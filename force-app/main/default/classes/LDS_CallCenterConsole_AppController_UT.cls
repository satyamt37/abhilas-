@isTest
public class LDS_CallCenterConsole_AppController_UT {
    
    /*
    @isTest
    public static void testgetOptionsCSCallWrapUp() {
        String objectName = 'Task';
        String param = 'Subject';
        List<String> lstOfpickVal = LDS_CallCenterConsole_AppController.getRequestedBy(objectName, param);
        System.assert(lstOfpickVal.size()!=0);
    }*/
    /*
    @isTest
    public static void testgetOptionsBuyoutCase() {
        String objectName = 'Case';
        String param = 'Type';
        List<String> lstOfpickVal = LDS_CallCenterConsole_AppController.getRequestedBy(objectName, param);
        System.assert(lstOfpickVal.size()!=0);
    }*/
    
    @isTest
    public static void testProfile() {
        Boolean boolVal = LDS_CallCenterConsole_AppController.checkProfile();
        System.assert(boolVal);
    }
    
    @isTest
    public static void testTaskInsertCCCallWrapUp() {
        List<String> attemptTypelst = new List<String>{'Called TM'};
        Account acc = new Account(name='Test Acc');
        insert acc;
        Case cs = new Case();
        Id objectRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Collections').getRecordTypeId();
        cs.RecordTypeId = objectRecordTypeId;
        cs.Status = 'Open';
        cs.AccountId = acc.Id;
        Insert cs;
		DateTime DT = DateTime.now();        
        String strRecId = LDS_CallCenterConsole_AppController.sendTaskRequest(acc.Id,'Collections Call Wrap-Up',DT,'Call', attemptTypelst,'Customer','Call Recieved','First Call Resolution','Call back','Payment Information / Account Status','Payment Made with Representative','Test');
        System.assert(strRecId!= NULL);
    }
    
    @isTest
    public static void testTaskInsertCSCallWrapUp() {
        List<String> attemptTypelst = new List<String>{'Called TM'};
        Account acc = new Account(name='Test Acc');
        insert acc;
		DateTime DT = DateTime.now();        
        String strRecId = LDS_CallCenterConsole_AppController.sendTaskRequest(acc.Id,'Customer Service Call Wrap Up',DT,'Call', attemptTypelst,'Customer','Call Recieved','First Call Resolution','Call back','Payment Information / Account Status','Payment Made with Representative','Test');
        System.assert(strRecId!= NULL);
    }  

    @isTest
    public static void testPicklistItemsCSCallWrapUp()
    {
        LDS_CallCenterConsole_AppController.PicklistWrapper pickListMap = LDS_CallCenterConsole_AppController.getPicklistItems('Task','Primary_Category__c','Primary_Reason__c');
        System.assert(pickListMap!= NULL);
    }
    
    @isTest
    public static void testPicklistItemsCSCallWrapUp1()
    {
        LDS_CallCenterConsole_AppController.PicklistWrapper pickListMap = LDS_CallCenterConsole_AppController.getPicklistItems('Task','Primary_Category__c','');
        System.assert(pickListMap!= NULL);
    }
    
    @isTest
    public static void testPicklistItemsBuyoutCase()
    {
        LDS_CallCenterConsole_AppController.PicklistWrapper pickListMap = LDS_CallCenterConsole_AppController.getPicklistItems('Case','Type','Sub_Type__c');
        System.assert(pickListMap!= NULL);
    }
    
    @isTest
    public static void testPicklistItemsBuyoutCase1()
    {
        LDS_CallCenterConsole_AppController.PicklistWrapper pickListMap = LDS_CallCenterConsole_AppController.getPicklistItems('Case','Type','');
        System.assert(pickListMap!= NULL);
    }
    
    @isTest
    public static void testgetMetaData()
    {
        String mdtTestMetaDataTypeName = [SELECT DeveloperName FROM FPD_Call_Center_Setting__mdt LIMIT 1].DeveloperName;
        LDS_CallCenterConsole_AppController.MetaDataWrapper p = LDS_CallCenterConsole_AppController.getMetaData(mdtTestMetaDataTypeName);
        System.assert(p!= NULL);
    }
    
    @isTest
    public static void testgetMetaData1()
    {
        Map<String, String> mapTemp = LDS_CallCenterConsole_AppController.getQuickText('Case');
        System.assert(mapTemp!= NULL);
        
        String mdtTestMetaDataTypeObject = [SELECT Object__c FROM FPD_Call_Center_Setting__mdt WHERE Object__c !='' AND Quick_Text_Name__c !='' LIMIT 1].Object__c;
        Map<String, String> mapTemp1 = LDS_CallCenterConsole_AppController.getQuickText(mdtTestMetaDataTypeObject);
        System.assert(mapTemp1!= NULL);
    }
    
    @isTest
    public static void testgetRecTypeName()
    { 
        Account acc = new Account();
        acc.Name='test';
        insert acc;
        String recTypeName = LDS_CallCenterConsole_AppController.getRecTypeName(acc.Id);
        System.assert(recTypeName!= NULL);
    }
    
    @isTest
    public static void testSOSLSearch() {
        LDS_CallCenterConsole_AppController.WrapperForStorage s = LDS_CallCenterConsole_AppController.getSearchRelated('test');
        System.assert(s!=NULL);
    }
    
    @isTest
    public static void testWait() {
        Boolean boolVal = LDS_CallCenterConsole_AppController.Wait();
        System.assert(boolVal);
    }
    
    @isTest
    public static void testDateTime() {
        DateTime DTB = LDS_CallCenterConsole_AppController.getDateTime('Buyout');
        System.assert(DTB!=NULL);
        DateTime DTC = LDS_CallCenterConsole_AppController.getDateTime('Contract Modification');
        System.assert(DTC!=NULL);
        
    }
    
    @isTest static void getRelatedContactsTest(){
        Account testAccount = new Account ();
        testAccount.Name = 'Test Account';
        Insert testAccount; //Created the Test Account
        
        Contact testContact = new Contact ();
        testContact.LastName = 'Test Contact';
        testContact.AccountId = testAccount.Id;
        Insert testContact; //Creating the Test Contact in the "Test Account" that was created above.
        
        Test.startTest();
        List<Contact> returnedContacts = LDS_CallCenterConsole_AppController.getRelatedContacts(testAccount.Id);
        
        LDS_CallCenterConsole_AppController.getRolePickList();
        
        Test.stopTest();
        system.assertEquals('Test Contact', returnedContacts[0].LastName, 'Correct Contact not fetched.');
    }
    
    //SP
    @isTest static void checkEmailTest(){
        Test.startTest();
        LDS_CallCenterConsole_AppController.checkEmail('test@gmail.com');
        Test.stopTest();
    }
    @isTest static void checkEmailNegativeTest(){
        Test.startTest();
        LDS_CallCenterConsole_AppController.checkEmail('test');
        Test.stopTest();
    }
    @isTest static void getEmailSignTest(){
        /*List<FPD_Call_Center_Setting__mdt> lstOfCollectionMdt = [SELECT Id, DeveloperName, Toll_Free__c, Direct_Line__c, Fax__c FROM FPD_Call_Center_Setting__mdt WHERE DeveloperName='Collection_CaseWrap_Up'];        
        Test.startTest();
        LDS_CallCenterConsole_AppController.getEmailSign();
        Test.stopTest();
        system.assertEquals('Collection_CaseWrap_Up', lstOfCollectionMdt[0].DeveloperName, 'Collection CaseWrap Up not fetched.');*/
        Test.startTest();
        LDS_CallCenterConsole_AppController.EmailSignatureWrapper emailSignWrapper = LDS_CallCenterConsole_AppController.getEmailSign();
        Test.stopTest();
        system.assertEquals(UserInfo.getName(), emailSignWrapper.Name);
    }
    @isTest static void  getEmailTemplatesBodyDataTest(){
        Account testAccount = new Account ();
        testAccount.Name = 'Test 123';
        Insert testAccount; //Created the Test Account
        
        Test.startTest();
        String emailBody = LDS_CallCenterConsole_AppController.getEmailTemplateBodyData('Account Name {!Account.Name} for email body.', testAccount.Id);
        Test.stopTest();
        system.assertEquals('Account Name Test 123 for email body.', emailBody, 'Merge field values are not extracted properly in the email body.');
    }
    @isTest static void emailTemplateRetrievalTest(){
        LDS_CallCenterConsole_AppController.EmailTemplateWrapperClass tempWrapper = LDS_CallCenterConsole_AppController.emailTemplateRetrieval();
        system.assert(tempWrapper!=NULL);
    }
    @isTest static void sendEmailMethodTest(){
        Account testAccount = new Account ();
        testAccount.Name = 'Test 123';
        Insert testAccount; //Created the Test Account
        
        Test.startTest();
        String toAddress = 'test@gmail.com;test1@gmail.com';
        String emailBody = 'Test {!Account.Name} email body found.';
        LDS_CallCenterConsole_AppController.sendEmailMethod(toAddress, true, emailBody, 'Test Subject', testAccount.Id);
        LDS_CallCenterConsole_AppController.method1();
        Test.stopTest();
      	//System.assertEquals(1,Limits.getEmailInvocations(),' An email should be sent');
    }
    //SP
}