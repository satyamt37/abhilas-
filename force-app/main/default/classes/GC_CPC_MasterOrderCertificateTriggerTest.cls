@isTest
public with sharing class GC_CPC_MasterOrderCertificateTriggerTest {
    
    @TestSetup
    static void makeData() {
        String orderRecordTypeId =  [SELECT Name, Id From RecordType WHERE sObjectType='cpc_Order_Temp__c' AND isActive=true AND DeveloperName = 'Order' LIMIT 1].Id;
        String dealerRecordTypeId =  [SELECT Name, Id From RecordType WHERE sObjectType='cpc_Order_Temp__c' AND isActive=true AND DeveloperName = 'Dealer' LIMIT 1].Id;        
        Account a = new Account();
        a.Name = 'test';
        insert a;
        
        list<cpc_Order_Temp__c> lstMstrOrd = new list<cpc_Order_Temp__c>();
        cpc_Order_Temp__c masterOrder = new cpc_Order_Temp__c(
            Name = 'Master Order Test',
            Last_Name__c = 'LastName',
            AmountIssued__c = 50000,
            SubmittedDate__c = Datetime.newInstance(2022, 2, 17).date(),
            Expiration_Date__c = Datetime.newInstance(2022, 2, 19).date(),
            Company_Name__c = 'Company Test',
            Order_Status__c = 'Pending',
            Bundled__c = false,
            Country__c = 'US',
            Program__c = a.Id,
            RecordTypeId = orderRecordTypeId
        );
        lstMstrOrd.add(masterOrder);
         cpc_Order_Temp__c masterOrder2 = new cpc_Order_Temp__c(
            Name = 'Master Order Test 2',
            Last_Name__c = 'LastName',
            AmountIssued__c = 50000,
            SubmittedDate__c = Datetime.newInstance(2022, 2, 17).date(),
            Expiration_Date__c = Datetime.newInstance(2022, 2, 19).date(),
            Company_Name__c = 'Company Test',
            Order_Status__c = 'Pending',
            Bundled__c = true,
            Country__c = 'US',
            RecordTypeId = orderRecordTypeId,
             Program__c = a.Id
        );
        lstMstrOrd.add(masterOrder2);
        insert lstMstrOrd;
        
        List<cpc_Order_Temp__c> ordersToInsert = new List<cpc_Order_Temp__c>();
        
        for(Integer i=0; i<5; i++) {
            cpc_Order_Temp__c newOrder = new cpc_Order_Temp__c(
                AmountIssued__c = 50000,
                SubmittedDate__c = Datetime.newInstance(2022, 2, 17).date(),
                Expiration_Date__c = Datetime.newInstance(2022, 2, 19).date(),
                Company_Name__c = 'Company Test #' + i,
                Last_Name__c = 'Last Name Test #' + i,
                Order_Status__c = 'New',
                Bundled__c = false,
                Country__c = 'US',
                Master_Order__c = masterOrder.Id,
                RecordTypeId = dealerRecordTypeId,
                Program__c = a.Id
            );
            ordersToInsert.add(newOrder);
            cpc_Order_Temp__c newOrder2 = new cpc_Order_Temp__c(
                AmountIssued__c = 50000,
                SubmittedDate__c = Datetime.newInstance(2022, 2, 17).date(),
                Expiration_Date__c = Datetime.newInstance(2022, 2, 19).date(),
                Company_Name__c = 'Company Test #' + i,
                Last_Name__c = 'Last Name Test #' + i,
                Order_Status__c = 'New',
                Bundled__c = false,
                Country__c = 'US',
                Bundled_Certificates__c = masterOrder2.Id,
                RecordTypeId = dealerRecordTypeId,Program__c = a.Id
            );
            ordersToInsert.add(newOrder2);
        }

        insert ordersToInsert;
    }

    @isTest
    public static void updateStatusToSubmitted(){

        String dealerRecordTypeId =  [SELECT Name, Id From RecordType WHERE sObjectType='cpc_Order_Temp__c' AND isActive=true AND DeveloperName = 'Dealer' LIMIT 1].Id;

        List<cpc_Order_Temp__c> retrievedOrders = [
            SELECT Id, Order_Status__c
            FROM cpc_Order_Temp__c
            WHERE RecordTypeId =: dealerRecordTypeId AND Bundled_Certificates__c = null
        ];

        List<cpc_Order_Temp__c> updatedOrders = new List<cpc_Order_Temp__c>();

        for(cpc_Order_Temp__c record : retrievedOrders) {
            record.Order_Status__c = 'Submitted';
            updatedOrders.add(record);
        }

        Test.startTest();
        update updatedOrders;
        Test.stopTest();

        List<cpc_Order_Temp__c> updatedRecords = [
            SELECT Id, Order_Status__c
            FROM cpc_Order_Temp__c
            WHERE Order_Status__c = 'Submitted' and RecordTypeId =: dealerRecordTypeId
        ];

        System.assertEquals(retrievedOrders.size(), updatedRecords.size());
    }

    @isTest
    public static void updateStatusToApproved(){

        String dealerRecordTypeId =  [SELECT Name, Id From RecordType WHERE sObjectType='cpc_Order_Temp__c' AND isActive=true AND DeveloperName = 'Dealer' LIMIT 1].Id;
        
        List<cpc_Order_Temp__c> retrievedOrders = [
            SELECT Id, Order_Status__c
            FROM cpc_Order_Temp__c
            WHERE RecordTypeId =: dealerRecordTypeId AND Bundled_Certificates__c = null
        ];

        for(cpc_Order_Temp__c record : retrievedOrders) {
            record.Order_Status__c = 'Approved';
        }

        Test.startTest();
        update retrievedOrders;
        Test.stopTest();

        List<cpc_Order_Temp__c> updatedRecords = [
            SELECT Id, Order_Status__c
            FROM cpc_Order_Temp__c
            WHERE Order_Status__c = 'Approved' and RecordTypeId =: dealerRecordTypeId
        ];

        System.assertEquals(retrievedOrders.size(), updatedRecords.size());
    }

    @isTest
    public static void updateStatusToRejected(){

        String dealerRecordTypeId =  [SELECT Name, Id From RecordType WHERE sObjectType='cpc_Order_Temp__c' AND isActive=true AND DeveloperName = 'Dealer' LIMIT 1].Id;

        List<cpc_Order_Temp__c> retrievedOrders = [
            SELECT Id, Order_Status__c
            FROM cpc_Order_Temp__c
            WHERE RecordTypeId =: dealerRecordTypeId AND Bundled_Certificates__c = null
        ];

        for(cpc_Order_Temp__c record : retrievedOrders) {
            record.Order_Status__c = 'Rejected';
        }

        Test.startTest();
        update retrievedOrders;
        Test.stopTest();

        List<cpc_Order_Temp__c> updatedRecords = [
            SELECT Id, Order_Status__c
            FROM cpc_Order_Temp__c
            WHERE Order_Status__c = 'Rejected' and RecordTypeId =: dealerRecordTypeId 
        ];

        System.assertEquals(retrievedOrders.size(), updatedRecords.size());
    }

    @isTest
    public static void updateAmount(){

        String dealerRecordTypeId =  [SELECT Name, Id From RecordType WHERE sObjectType='cpc_Order_Temp__c' AND isActive=true AND DeveloperName = 'Dealer' LIMIT 1].Id;

        List<cpc_Order_Temp__c> retrievedOrders = [
            SELECT Id, Order_Status__c
            FROM cpc_Order_Temp__c
            WHERE RecordTypeId =: dealerRecordTypeId AND Bundled_Certificates__c = null
        ];

        for(cpc_Order_Temp__c record : retrievedOrders) {
            record.AmountIssued__c = 2589;
        }

        Test.startTest();
        update retrievedOrders;
        Test.stopTest();

        List<cpc_Order_Temp__c> updatedRecords = [
            SELECT Id, Order_Status__c
            FROM cpc_Order_Temp__c
            WHERE AmountIssued__c = 2589 and RecordTypeId =: dealerRecordTypeId
        ];

        System.assertEquals(retrievedOrders.size(), updatedRecords.size());
    }

    @isTest
    public static void updateParent(){

        String dealerRecordTypeId =  [SELECT Name, Id From RecordType WHERE sObjectType='cpc_Order_Temp__c' AND isActive=true AND DeveloperName = 'Dealer' LIMIT 1].Id;

        List<cpc_Order_Temp__c> retrievedOrders = [
            SELECT Id, Order_Status__c
            FROM cpc_Order_Temp__c
            WHERE RecordTypeId =: dealerRecordTypeId AND Bundled_Certificates__c = null
        ];

        for(cpc_Order_Temp__c record : retrievedOrders) {
            record.AmountIssued__c = 2589;
        }
        List<String> recordIds = new List<String>();
        for(cpc_Order_Temp__c idRecord : retrievedOrders){
            recordIds.add(idRecord.id);
        }

        Test.startTest();
        update retrievedOrders;
        GC_CPC_MasterOrderCertificateHandler.checkCertificateTotal(recordIds);
        Test.stopTest();

        List<cpc_Order_Temp__c> updatedRecords = [
            SELECT Id, Order_Status__c
            FROM cpc_Order_Temp__c
            WHERE AmountIssued__c = 2589 and RecordTypeId =: dealerRecordTypeId
        ];

        System.assertEquals(retrievedOrders.size(), updatedRecords.size());
    }
    @isTest
    public static void updateScreeningStatus(){
        list<cpc_Order_Temp__c> lstParent = [select Id,Screening_Status__c from cpc_Order_Temp__c where name = 'Master Order Test 2' ]; 
        list<cpc_Order_Temp__c> lstupdatechild = new list<cpc_Order_Temp__c>();
        for(cpc_Order_Temp__c cpcTemp : [select Id,Screening_Status__c from cpc_Order_Temp__c where Bundled_Certificates__c = null]){
            cpcTemp.Screening_Status__c = 'Passed';
            lstupdatechild.add(cpcTemp);
        }
        if(!lstupdatechild.isEmpty()){
            update lstupdatechild;
        }
        list<cpc_Order_Temp__c> lstParentupdte = [select Id,Screening_Status__c from cpc_Order_Temp__c where name = 'Master Order Test 2' ]; 
        system.assertEquals('Passed', lstParentupdte[0].Screening_Status__c);
    }

    @isTest
    public static void virtualAccountContactCreate() {
        String dealerRecordTypeId =  [SELECT Name, Id From RecordType WHERE sObjectType='cpc_Order_Temp__c' AND isActive = true AND DeveloperName = 'Dealer' LIMIT 1].Id;
        List<cpc_Order_Temp__c> lstRetrievedOrders = [SELECT Id, Order_Status__c, Screening_Status__c FROM cpc_Order_Temp__c WHERE RecordTypeId =: dealerRecordTypeId AND Bundled_Certificates__c = null];
        for (cpc_Order_Temp__c o : lstRetrievedOrders) {
            o.Order_Status__c = 'Approved';
            o.Screening_Status__c = 'Passed';
        }

        Test.startTest();
        update lstRetrievedOrders;
        Test.stopTest();
    }
}