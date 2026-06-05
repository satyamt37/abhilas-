public with sharing class API_POS_GenerateFailedPOSTransaction {
    public static API_POS_GenerateJSON.Request reqst = API_POS_AbstractHandler.requestTyped;
    
    public static String generateFailedPOSTransaction(
        List<Account> catCardAccountList,
        List<Account> catCardCorporateAccountList,
        List<Dealer_Location__c> lstDealerLoc,
        GC_CA_POS_APIGenericJSON.APIResponse authResponse
    ) {
        List<POS_Transactions__c> newCardTransactions = new List<POS_Transactions__c>();
        try { 
            POS_Transactions__c posOrder = new POS_Transactions__c();
            posOrder.Account__c = catCardCorporateAccountList != null && !catCardCorporateAccountList.isEmpty() ? catCardCorporateAccountList[0].Id : null; // corrected ID -> Id
            posOrder.CurrencyIsoCode = reqst.tenderCurrency; // corrected case
            posOrder.Converted_Currency__c = reqst.tenderForeignCurrency;
            if(!catCardAccountList.isEmpty()) {
                posOrder.Source_Database__c = !catCardAccountList.isEmpty() ? (catCardAccountList[0].Source__c) : ''; // corrected SOURCE__c -> Source__c
                posOrder.Transacting_Account_Name__c = !catCardAccountList.isEmpty() ? catCardAccountList[0].Name : '';
                posOrder.Transacting_Account_Number__c = !catCardAccountList.isEmpty() ? catCardAccountList[0].AccountNumber : '';// corrected accountNumber -> AccountNumber
                posOrder.Sub_Account_Number__c = (catCardAccountList[0].Parent.Account_Classification_TSYS__c == API_POS_Constants.SUB_ACCOUNT)
                    ? catCardAccountList[0].Parent.AccountNumber : ''; // corrected parent.accountNumber -> Parent.AccountNumber
                posOrder.Sub_Account_Name__c = (catCardAccountList[0].Parent.Account_Classification_TSYS__c == API_POS_Constants.SUB_ACCOUNT)
                    ? catCardAccountList[0].Parent.Name : ''; // corrected parent.Name -> Parent.Name
            }
            // Ensure the list is not empty before checking
            newCardTransactions.add(posOrder);

            if (!newCardTransactions.isEmpty()) {
                SObjectAccessDecision newCreatexaction = Security.stripInaccessible(
                    AccessType.CREATABLE,
                    newCardTransactions
                );
                insert newCreatexaction.getRecords();
                String posId = generateFailedPOSTransactionDetails(
                    catCardAccountList,
                    catCardCorporateAccountList,
                    newCreatexaction.getRecords(), // pass inserted records
                    lstDealerLoc,
                    authResponse
                );
                return posId;
            }
            return '';
        } catch(Exception e) {
            System.debug('e getMessage===> '+e.getMessage());
            System.debug('e getLineNumber===> '+e.getLineNumber());
            return '';
        }
    }

    public static String generateFailedPOSTransactionDetails(
        List<Account> catCardAccountList,
        List<Account> catCardCorporateAccountList,
        List<POS_Transactions__c> newCardTransactions,
        List<Dealer_Location__c> lstDealerLoc,
        GC_CA_POS_APIGenericJSON.APIResponse authResponse
    ) {
        try { 
            String posTransactionId = '';
            for (SObject strippedPos : newCardTransactions) {
                posTransactionId = strippedPos.Id;
            }
            List<POS_Transaction_Details__c> lstPosTransDetail = new List<POS_Transaction_Details__c>(); 
            if (posTransactionId != '') {
                POS_Transaction_Details__c posTransDetail = new POS_Transaction_Details__c();
                /**start us:40981 */
                List<TA_Country__c> countryRecord = new List<TA_Country__c>();
                List<String> countryCode = new List<String>();
                /**end us:40981 */
                if( catCardCorporateAccountList != null && catCardAccountList != null && 
                !catCardCorporateAccountList.isEmpty() && !catCardAccountList.isEmpty()) {
                    posTransDetail.Account__c = catCardCorporateAccountList[0].Id; // corrected ID -> Id
                    posTransDetail.Transacting_Account_Name__c = catCardAccountList[0].Name;
                    posTransDetail.Transacting_Account_Number__c = catCardAccountList[0].AccountNumber; // corrected accountNumber -> AccountNumber
                    posTransDetail.Transacting_Account__c = catCardAccountList[0].Id;    
                    posTransDetail.Sub_Account_Name__c = (catCardAccountList[0].Parent.Account_Classification_TSYS__c == API_POS_Constants.SUB_ACCOUNT)
                        ? catCardAccountList[0].Parent.Name : '';
                    posTransDetail.Sub_Account_Number__c = (catCardAccountList[0].Parent.Account_Classification_TSYS__c == API_POS_Constants.SUB_ACCOUNT)
                        ? catCardAccountList[0].Parent.AccountNumber : '';
                        posTransDetail.Source_Database__c = catCardAccountList[0].Source__c; // corrected source__c -> Source__c
                }
                    posTransDetail.Financing_Offer__c = (reqst.financingOfferId != null && reqst.financingOfferId != '') ? reqst.financingOfferId : null;
                /**start us:40981 */
                countryCode = String.isNotEmpty(posTransDetail.Source_Database__c) ? posTransDetail.Source_Database__c.split('_') : countryCode;
                if (!countryCode.isEmpty()) {
                    countryRecord = [
                        SELECT Id, Name, Country_Code__c, Bank_Id_Number__c, POS_Auth_Expiration_Days__c
                        FROM TA_Country__c 
                        WHERE Country_Code__c = :countryCode[1]
                        WITH USER_MODE
                    ];
                }
                Integer ExpirationDays = 30; // US 64739 // Adding default value for fall back option
                if (!countryRecord.isEmpty()) {
                    posTransDetail.Country__c = countryRecord[0].Id;
                    ExpirationDays = countryRecord[0].POS_Auth_Expiration_Days__c != null
                        ? Integer.valueOf(countryRecord[0].POS_Auth_Expiration_Days__c)
                        : ExpirationDays;
                }
                posTransDetail.Dealer_Location__c = lstDealerLoc[0].Id;
                /**end us:40981 */
                posTransDetail.Transaction_Type__c = (reqst.financingOfferId != null && reqst.financingOfferId != '')
                    ? API_POS_Constants.FINANCING_OFFER
                    : API_POS_Constants.SALE;
                if (API_POS_Utility.IS_CARD_COMMERCE) { //36868
                    posTransDetail.Transaction_Status__c = 'SystemError';
                    posTransDetail.Batch_Status__c = '';
                    posTransDetail.Online_Order_ID__c = reqst.onlineOrderId;
                } else {
                    posTransDetail.Transaction_Status__c = 'SystemError';
                    //47591 - Batch Status should be Pending Capture only for Sale & TSYS Approved POS TRXs.
                    posTransDetail.Batch_Status__c = reqst.isImmediateCapture == true && authResponse.statusMsg == API_POS_Constants.APPROVED
                        ? API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('Batch_Status_Pending_Capture').SF_Value__c
                        : '';
                }
                
                posTransDetail.Transaction_Date__c = System.now(); //Changed to System.now() for US 59221
                posTransDetail.Tender_Amount__c = Decimal.valueOf(reqst.tenderAmount);
                posTransDetail.Tender_Amount_Converted__c = reqst.tenderAmountForeignCurrency;
                posTransDetail.Approval_Code__c = authResponse != null ? authResponse.approvalCode : '';
                posTransDetail.Auth_ID__c = authResponse != null ? authResponse.authId : '';
                System.debug('**ExpirationDays***' + ExpirationDays);
                posTransDetail.Auth_Expiration__c = System.today().addDays(ExpirationDays);
                
                posTransDetail.Dealer_Code__c = lstDealerLoc[0].Dealer_Code__c;
                posTransDetail.Dealer_Name__c = lstDealerLoc[0].Dealer_Name__c;
                posTransDetail.Dealer_Location_Code__c = lstDealerLoc[0].Name;
                posTransDetail.Dealer_Location_Name__c = lstDealerLoc[0].Dealer_Location_Name__c;
                posTransDetail.Origination_System__c = reqst.originApplicationName;
                /**US - 80042 Starts */
                String dealerCustomerNumber1 = reqst.dealerCustomerNumber;
                if (String.isNotBlank(dealerCustomerNumber1)) {
                    posTransDetail.Dealer_Customer_Number__c = dealerCustomerNumber1.replaceAll('\\s+', '');
                }
                String dealerInvoiceNumber1 = reqst.dealerDocumentNumber;
                if (String.isNotBlank(dealerInvoiceNumber1)) {
                    posTransDetail.Dealer_Invoice_Number__c = dealerInvoiceNumber1.replaceAll('\\s+', '');
                }
                /**US - 80042 Ends */
                posTransDetail.Dealer_Invoice_Type__c = reqst.invoiceType;
                //Check if orderTotalAmount value is available US:83434
                if (reqst.orderTotalAmount != null && reqst.orderTotalAmount != '') {
                    posTransDetail.Dealer_Invoice_Total__c = Decimal.valueOf(reqst.orderTotalAmount);
                }
                posTransDetail.Dealer_Invoice_Total_Converted__c = reqst.orderTotalAmountForeignCurrency;
                posTransDetail.CurrencyIsoCode = reqst.tenderCurrency;
                posTransDetail.Converted_Currency__c = reqst.tenderForeignCurrency;
                posTransDetail.POS_Transaction_Number__c = posTransactionId;
                if (authResponse != null && authResponse.TransactionDate != null) {
                    posTransDetail.Effective_Date_FISV__c = authResponse.TransactionDate;
                }
                if (authResponse != null && authResponse.TransactionTime != null) {
                    posTransDetail.Effective_Time_FISV__c = authResponse.TransactionTime;
                }
                lstPosTransDetail.add(posTransDetail);
                if (!lstPosTransDetail.isEmpty()) {
                    SObjectAccessDecision newCreatePosTrxDetail = Security.stripInaccessible(
                        AccessType.CREATABLE,
                        lstPosTransDetail
                    );
                    insert newCreatePosTrxDetail.getRecords();
                    return newCreatePosTrxDetail.getRecords()[0].Id;
                }
                return '';
            }
            // If posTransactionId is empty, return safe default
            return '';
        } catch(Exception e) {
            System.debug('e getMessage===> '+e.getMessage());
            System.debug('e getLineNumber===> '+e.getLineNumber());
            return '';
        }
    }
}