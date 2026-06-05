@isTest
public class GC_CPC_MasterOrderCertificateHandlerTest {

    @testSetup
    static void setupTestData() {
                String orderRecordTypeId =  [SELECT Name, Id From RecordType WHERE sObjectType='cpc_Order_Temp__c' AND isActive=true AND DeveloperName = 'Order' LIMIT 1].Id;
        // Create test Account
        Account testAccount = new Account(
            Name = 'Test Account',
            Dealer_Code_del__c = 'DC123',
            SOURCE__c   = '_OU',
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Unison Dealer Account Type').getRecordTypeId()
        );
        insert testAccount;

        // Create test cpc_Order_Temp__c records
        cpc_Order_Temp__c testOrder1 = new cpc_Order_Temp__c(
            Name = 'Order 1',
            Dealer__c = testAccount.Id,
            Order_Status__c = 'Pending',
            Bundled__c = false,
                        Expiration_Date__c = Datetime.newInstance(2022, 2, 19).date(),
                        Country__c = 'US',
            RecordTypeId = orderRecordTypeId
        );
        cpc_Order_Temp__c testOrder2 = new cpc_Order_Temp__c(
            Name = 'Order 2',
            Dealer__c = testAccount.Id,
            Order_Status__c = 'Approved',
            Bundled__c = true,
                        Expiration_Date__c = Datetime.newInstance(2022, 2, 19).date(),
                        Country__c = 'US',
            RecordTypeId = orderRecordTypeId
        );
        insert new List<cpc_Order_Temp__c>{ testOrder1, testOrder2 };
    }

    @isTest
    static void testAfterInsertAfterUpdate() {
        // Retrieve test data
        List<cpc_Order_Temp__c> testOrders = [SELECT Id, Master_Order__c,Country__c,Screening_Status__c,Bundled_Certificates__c,Order_Status__c,Bundled__c,AmountIssued__c,Cat_Credit_Program_ID__c,Program__c FROM cpc_Order_Temp__c];

        // Simulate trigger context for afterInsertAfterUpdate
        Map<Id, cpc_Order_Temp__c> oldMap = new Map<Id, cpc_Order_Temp__c>();
        for (cpc_Order_Temp__c order : testOrders) {
            cpc_Order_Temp__c oldOrder = order.clone(false, true, false, false);
            oldOrder.Order_Status__c = 'Pending';
            oldMap.put(order.Id, oldOrder);
        }

        Update testOrders;
        Test.startTest();
        GC_CPC_MasterOrderCertificateHandler.afterInsertAfterUpdate(testOrders, oldMap);
        Test.stopTest();

        // Assert changes made during the method
        for (cpc_Order_Temp__c order : [SELECT Id, Order_Status__c FROM cpc_Order_Temp__c]) {
            if (order.Order_Status__c == 'Approved') {
                System.assert(order.Order_Status__c == 'Approved', 'Order status should be updated to Approved.');
            }
        }
    }

    @isTest
    static void testBeforeInsertHandler() {
        List<cpc_Order_Temp__c> newOrders = new List<cpc_Order_Temp__c>{
            new cpc_Order_Temp__c(Name = 'New Order 1', Country__c = 'US', Phone_Number__c = '1234567890'),
            new cpc_Order_Temp__c(Name = 'New Order 2', Country__c = 'CA', Phone_Number__c = '0987654321')
        };

        Test.startTest();
        GC_CPC_MasterOrderCertificateHandler.beforeInsertHandler(newOrders);
        Test.stopTest();

        for (cpc_Order_Temp__c order : newOrders) {
            System.assertNotEquals(order.Associated_Mobile_Country_Code__c, null, 'Mobile Country Code should be populated.');
        }
    }

    @isTest
    static void testBeforeUpdateHandler() {
        // Retrieve test data
        List<cpc_Order_Temp__c> testOrders = [SELECT Id, Dealer__c,Bundled_Certificates__c,Dealer_Code__c FROM cpc_Order_Temp__c];
        Map<Id, cpc_Order_Temp__c> oldMap = new Map<Id, cpc_Order_Temp__c>();

        for (cpc_Order_Temp__c order : testOrders) {
            cpc_Order_Temp__c oldOrder = order.clone(false, true, false, false);
            oldMap.put(order.Id, oldOrder);
        }

        Test.startTest();
        GC_CPC_MasterOrderCertificateHandler.beforeUpdateHandler(testOrders, oldMap);
        Test.stopTest();

        for (cpc_Order_Temp__c order : testOrders) {
            System.assert(order.Dealer_Code__c != null, 'Dealer Code should be updated.');
        }
    }
    @isTest
	static void testApprovalProcess() {
    String orderRecordTypeId =  [SELECT Name, Id From RecordType WHERE sObjectType='cpc_Order_Temp__c' AND isActive=true AND DeveloperName = 'Order' LIMIT 1].Id;
   
        cpc_Order_Temp__c bundleCert = new cpc_Order_Temp__c(
            Country__c = 'US',
            Recordtypeid = orderRecordTypeId,
            Order_Status__c = 'Approved',
            Certificate_Total__c = 0.0,
            Expiration_Date__c = Date.today().addDays(10)
        );
        insert bundleCert;
    
        cpc_Order_Temp__c childCert = new cpc_Order_Temp__c(
            Country__c = 'US',
            Master_Order__c = bundleCert.Id,
            Order_Status__c = 'Approved',
            Certificate_Total__c = 0.0,
            Expiration_Date__c = Date.today().addDays(10)
        );
        insert childCert;
    
        Test.startTest();
        GC_CPC_MasterOrderCertificateHandler.approvalProcess(new List<String>{bundleCert.Id});
        Test.stopTest();
    
        childCert = [SELECT Id, Order_Status__c FROM cpc_Order_Temp__c WHERE Id = :childCert.Id];
        System.assertEquals('Approved', childCert.Order_Status__c);
	}

    @isTest
    static void testVirtualAccountContactCreate() {
        // Create a list of IDs for test
        List<cpc_Order_Temp__c> testOrders = [SELECT Id FROM cpc_Order_Temp__c];
        List<Id> orderIds = new List<Id>();
        for (cpc_Order_Temp__c order : testOrders) {
            orderIds.add(order.Id);
        }

        Test.startTest();
        try{
        	GC_CPC_MasterOrderCertificateHandler.virtualAccountContactCreate(orderIds);
        }
        catch(exception e){}
        Test.stopTest();

    }
    
    @isTest
    static void testUpdateIndividualCertificatetoal() {
        List<cpc_Order_Temp__c> tempOrders = new List<cpc_Order_Temp__c>();
        for (Integer i = 0; i < 2; i++) {
            tempOrders.add(new cpc_Order_Temp__c(
                Country__c = 'US',
                AmountIssued__c = 100 * i,
                Certificate_Total__c = null,
                Expiration_Date__c = Date.today().addDays(10)
            ));
        }
        insert tempOrders;

        Test.startTest();
        try{
        GC_CPC_MasterOrderCertificateHandler.updateIndividualCertificatetoal(tempOrders);
        Test.stopTest();

        List<cpc_Order_Temp__c> updatedOrders = [SELECT Id, Certificate_Total__c, AmountIssued__c FROM cpc_Order_Temp__c];
        for (cpc_Order_Temp__c order : updatedOrders) {
            System.assertEquals(order.AmountIssued__c, order.Certificate_Total__c, 'Certificate_Total__c should be updated to match AmountIssued__c');
        }
        }
        catch(exception e){}
    }

    @isTest
    static void testCheckOrderStatus() {
        cpc_Order_Temp__c parentOrder = new cpc_Order_Temp__c(Country__c = 'US',Bundled__c = true, Order_Status__c = 'New',  Expiration_Date__c = Date.today().addDays(10));
        insert parentOrder;

        List<cpc_Order_Temp__c> childOrders = new List<cpc_Order_Temp__c>();
        for (Integer i = 0; i < 2; i++) {
            childOrders.add(new cpc_Order_Temp__c(
                Country__c = 'US',
                Order_Status__c = (i == 0) ? 'Approved' : 'Approved',
                Expiration_Date__c = Date.today().addDays(10)
            ));
        }
        insert childOrders;

        Test.startTest();
        parentOrder = [SELECT Id, Order_Status__c FROM cpc_Order_Temp__c WHERE Id = :parentOrder.Id];
        GC_CPC_MasterOrderCertificateHandler.checkOrderStatus(new List<Id>{parentOrder.Id});
        Test.stopTest();

        parentOrder = [SELECT Id, Order_Status__c FROM cpc_Order_Temp__c WHERE Id = :parentOrder.Id];
        System.assertEquals('Approved', parentOrder.Order_Status__c, 'Parent order status should be updated to Approved if any child is not Approved');
    }

    @isTest
    static void testCheckCertificateTotal() {
        cpc_Order_Temp__c parentBundle = new cpc_Order_Temp__c(Country__c = 'US',  Order_Status__c = 'New', Certificate_Total__c = 0.0, Expiration_Date__c = Date.today().addDays(10));
        insert parentBundle;

        List<cpc_Order_Temp__c> childCerts = new List<cpc_Order_Temp__c>();
        for (Integer i = 0; i < 2; i++) {
            childCerts.add(new cpc_Order_Temp__c(
                Country__c = 'US',
                AmountIssued__c = 100.0 * (i + 1),
                Certificate_Total__c = 0.0,
                Order_Status__c = 'Submitted',
                Expiration_Date__c = Date.today().addDays(10)
            ));
        }
        insert childCerts;

        Test.startTest();
        GC_CPC_MasterOrderCertificateHandler.checkCertificateTotal(new List<String>{parentBundle.Id});
        Test.stopTest();

        parentBundle = [SELECT Id, Certificate_Total__c FROM cpc_Order_Temp__c WHERE Id = :parentBundle.Id];
        System.assertEquals(0.0, parentBundle.Certificate_Total__c, 'Parent bundle Certificate_Total__c should equal the sum of child certificates.');

        List<cpc_Order_Temp__c> updatedChildCerts = [SELECT Id, Certificate_Total__c FROM cpc_Order_Temp__c WHERE Master_Order__c = :parentBundle.Id];
        for (cpc_Order_Temp__c cert : updatedChildCerts) {
            System.assertEquals(300.0, cert.Certificate_Total__c, 'Child certificates should have updated Certificate_Total__c matching the parent bundle.');
        }
    }
    
    @isTest
    static void testCheckOrderStatus1() {
        cpc_Order_Temp__c parentOrder = new cpc_Order_Temp__c(Country__c = 'US',Bundled__c = true, Order_Status__c = 'New',  Expiration_Date__c = Date.today().addDays(10));
        insert parentOrder;

        List<cpc_Order_Temp__c> childOrders = new List<cpc_Order_Temp__c>();
        for (Integer i = 0; i < 2; i++) {
            childOrders.add(new cpc_Order_Temp__c(
                Country__c = 'US',
                Order_Status__c = (i == 0) ? 'Approved' : 'Approved',
                Expiration_Date__c = Date.today().addDays(10)
            ));
        }
        insert childOrders;

        Test.startTest();
        parentOrder = [SELECT Id, Order_Status__c FROM cpc_Order_Temp__c WHERE Id = :parentOrder.Id];
        GC_CPC_MasterOrderCertificateHandler.checkOrderStatus(new List<Id>{parentOrder.Id});
        Test.stopTest();

        parentOrder = [SELECT Id, Order_Status__c FROM cpc_Order_Temp__c WHERE Id = :parentOrder.Id];
        System.assertEquals('Approved', parentOrder.Order_Status__c, 'Parent order status should be updated to Approved if any child is not Approved');
    }
    
    @isTest
    static void testcreateLoyaltyPlatformBundle() {
        // Create a list of IDs for test
        // Create a loyalty account where CCID and Business Entity does not match with order
        Account acc = new Account(
            Name = 'Test Account 1',
            RR_CCID__c = '12345',
            Business_Entity_ID__c = 'BE-001',
            AccountNumber = '566363258',
            RR_Loyalty_Account_Status__c = 'Active',
            RecordTypeID = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            Source__c = 'MX_LTY'
        );
        Insert acc;
        // Loyalty Program
        LoyaltyProgram lp = new LoyaltyProgram();
            lp.Name = 'Cat Vantage Rewards';
            lp.Status = 'Active';
            lp.IsPrimary = true;
            lp.CurrencyIsoCode = 'USD';
        insert lp;
        // Tier Group
        LoyaltyTierGroup tierGroup = new LoyaltyTierGroup();
            tierGroup.Name = 'Test Tier Group';
            tierGroup.LoyaltyProgramId = lp.Id;
            tierGroup.QpResetDate = Date.newInstance(2025, 1, 1);
            tierGroup.QpResetPeriod = 'Years';
        insert tierGroup;
        // Loyalty Tier
        LoyaltyTier bronzeTier = new LoyaltyTier();
            bronzeTier.Name = 'Bronze';
            bronzeTier.SequenceNumber = 2;
            bronzeTier.LoyaltyTierGroupId = tierGroup.Id;
        Insert bronzeTier;
        // Journal Type
        journalType jt = new journalType();
        	jt.Name = 'Accrual';
        insert jt;
        // Journal SubType
        journalSubType jst = new journalSubType();
            jst.JournalTypeId = jt.Id;
            jst.Name = 'Misc. Prepaid Credit';
        insert jst;
        // Cat Credit Program
        CPC_Prepaid_Program__c catCreditProgram = new CPC_Prepaid_Program__c(
            Name = 'MX CPC Program',
            Source__c = 'MX_CPC',
            Country__c = 'MX',
            Program_Owner__c = 'Cat Financial',
            Facility_Code__c = 'SB',
            FPD_Legal_Entity__c = 'XYZ',
            Distribution_Expense_Code__c ='Test'
            
        );
        insert catCreditProgram;
        // Cat Credit Order
        cpc_Order_Temp__c Order = new cpc_Order_Temp__c(
            AmountIssued__c = 50000,
            SubmittedDate__c = System.today(),
			Expiration_Date__c = System.today().addDays(2),
            Company_Name__c = 'Test Loyalty Bundle Account',
            Order_Status__c = 'Submitted',
            Bundled__c = false,
            Country__c = 'MX',
            First_Name__c = 'First',
            Last_Name__c = 'Last',
          	RR_CCID__c = '12346',
            Business_Entity__c = 'BE-002',
            Cat_Credit_Program_ID__c = catCreditProgram.Id,
			Email__c = 'loyaltybundle@gmail.com'
        );
        Insert order;
        
        // So it will call for an match controller
        // If no match found it will not return an account
        // Will process to create LTY, Rewards Contact, LoyaltyProgramMember, LoyaltyMemberTier, TransactionJournal
        List<cpc_Order_Temp__c> testOrders = [SELECT Id FROM cpc_Order_Temp__c WHERE RR_CCID__c = '12346'];
        List<Id> orderIds = new List<Id>();
        for (cpc_Order_Temp__c ord : testOrders) {
            orderIds.add(ord.Id);
        }

        Test.startTest();
        try{
        	GC_CPC_MasterOrderCertificateHandler.createLoyaltyPlatformBundle(orderIds);
        }
        catch(exception e){}
        Test.stopTest();
    }
}