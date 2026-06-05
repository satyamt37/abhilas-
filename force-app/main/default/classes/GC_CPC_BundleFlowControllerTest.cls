@isTest
public with sharing class GC_CPC_BundleFlowControllerTest {

    @TestSetup
    static void makeData() {
        CPC_Prepaid_Program__c catCreditProgramOne = new CPC_Prepaid_Program__c(
            Name = 'MX CPC Program',
            Source__c = 'MX_CPC',
            Country__c = 'MX',
            Program_Owner__c = 'Cat Financial',
            Facility_Code__c = 'SB',
            FPD_Legal_Entity__c = 'XYZ',
            //Distribution_Expense_Code_Fees__c = 'Test',
            Distribution_Expense_Code__c ='Test'
            
        );
        insert catCreditProgramOne;
        List<cpc_Order_Temp__c> ordersToInsert = new List<cpc_Order_Temp__c>();
        
        for(Integer i=0; i<5; i++) {
            cpc_Order_Temp__c newOrder = new cpc_Order_Temp__c(
                AmountIssued__c = 50000,
                SubmittedDate__c = Datetime.newInstance(2022, 2, 17).date(),
                Expiration_Date__c = Datetime.newInstance(2022, 2, 19).date(),
                Company_Name__c = 'Company Test #' + i,
                Order_Status__c = 'Submitted',
                Bundled__c = false,
                Country__c = 'US',
                First_Name__c = 'First',
                Last_Name__c = 'Last',
                Cat_Credit_Program_ID__c = catCreditProgramOne.Id
            );
            ordersToInsert.add(newOrder);
        }

        insert ordersToInsert;

        
    }

    @future
    private static void createRelationship(){
        Id systemAdminProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1].Id;

        user publicGroupUser = new user(
            Username = 'emailtest@test.com.catfinancial',
            FirstName = 'First',
            LastName = 'Last',
            Alias = 'Alias',
            Email = 'emailtest@test.com',
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'ISO-8859-1',
            ProfileId = systemAdminProfileId,
            LanguageLocaleKey = 'en_US'
        );
        insert publicGroupUser;

        List<Group> publicGroupId = [Select Id from Group where DeveloperName = 'GC_CPC_CertificateApprovalManagers' ];
        GroupMember groupRelationship = new GroupMember(
            GroupId = publicGroupId[0].Id,
            UserOrGroupId = publicGroupUser.Id
        );

        insert groupRelationship;
    }

   @isTest
    public static void getSubmittedOrdersInfoTest() {
        List<GC_CPC_BundleFlowController.wrapFlowTable> retrievedOrders = new List<GC_CPC_BundleFlowController.wrapFlowTable>();
        Test.startTest();
        retrievedOrders = GC_CPC_BundleFlowController.getSubmittedOrdersInfo();
        Test.stopTest();
        System.assertEquals(5, retrievedOrders.size());
    } 

    @isTest
    public static void getSubmittedOrdersInfoApproveTest() {
        List<GC_CPC_BundleFlowController.wrapFlowTable> retrievedOrders = new List<GC_CPC_BundleFlowController.wrapFlowTable>();
        Test.startTest();
        retrievedOrders = GC_CPC_BundleFlowController.getSubmittedOrdersInfoApprove();
        Test.stopTest();

        System.assertEquals(5, retrievedOrders.size());
    }

   @isTest
    public static void getListViewIdTest() {
        String listViewId = '';
        Test.startTest();
        listViewId = GC_CPC_BundleFlowController.getListViewId();
        Test.stopTest();

        System.assertEquals(false, listViewId == null);
    }

    @isTest
    public static void approveWithCertificateTotalEqualTreshhold() {
        List<Id> setOfOrdersToReject = new List<Id>();
        cpc_Order_Temp__c orderToReject = [SELECT Id, Name FROM cpc_Order_Temp__c WHERE Company_Name__c LIKE '%Company Test #%' LIMIT 1];

        GC_CPC_Parameter__mdt cpcApprovalCMT = [select Id,Manager_Email__c,Order_approval_threshold__c from GC_CPC_Parameter__mdt where developerName = 'Approval_parameters' WITH SECURITY_ENFORCED];

        orderToReject.Certificate_Total__c = cpcApprovalCMT.Order_approval_threshold__c;

        update orderToReject;

        setOfOrdersToReject.add(orderToReject.Id);
       // String tokenData = '{"setOrderId":"' + JSON.serialize(setOfOrdersToReject) + '",' +'"decision":true}'; 
        Map<String,Object> dataMap= new Map<String,Object>();
        dataMap.put('setOrderId',setOfOrdersToReject);
        dataMap.put('decision',true);
        
        Blob jsonBlob = Blob.valueOf(JSON.serialize(dataMap));
        String rawDataForToken = EncodingUtil.base64Encode(jsonBlob);
        String encData = MCF_EncryptionUtility.getsignedEncryption(rawDataForToken);
      
        
       // String resString = GC_RR_RewardsSummaryControllerTest.prepareEncodedData(tokenData);
        Test.startTest();
        GC_CPC_BundleFlowController.approveRejetOrders(encData);
        Integer invocations = Limits.getEmailInvocations();
        Test.stopTest();

        system.assertEquals(1, invocations, 'An email should not be sent');
    } 

    @isTest
    public static void approveOrderWithNoCertificateTotal() {
        List<Id> setOfOrdersToReject = new List<Id>();
        cpc_Order_Temp__c orderToReject = [SELECT Id, Name FROM cpc_Order_Temp__c WHERE Company_Name__c LIKE '%Company Test #%' LIMIT 1];
        setOfOrdersToReject.add(orderToReject.Id);
        //String tokenData = '{"setOrderId":"' + JSON.serialize(setOfOrdersToReject) + '",' +'"decision":true}'; 
        //String resString = GC_RR_RewardsSummaryControllerTest.prepareEncodedData(tokenData);
        
        Map<String,Object> dataMap= new Map<String,Object>();
        dataMap.put('setOrderId',setOfOrdersToReject);
        dataMap.put('decision',true);
        
        Blob jsonBlob = Blob.valueOf(JSON.serialize(dataMap));
        String rawDataForToken = EncodingUtil.base64Encode(jsonBlob);
        String encData = MCF_EncryptionUtility.getsignedEncryption(rawDataForToken);
      
        Test.startTest();
        GC_CPC_BundleFlowController.approveRejetOrders(encData);
        Integer invocations = Limits.getEmailInvocations();
        Test.stopTest();

        system.assertEquals(1, invocations, 'An email should be sent');
    } 

   @isTest
    public static void rejectOrder() {
        Boolean isOK=true;
        try{
            List<Id> setOfOrdersToReject = new List<Id>();
            cpc_Order_Temp__c orderToReject = [SELECT Id, Name FROM cpc_Order_Temp__c WHERE Company_Name__c LIKE '%Company Test #%' LIMIT 1];
            setOfOrdersToReject.add(orderToReject.Id);
            Map<String,Object> dataMap= new Map<String,Object>();
            dataMap.put('setOrderId',setOfOrdersToReject);
            dataMap.put('decision',true);
            
            Blob jsonBlob = Blob.valueOf(JSON.serialize(dataMap));
            String rawDataForToken = EncodingUtil.base64Encode(jsonBlob);
            String encData = MCF_EncryptionUtility.getsignedEncryption(rawDataForToken);
            
            Test.startTest();
            GC_CPC_BundleFlowController.approveRejetOrders(encData);
            Integer invocations = Limits.getEmailInvocations();
            Test.stopTest();
            
        }catch(Exception ex){
            isOk=false;
        }
        System.assertEquals(isOK, true, 'An exception occured');
    } 
}