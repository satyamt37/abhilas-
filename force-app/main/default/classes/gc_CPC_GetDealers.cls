public with sharing class gc_CPC_GetDealers {
    
    public static Boolean ISINTUSER =false;
    public static List <Account> getDealerNamesHelper(List<String> programsCountryCodes, String searchTerm){
        List<Account> dealers = getDealerNames(programsCountryCodes, searchTerm);
        return dealers;
    }

    public static void  certificateHelper(String record, String action){
        String strTrype = 'List<cpc_Order_Temp__c>';
        List<cpc_Order_Temp__c> lstObjects = new List<cpc_Order_Temp__c>();
        lstObjects = (List<cpc_Order_Temp__c>) JSON.deserialize(record, Type.forName(strTrype));
        saveSingleRecord(lstObjects, action);
    }

    public static String  fileUploadHelper(String record, String action){
        String strTrype = 'List<cpc_Order_Temp__c>';
        List<cpc_Order_Temp__c> lstObjects = new List<cpc_Order_Temp__c>();
        lstObjects = (List<cpc_Order_Temp__c>) JSON.deserialize(record, Type.forName(strTrype));
        String resultsString = fileUploadSaveSingleRecord(lstObjects, action);
        return resultsString;
    }
    
    public static List<Account> getVirtualAccountsHelper(String programId){
        List<Account> virtualAccountsToReturn = new List<Account>();
        virtualAccountsToReturn = getVirtualAccounts(programId);
        return virtualAccountsToReturn;
    }

    private static List<Account> getVirtualAccounts(String programId) {

        String virtualAccountId = [SELECT Id FROM RecordType WHERE DeveloperName = 'Virtual_Account_Type' limit 1].Id;

        Date todayDate = Date.today();
        Date filterDate = todayDate.addDays(30);

        List<Account> virtualAccounts = new List<Account>();
        virtualAccounts = [
            SELECT Id, Name, Account_Status__c, Lifetime_Rewards_Spent__c, Lifetime_Rewards_Earned__c, Credit_Expiration_Date__c, RecordType.DeveloperName, Available_Amount__c
            FROM Account 
            WHERE ParentId=: programId AND RecordTypeId =: virtualAccountId AND GC_CA_Virtual_Account_Status__c  = 'ACTIVE' AND Credit_Expiration_Date__c <=: filterDate WITH USER_MODE
        ];
        return virtualAccounts;
    }

    private static void saveSingleRecord(List<cpc_Order_Temp__c> record, String action) {
        if(action == 'Create'){
                if(!record.isEmpty() && Schema.SObjectType.cpc_Order_Temp__c.isCreateable()){
                                try{

                    SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, record);
                    insert as user securityDecision.getRecords();
            } catch (Exception e) {
                throw new AuraHandledException(e.getMessage());
            }
                                    }

        } else if (action == 'Update'){
            try{
                if(!record.isEmpty() && Schema.SObjectType.cpc_Order_Temp__c.isUpdateable()){
                    SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.UPDATABLE, record);
                    update as user securityDecision.getRecords();
                    }
            } catch (Exception e) {
                throw new AuraHandledException(e.getMessage());
            }
        }
    }

    private static String fileUploadSaveSingleRecord(List<cpc_Order_Temp__c> record, String action) {
        String resultsString;
        String recordTypeName = [SELECT MasterLabel, DeveloperName FROM gc_CPC_OrderRecordType__mdt WHERE MasterLabel = 'Certificate'  WITH USER_MODE LIMIT 1][0].DeveloperName;
        String dealerRecordId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName =: recordTypeName WITH USER_MODE LIMIT 1 ][0].Id;
        /* START: US 28138 - Cat Credits NA - ENH - Remove Exposed SF IDs from File Upload Templates */
        Set<String> dealerCodeSet = new Set<String>();
        for (cpc_Order_Temp__c certificateRecord : record) {
            certificateRecord.RecordTypeId = dealerRecordId;
            dealerCodeSet.add(certificateRecord.Dealer_Code__c);
        }
        Map<ID, Account> dealerIdToCodeMap = new Map<ID, Account>([
            SELECT Id, Dealer_Code_del__c
            FROM Account 
            WHERE Dealer_Code_del__c IN :dealerCodeSet AND RecordType.DeveloperName = 'Unison_Dealer_Account_Type' WITH USER_MODE
        ]);
        Map<String, ID> dealerCodeToIdMap = new Map<String, ID>();
        for (ID idKey : dealerIdToCodeMap.keyset()) {
            Account a = dealerIdToCodeMap.get(idKey);
            dealerCodeToIdMap.put(a.Dealer_Code_del__c, idKey);
        }
        for (cpc_Order_Temp__c certificateRecord : record) {
            ID dealerAccountID = dealerCodeToIdMap.get(certificateRecord.Dealer_Code__c);
            if (dealerAccountID != null) {
                certificateRecord.Dealer__c = dealerAccountID;
            }
        }
        /* END: US 28138 - Cat Credits NA - ENH - Remove Exposed SF IDs from File Upload Templates */
        if(action == 'Create'){
            try{
                if(!record.isEmpty() && Schema.SObjectType.cpc_Order_Temp__c.isCreateable()){
                    SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, record);
                    insert as user securityDecision.getRecords();
                    resultsString = 'Success';
                }
            } catch (Exception e) {
                resultsString = e.getMessage();
                //throw new AuraHandledException(e.getMessage());
            }
        } else if (action == 'Update'){
            try{
                if(!record.isEmpty() && Schema.SObjectType.cpc_Order_Temp__c.isUpdateable()){
                    SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.UPDATABLE, record);
                    update as user securityDecision.getRecords();
                    resultsString = 'Success';
                }
            } catch (Exception e) {
                resultsString = e.getMessage();
                //throw new AuraHandledException(e.getMessage());
            }
        }
        return resultsString;
    }

    private static List<Account> getDealerNames(List<String> programsCountryCodes, String searchTerm) {

        String myQuery = null;
        String queryFilter = '';

        List<Account> dealersToReturn = new List<Account>();
        List<GC_Lookup_Filter__mdt> filters = [
            SELECT Country__c, Source_Value__c, RecordType__c
            FROM GC_Lookup_Filter__mdt
            WHERE Country__c IN: programsCountryCodes
            WITH USER_MODE
        ];

        String prodType = [SELECT MasterLabel, Product_Type__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Product_Type__c;
        String recordTypes = '';
        String sources = '';

        // Get the record Types and Sources
        for(Integer i=0; i<filters.size(); i++) {
            if(!recordTypes.contains(filters[i].RecordType__c)) {
                recordTypes += filters[i].RecordType__c + ',';
            }
            if(!sources.contains(filters[i].Source_Value__c)) {
                sources += filters[i].Source_Value__c + ',';
            }
        }

        // Remove the last "," and add "()" for avoid errors making the query
        prodType = '(\'' + prodType + '\')';
        recordTypes = '('+ recordTypes.removeEnd(',') + ')';
        sources = '('+ sources.removeEnd(',') + ')';


        searchTerm = String.escapeSingleQuotes(searchTerm);
        // Make the Query
        if(!filters.isEmpty()){
            queryFilter = 'recordtype.developername IN ' + recordTypes + ' AND Source__c IN ' + sources;
            myQuery = 'SELECT Id, Name, Dealer_Code_del__c FROM Account WHERE (Name Like  \'%' + searchTerm + '%\' OR  Dealer_Code_del__c Like  \'%' + searchTerm + '%\') AND ' + queryFilter + ' WITH USER_MODE';
        }

       
        if(myQuery != null && myQuery != ''){
            dealersToReturn = Database.query(myQuery);
        }

        return dealersToReturn;
    }

    public static List<cpc_Order_Temp__c> getOrdersHelper(String searchTerm){
        List<cpc_Order_Temp__c> orders =  getOrders(searchTerm);
        return orders;
    }

    private static List<cpc_Order_Temp__c> getOrders(String searchTerm) {

        String myQuery = null;
        String queryFilter = '';

        List<cpc_Order_Temp__c> ordersToReturn = new List<cpc_Order_Temp__c>();
        
        String masterRecordTypeName = [SELECT MasterLabel, DeveloperName FROM gc_CPC_OrderRecordType__mdt WHERE MasterLabel = 'Master Order' LIMIT 1][0].DeveloperName;
        String recordTypes = [SELECT Id, DeveloperName FROM RecordType WHERE SobjectType = 'cpc_Order_Temp__c' AND DeveloperName =: masterRecordTypeName][0].Id;

        searchTerm = String.escapeSingleQuotes(searchTerm);
        // Make the Query
        queryFilter = 'RecordTypeId =  \'' + recordTypes + '\' ';
        myQuery = 'SELECT Id, Name, Order_Number__c FROM cpc_Order_Temp__c WHERE (Name Like  \'%' + searchTerm + '%\' OR  Order_Number__c Like  \'%' + searchTerm + '%\') AND ' + queryFilter + ' WITH USER_MODE';

        if(myQuery != null && myQuery != ''){
            ordersToReturn = Database.query(myQuery);
        }

        return ordersToReturn;
    }
    
    @AuraEnabled 
    public static List<WrapOrderReport> getFilteredData( List<String> programsList, List<String> dealersList, List<String> statusList, Date startDate, Date endDate, List<String> orderNumberList) {
          /**US - 24927 - CPC record sharing for order reporting page - code starts */
         Id currentUserId= UserInfo.getUserId();
        User userDetails = [SELECT Portal_Country__c from User Where Id =: currentUserId WITH USER_MODE LIMIT 1];
        Boolean  isINTCountryForUser = isInternationalCountry(userDetails.Portal_Country__c);
        ISINTUSER = isINTCountryForUser;
        List<Id> programIds = new List<Id>();
       
        if(!ISINTUSER){
            for(CPC_Program_Access__c PA: [Select Id,Program__c,User__c from CPC_Program_Access__c where User__c=:currentUserId WITH USER_MODE]){
                programIds.add(PA.Program__c);
            }
        }
        
         /**US - 24927 - CPC record sharing for order reporting page - code ends */
       
        programsList = escapeSingleQuotes(programsList);
        dealersList = escapeSingleQuotes(dealersList);
        statusList = escapeSingleQuotes(statusList);
        orderNumberList = escapeSingleQuotes(orderNumberList);
        
        String query = 'SELECT Id, Master_Order_Number__c, ApprovalStatus__c, Company_Name__c, SubmittedDate__c, Certificate_Total__c, AmountIssued__c, First_Name__c, Last_Name__c, Email__c,'
            + 'Dealer__c, Dealer__r.Name, Dealer_Name_Formula__c, Dealer_Code__c, Branch__c, Dealer_Sales_Rep__c, Serial_Number__c, Model__c, Mobile_Country_Code__c, Phone_Number__c, PhoneNumber2__c,'
            + 'streetaddress__c, City__c, State_Province__c, Zip_Postal_Code__c, Country__c, CurrencyIsoCode, Primary_Language__c, Bundled__c, Owner_FullName__c, Program__c, Order_Status__c, '
            + 'van__c, amount_spent__c, available_amount__c, Expiration_Date__c, credit_effective_start_date__c, Program_Number__c, '
            + 'Split_Party_1_Issued_Amts__c,Split_Party_2_Issued_Amts__c, Dealer_Eligible_Invoice_Date__c, Dealer_Eligible_Invoice_Number__c, RR_CCID__c, ';
            
            if(ISINTUSER){
                query += 'Cat_Credit_Program_ID__r.Name, Business_Entity__c FROM cpc_Order_Temp__c ';
            }else{
                query += 'Program__r.Name FROM cpc_Order_Temp__c ';
            }        

        query += ' WHERE Id <> null '; // DONOT DELETE -->  written for build query in below if condition and commented extra code , so it's more readable
        Boolean isFilterAvailabel = false;
        if (programsList!=null && !programsList.isEmpty()) { 
            isFilterAvailabel = true;           

             if(!isINTCountryForUser){
                query +=' AND Program__c IN :programIds ';
             }else{
                query +=' AND Cat_Credit_Program_ID__c IN :programsList ';
             }
        }
        
        if(dealersList!=null && !dealersList.isEmpty()) {
             isFilterAvailabel = true;
             query += ' AND Dealer__c IN: dealersList ';
        }

        if(statusList!=null && !statusList.isEmpty()) {
            isFilterAvailabel = true;
            query += ' AND ApprovalStatus__c IN :statusList ';
        }

        if(startDate != null && endDate != null) {
            isFilterAvailabel = true;
            query += ' AND Expiration_Date__c >=:  startDate AND Expiration_Date__c <=: endDate ';
        }

        if(orderNumberList!=null && !orderNumberList.isEmpty()) {
            isFilterAvailabel = true;
            query += ' AND Master_Order__c IN: orderNumberList ';
        }
        if(!isFilterAvailabel){
            query += ' AND Id = null '; // for security check without any  filter we are not returning any data
        }

        List<String> statuses = new List<String>();
        statuses.add('Submitted');
        statuses.add('Rejected');
        statuses.add('Approved');
        query += ' AND master_order__c <> null AND order_status__c IN: statuses ';
        
        if(!isINTCountryForUser){
            if (programIds!=null && !programIds.isEmpty()){
                query +=' AND Program__c IN :programIds';
            }                
        }
        else{
            if (programsList!=null && !programsList.isEmpty()){
                query +=' AND Cat_Credit_Program_ID__c IN :programsList';
            }            
        }

        query += ' WITH USER_MODE ORDER BY CreatedDate DESC LIMIT 10000';
        
        List<WrapOrderReport> filteredData = new List<WrapOrderReport>();
        
        for (cpc_Order_Temp__c orderRecord : Database.query(query)) {
            filteredData.add(new WrapOrderReport(orderRecord));
        }
        
        return filteredData;
        
        
    } 
	
    public static List<String> escapeSingleQuotes(List<String> dataList){
        if(dataList==null || dataList.isEmpty())
            return dataList;
        List<String> newDataList = new List<String>();
        for(String data : dataList){
            newDataList.add(String.escapeSingleQuotes(data));
        }
        return newDataList;
    }
    
    private static Boolean isInternationalCountry(String country){
        if(String.isBlank(country)){
            return false;
        }
        GC_CPC_Countries_Config__mdt userCountryRecord = [SELECT Id, DeveloperName, Source__c, Is_International__c 
                                                          FROM GC_CPC_Countries_Config__mdt 
                                                          WHERE DeveloperName =: country 
                                                          WITH USER_MODE LIMIT 1];
        return userCountryRecord.Is_International__c;
    }
    
    
    public class WrapOrderReport {
        @AuraEnabled
        public String id {get; set;}
        @AuraEnabled
        public String certificateNumber {get; set;}
        @AuraEnabled
        public String status {get; set;}
        @AuraEnabled
        public String company {get; set;}
        @AuraEnabled
        public String orderDate {get; set;}
        @AuraEnabled
        public String certificateTotal {get; set;}
        @AuraEnabled
        public String certificateSpent {get; set;}
        @AuraEnabled
        public String certificateBalance {get; set;}
        @AuraEnabled
        public String expirationDate {get; set;}
        @AuraEnabled
        public String effectiveStartDate {get; set;}
        @AuraEnabled
        public String orderAmountissued {get; set;}
        @AuraEnabled
        public String firstName {get; set;}
        @AuraEnabled
        public String lastName {get; set;}
        @AuraEnabled
        public String email {get; set;}
        @AuraEnabled
        public String dealerName {get; set;}
        @AuraEnabled
        public String dealerCode {get; set;}
        @AuraEnabled
        public String branch {get; set;}
        @AuraEnabled
        public String dealerSalesRep {get; set;}
        @AuraEnabled
        public String serialNumber {get; set;}
        @AuraEnabled
        public String model {get; set;}
        @AuraEnabled
        public String mobileCountryCode {get; set;}
        @AuraEnabled
        public String mobileNumber {get; set;}
        @AuraEnabled
        public String phoneNumber {get; set;}
        @AuraEnabled
        public String streetAddress {get; set;}
        @AuraEnabled
        public String city {get; set;}
        @AuraEnabled
        public String stateProvince {get; set;}
        @AuraEnabled
        public String zipPostalCode {get; set;}
        @AuraEnabled
        public String country {get; set;}
        @AuraEnabled
        public String currencyIso {get; set;}
        @AuraEnabled
        public String language {get; set;}
        @AuraEnabled
        public String bundled {get; set;}
        @AuraEnabled
        public String submittedBy {get; set;}
        @AuraEnabled
        public String orderNumber {get; set;}
        @AuraEnabled
        public String programNumber {get; set;}
        @AuraEnabled
        public String programName {get; set;}

        @AuraEnabled
        public  String sp1IssuedAmt{get;set;} 

        @AuraEnabled
        public  String sp2IssuedAmt{get;set;} 
        @AuraEnabled
        public  String dealerInvoiceDate{get;set;} 
        @AuraEnabled
        public  String dealerInvoiceNumber{get;set;}
        @AuraEnabled
        public  String ccid{get;set;}
        @AuraEnabled
        public  String cellPhone{get;set;}
        @AuraEnabled
        public  String businessEntity{get;set;}
               

        // Constructor
        public WrapOrderReport(cpc_Order_Temp__c orderRecord) {

            id = (orderRecord.Id != null) ? orderRecord.Id : '';
            certificateNumber = (orderRecord.VAN__c != null) ? String.valueOf(orderRecord.VAN__c) : '';
            status = (orderRecord.ApprovalStatus__c != null) ? orderRecord.ApprovalStatus__c : ''; // Data error
            company = (orderRecord.Company_Name__c != null) ? orderRecord.Company_Name__c : '';
            orderDate = (orderRecord.SubmittedDate__c != null) ? String.valueOf(orderRecord.SubmittedDate__c) : '';
            certificateTotal = (orderRecord.Certificate_Total__c != null) ? String.valueOf(orderRecord.Certificate_Total__c) : '';
            certificateSpent = (orderRecord.amount_spent__c != null) ? String.valueOf(orderRecord.amount_spent__c) : '';
            certificateBalance =(orderRecord.available_amount__c != null) ? String.valueOf(orderRecord.available_amount__c) : '';
            expirationDate = (orderRecord.Expiration_Date__c != null) ? String.valueOf(orderRecord.Expiration_Date__c) : '';
            effectiveStartDate = (orderRecord.credit_effective_start_date__c != null) ? String.valueOf(orderRecord.credit_effective_start_date__c) : '';
            orderAmountissued = (orderRecord.AmountIssued__c != null) ? String.valueOf(orderRecord.AmountIssued__c) : ''; // Missing
            firstName = (orderRecord.First_Name__c != null) ? orderRecord.First_Name__c : '';
            lastName = (orderRecord.Last_Name__c != null) ? orderRecord.Last_Name__c : '';
            email = (orderRecord.Email__c != null) ? orderRecord.Email__c : '';
            dealerName = (orderRecord.Dealer_Name_Formula__c != null) ? orderRecord.Dealer_Name_Formula__c : ''; // Missing
            dealerCode = (orderRecord.Dealer_Code__c != null) ? orderRecord.Dealer_Code__c : '';
            branch = (orderRecord.Branch__c != null) ? orderRecord.Branch__c : '';
            dealerSalesRep = (orderRecord.Dealer_Sales_Rep__c != null) ? orderRecord.Dealer_Sales_Rep__c : '';
            serialNumber = (orderRecord.Serial_Number__c != null) ? orderRecord.Serial_Number__c : '';
            model = (orderRecord.Model__c != null) ? orderRecord.Model__c : '';
            mobileCountryCode = (orderRecord.Mobile_Country_Code__c != null) ? orderRecord.Mobile_Country_Code__c : '';
            mobileNumber =  (orderRecord.Phone_Number__c != null)  ? mobileCountryCode + ' ' + orderRecord.Phone_Number__c  : '';
            phoneNumber = (orderRecord.PhoneNumber2__c != null) ? orderRecord.PhoneNumber2__c : ''; // Missing
            streetAddress = (orderRecord.streetaddress__c != null) ? orderRecord.streetaddress__c : ''; // Missing
            city = (orderRecord.City__c != null) ? orderRecord.City__c : '';
            stateProvince = (orderRecord.State_Province__c != null) ? orderRecord.State_Province__c : '';
            zipPostalCode = (orderRecord.Zip_Postal_Code__c != null) ? orderRecord.Zip_Postal_Code__c : '';
            country = (orderRecord.Country__c != null) ? orderRecord.Country__c : '';
            currencyIso = (orderRecord.CurrencyIsoCode != null) ? orderRecord.CurrencyIsoCode : '';
            language = (orderRecord.Primary_Language__c != null) ? orderRecord.Primary_Language__c : ''; // Missing
            bundled = (orderRecord.Bundled__c != null) ? String.valueOf(orderRecord.Bundled__c) : '';
            submittedBy = (orderRecord.Owner_FullName__c != null) ? orderRecord.Owner_FullName__c : '';
            orderNumber = (orderRecord.Master_Order_Number__c != null) ? orderRecord.Master_Order_Number__c : '';  // Master_Order_Number__c
            programNumber = (orderRecord.Program_Number__c != null) ? orderRecord.Program_Number__c : '';
            if(ISINTUSER){
                    programName = (orderRecord.Cat_Credit_Program_ID__r.Name != null) ? orderRecord.Cat_Credit_Program_ID__r.Name : '';
                    businessEntity = (orderRecord.Business_Entity__c != null) ? orderRecord.Business_Entity__c : '';
            }else{
                programName = (orderRecord.Program__r.Name != null) ? orderRecord.Program__r.Name : '';
            }
            

            sp1IssuedAmt= orderRecord.Split_Party_1_Issued_Amts__c!=null ? String.valueOf(orderRecord.Split_Party_1_Issued_Amts__c): '0';
            sp2IssuedAmt= orderRecord.Split_Party_2_Issued_Amts__c!=null ? String.valueOf(orderRecord.Split_Party_2_Issued_Amts__c): '0';
            
            dealerInvoiceDate= orderRecord.Dealer_Eligible_Invoice_Date__c!=null ? String.valueOf(orderRecord.Dealer_Eligible_Invoice_Date__c): null;
            dealerInvoiceNumber= orderRecord.Dealer_Eligible_Invoice_Number__c!=null ? String.valueOf(orderRecord.Dealer_Eligible_Invoice_Number__c): null;
            ccid= orderRecord.RR_CCID__c!=null ? String.valueOf(orderRecord.RR_CCID__c): null;
            cellPhone= orderRecord.Phone_Number__c!=null ? mobileCountryCode+ ' '+ String.valueOf(orderRecord.Phone_Number__c): null;
                    
        }
    }
}