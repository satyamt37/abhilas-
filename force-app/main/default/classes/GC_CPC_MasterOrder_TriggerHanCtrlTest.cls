@isTest
public with sharing class GC_CPC_MasterOrder_TriggerHanCtrlTest {
    
@isTest
    static void testSetParentScreeningStatusWithoutParent() {
        CPC_Prepaid_Program__c catCreditProgramOne = new CPC_Prepaid_Program__c(
            Name = 'MX CPC Program',
            Source__c = 'MX_CPC',
            Country__c = 'MX',
            Program_Owner__c = 'Cat Financial',
            Facility_Code__c = 'SB',
            FPD_Legal_Entity__c = 'XYZ',
            Distribution_Expense_Code__c = 'Test'
        );
        insert catCreditProgramOne;
        RecordType RType =  [select Id from RecordType where Name = 'Order'];
        
        List<cpc_Order_Temp__c> ordersToInsert = new List<cpc_Order_Temp__c>();
        for (Integer i = 0; i < 5; i++) {
            ordersToInsert.add(new cpc_Order_Temp__c(
                AmountIssued__c = 50000,
                SubmittedDate__c = Date.newInstance(2022, 2, 17),
                Expiration_Date__c = Date.newInstance(2022, 2, 19),
                Company_Name__c = 'Company Test #' + i,
                Order_Status__c = 'Approved',
                Bundled__c = false,
                Country__c = 'US',
                First_Name__c = 'First',
                Last_Name__c = 'Last',
                Screening_Status__c = 'Pending Review',
                RecordTypeId = RType.Id, 
                Cat_Credit_Program_ID__c = catCreditProgramOne.Id
            ));
        }
        insert ordersToInsert;
        
        cpc_Order_Temp__c childOrder = new cpc_Order_Temp__c(
                AmountIssued__c = 50000,
                SubmittedDate__c = Date.newInstance(2022, 2, 17),
                Expiration_Date__c = Date.newInstance(2022, 2, 19),
                Company_Name__c = 'Company Test # No number',
                Order_Status__c = 'Submitted',
                Bundled__c = false,
                Country__c = 'US',
                First_Name__c = 'First',
                Last_Name__c = 'Last',
                Screening_Status__c = 'Pending Review',
                Master_Order__c =  ordersToInsert[0].Id,
                Cat_Credit_Program_ID__c = catCreditProgramOne.Id
            );
        insert childOrder;
        
        /*cpc_Order_Temp__c bundleOrder = new cpc_Order_Temp__c(
                AmountIssued__c = 50000,
                SubmittedDate__c = Date.newInstance(2022, 2, 17),
                Expiration_Date__c = Date.newInstance(2022, 2, 19),
                Company_Name__c = 'Company Test # Bundle',
                Order_Status__c = 'Submitted',
                Country__c = 'US',
                First_Name__c = 'First',
                Last_Name__c = 'Last',
                Screening_Status__c = 'Pending Review',
                Bundled_Certificates__c =  ordersToInsert[0].Id,
                Bundled__c = true,
                Cat_Credit_Program_ID__c = catCreditProgramOne.Id
            );
        insert bundleOrder;*/
        
        Set<Id> orderIds = new Set<Id>();
        for (cpc_Order_Temp__c order : ordersToInsert) {
            orderIds.add(order.Id);
        }
        //orderIds.add(bundleOrder.id);
        orderIds.add(childOrder.id);
        

        Test.startTest();
        try{
         GC_CPC_MasterOrder_TriggerHandlerCtrl.setParentScreeningStatus(orderIds);
        }
        catch(Exception e){
            System.debug('Generic Catch Debug');
        }    
        Test.stopTest();
    }
    @isTest
    static void testSetParentScreeningStatusWithParent() {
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
        
        Set<Id> orderIds = new Set<Id>();
        for (cpc_Order_Temp__c order : ordersToInsert) {
            orderIds.add(order.Id);
        }
        for (cpc_Order_Temp__c order : lstMstrOrd) {
            orderIds.add(order.Id);
        }
        
        Test.startTest();
        try{
         GC_CPC_MasterOrder_TriggerHandlerCtrl.setParentScreeningStatus(orderIds);
        }
        catch(Exception e){
            System.debug('Generic Catch Debug');
        }    
        Test.stopTest();
        
    }
      @isTest
    static void testSetParentScreeningStatusWithParentDiffStatus() {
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
                Order_Status__c = 'Rejected',
                Screening_Status__c = 'Pending Review',
                Bundled__c = false,
                Country__c = 'US',
                Bundled_Certificates__c = masterOrder2.Id,
                RecordTypeId = dealerRecordTypeId,Program__c = a.Id
            );
            ordersToInsert.add(newOrder2);
        }

        insert ordersToInsert;
        
        Set<Id> orderIds = new Set<Id>();
        for (cpc_Order_Temp__c order : ordersToInsert) {
            orderIds.add(order.Id);
        }
        for (cpc_Order_Temp__c order : lstMstrOrd) {
            orderIds.add(order.Id);
        }
        
        Test.startTest();
        try{
         GC_CPC_MasterOrder_TriggerHandlerCtrl.setParentScreeningStatus(orderIds);
        }
        catch(Exception e){
            System.debug('Generic Catch Debug');
        }    
        Test.stopTest();
        
    }
    

}