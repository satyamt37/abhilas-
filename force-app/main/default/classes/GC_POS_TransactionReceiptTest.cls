@isTest
public with sharing class GC_POS_TransactionReceiptTest {
     private static final String testString = 'JVBERi0xLjcKCjEgMCBvYmogICUgZW50cnkgcG9pbnQKPDwKICAvVHlwZSAvQ2F0YWxvZwog' +
	'IC9QYWdlcyAyIDAgUgo+PgplbmRvYmoKCjIgMCBvYmoKPDwKICAvVHlwZSAvUGFnZXMKICAv' +
	'TWVkaWFCb3ggWyAwIDAgMjAwIDIwMCBdCiAgL0NvdW50IDEKICAvS2lkcyBbIDMgMCBSIF0K' +
	'Pj4KZW5kb2JqCgozIDAgb2JqCjw8CiAgL1R5cGUgL1BhZ2UKICAvUGFyZW50IDIgMCBSCiAg' +
	'L1Jlc291cmNlcyA8PAogICAgL0ZvbnQgPDwKICAgICAgL0YxIDQgMCBSIAogICAgPj4KICA+' +
	'PgogIC9Db250ZW50cyA1IDAgUgo+PgplbmRvYmoKCjQgMCBvYmoKPDwKICAvVHlwZSAvRm9u' +
	'dAogIC9TdWJ0eXBlIC9UeXBlMQogIC9CYXNlRm9udCAvVGltZXMtUm9tYW4KPj4KZW5kb2Jq' +
	'Cgo1IDAgb2JqICAlIHBhZ2UgY29udGVudAo8PAogIC9MZW5ndGggNDQKPj4Kc3RyZWFtCkJU' +
	'CjcwIDUwIFRECi9GMSAxMiBUZgooSGVsbG8sIHdvcmxkISkgVGoKRVQKZW5kc3RyZWFtCmVu' +
	'ZG9iagoKeHJlZgowIDYKMDAwMDAwMDAwMCA2NTUzNSBmIAowMDAwMDAwMDEwIDAwMDAwIG4g' +
	'CjAwMDAwMDAwNzkgMDAwMDAgbiAKMDAwMDAwMDE3MyAwMDAwMCBuIAowMDAwMDAwMzAxIDAw' +
	'MDAwIG4gCjAwMDAwMDAzODAgMDAwMDAgbiAKdHJhaWxlcgo8PAogIC9TaXplIDYKICAvUm9v' +
	'dCAxIDAgUgo+PgpzdGFydHhyZWYKNDkyCiUlRU9G';
    @TestSetup
    static void setupTestData() {
        
        Account testAccountCommercial=new Account(
            Name='Test Account',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Source__c = 'MX',
            Account_Country__c = 'MX',
            status__c='BK',
            SIC_Code__c='IBU',
            Cust_Type_of_Business__c='C',
            Legal__c=false,
            CCAN__c='1234730543270000',
            Outstanding_Balance__c=25000,
            Credit_Limit__c=40000,
            Minimum_Payment_Date__c=date.today(),
            Available_Credit__c=23344,
            Past_Due_Total__c=12300,
            Minimum_Payment_Due__c=1300,
            Next_Due_Date__c=date.today(),
            Previous_Balance__c=4335,
            Product_Type_TSYS__c='Statement Bill',
            Account_Classification_TSYS__c='Corporate',
            Direct_Debit__c =false
        );
        insert testAccountCommercial;
        Contact contact = new Contact(
            AccountId = testAccountCommercial.id,
            LastName = 'sampleName',
            Email = 'a' + Math.random() + '@example.com',
            Reason_for_No_Mobile_Number__c = 'Does not have mobile number.',
            Contact_Type__c = 'Customer',
            Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online',
            Phone='121 212121212',
            CommunityUserValidation__c = true,
            MobilePhone='12112 121212'
        );
        insert contact;
        String username = 'a' + Math.random() + '@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Dealer Partner'][0].Id;
        User usercheck = new User(
            ContactId = contact.Id,
            Username = username,
            Email = 'bob@example.com',
            FederationIdentifier = username,
            FirstName = 'bob',
            LastName = 'example',
            Alias = 'Bob',
            CommunityNickname = username,
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'es_MX',
            LanguageLocaleKey = 'es_MX',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'MX',
            Portal_Locale__c = 'es_MX',
            FPD_Division__c='Support',
            FPD_Office__c='Support'
        );
        insert usercheck;
        
         Dealer_Location__c deal = new Dealer_Location__c(
            Name = 'NO22',
            Dealer_Name__c = 'Test Dealer',
            Dealer_Location_Name__c = 'Test Dealer Loc',
            Dealer_Code__c = 'NO22'
        );
        insert deal;
        
        POS_Dealer_Locations__c loc = new POS_Dealer_Locations__c();
        loc.Contact__c = contact.id;
        loc.Dealer_Location__c = deal.id;
        insert loc;
        
        POS_Transactions__c posTransactions = new POS_Transactions__c();
        posTransactions.Source_Database__c = 'TSYS_MX';
        posTransactions.Transacting_Account_Number__c = '9876543210';
        posTransactions.Transacting_Account_Name__c = 'Test Individual Account';
        posTransactions.Sub_Account_Number__c = '0123456789';
        posTransactions.Sub_Account_Name__c = 'Test Sub Account';
        insert posTransactions;
        
        List<POS_Transaction_Details__c> testPosTransactionDetails = new List<POS_Transaction_Details__c>();
        testPosTransactionDetails.add(New POS_Transaction_Details__c(POS_Transaction_Number__c = posTransactions.Id,
                                                                     Transaction_Type__c = 'Sale',
                                                                     Batch_Status__c = 'Captured',
                                                                     Tender_Amount__c = 8130.60,
                                                                     Dealer_Code__c = 'DC123', Dealer_Location__c = deal.Id, Transaction_Date__c = System.today()));
        
        testPosTransactionDetails.add(New POS_Transaction_Details__c(POS_Transaction_Number__c = posTransactions.Id,
                                                                     Transaction_Type__c = 'Sale',
                                                                     Batch_Status__c = 'Captured',
                                                                     Tender_Amount__c = 8130.60,
                                                                     Dealer_Code__c = 'DC1234', Dealer_Location__c = deal.Id));
        
        insert testPosTransactionDetails;
        
        List<GP_Properties__c> gpProperties = new List<GP_Properties__c>();
        gpProperties.add(new GP_Properties__c(Name = 'GC_POS_TransactionLetter', Long_Value__c = '/getpostransactionletter'));
        insert gpProperties;
       
        
    }
    
    @isTest
    static void testProcessModalAccountisEmpty() {
        
        list<POS_Transaction_Details__c> posTRXRecord =[Select id from POS_Transaction_Details__c];
        List<string> lstposId =  new list<string>();
        for(POS_Transaction_Details__c pos:posTRXRecord)
        {
            lstposId.add(pos.Id);
        }
        
        Test.startTest();
        string result = gc_POS_ProcessTransactionModalController.getTransactionLetter(lstposId); 
        Test.stopTest();
        System.assert(result==null);
    }
    
    static testMethod void testGetAccountDataWithpdf() {
		string fileName = 'POSTransactionReceipt.pdf'; 
        User usr = [SELECT Id, ContactId, Name FROM User WHERE Email = 'bob@example.com' and FirstName = 'bob' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        
        Set<ID> dealerId = new Set<ID>();
		list<POS_Transaction_Details__c> posTRXRecord =[Select id, Dealer_Location__c  from POS_Transaction_Details__c WHERE Dealer_Code__c = 'DC123']; 
        for(POS_Transaction_Details__c trx : posTRXRecord){
                    dealerId.add(trx.Dealer_Location__c);
                }
        List<POS_Dealer_Locations__c> posAccessLst=[SELECT Id, Contact__c, Dealer_Location_Name__c,Dealer_Location__c,Dealer_Name__c,Dealer_Location_Code__c
                                                            FROM POS_Dealer_Locations__c WHERE Contact__c =: usr.ContactId AND Dealer_Location__c =: dealerId];
        List<string> lstposId =  new list<string>();
        for(POS_Transaction_Details__c pos:posTRXRecord)
        {
            lstposId.add(pos.Id);
        }
        GC_POS_TransactionReceiptHandler trxRecepit = new GC_POS_TransactionReceiptHandler();
        String str;
        System.runAs(usr){
        Test.startTest();
           String responseBody = '{}';   
           Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 400));
           str =  trxRecepit.getTransactionLetter('MX_MCF_POSTrxLetter_es_MX',lstposId);
        Test.stopTest();
            System.assert(str!=null);
       }
    }
    
    static testMethod void testgeneratePdfurl(){
        List<GP_Properties__c> gpProperties = new List<GP_Properties__c>();
        gpProperties.add(new GP_Properties__c(Name = 'Admin Profile ID', Long_Value__c = ' '));
        insert gpProperties;
        GC_POS_TransactionReceiptHandler trxRecepit1 = new GC_POS_TransactionReceiptHandler();
        String docId = '000111';
        String pdfurlgenerate;
        Test.startTest();
        	pdfurlgenerate = trxRecepit1.generatePdfurl(docId);
        	System.debug('pdfurlgenerate >>' + pdfurlgenerate);
        Test.stopTest();
        System.assert(pdfurlgenerate!=null);
    }
    
}