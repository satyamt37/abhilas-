@isTest
public class GC_CA_ApplyCreditsRequestControllerTest {
    @TestSetup
    static void setupData() {
        Account acct = new Account(
            Name = 'Test Commercial Account',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Cust_Type_of_Business__c = 'C',
            CCAN__c = '13245',
            Dealer_Code_del__c = 'B010',
            SOURCE__c = 'TSYS_US',
            Active_OCA_Status__c=  'Primary Application',
            account_ext_id__c = 'PORTAL_US_13245',
            SIC_Code__c = 'IBU',
    		Past_Due_91__c = 0,
            CurrencyIsoCode = 'USD'
        );
        insert acct;
        GC_TestUtil.createUSUser(acct);
    }
    
	@isTest
    static void createCaseTest() {
        User testUser = [SELECT Id, Email, ContactId FROM User WHERE Profile.Name = 'FPD-Global Portal Manager Overage' And IsActive = true limit 1];
        String accountId = [SELECT Id FROM Account WHERE CCAN__c = '13245' limit 1].Id;
        
        //System.runAs(testUser){
            String invoice1 = '{"Type": "PAYMENT", "TotalAmount": "USD 1200.00", "InvoiceNumber": "INV-12345", "AmountApplied": "USD 1200.00", "PostDate": "Aug 21, 2023", "PaymentOrCreditName": "PAYMENT (Aug 21, 2023) - USD 1200.00"}';
            String invoice2 = '{"Type": "CREDIT", "TotalAmount": "USD 300.00", "InvoiceNumber": "INV-67890", "AmountApplied": "USD 300.00", "PostDate": "Aug 22, 2023", "PaymentOrCreditName": "CREDIT (Aug 22, 2023) Test Commercial Account 3245 - USD 300.00"}';
            Decimal total = 1500.00;
            String caseData = '{"total": ' + total + ', "accountId": "' + accountId + '", "userId": "' + testUser.Id + '", "items": [' + invoice1 + ', ' + invoice2 +']}';
            
            Test.startTest();
            String response = GC_CA_ApplyCreditsRequestController.createCase(caseData);
            Test.stopTest();
            
            String OwnerId = [Select Id FROM Group WHERE Type = 'Queue' AND DeveloperName = 'NABC_CFCA_Cash' WITH USER_MODE LIMIT 1].Id;
            String RecordTypeId = AdminUtility.getAccountRecordTypeId('Portfolio_Management');
            Case c = [Select Id, Amount_Due__c, Country__c, Priority, Subject, Description, SuppliedEmail FROM Case WHERE Status = 'Open' AND ContactId =: testUser.ContactId AND OwnerId =: OwnerId AND RecordTypeId =: RecordTypeId AND AccountId =: accountId AND Type = 'Cash Apps Instructions' AND Sub_Type__c = 'Check Posting Instructions' AND Origin = 'Portal'];
            
            Assert.areEqual('Success: Case Created.', response, 'Case Should be created');
            Assert.areEqual(total, c.Amount_Due__c, 'Case Amount Due Should match');
            Assert.areEqual('US', c.Country__c, 'Case Country Should match');
            Assert.areEqual('Medium', c.Priority, 'Case Priority Should match');
            Assert.areEqual('Apply Credits Request', c.Subject, 'Case Subject Should match');
            Assert.areEqual(testUser.Email, c.SuppliedEmail, 'Case Web Email Should match');
        	String description = 'Please apply the below credit:\n';
            description = description + 'PAYMENT (Aug 21, 2023) - USD 1200.00\n';
            description = description + 'to the below invoice:\n';
            description = description + 'Aug 21, 2023 INV-12345 USD 1200.00\n\n';
            description = description + 'Please apply the below credit:\n';
            description = description + 'CREDIT (Aug 22, 2023) Test Commercial Account 3245 - USD 300.00\n';
            description = description + 'to the below invoice:\n';
            description = description + 'Aug 22, 2023 INV-67890 USD 300.00';
            Assert.areEqual(true, c.Description.contains(description), 'Case Description Should match');
        //}
    }
    
    @isTest
    static void fetchApplyCreditsOpenCasesTest() {
        User testUser = [SELECT Id, Email, ContactId FROM User WHERE Profile.Name = 'FPD-Global Portal Manager Overage' And IsActive = true limit 1];
        String accountId = [SELECT Id FROM Account WHERE CCAN__c = '13245' limit 1].Id;
        
        //System.runAs(testUser){
			String invoice1 = '{"Type": "PAYMENT", "TotalAmount": "USD 1200.00", "InvoiceNumber": "INV-12345", "AmountApplied": "USD 1200.00", "PostDate": "Aug 21, 2023", "PaymentOrCreditName": "PAYMENT (Aug 21, 2023) - USD 1200.00"}';
        	String invoice2 = '{"Type": "CREDIT", "TotalAmount": "USD 300.00", "InvoiceNumber": "INV-67890", "AmountApplied": "USD 300.00", "PostDate": "Aug 22, 2023", "PaymentOrCreditName": "CREDIT (Aug 22, 2023) Test Commercial Account 3245 - USD 300.00"}';
            Decimal total = 1500.00;
            String caseData = '{"total": ' + total + ', "accountId": "' + accountId + '", "userId": "' + testUser.Id + '", "items": [' + invoice1 + ', ' + invoice2 +']}';
            
            Test.startTest();
            String response = GC_CA_ApplyCreditsRequestController.createCase(caseData);
            Assert.areEqual('Success: Case Created.', response, 'Case Should be created');
            
            List<Case> cases = GC_CA_ApplyCreditsRequestController.fetchApplyCreditsOpenCases(accountId);
            Test.stopTest();
            
            Assert.areEqual(1, cases.size(), 'Open Case Should exist');
            String OwnerId = [Select Id FROM Group WHERE Type = 'Queue' AND DeveloperName = 'NABC_CFCA_Cash' WITH USER_MODE LIMIT 1].Id;
            String RecordTypeId = AdminUtility.getAccountRecordTypeId('Portfolio_Management');
            Case c = [Select Id, Amount_Due__c, Country__c, Priority, Subject, Description, Status, OwnerId, RecordTypeId, AccountId, Type, Sub_Type__c, Origin, SuppliedEmail, ContactId FROM Case WHERE Id =: cases[0].Id];
            
            Assert.areEqual(total, c.Amount_Due__c, 'Case Amount Due Should match');
            Assert.areEqual('US', c.Country__c, 'Case Country Should match');
            Assert.areEqual('Medium', c.Priority, 'Case Priority Should match');
            Assert.areEqual('Apply Credits Request', c.Subject, 'Case Subject Should match');
            Assert.areEqual('Open', c.Status, 'Case Status Should match');
            Assert.areEqual(OwnerId, c.OwnerId, 'Case Owner Should be NABC - CFCA Cash Queue');
            Assert.areEqual(RecordTypeId, c.RecordTypeId, 'Case RecordType Should be Portfolio Management');
            Assert.areEqual(accountId, c.AccountId, 'Case Account Should match');
            Assert.areEqual('Cash Apps Instructions', c.Type, 'Case Account Should match');
            Assert.areEqual('Check Posting Instructions', c.Sub_Type__c, 'Case Sub Type Should match');
            Assert.areEqual('Portal', c.Origin, 'Case Origin Should match');           
            Assert.areEqual(testUser.Email, c.SuppliedEmail, 'Case Web Email Should match');
            Assert.areEqual(testUser.ContactId, c.ContactId, 'Case Contact Name Should match');
        	
        	String description = 'Please apply the below credit:\n';
            description = description + 'PAYMENT (Aug 21, 2023) - USD 1200.00\n';
            description = description + 'to the below invoice:\n';
            description = description + 'Aug 21, 2023 INV-12345 USD 1200.00\n\n';
            description = description + 'Please apply the below credit:\n';
            description = description + 'CREDIT (Aug 22, 2023) Test Commercial Account 3245 - USD 300.00\n';
            description = description + 'to the below invoice:\n';
            description = description + 'Aug 22, 2023 INV-67890 USD 300.00';
            Assert.areEqual(true, c.Description.contains(description), 'Case Description Should match');
            
        //}
    }    
}