public with sharing class GC_CPC_POS_OrderController {
    @AuraEnabled
    public static String createOrder(
        String dealerCustomerNumber,
        String dealerInvoiceNumber,
        String dealerInvoiceType,
        String dealerWorkOrderNumber,
        Decimal dealerInvoiceAmount,
        Id accountID,
        Id contactID,
        String serializedTransactionList,
        String customerContactName
    ){
        try{
            // Deserialize list of Prepaid Credit Transaction details
            List<TransactionWrapper> transactionList = (List<TransactionWrapper>)System.JSON.deserialize(serializedTransactionList, List<TransactionWrapper>.class);

            if (transactionList.size() > 0) {
                // Get Account from DB
                List<Account> accounts = [
                    SELECT ID, Name, AccountNumber, CurrencyIsoCode, SOURCE__c
                    FROM Account WHERE ID = :accountID
                    WITH USER_MODE
                ];

                if(accounts == null || accounts.size() == 0){
                    return null;
                }
            
                // Create Prepaid Credit POS Order
                CPC_Prepaid_Credit_POS_Order__c posOrder = new CPC_Prepaid_Credit_POS_Order__c(
                    Account__c = accounts[0].ID,
                    CPC_Transacting_Account_Name__c = accounts[0].Name,
                    CPC_Transacting_Account_Number__c = accounts[0].AccountNumber,
                    CurrencyIsoCode = accounts[0].CurrencyIsoCode,
                    Source__c = accounts[0].SOURCE__c,
                    CPC_Dealer_Customer_Number__c = dealerCustomerNumber,
                    CPC_Dealer_Invoice_Number__c = dealerInvoiceNumber,
                    CPC_Dealer_Invoice_Type__c = dealerInvoiceType,
                    CPC_Dealer_Work_Order_Number__c = dealerWorkOrderNumber,
                    CPC_Dealer_Invoice_Amount__c = dealerInvoiceAmount,
                    CPC_Transacting_Contact_Name__c = customerContactName,
                    CPC_Origination_System__c = 'POS'// US:73168- this value should be static hence hardcoded.
                );

                // Get Contact from DB
                if (String.isNotBlank(contactID)) {
                    Contact con = new ContactUtil().getContactShare(contactID);
                    if (String.isBlank(con.Dealer_Location__r.Name)) {
                        return 'EMPTY_DEALER_LOCATION';
                    }
                    posOrder.Dealer_Name__c = con.Dealer_Location__r.Dealer_Name__c;
                    posOrder.CPC_Dealer_Code__c = con.Dealer_Location__r.Dealer_Code__c;
                    posOrder.CPC_Dealer_Location_Name__c = con.Dealer_Location__r.Dealer_Location_Name__c;
                    posOrder.CPC_Dealer_Location_Code__c = con.Dealer_Location__r.Name;
                    posOrder.CPC_Dealer_Location__c = con.Dealer_Location__c; // US 66062 - Clay Phillips
                }

                CPC_Prepaid_Credit_POS_Order__c posOrderNumber = new OrderUtil().createOrderShare(posOrder);

                // Added for code refactor removing query in forloop 
                list<String> catCreditIds = new list<String>();
                for(TransactionWrapper wrapper : transactionList) {
                    catCreditIds.add(wrapper.catCreditId);
                }

                Map<String, CPC_Prepaid_Credit__c> catCreditsMap = new Map<String, CPC_Prepaid_Credit__c>();
                for(CPC_Prepaid_Credit__c catCredit : [SELECT Id, Name, CurrencyIsoCode, Source__c FROM CPC_Prepaid_Credit__c WHERE Id IN :catCreditIds WITH USER_MODE]){
                    catCreditsMap.put(catCredit.Name, catCredit);
                }
                
                if(catCreditsMap != null && catCreditsMap.size() > 0){
                    // Create Prepaid Credit transactions for the above order number
                    for (TransactionWrapper wrapper : transactionList) {
                        CPC_Prepaid_Credit_Transaction__c xaction = new CPC_Prepaid_Credit_Transaction__c(
                            CurrencyIsoCode = catCreditsMap.get(wrapper.catCreditName).CurrencyIsoCode,
                            Source__c = catCreditsMap.get(wrapper.catCreditName).Source__c,
                            CPC_Prepaid_Credit__c =  catCreditsMap.get(wrapper.catCreditName).Id,
                            CPC_Prepaid_Credit_POS_Order__c = posOrderNumber.ID,
                            CPC_Transacting_Account_Name__c = accounts[0].Name,
                            CPC_Transacting_Account_Number__c = accounts[0].AccountNumber,
                            CPC_Transaction_Amount__c = (-1 * wrapper.amountApplied).setScale(2, RoundingMode.HALF_UP),  // Insert as negative // US 47156
                            CPC_Prepaid_Credit_Balance_Remaining__c = wrapper.remainingBalance,
                            CPC_Transaction_Date__c = Date.today(),
                            CPC_Transaction_Type__c = 'PURCHASE'// US:73168- this value should be static hence hardcoded.
                            // TODO: Populate other fields later if needed
                        );
                        new TransactionUtil().createTransactionShare(wrapper.catCreditName, xaction);
                    }
                }

                return posOrderNumber.Name;
            } else{
                return null;
            }
        } catch(exception ex){
            System.debug(Logginglevel.INFO, ex.getStackTraceString());
            throw new AuraHandledException(ex.getMessage());
        }
    }

    // Trampoline to "bounce" up into "with sharing" context
    // changed to private shankar US: 52649
    private without sharing class OrderUtil {
        private  CPC_Prepaid_Credit_POS_Order__c createOrderShare(CPC_Prepaid_Credit_POS_Order__c posOrder) {
             List< Database.SaveResult> posOrderRec = New List< Database.SaveResult>();  
            try {
                List<CPC_Prepaid_Credit_POS_Order__c> posOrderObjRecord= new List<CPC_Prepaid_Credit_POS_Order__c>();
                posOrderObjRecord.add(posOrder);
                SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE,posOrderObjRecord);
                posOrderObjRecord = securityDecision.getRecords();
                posOrderRec = Database.insert(posOrderObjRecord, false,Accesslevel.USER_MODE);
            //    insert posOrder;
            } catch(Exception e) {
                System.debug(Logginglevel.ERROR, e.getMessage());
                System.debug(Logginglevel.INFO, e.getStackTraceString());
                throw new AuraHandledException(e.getMessage());
            }
            // Get POS Order Name (i.e. AutoNumber generated after insert)
            // System.debug('Inserted POS Order: ' + posOrderRec);
            CPC_Prepaid_Credit_POS_Order__c recordedOrder = [
                SELECT ID, Name FROM CPC_Prepaid_Credit_POS_Order__c WHERE ID = :posOrderRec[0].Id WITH USER_MODE
            ];
            return recordedOrder;
        }
    }

    // Trampoline to "bounce" up into "with sharing" context
    // changed to private shankar US: 52649
    private without sharing class TransactionUtil {
        private  void createTransactionShare(String ppcNumber, CPC_Prepaid_Credit_Transaction__c xaction) {
           List<CPC_Prepaid_Credit_Transaction__c> xactionObjRecords = new List<CPC_Prepaid_Credit_Transaction__c>();
           xactionObjRecords.add(xaction);
           SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, xactionObjRecords);
           List<CPC_Prepaid_Credit_Transaction__c> sanitizedRecords = securityDecision.getRecords();
           Database.SaveResult[] results = Database.insert(sanitizedRecords, false,Accesslevel.SYSTEM_MODE);
           Database.SaveResult result = results[0];
            
            if (!result.isSuccess()) {
                String errorMessage = '';
                for(Database.Error err : result.getErrors()) {
                    errorMessage += 'Fields: ' + err.getFields() + ', ';
                    errorMessage += 'Message: ' + err.getMessage() + ', ';
                    errorMessage += 'Status: ' + err.getStatusCode() + ', ';
                }
                errorMessage += 'PPC Number: $' + ppcNumber + '$';
                throw new AuraHandledException(errorMessage);
            }
        }
    }

    // Trampoline to "bounce" up into "with sharing" context
    // changed to private shankar US: 52649
    private without sharing class ContactUtil {
        private  Contact getContactShare(String contactID) {
           try {
                Contact con = [
                    SELECT ID,
                    Dealer_Location__c, // US 66062 - Clay Phillips
                    Dealer_Location__r.Dealer_Code__c,
                    Dealer_Location__r.Dealer_Name__c,
                    Dealer_Location__r.Name,
                    Dealer_Location__r.Dealer_Location_Name__c
                    FROM Contact WHERE ID = :contactID WITH USER_MODE
                ];
                return con;
            } catch(Exception e) {
                System.debug(Logginglevel.ERROR, e.getMessage());
                System.debug(Logginglevel.INFO, e.getStackTraceString());
                throw new AuraHandledException(e.getMessage());
            } 
        }
    }

    public class TransactionWrapper {
        public String catCreditId;
        public String catCreditName;
        public Decimal amountApplied;
        public Decimal remainingBalance;
    }
}