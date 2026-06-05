/*<!--
- @author  Clay Phillips
- @date    16 DEC 2024
- @group
-
- @description
- Test class for GC_POS_TransactionAccountBatch
- @log
- =======================================================================================
- Date            Developer                               Description
- =======================================================================================
- 16 DEC 2024     Clay Phillips                          Initial Creation
-->*/

@isTest
public with sharing class GC_POS_TransactionAccountBatchTest {
    //Method to create test records
    @testSetup
    static void setup() {
        //Insert test user
        Id profileId = [Select Id From Profile Where Name = 'System Administrator'].Id;
        User testUser = prepareUser(profileId, 'Test', 'User12345');
        insert testUser;

        //Insert accounts for scenario 1 (has sub account)
        Account corporateAccountOne = createAccount('Corporate Account 1', '11111', 'US', 'USD', 'TSYS_US', 'Corporate', null, 'Commercial_Account_Type');
        insert corporateAccountOne;

        Account subAccount = createAccount('Sub Account', '22222', 'US', 'USD', 'TSYS_US', 'FO', corporateAccountOne.Id, 'Commercial_Account_Type');
        insert subAccount;

        Account individualAccountOne = createAccount('Individual Account 1', '33333', 'US', 'USD', 'TSYS_US', 'Individual', subAccount.Id, 'Commercial_Account_Type');
        insert individualAccountOne;


        //Insert accounts for scenario 2 (doesn't have sub account)
        Account corporateAccountTwo = createAccount('Corporate Account 2', '44444', 'US', 'USD', 'TSYS_US', 'Corporate', null, 'Commercial_Account_Type');
        insert corporateAccountTwo;

        Account individualAccountTwo = createAccount('Individual Account 2', '55555', 'US', 'USD', 'TSYS_US', 'Individual', corporateAccountTwo.Id, 'Commercial_Account_Type');
        insert individualAccountTwo;


        //Insert transaction header and detail for scenario 1
        POS_Transactions__c transactionOne = new POS_Transactions__c();
        transactionOne.OwnerId = testUser.Id;
        insert transactionOne;

        POS_Transaction_Details__c transactionDetailOne = new POS_Transaction_Details__c();
        transactionDetailOne.POS_Transaction_Number__c = transactionOne.Id;
        transactionDetailOne.Transacting_Account_Number__c = '33333';
        insert transactionDetailOne;


        //Insert transaction header and detail for scenario 2
        POS_Transactions__c transactionTwo = new POS_Transactions__c();
        transactionTwo.OwnerId = testUser.Id;
        insert transactionTwo;

        POS_Transaction_Details__c transactionDetailTwo = new POS_Transaction_Details__c();
        transactionDetailTwo.POS_Transaction_Number__c = transactionTwo.Id;
        transactionDetailTwo.Transacting_Account_Number__c = '55555';
        insert transactionDetailTwo;
    }

    @isTest
    static void testBatch() {
        //Get sys admin user to run test as
        User testUser = [SELECT Id From User WHERE LastName = 'User12345' LIMIT 1];

        //Run batch
        Test.startTest();
            System.runAs(testUser){
                GC_POS_TransactionAccountBatch transactionAccountBatch = new GC_POS_TransactionAccountBatch(); 
                Database.executeBatch(transactionAccountBatch);
            }
        Test.stopTest();

        Account corporateAccountOne;
        Account subAccount;
        Account individualAccountOne;
        Account corporateAccountTwo;
        Account individualAccountTwo;

        //Get test accounts
        for(Account account : [SELECT Id, Name, AccountNumber FROM Account]){
            if(account.Name == 'Corporate Account 1'){
                corporateAccountOne = account;
            } else if(account.Name == 'Sub Account'){
                subAccount = account;
            } else if(account.Name == 'Individual Account 1'){
                individualAccountOne = account;
            } else if(account.Name == 'Corporate Account 2'){
                corporateAccountTwo = account;
            } else if(account.Name == 'Individual Account 2'){
                individualAccountTwo = account;
            }
        }

        POS_Transaction_Details__c transactionDetailOne;
        POS_Transaction_Details__c transactionDetailTwo;

        //Get test transaction details with header information too
        for(POS_Transaction_Details__c transacationDetail : [SELECT Id,
                                                                    Name,
                                                                    Account__c,
                                                                    Transacting_Account_Number__c,
                                                                    Transacting_Account_Name__c,
                                                                    Company_Account_Name__c,
                                                                    Company_Account_Number__c,
                                                                    Sub_Account_Name__c,
                                                                    Sub_Account_Number__c,
                                                                    POS_Transaction_Number__r.Account__c,
                                                                    POS_Transaction_Number__r.Transacting_Account_Name__c,
                                                                    POS_Transaction_Number__r.Sub_Account_Name__c,
                                                                    POS_Transaction_Number__r.Sub_Account_Number__c
                                                                FROM POS_Transaction_Details__c]){
            if(transacationDetail.Transacting_Account_Number__c == '33333'){
                transactionDetailOne = transacationDetail;
            } else if(transacationDetail.Transacting_Account_Number__c == '55555'){
                transactionDetailTwo = transacationDetail;
            }
        }

        //Check fields on transaction detail one record
        Assert.areEqual(corporateAccountOne.Id, transactionDetailOne.Account__c, 'Account lookup is incorrect');
        Assert.areEqual(individualAccountOne.Name, transactionDetailOne.Transacting_Account_Name__c, 'Transacting Account name is incorrect');
        Assert.areEqual(corporateAccountOne.Name, transactionDetailOne.Company_Account_Name__c, 'Company Account name is incorrect');
        Assert.areEqual(corporateAccountOne.AccountNumber, transactionDetailOne.Company_Account_Number__c, 'Company Account number is incorrect');
        Assert.areEqual(subAccount.Name, transactionDetailOne.Sub_Account_Name__c, 'Sub Account Name is incorrect');
        Assert.areEqual(subAccount.AccountNumber, transactionDetailOne.Sub_Account_Number__c, 'Sub Account Number is incorrect');

        
        //Check fields on transaction header one record
        Assert.areEqual(corporateAccountOne.Id, transactionDetailOne.POS_Transaction_Number__r.Account__c, 'Transaction Header Account lookup is incorrect');
        Assert.areEqual(individualAccountOne.Name, transactionDetailOne.POS_Transaction_Number__r.Transacting_Account_Name__c, 'Transaction Header Transacting Account name is incorrect');
        Assert.areEqual(subAccount.Name, transactionDetailOne.POS_Transaction_Number__r.Sub_Account_Name__c, 'Transaction Header Sub Account Name is incorrect');
        Assert.areEqual(subAccount.AccountNumber, transactionDetailOne.POS_Transaction_Number__r.Sub_Account_Number__c, 'Transaction Header Sub Account Number is incorrect');


        //Check fields on transaction detail two record
        Assert.areEqual(corporateAccountTwo.Id, transactionDetailTwo.Account__c, 'Account lookup is incorrect');
        Assert.areEqual(individualAccountTwo.Name, transactionDetailTwo.Transacting_Account_Name__c, 'Transacting Account name is incorrect');
        Assert.areEqual(corporateAccountTwo.Name, transactionDetailTwo.Company_Account_Name__c, 'Company Account name is incorrect');
        Assert.areEqual(corporateAccountTwo.AccountNumber, transactionDetailTwo.Company_Account_Number__c, 'Company Account number is incorrect');

        //Check fields on transaction header two record
        Assert.areEqual(corporateAccountTwo.Id, transactionDetailTwo.POS_Transaction_Number__r.Account__c, 'Transaction Header Account lookup is incorrect');
        Assert.areEqual(individualAccountTwo.Name, transactionDetailTwo.POS_Transaction_Number__r.Transacting_Account_Name__c, 'Transaction Header Transacting Account name is incorrect');
    }

    //Method to create test account variables
    private static Account createAccount(String name, String accountNumber, String country, String currencyCode, String source, String classification, String parentAccountId, String recordTypeName){
        Account testAccount = new Account(
            Name = name,
            AccountNumber = accountNumber,
            Account_Country__c = country,
            CurrencyIsoCode = currencyCode,
            Source__c = source,
            Account_Classification_TSYS__c = classification,
            RecordTypeID = AdminUtility.getAccountRecordTypeId(recordTypeName)
        );

        if(parentAccountId != null){
            testAccount.ParentId = parentAccountId;
        }

        return testAccount;
    }

    private static User prepareUser(String profileId, String firstName, String lastName) {  
        String orgId = UserInfo.getOrganizationId();  
        String dateString = String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','');  
        Integer randomInt = Integer.valueOf(math.rint(math.random()*1000000));  
        String uniqueName = orgId + dateString + randomInt;  
        User tempUser = new User(  
            FirstName = firstName,  
            LastName = lastName,  
            email = uniqueName + '@sfdc' + orgId + '.org',  
            Username = uniqueName + '@sfdc' + orgId + '.org',  
            EmailEncodingKey = 'ISO-8859-1',  
            Alias = uniqueName.substring(18, 23),  
            TimeZoneSidKey = 'America/Los_Angeles',  
            LocaleSidKey = 'en_US',  
            Country__c = 'US',
            Portal_Country__c = 'US',
            LanguageLocaleKey = 'en_US',  
            ProfileId = profileId,
            FederationIdentifier = uniqueName
        );    
        return tempUser;  
    }
}