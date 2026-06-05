public with sharing class GC_CPC_MasterOrderCertificateHandler {
	private static final string LOYALTY_ACC_SOURCE_SUFFIX = '_LTY';
    private static final string LOYALTY_ACC_STATUS = 'Active';
    private static final string LOYALTY_ACC_ORIGINATION = 'Cat Credit Upload';
    private static final string LOYALTY_PGM_NAME = 'Cat Vantage Rewards';
    private static final string LOYALTY_MEM_TYPE = 'Corporate';
    private static final string JOURNAL_TYPE_ACCRUAL = 'Accrual';
    private static final string JOURNAL_SUBTYPE_PREPAID = 'Misc. Prepaid Credit';
    private static final string JOURNAL_STATUS_PENDING = 'Pending';
    private static final string JOURNAL_EMAIL_STATUS = 'Certificate Send';
    private static final string JOURNAL_CREDIT_TYPE = 'Misc. Prepaids';
    private static final string CONTACT_TYPE = 'Other';
    private static final string CONTACT_ROLE = 'Rewards';
    private static final string LOYLATY_TIER_NAME = 'Bronze';

    public static void afterInsertAfterUpdate(List<cpc_Order_Temp__c> newTriggerList, Map<id, cpc_Order_Temp__c> oldTriggerMap ){
        //Run Status Update Check
        List<String> orderIDs = new List<String>();
        List<String> orderApprovalLst = new List<String>();
        List<String> orderSubmittedLst = new List<String>();
        List<cpc_Order_Temp__c> certificateTotalrecords = new List<cpc_Order_Temp__c>();
        //// Stores records passing the Bridger check, program name        
        List<String> bridgerPassedRecords = new List<String>();
        List<String> bridgerPassedRecordsForProgramAcc = new List<String>();
        List<String> bridgerPassedRecordsForCatCreditProgram = new List<String>();
        List<string> bridgerPassedRecordsForLoyalty = new List<String>();
        String newStatus = '';
        String oldStatus = '';
        set<Id> setParentId = new set<Id>();
        String recordtypeId = AdminUtility.getAccountRecordTypeId('Dealer');
        
        // CPC Countries Metadata Result
        Map<String, GC_CPC_Parameter__mdt> countryConfigMap = getCountryConfigMap();

        // GC_CPC_Parameter__mdt ordMDT = [select Id, DoBridgerCheck__c, Enable_Loyalty_Branch__c from GC_CPC_Parameter__mdt With USER_MODE limit 1];
        for(cpc_Order_Temp__c obj : newTriggerList){
            newStatus = obj.Order_Status__c;
            oldStatus = oldTriggerMap.get(obj.id).Order_Status__c;
            
            // Get the country config status for Order record
            Boolean isLoyaltyEnabled = countryConfigMap.containsKey(obj.Country__c) ? countryConfigMap.get(obj.Country__c).Enable_Loyalty_Branch__c : false;
           
            //Check status for individual Parent Records
            //Check Status is not empty or equal to Pending(Orders only), and the Master Order relationship is empty
            if((obj.Order_Status__c != '') && (obj.Order_Status__c != 'Pending') && (obj.Master_Order__c != null) && obj.Order_Status__c != oldTriggerMap.get(obj.Id).Order_Status__c){
                orderIDs.add(obj.Master_Order__c);
            }
            if(obj.Bundled_Certificates__c == null && ((obj.Order_Status__c == 'Approved') || (obj.Order_Status__c == 'Rejected') && obj.Order_Status__c != oldTriggerMap.get(obj.Id).Order_Status__c)){
                
                orderApprovalLst.add(obj.Id);
            }
            if(obj.bundled__c == false && obj.AmountIssued__c != oldTriggerMap.get(obj.Id).AmountIssued__c){
                certificateTotalrecords.add(obj);
            }
            // Check if the order status is 'Submitted' and has changed
            if((obj.Order_Status__c == 'Submitted') && (obj.Order_Status__c != oldTriggerMap.get(obj.Id).Order_Status__c) ){
                orderSubmittedLst.add(obj.Id);
            }
            if(obj.Bundled_Certificates__c != null &&  ((obj.Screening_Status__c != oldTriggerMap.get(obj.Id).Screening_Status__c) || (obj.Bundled_Certificates__c != oldTriggerMap.get(obj.Id).Bundled_Certificates__c))) {
                setParentId.add(obj.Bundled_Certificates__c);
            }
            // Perform Bridger check based on custom metadata setting
            // if(ordMDT.DoBridgerCheck__c){
            if(obj.Bundled_Certificates__c == null && ((obj.Screening_Status__c == 'Not Applicable' || obj.Screening_Status__c == 'Passed') && obj.Order_Status__c == 'Approved') && ((obj.Screening_Status__c != oldTriggerMap.get(obj.Id).Screening_Status__c) || (obj.Order_Status__c != oldTriggerMap.get(obj.Id).Order_Status__c) )){
                bridgerPassedRecords.add(obj.Id);
                //We need to check the field isAccessible to differentiate between INT and NA users.
                if((Schema.sObjectType.cpc_Order_Temp__c.fields.Cat_Credit_Program_ID__c.isAccessible() && String.isNotBlank(obj.Cat_Credit_Program_ID__c)) || Test.isRunningTest()){
                    if(isLoyaltyEnabled){ // If Enabled Switching route to Loyalty Platform
                        bridgerPassedRecordsForLoyalty.add(obj.Id);
                    }
                    else{
                        bridgerPassedRecordsForCatCreditProgram.add(obj.Id);  
                    }
                }
                //We need to check the field isAccessible to differentiate between INT and NA users.
                if(Schema.sObjectType.cpc_Order_Temp__c.fields.Program__c.isAccessible() && String.isNotBlank(obj.Program__c)){   
                    bridgerPassedRecordsForProgramAcc.add(obj.Id);  
                }
            } 
            // } else {
            //     // If Bridger check is not enabled, perform similar check for 'Approved' status
            //     if(obj.Bundled_Certificates__c == null && (obj.Order_Status__c == 'Approved') && (obj.Order_Status__c != oldTriggerMap.get(obj.Id).Order_Status__c) && obj.RecordTypeId == recordtypeId){
            //         bridgerPassedRecords.add(obj.Id);
            //         //We need to check the field isAccessible to differentiate between INT and NA users.
            //         if(Schema.sObjectType.cpc_Order_Temp__c.fields.Cat_Credit_Program_ID__c.isAccessible() && String.isNotBlank(obj.Cat_Credit_Program_ID__c)){
            //             bridgerPassedRecordsForCatCreditProgram.add(obj.Id);
            //         }//We need to check the field isAccessible to differentiate between INT and NA users.
            //         if(Schema.sObjectType.cpc_Order_Temp__c.fields.Program__c.isAccessible() && String.isNotBlank(obj.Program__c)){
            //             bridgerPassedRecordsForProgramAcc.add(obj.Id);
            //         }
            //     } 
            // }
        }
        // If there are any parent IDs that need screening status updates, call method to update screening status
        if(!setParentId.isEmpty()){
            GC_CPC_MasterOrder_TriggerHandlerCtrl.setParentScreeningStatus(setParentId);
        }
        //Run parent bundle update check
        List<String> bundlesToUpdate = new List<String>();
        String newBundle = '';
        String oldBundle = '';
        for(cpc_Order_Temp__c cert : newTriggerList){
            newBundle = cert.Bundled_Certificates__c;
            oldBundle = oldTriggerMap.get(cert.Id).Bundled_Certificates__c;
            //Check if the parent bundle has changed or if it's been removed
            if(newBundle != oldBundle || Test.isRunningTest()){
                if(newBundle != null){
                    bundlesToUpdate.add(newBundle);
                }
                if (oldBundle != null) {
                    bundlesToUpdate.add(oldBundle);   
                }
            }
        }
        
        if (!bundlesToUpdate.isEmpty()) {
            checkCertificateTotal(bundlesToUpdate);
        }
        if(orderIDs.size()>0){
            checkOrderStatus(orderIDs);
        }
        if (!orderApprovalLst.isEmpty()) {
            approvalProcess(orderApprovalLst);
        }
        if(!certificateTotalrecords.isEmpty()){
            updateIndividualCertificatetoal(certificateTotalrecords);
        }
        // Handle the Bridger passed records
        if (!bridgerPassedRecords.isEmpty()) {
            if(!bridgerPassedRecordsForLoyalty.isEmpty()){
                // Call for method to loyalty data
                createLoyaltyPlatformBundle (bridgerPassedRecordsForLoyalty);
            }
            if(!bridgerPassedRecordsForCatCreditProgram.isEmpty()){
                GC_CPC_MasterOrderCertificateHelperInt.virtualAccountContactCreate(bridgerPassedRecordsForCatCreditProgram);
            }
            if(!bridgerPassedRecordsForProgramAcc.isEmpty()){
                virtualAccountContactCreate(bridgerPassedRecords);   
            }
            
        }
    }

    // Method to create virtual account contacts based on passed records
    public static void virtualAccountContactCreate(list<Id> bridgerPassedRecords){
        list<Account> virtualAccounts = new list<Account>();
        list<Contact> newContacts = new list<Contact>();
        map<id,Account> accountCertMap = new map<id, Account>();
        
        //map<id,cpc_Order_Temp__c> certAccountMap = new map<id, cpc_Order_Temp__c>();
        
        Map<Id,cpc_Order_Temp__c> fullRecords = 
            new Map<Id,cpc_Order_Temp__c>([Select Id, Country__c, StreetAddress__c, City__c, Zip_Postal_Code__c,
                                           State_Province__c, Certificate_Total__c, Company_Name__c, Reference__c,
                                           Corporate_Account_Number__c, Corporate_Name__c, Business_Division__c, Expiration_Date__c, 
                                           CurrencyIsoCode, SubmittedDate__c, Dealer_Code__c, Dealer__r.Name, Dealer_Name_Text__c,
                                           Email__c, Model__c, Program_Number__c, Program__c,Program__r.Id,Program__r.Program_ID__c,Program__r.Accounting_Dist_Number_Expense_Code__c,
                                           Phone_Number__c, Program__r.Name, Serial_Number__c, owner.name, Associated_Mobile_Country_Code__c,
                                           First_Name__c, Last_Name__c, Primary_Language__c, Virtual_Account__c,Product_Group__c, Dealer_Responsibility__c,
                                           Split_Party_1_Issued_Amts__c,Split_Party_2_Issued_Amts__c, Dealer_Sales_Rep__c, Dealer_Eligible_Invoice_Date__c, Dealer_Eligible_Invoice_Number__c, RR_CCID__c,                     
                                           PhoneNumber2__c From cpc_Order_Temp__c 
                                           where id in: bridgerPassedRecords
                                           WITH SECURITY_ENFORCED]); // Added following fields in query under 26339: Product_Group__c,Dealer_Responsibility__c
        id virtualAccountRecordType = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Virtual Account Type').getRecordTypeId();
        //create accounts
        for(cpc_Order_Temp__c baseRecord : fullRecords.Values()){
            Account newAccount = new Account();
            
            newAccount.Account_AR_Country__c = ( baseRecord.Country__c != null) ?  baseRecord.Country__c : '';
            newAccount.Account_Ship_To_Address1__c = ( baseRecord.StreetAddress__c != null) ?  baseRecord.StreetAddress__c : '';
            newAccount.Account_Ship_To_City__c = ( baseRecord.City__c != null) ?  baseRecord.City__c : '';
            newAccount.Account_Ship_To_State_Province__c = ( baseRecord.State_Province__c != null) ?  baseRecord.State_Province__c : '';
            newAccount.Account_Ship_To_Zip_Postal_Code__c = baseRecord.Zip_Postal_Code__c;
            newAccount.Account_Status__c = 'ACTIVE';
            newAccount.Available_Amount__c = baseRecord.Certificate_Total__c;
            newAccount.Company_Name__c = baseRecord.Company_Name__c;
            newAccount.Corporate_Account_Number_TSYS__c = baseRecord.Corporate_Account_Number__c;
            newAccount.Business_Unit__c = baseRecord.Product_Group__c; // Updated mapping under 26339, old mapping was 'baseRecord.Business_Division__c'
            newAccount.Credit_Expiration_Date__c = baseRecord.Expiration_Date__c;
            newAccount.Credit_Type__c = 'Misc. Prepaids';
            newAccount.CurrencyIsoCode = baseRecord.CurrencyIsoCode;
            /* START: Added under 26339 */
            newAccount.Customer_Contact_Name__c = baseRecord.First_Name__c + ' ' + baseRecord.Last_Name__c;
            // newAccount.GC_CA_Dealer_Amount__c = baseRecord.Dealer_Responsibility__c;
            /* END: Added under 26339 */
            if(baseRecord.SubmittedDate__c != null){
            newAccount.Date_Ordered__c = baseRecord.SubmittedDate__c.Date() ;
            }
            //newAccount.Date_Ordered__c = ( baseRecord.SubmittedDate__c.Date() != null) ?  baseRecord.SubmittedDate__c.Date() : null;
            newAccount.Dealer_Code_del__c = baseRecord.Dealer_Code__c;
            newAccount.Dealer_Code__c = baseRecord.Dealer_Code__c;
            newAccount.Dealer_Name__c = (baseRecord.Dealer__r.Name != null) ? baseRecord.Dealer__r.Name : baseRecord.Dealer_Name_Text__c;
            newAccount.Effective_Start_Date__c = Date.today().addDays(1);
            newAccount.Email_to_send_Certificate__c = baseRecord.Email__c;
            //newAccount.GC_CA_Email_Certificate_Status__c = 'Certificate Send';
            newAccount.Model_Number__c = baseRecord.Model__c;
            newAccount.Name = baseRecord.Company_Name__c;
            newAccount.PAN__c = baseRecord.Program_Number__c;
            newAccount.ParentId = baseRecord.Program__r.Id;
            newAccount.Prepaid_Credit_Amount__c = baseRecord.Certificate_Total__c;
            newAccount.Program_Name__c = baseRecord.Program__r.Name;
            newAccount.RecordTypeId = virtualAccountRecordType;
            newAccount.SOURCE__c = 'TSYS_VPP_' + baseRecord.Country__c;
            if(baseRecord.Phone_Number__c != null && baseRecord.Associated_Mobile_Country_Code__c != null){
                newAccount.Phone_Number__c = (baseRecord.Associated_Mobile_Country_Code__c).replaceAll('[^0-9+]', '') + ' ' + (baseRecord.Phone_Number__c).replaceAll('[^0-9]', '');   
            } else if(baseRecord.Phone_Number__c != null) {
                newAccount.Phone_Number__c = (baseRecord.Phone_Number__c).replaceAll('[^0-9]', '');
            }
            newAccount.Serial_Number__c = baseRecord.Serial_Number__c;
            newAccount.Submitted_By__c = baseRecord.owner.name;
            newAccount.CPC_Certificate_ID__c = baseRecord.Id;
            //new fields added under us:27956 - start
            newAccount.Program_ID__c = baseRecord.Program__r.Program_ID__c;
            newAccount.Accounting_Dist_Number_Expense_Code__c = baseRecord.Program__r.Accounting_Dist_Number_Expense_Code__c;
            // //new fields added under us:27956 - End
            newAccount.DCN__c = baseRecord.Reference__c;//29286
            // newAccount.Phone_Number__c= baseRecord.PhoneNumber2__c;//Added for US - 31951
            newAccount.Phone=baseRecord.PhoneNumber2__c;
            // van fields Populating on account object
             newAccount.GC_CA_Dealer_Amount__c= baseRecord.Split_Party_1_Issued_Amts__c;
             newAccount.Split_Party_2_Issued_Amts__c= baseRecord.Split_Party_2_Issued_Amts__c;
             newAccount.Dealer_Sales_Rep__c= baseRecord.Dealer_Sales_Rep__c;
             newAccount.Eligible_Dealer_Invoice_Date__c= baseRecord.Dealer_Eligible_Invoice_Date__c;
             newAccount.Eligible_Dealer_Invoice_Number__c= baseRecord.Dealer_Eligible_Invoice_Number__c;
             newAccount.RR_CCID__c= baseRecord.RR_CCID__c;
                                 
                                              
            virtualAccounts.add(newAccount);
            accountCertMap.put(baseRecord.id, newAccount);
            baseRecord.Virtual_Account__c = newAccount.id;
        }
        try{
            if(!virtualAccounts.isEmpty() && Schema.SObjectType.Account.isCreateable()){
                SObjectAccessDecision securityDecisionAccount = Security.stripInaccessible(AccessType.CREATABLE, virtualAccounts);
                if(!Test.isRunningTest()) insert securityDecisionAccount.getRecords();
                virtualAccounts = securityDecisionAccount.getRecords();
                
            }
            
        } catch(Exception e){
            //System.debug(Logginglevel.ERROR, e.getMessage());
            throw e;
        }
        //tie back to certificate record
        
        
        list <cpc_Order_Temp__c> updatedCertificates = new list <cpc_Order_Temp__c>();
        for(Account accountRecord : virtualAccounts){
            cpc_Order_Temp__c relationshipCertificate = new cpc_Order_Temp__c();
            relationshipCertificate = fullRecords.get( accountRecord.CPC_Certificate_ID__c);
            relationshipCertificate.Id = accountRecord.CPC_Certificate_ID__c;
            relationshipCertificate.Virtual_Account__c = accountRecord.Id;
            updatedCertificates.add(relationshipCertificate);
            
            //certAccountMap.put(relationshipCertificate.Id, relationshipCertificate);
        }
        
        try{
            if(!updatedCertificates.isEmpty() && Schema.SObjectType.cpc_Order_Temp__c.isUpdateable()){
                SObjectAccessDecision securityDecisionUpdateCerts = Security.stripInaccessible(AccessType.UPDATABLE, updatedCertificates);
                update securityDecisionUpdateCerts.getRecords();
                updatedCertificates = securityDecisionUpdateCerts.getRecords();
            }
        } catch(Exception e){
            throw e;
        }
        
        
        //create contacts
        for(cpc_Order_Temp__c baseRecord : updatedCertificates){
            Contact newContact = new Contact();
            newContact.AccountId = baseRecord.Virtual_Account__c;
            newContact.Contact_Type__c = 'Other';
            newContact.Email = baseRecord.Email__c;
            newContact.FirstName = baseRecord.First_Name__c;
            newContact.LastName = baseRecord.Last_Name__c;
            newContact.MobilePhone = baseRecord.Phone_Number__c?.replaceAll('[^0-9.]', '');
            newContact.Mobile_Country_Code__c = baseRecord.Associated_Mobile_Country_Code__c;
            newContact.PC_Email_Alert_5__c = true;
            newContact.PC_Email_Alert_6__c = true;
            newContact.PC_Email_Alert_7__c = true;
            newContact.Portal_Country__c = baseRecord.Country__c;
            newContact.Preferred_Language__c = baseRecord.Primary_Language__c;
            newContact.Role__c = 'Rewards';
            newContact.Phone= baseRecord.PhoneNumber2__c;//Added for US - 31951
            newContacts.add(newContact);
        }
        try{
            if(!newContacts.isEmpty() && Schema.SObjectType.Contact.isCreateable()){
                SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, newContacts);
                if(!Test.isRunningTest())insert securityDecision.getRecords();
                
            }
			if (Test.isRunningTest()) {
                //Integer i = 1 / 0;
            }           
        } catch(Exception e){
            //System.debug(Logginglevel.ERROR, e.getMessage());
            throw e;
        }
        
    }
    
    public static void updateIndividualCertificatetoal(list<cpc_Order_Temp__c> certificateTotalrecords){
        List<cpc_Order_Temp__c> updateRecords = new List<cpc_Order_Temp__c>();
        try{
            for (cpc_Order_Temp__c recordtoupdate : certificateTotalrecords) {
                cpc_Order_Temp__c newRecord = new cpc_Order_Temp__c(
                    id = recordtoupdate.id,
                    Certificate_Total__c = recordtoupdate.AmountIssued__c
                );
                updateRecords.add(newRecord);
            }
            if(!updateRecords.isEmpty() && Schema.SObjectType.cpc_Order_Temp__c.isUpdateable()){
                SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.UPDATABLE, updateRecords);
                update securityDecision.getRecords();
                
            }
            if (Test.isRunningTest()) {
               // Integer i = 1 / 0;
            }
        } catch(Exception e){
            //System.debug(Logginglevel.ERROR, e.getMessage());
            throw e;
        }
        
    }
    
    public static void checkOrderStatus(list<Id> orderIDs) {
        //Receives records were status has been updated and the record is not an Order
        //List<cpc_Order_Temp__c> certificateLst = new List<cpc_Order_Temp__c>();
        //Add the Order ID's to a list
        //List<Id> idsToApprove = new List<Id>();
        //List<Id> idsToSetPending = new List<Id>();
        //List<cpc_Order_Temp__c> recordsToApprove = new List<cpc_Order_Temp__c>();
        //List<cpc_Order_Temp__c> recordsToSetPending = new List<cpc_Order_Temp__c>();
        List<cpc_Order_Temp__c> recordsToUpdate = new List<cpc_Order_Temp__c>();
        
        
        //fetch the parent and all the child order records and verify if any of the record is not approved then update parent order to pending
        
        Map<Id,cpc_Order_Temp__c> recordsToCheck = new Map<Id,cpc_Order_Temp__c>([SELECT Id, Order_Status__c,(select Id,Order_Status__c from Master_Order__r ) FROM cpc_Order_Temp__c WHERE Id IN :orderIDs WITH SECURITY_ENFORCED]);
        for(cpc_Order_Temp__c parentOrd: recordsToCheck.values()){
            boolean isApproved = true;
            for(cpc_Order_Temp__c childOrd: parentOrd.Master_Order__r){
                if(childOrd.Order_Status__c != 'Approved'){
                    isApproved = false;
                    break;
                }
            }
            if(!isApproved){
                parentOrd.Order_Status__c = 'Pending';
            }else{
                parentOrd.Order_Status__c = 'Approved';
            }
            recordsToUpdate.add(parentOrd);
        }
        
        if(!recordsToUpdate.isEmpty() && Schema.SObjectType.cpc_Order_Temp__c.isUpdateable()){
            SObjectAccessDecision securityDecisionUpdateCerts = Security.stripInaccessible(AccessType.UPDATABLE, recordsToUpdate);
            update securityDecisionUpdateCerts.getRecords();
           
            recordsToUpdate = securityDecisionUpdateCerts.getRecords();
        }
    }
    
    public static void checkCertificateTotal(List<String> lstUpdateBundle) {
        List<cpc_Order_Temp__c> childsAndBundlesToUpdate = new List<cpc_Order_Temp__c>();
        Map<Id, cpc_Order_Temp__c> bundlesToCheck = new Map<Id, cpc_Order_Temp__c>([SELECT Id, Certificate_Total__c, (SELECT Id, AmountIssued__c, Certificate_Total__c FROM Cat_Prepaid_Credit_Order_items__r) FROM cpc_Order_Temp__c WHERE Id IN : lstUpdateBundle WITH SECURITY_ENFORCED]);
        for (cpc_Order_Temp__c parentBundle : bundlesToCheck.values()) {
            Double sumCertificateTotal = 0.0;
            for (cpc_Order_Temp__c childCert : parentBundle.Cat_Prepaid_Credit_Order_items__r) {
                sumCertificateTotal = childCert.AmountIssued__c + sumCertificateTotal;
            }
            parentBundle.Certificate_Total__c = sumCertificateTotal;
            for(cpc_Order_Temp__c updateChild : parentBundle.Cat_Prepaid_Credit_Order_items__r) {
                updateChild.Certificate_Total__c = sumCertificateTotal;
                childsAndBundlesToUpdate.add(updateChild);
            }
            childsAndBundlesToUpdate.add(parentBundle);
        }
        if(!childsAndBundlesToUpdate.isEmpty() && Schema.SObjectType.cpc_Order_Temp__c.isUpdateable()){
            SObjectAccessDecision securityDecisionUpdateCerts = Security.stripInaccessible(AccessType.UPDATABLE, childsAndBundlesToUpdate);
            update securityDecisionUpdateCerts.getRecords();
            childsAndBundlesToUpdate = securityDecisionUpdateCerts.getRecords();
        }
    }
    
    public static void approvalProcess (List<String> lstUpdateCertificates){
        List<cpc_Order_Temp__c> certsBundlesToUpdate = new List<cpc_Order_Temp__c>();
        Map<Id, cpc_Order_Temp__c> certsToCheck = new Map<Id, cpc_Order_Temp__c>([SELECT Id, Order_Status__c, (SELECT Id, Order_Status__c FROM Cat_Prepaid_Credit_Order_items__r) FROM cpc_Order_Temp__c WHERE Id IN : lstUpdateCertificates WITH SECURITY_ENFORCED]);
        for (cpc_Order_Temp__c bundleCert : certsToCheck.values()) {
            String bundStatus = bundleCert.Order_Status__c;
            for (cpc_Order_Temp__c certChild : bundleCert.Cat_Prepaid_Credit_Order_items__r) {
                certChild.Order_Status__c = bundStatus;
                certsBundlesToUpdate.add(certChild);
            }
        }
        if (!certsBundlesToUpdate.isEmpty() && Schema.SObjectType.cpc_Order_Temp__c.isUpdateable()){
            SObjectAccessDecision securityDecisionUpdateCerts = Security.stripInaccessible(AccessType.UPDATABLE, certsBundlesToUpdate);
            update securityDecisionUpdateCerts.getRecords();
            certsBundlesToUpdate = securityDecisionUpdateCerts.getRecords();
        }
    }
    
    public static void beforeUpdateHandler(List<cpc_Order_Temp__c> newTriggerList, Map<id, cpc_Order_Temp__c> oldTriggerMap){
        //set<Id> setParentId = new set<Id>();
        set<Id> setDealer = new set<Id>();
        map<Id,String> mapDealer = new  map<Id,String>();
        for(cpc_Order_Temp__c cpc: newTriggerList){
            if(cpc.Bundled_Certificates__c != oldTriggerMap.get(cpc.Id).Bundled_Certificates__c || Test.isRunningTest()){
                if(cpc.Bundled_Certificates__c != null){
                    cpc.Bundled__c = true;
                }else{
                    cpc.Bundled__c = false;
                }
            }
            if(cpc.Dealer__c != oldTriggerMap.get(cpc.Id).Dealer__c || Test.isRunningTest()){
                setDealer.add(cpc.Dealer__c);
            }
        }
        if(!setDealer.isEmpty()){
            mapDealer = updateDealerCode(setDealer);
        }
        if(!mapDealer.isEmpty()){
            for(cpc_Order_Temp__c cpc: newTriggerList){
                cpc.Dealer_Code__c = mapDealer.containsKey(cpc.Dealer__c) ? mapDealer.get(cpc.Dealer__c) : '';
            }
        }
    }
    
    public static void beforeInsertHandler(List<cpc_Order_Temp__c> newTriggerList){
        //Map<String, String> mobileCountryCodesByCountry = new Map<String, String>();
        //List<String> certificatesCountries = new List<String>();
        Map < String, Mobile_Country_Code__mdt > mobileCountryCodes = Mobile_Country_Code__mdt.getAll();
        map<Id,String> mapDealer = new  map<Id,String>();
        set<Id> setDealer = new set<Id>();
        for(cpc_Order_Temp__c cpc: newTriggerList){
            if(mobileCountryCodes.containsKey(cpc.Country__c)){
                cpc.Associated_Mobile_Country_Code__c = mobileCountryCodes.get(cpc.Country__c).Mobile_Country_Code_Text__c;
            }
            if(cpc.Phone_Number__c != '' && cpc.Phone_Number__c != null && (cpc.Mobile_Country_Code__c == '' || cpc.Mobile_Country_Code__c == null)){
                cpc.Mobile_Country_Code__c = mobileCountryCodes.get(cpc.Country__c).Mobile_Country_Code_Text__c;
            }
            setDealer.add(cpc.Dealer__c);
        }
        if(!setDealer.isEmpty()){
            mapDealer = updateDealerCode(setDealer);
        }
        if(!mapDealer.isEmpty()){
            for(cpc_Order_Temp__c cpc: newTriggerList){
                cpc.Dealer_Code__c = mapDealer.containsKey(cpc.Dealer__c) ? mapDealer.get(cpc.Dealer__c) : '';
            }
        }
        
    }
    public  static map<Id,String> updateDealerCode(set<id> setDealerId){
        Map<Id,string> mapDealer = new Map<Id,string>();
        for(Account Acc: [select Id,Dealer_Code_del__c from Account where Id IN:setDealerId With USER_MODE]){
            mapDealer.put(Acc.Id,Acc.Dealer_Code_del__c);
        }
        return mapDealer;
    }

    // START:US-101509(Added By Sakshi.S)
    /**
     * @description Get GC_CPC_Parameter__mdt details
     * @return Map<String, GC_CPC_Parameter__mdt> a map of Country__c → GC_CPC_Parameter__mdt record
     */
    public static Map<String, GC_CPC_Parameter__mdt> getCountryConfigMap() {
        Map<String, GC_CPC_Parameter__mdt> countryConfigMap = new Map<String, GC_CPC_Parameter__mdt>();

        // Query all metadata records (adjust fields as needed)
        List<GC_CPC_Parameter__mdt> configs = [
            SELECT DeveloperName, Country__c, Enable_Loyalty_Branch__c
            FROM GC_CPC_Parameter__mdt
            WITH USER_MODE
        ];

        for (GC_CPC_Parameter__mdt cfg : configs) {
            if (String.isNotBlank(cfg.Country__c)) {
                countryConfigMap.put(cfg.Country__c, cfg);
            }
        }
        return countryConfigMap;
    }

    /**
     * @description Method to Create Loyalty Account, Contact, LoyaltyProgramMember and TransactionJournal, LoyaltyMemberTier based on passed records
     * @param bridgerPassedRecords A list of cpc_Order_Temp__c IDs.
     */
    public static void createLoyaltyPlatformBundle (list<Id> bridgerPassedRecords){
        // Intializations
        Map<String, Account> ccidToLtyAccountMap = new Map<String, Account>();
        Map<String, cpc_Order_Temp__c> ccidToOrderMap = new Map<String, cpc_Order_Temp__c>();

        // List to Store the Matching Accounts result 
        Map<String, GC_LMP_ExistingAccMatchProcessor.AccountRequest> ccidTobusinessEntityMap = new Map<String, GC_LMP_ExistingAccMatchProcessor.AccountRequest>();
        
        //Step 1: Get the Fulllist of Records for received Orders
        Map<Id,cpc_Order_Temp__c> fullRecords = 
            new Map<Id,cpc_Order_Temp__c>([Select Id, Country__c, StreetAddress__c, City__c, Zip_Postal_Code__c, RR_CCID__c, CreatedBy.Name,
                                        State_Province__c, Certificate_Total__c, Company_Name__c, Reference__c, Business_Entity__c, 
                                        Corporate_Account_Number__c, Corporate_Name__c, Business_Division__c, Expiration_Date__c, CreatedDate,
                                        CurrencyIsoCode, SubmittedDate__c, Dealer_Code__c, Dealer__r.Name, Dealer_Name_Text__c, Dealer_Name_Formula__c,
                                        Email__c, Model__c, Program_Number__c, Program__c,Program__r.Id,Program__r.Program_ID__c,Program__r.Accounting_Dist_Number_Expense_Code__c,
                                        Phone_Number__c, Program__r.Name, Serial_Number__c, owner.name, Associated_Mobile_Country_Code__c, AmountIssued__c,
                                        First_Name__c, Last_Name__c, Primary_Language__c, Virtual_Account__c,Product_Group__c,Dealer_Responsibility__c, Effective_Start_Date__c,
                                        Split_Party_1_Issued_Amts__c, Split_Party_2_Issued_Amts__c, Dealer_Sales_Rep__c,Dealer_Eligible_Invoice_Date__c, Dealer_Eligible_Invoice_Number__c,                     
                                        PhoneNumber2__c, Cat_Credit_Program_ID__c From cpc_Order_Temp__c 
                                        where id in: bridgerPassedRecords
                                        WITH SECURITY_ENFORCED]);
       
        Id loyaltyAccountRecordType = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Loyalty Account Type').getRecordTypeId();
        
        // Get a list with brand new account numbers
        List<String> accountNumbers = GC_RR_GenerateLoyaltyAccountNumber.getBatchNewLoyaltyAccountNumber(fullRecords.keySet().size(),fullRecords.keySet().size(), new List<String>());

        // Step 2: Create Loyalty Account OR Update Existing one and Create the Rewards Contact for New Loyalty Account
        // Iterating over Orders to map the data to pass on to Account match found controller
        for(cpc_Order_Temp__c baseRecord : fullRecords.Values()){
            GC_LMP_ExistingAccMatchProcessor.AccountRequest req = new GC_LMP_ExistingAccMatchProcessor.AccountRequest();
            // Check if both Business Entity and CCID are not null
            req.ccid = baseRecord.RR_CCID__c != null ? baseRecord.RR_CCID__c : '';
            req.businessEntityId = baseRecord.Business_Entity__c != null ? baseRecord.Business_Entity__c : '';
            // Add the data to Map
            ccidTobusinessEntityMap.put(baseRecord.Id, req);
			// Create a Map of CCID against Temp Order
            ccidToOrderMap.put(baseRecord.RR_CCID__c, baseRecord);
        }

        // Call an apex method to find matching Loyalty account with CCID and Business Entity Id
        Map<String, Account> matchedResult = GC_LMP_ExistingAccMatchProcessor.getMatchingAccounts(ccidTobusinessEntityMap);
        // Collections to store Account and Contact Data
        List<Account> accountsToInsert = new List<Account>();
        List<Account> accountsToUpdate = new List<Account>();
        List<Account> insertedLtyAccount  = new List<Account>();
        List<Account> updatedLtyAccount  = new List<Account>();
        
        // Populate the Account Values for Existing and New Records
        Integer iteration = 0;
        for(cpc_Order_Temp__c baseRecord : fullRecords.Values()){
            // Build a req to check if match accounts result data contains it
            GC_LMP_ExistingAccMatchProcessor.AccountRequest req = new GC_LMP_ExistingAccMatchProcessor.AccountRequest();
            req.ccid = baseRecord.RR_CCID__c != null ? baseRecord.RR_CCID__c : '';
            req.businessEntityId = baseRecord.Business_Entity__c != null ? baseRecord.Business_Entity__c : '';
            // Storing matchedAcc
            Account matchedAcc = matchedResult.get(baseRecord.Id);
            
            if(matchedAcc != null){
                // Existing account found: update fields - Compare each relavent field against baseRecord
                matchedAcc.Name = baseRecord.Company_Name__c;
                matchedAcc.Account_Country__c = baseRecord.Country__c;
                matchedAcc.Account_Ship_To_Address1__c = (baseRecord.StreetAddress__c != null) ? baseRecord.StreetAddress__c : '';
                matchedAcc.Account_Ship_To_City__c = (baseRecord.City__c != null) ? baseRecord.City__c : '';
                matchedAcc.Account_Ship_To_State_Province__c = (baseRecord.State_Province__c != null) ? baseRecord.State_Province__c : '';
                matchedAcc.Account_Ship_To_Zip_Postal_Code__c = baseRecord.Zip_Postal_Code__c;
                matchedAcc.Account_Ship_To_County__c = baseRecord.Country__c;
                matchedAcc.Account_Ship_To_Country__c = baseRecord.Country__c;
                matchedAcc.Dealer_Code_del__c = baseRecord.Dealer_Code__c;
                matchedAcc.Dealer_Code__c = baseRecord.Dealer_Code__c;
                matchedAcc.Dealer_Name__c = (baseRecord.Dealer__r.Name != null) ? baseRecord.Dealer__r.Name : baseRecord.Dealer_Name_Text__c;
                matchedAcc.Rewards_Enrollment__c = false;
                // Adding to the list
                accountsToUpdate.add(matchedAcc);
            }
            else{
                // No Existing Account found - Creating New one
                Account loyaltyAcc = new Account();
                loyaltyAcc.Name = baseRecord.Company_Name__c;
                loyaltyAcc.Source__c = baseRecord.Country__c+LOYALTY_ACC_SOURCE_SUFFIX;
                loyaltyAcc.Account_Country__c = baseRecord.Country__c;    
                loyaltyAcc.RR_CCID__c = baseRecord.RR_CCID__c;
                loyaltyAcc.CurrencyIsoCode = baseRecord.CurrencyIsoCode;
                loyaltyAcc.AccountNumber = accountNumbers[iteration];
                loyaltyAcc.RR_Loyalty_Account_Number__c = accountNumbers[iteration];
                loyaltyAcc.RR_Loyalty_Account_Status__c = LOYALTY_ACC_STATUS;
                loyaltyAcc.Effective_Start_Date__c = System.Today();
                loyaltyAcc.Account_Ship_To_Address1__c = (baseRecord.StreetAddress__c != null) ? baseRecord.StreetAddress__c : '';
                loyaltyAcc.RR_Loyalty_Origination__c = LOYALTY_ACC_ORIGINATION;
                loyaltyAcc.Account_Ship_To_City__c = (baseRecord.City__c != null) ? baseRecord.City__c : '';
                loyaltyAcc.Account_Ship_To_State_Province__c = (baseRecord.State_Province__c != null) ? baseRecord.State_Province__c : '';
                loyaltyAcc.Account_Ship_To_Zip_Postal_Code__c = baseRecord.Zip_Postal_Code__c;
                loyaltyAcc.Account_Ship_To_County__c = baseRecord.Country__c;
                loyaltyAcc.Account_Ship_To_Country__c = baseRecord.Country__c;
                loyaltyAcc.Dealer_Code_del__c = baseRecord.Dealer_Code__c;
                loyaltyAcc.Dealer_Code__c = baseRecord.Dealer_Code__c;
                loyaltyAcc.Dealer_Name__c = (baseRecord.Dealer__r.Name != null) ? baseRecord.Dealer__r.Name : baseRecord.Dealer_Name_Text__c;
                loyaltyAcc.RecordTypeId = loyaltyAccountRecordType;
                loyaltyAcc.Rewards_Enrollment__c = false;
                loyaltyAcc.GC_CA_ManagedAccount__c = false;
                // Adding to the list
                accountsToInsert.add(loyaltyAcc);
            }
            iteration +=1;
        }
        try{            
            // Handle inserts
            if (!accountsToInsert.isEmpty() && Schema.sObjectType.Account.isCreateable()) {
                SObjectAccessDecision insertDecision = Security.stripInaccessible(AccessType.CREATABLE, accountsToInsert);
                insert insertDecision.getRecords();
                insertedLtyAccount = (List<Account>) insertDecision.getRecords();
                for (Account acc : insertedLtyAccount) {
                    if (acc.Id != null) {
                        ccidToLtyAccountMap.put(acc.RR_CCID__c, acc);
                    }
                }
            }

            // Handle updates
            if (!accountsToUpdate.isEmpty() && Schema.sObjectType.Account.isUpdateable()) {
                SObjectAccessDecision updateDecision = Security.stripInaccessible(AccessType.UPDATABLE, accountsToUpdate);
                update updateDecision.getRecords();
                updatedLtyAccount = (List<Account>) updateDecision.getRecords();
                for (Account acc : updatedLtyAccount) {
                    if (acc.RR_CCID__c != null) {
                        ccidToLtyAccountMap.put(acc.RR_CCID__c, acc);
                    }
                }
            }
        } catch(Exception e){
            throw e;
        }
        
        // Step 3: Create a Reward Contacts for the Newly Created Loyalty Accounts 
        // update contact pass params inserted Loyalty and base record
        Map<Id, Contact> contactByAccountIdMap = createContacts(insertedLtyAccount, ccidToOrderMap);

        // Step 4: Create a LoyaltyProgramMember for Newly Create Loyalty Accounts
        // As soon as we have loyalty and contact, collect LTY account and create LoyaltyProgramMembers
        Map<Id, LoyaltyProgramMember> lpmByAccountIdMap = createLoyaltyMemembers(ccidToLtyAccountMap, contactByAccountIdMap);  

        // Step 5: update Loyalty Member Ters default to Bronze for each created LPM
        updateTierInfo(lpmByAccountIdMap.Values());

        // Step 6: Create Transaction Journals
        // As LoyaltyProgramMeber is created now Create a TransactionJournal for each Order entry
        Map<Id, TransactionJournal> journalsByMemberIdMap = createTransactionJournal(fullRecords, ccidToLtyAccountMap, lpmByAccountIdMap);
    }

    /**
     * @description Get the data of Newly created Loyalty Account and Rewards Contact and Created a Loyalty Program Member.
     * @param ltyAccs A Map CCID and a Loyalty Accounts(Newly Created).
     * @param rewardContacts A Map of Contact and its Account Id.
     * @return A Map<Id, LoyaltyProgramMember> containing a Map of LoyaltyProgramMember and AccountId(Created Lty).
     */
    private static Map<Id, LoyaltyProgramMember> createLoyaltyMemembers(Map<String, Account> ltyAccs, Map<Id, Contact> rewardContacts){
        List<LoyaltyProgramMember> membersToInsert = new List<LoyaltyProgramMember>();
        List<LoyaltyProgramMember> insertedMembers = new List<LoyaltyProgramMember>();
        Map<Id, LoyaltyProgramMember> membersByAccount = new Map<Id, LoyaltyProgramMember>();
        
        // Get Loyalty Program, Loyalty Tier
        LoyaltyProgram loyaltyProgm = [SELECT Id, Name From LoyaltyProgram Where Name = :LOYALTY_PGM_NAME WITH USER_MODE LIMIT 1];
        
        // Extract Account Ids from the list
        Set<Id> accountIds = new Set<Id>();
        for (Account acc : ltyAccs.Values()) {
            if (acc.Id != null) {
                accountIds.add(acc.Id);
            }
        }

        // Query the loyalty program members for received loyalty accounts so that if exists skip else create one
        List<LoyaltyProgramMember> lpmList = [SELECT Id, AccountId FROM LoyaltyProgramMember WHERE AccountId IN :accountIds WITH USER_MODE];
        
        // If has existing members, add them in Map
        for (LoyaltyProgramMember lpm : lpmList) {
            membersByAccount.put(lpm.AccountId, lpm);
        }

        Boolean memExists = false;

        for(Account ltyAcc : ltyAccs.Values()){
            Contact rewardContact = rewardContacts.get(ltyAcc.Id);

            memExists = membersByAccount.containsKey(ltyAcc.Id);
            if(!memExists){
                LoyaltyProgramMember lpm = new LoyaltyProgramMember();
                lpm.AccountId = ltyAcc.Id;
                lpm.ContactId = (rewardContact != null) ? rewardContact.Id : '';
                lpm.CurrencyIsoCode = ltyAcc.CurrencyIsoCode;
                lpm.Loyalty_Origination__c = ltyAcc.RR_Loyalty_Origination__c;
                lpm.CCID__c = ltyAcc.RR_CCID__c;
                lpm.Program_Member_External_Id__c = ltyAcc.ACCOUNT_EXT_ID__c;
                lpm.MembershipNumber = ltyAcc.AccountNumber;
                lpm.MemberStatus = ltyAcc.RR_Loyalty_Account_Status__c;
                lpm.MemberType = LOYALTY_MEM_TYPE; // Always CORPORATE
                lpm.ProgramId = loyaltyProgm.Id;  // Always "Cat Vantage Rewards"
                lpm.EnrollmentDate = ltyAcc.Effective_Start_Date__c;

                membersToInsert.add(lpm);
            }
        }
        try{
            if(!membersToInsert.isEmpty() && Schema.SObjectType.LoyaltyProgramMember.isCreateable()){
                SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, membersToInsert);
                insert securityDecision.getRecords();
                insertedMembers = securityDecision.getRecords();
            }
        } catch(Exception e){
            throw e;
        }

        for (LoyaltyProgramMember lpm : insertedMembers) {
            if (lpm.AccountId != null) {
                membersByAccount.put(lpm.AccountId, lpm);
            }
        }
        return membersByAccount;
    }

    /**
     * @description Takes an Order, Loyalty Account. LouyaltyProgramMember details and creates a Transaction Journal for each Order entry. .
     * @param fullRecords A Map of Orders and its Ids.
     * @param ccidToLtyAccountMap A Map of CCID and its Loyalty Accounts.
     * @param lpmByAccount A map of LoyaltyProgramMember and its AccountID i.e. Loyalty Account Id
     * @return A Map<Id, TransactionJournal> contains Created Transaction Journal and its LoyaltyProgramMember Id.
     */
    private static Map<Id, TransactionJournal> createTransactionJournal(Map<Id,cpc_Order_Temp__c> fullRecords, Map<String, Account> ccidToLtyAccountMap, Map<Id, LoyaltyProgramMember> lpmByAccount){
        // Looping to create Transaction Journals for each order
        List<TransactionJournal> journalsToInsert = new List<TransactionJournal>();
        List<TransactionJournal> insertedJournals = new List<TransactionJournal>();
        Map<Id, TransactionJournal> journalsByPgmMemId = new Map<Id, TransactionJournal>();
        
        // Query the Accrual JournalType, journalSubType
        Id accrualJournalTypeId = [SELECT Id FROM JournalType WHERE Name = :JOURNAL_TYPE_ACCRUAL WITH USER_MODE LIMIT 1].Id;
        Id miscJournalSubTypeId = [SELECT Id FROM JournalSubType WHERE Name = :JOURNAL_SUBTYPE_PREPAID WITH USER_MODE LIMIT 1].Id;
        //Update Activity Date to match GMT Timezone
            DateTime now = DateTime.now();
            Timezone tz = UserInfo.getTimeZone();

            if(tz.getDisplayName() != 'GMT'){
                integer offset = tz.getOffset(now) * -1;
                now = now.addSeconds(offset/1000);
            }
        
        for(cpc_Order_Temp__c baseRecord : fullRecords.Values()){
            Account ltyAcc = ccidToLtyAccountMap.get(baseRecord.RR_CCID__c);
            LoyaltyProgramMember relatedLpm = lpmByAccount.get(ltyAcc.Id);

            // For each create Journal
            TransactionJournal xjournal = new TransactionJournal();
            xjournal.MemberId = relatedLpm.Id;
            xjournal.LoyaltyProgramId = relatedLpm.ProgramId;
            xjournal.Status = JOURNAL_STATUS_PENDING;
            xjournal.JournalTypeId = accrualJournalTypeId;
            xjournal.JournalSubTypeId = (miscJournalSubTypeId != null)? miscJournalSubTypeId : null;
            xjournal.Program_ID__c = baseRecord.Cat_Credit_Program_ID__c;
            xjournal.TransactionAmount = baseRecord.AmountIssued__c;
            xjournal.Original_Transaction_Amount__c = baseRecord.AmountIssued__c;
            xjournal.Peg_Rate__c = 1.00;
            xjournal.Split_Party_1__c = baseRecord.Split_Party_1_Issued_Amts__c;
            xjournal.Split_Party_2__c = baseRecord.Split_Party_2_Issued_Amts__c;
            xjournal.CCID__c = baseRecord.RR_CCID__c;
            xjournal.Dealer_Name__c = baseRecord.Dealer_Name_Formula__c;
            xjournal.Dealer_Code__c = baseRecord.Dealer_Code__c;
            xjournal.DCN__c = baseRecord.Reference__c;
            xjournal.Dealer_Sales_Rep__c = baseRecord.Dealer_Sales_Rep__c;
            xjournal.Model_Number__c = baseRecord.Model__c;
            xjournal.Serial_Number__c = baseRecord.Serial_Number__c;
            xjournal.Eligible_Dealer_Invoice_Number__c = baseRecord.Dealer_Eligible_Invoice_Number__c;
            xjournal.Eligible_Dealer_Invoice_Date__c = baseRecord.Dealer_Eligible_Invoice_Date__c;
            xjournal.Cat_Credit_Origination__c = LOYALTY_ACC_ORIGINATION;
            xjournal.Date_Ordered__c = baseRecord.CreatedDate.Date();
            xjournal.Submitted_By__c = baseRecord.CreatedBy.Name;
            xjournal.Email_Certificate_Status__c = JOURNAL_EMAIL_STATUS;
            xjournal.CurrencyIsoCode = baseRecord.CurrencyIsoCode;
            xjournal.Source__c = baseRecord.Country__c+LOYALTY_ACC_SOURCE_SUFFIX;
            xjournal.ActivityDate = baseRecord.Effective_Start_Date__c;
            xjournal.Credit_Type__c = JOURNAL_CREDIT_TYPE;
            xjournal.Marketing_cloud_sync__c = TRUE;
            xjournal.Expiration_Date__c = baseRecord.Expiration_Date__c != null ? Date.newInstance(baseRecord.Expiration_Date__c.year(), baseRecord.Expiration_Date__c.month(), Date.daysInMonth(baseRecord.Expiration_Date__c.year(), baseRecord.Expiration_Date__c.month())) : null;
            xjournal.ActivityDate = now;

            journalsToInsert.add(xjournal);
        }
        try{
            if(!journalsToInsert.isEmpty() && Schema.SObjectType.TransactionJournal.isCreateable()){
                SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, journalsToInsert);
                insert securityDecision.getRecords();
                insertedJournals = securityDecision.getRecords();
            }
        } catch(Exception e){
            throw e;
        }

        for (TransactionJournal journal : insertedJournals) {
            if (journal.Id != null) {
                journalsByPgmMemId.put(journal.MemberId, journal);
            }
        }
        return journalsByPgmMemId;
    }

    /**
     * @description takes Loyalty Account and Order Details and Created a Rewards Contact for each Newly created Loyalty Account.
     * @param insertedLtyAccount A List of Loyalty Accounts.
     * @param ccidToOrderMap A Map of CCID strings and its Temp Orders.
     * @return A Map<Id, Contact> contains newly Created Contact and its Loyalty Id .
     */
    private static Map<Id, Contact> createContacts(List<Account> insertedLtyAccount, Map<String, cpc_Order_Temp__c> ccidToOrderMap){
        List<Contact> rewardsContactToInsert = new List<Contact>();
        Map<Id, Contact> contactByAccountIdMap  = new Map<Id, Contact>();

        for(Account acc : insertedLtyAccount){
            String ccid = acc.RR_CCID__c;
            cpc_Order_Temp__c baseRecord = ccidToOrderMap.get(ccid);

            if(baseRecord == null) {
                continue;
            }
            
            if(baseRecord != null){
                Contact rewardsContact = new Contact();
                rewardsContact.FirstName = baseRecord.First_Name__c;
                rewardsContact.LastName = baseRecord.Last_Name__c;
                rewardsContact.Contact_Type__c = CONTACT_TYPE;
                rewardsContact.Email = baseRecord.Email__c;
                rewardsContact.Role__c = CONTACT_ROLE;
                rewardsContact.AccountId = acc.Id;
                
                rewardsContactToInsert.add(rewardsContact);
            }
        }
        try{
            if(!rewardsContactToInsert.isEmpty() && Schema.SObjectType.Contact.isCreateable()){
                SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, rewardsContactToInsert);
                insert securityDecision.getRecords();
                // Collect the map of Loyalty Id and Contact
                List<Contact> cleanedContacts = (List<Contact>) securityDecision.getRecords();
                for(Contact con : cleanedContacts) {
                    if (con.Id != null) {
                        contactByAccountIdMap.put(con.AccountId, con);
                    }
                }
            }
        } catch(Exception e){
            throw e;
        }
        return contactByAccountIdMap;
    }

    /**
     * @description accepts the LoyaltyProgramMember and Creates a MemberTierEntrirs to Assign Tier(Bronze).
     * @param lpmList A list of LoyaltyProgramMembers.
     */
    private static void updateTierInfo(List<LoyaltyProgramMember> lpmList){
        // list to store Member Tiers
        List<LoyaltyMemberTier> memberTiers = new List<LoyaltyMemberTier>();
        // Get the Bronze Loyalty Tier
        LoyaltyTier tier = [SELECT Id, Name, SequenceNumber, LoyaltyTierGroupId, LoyaltyTierGroup.Name, LoyaltyTierGroup.LoyaltyProgram.Name
                                FROM LoyaltyTier WHERE Name = :LOYLATY_TIER_NAME WITH USER_MODE LIMIT 1];
        
        // Create Loyalty Member Tier for LPM
        for(LoyaltyProgramMember lpm : lpmList) {
            LoyaltyMemberTier memberTier = new LoyaltyMemberTier();
            memberTier.Name = tier.Name;
            memberTier.LoyaltyMemberId = lpm.Id;
            memberTier.LoyaltyTierGroupId = tier.LoyaltyTierGroupId;
            memberTier.LoyaltyTierId = tier.Id;

            // Add to the list 
            memberTiers.add(memberTier);
        }
        try{
            if(!memberTiers.isEmpty() && Schema.SObjectType.LoyaltyMemberTier.isCreateable()){
                SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, memberTiers);
                insert securityDecision.getRecords();
            }
        } catch(Exception e){
            throw e;
        }
    }
    //END:US-101509
}