@IsTest 
public with sharing class GC_CVA_DocusignEnvelopeTriggerHandleTest {
    private static String aftermarketRecTypeDevName = GC_CVA_Utilities.getSetting('Record Type', 'Opportunity', null);
    public static Schedule_PermissionSet testQueue;
    public static Boolean runQueue = true;
    @TestSetup
    static void makeData(){
        GC_CVA_TestUtilities.customDealerCode = new List<String>{'B420'};
        GC_CVA_TestUtilities.generateCvaQuoteTestData();
    }

    
    @IsTest
    static void triggerTest(){
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        testQueue = null;
        Opportunity testOpp = [
            SELECT Id, AccountId, Dealer__c, CVA_Dealer_Code__c, Docusign_Envelope_Complete__c, Quote_Expiration_Date__c
            FROM Opportunity
            WHERE RecordType.DeveloperName = :aftermarketRecTypeDevName
            WITH USER_MODE LIMIT 1
        ];
        User dealerUser = [
            SELECT Id FROM User WHERE AccountId = :testOpp.Dealer__c WITH USER_MODE LIMIT 1
        ];
        Database.insert(new AccountShare(AccountId=testOpp.AccountId, UserOrGroupId=testUser.Id, AccountAccessLevel='Read',OpportunityAccessLevel='Read'));
        Database.insert(new AccountShare(AccountId=testOpp.Dealer__c, UserOrGroupId=testUser.Id, AccountAccessLevel='Read',OpportunityAccessLevel='Read'));
        GC_CVA_DocusignEnvelope__e testItems = new GC_CVA_DocusignEnvelope__e(
            OpportunityId__c = testOpp.Id,
            AccountId__c = testOpp.AccountId,
            SellingDealer__c = testOpp.Dealer__c,
            OnBehalfOf__c = dealerUser.Id
        );
        Database.SaveResult sr;
        Test.startTest();
        runQueue = false;
        System.runAs(testUser){
            sr = EventBus.publish(testItems);
        }
        Test.stopTest();
        Assert.isTrue(sr.isSuccess(), 'the save should have taken place');
    }

    @IsTest
    static void handleInsertsTestPositive(){
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        testQueue = null;
        Opportunity testOpp = [
            SELECT Id, AccountId, Dealer__c, CVA_Dealer_Code__c, Docusign_Envelope_Complete__c, Quote_Expiration_Date__c
            FROM Opportunity
            WHERE RecordType.DeveloperName = :aftermarketRecTypeDevName
            WITH USER_MODE LIMIT 1
        ];
        User dealerUser = [
            SELECT Id FROM User WHERE AccountId = :testOpp.Dealer__c WITH USER_MODE LIMIT 1
        ];
        Database.insert(new AccountShare(AccountId=testOpp.AccountId, UserOrGroupId=testUser.Id, AccountAccessLevel='Read',OpportunityAccessLevel='Read'));
        Database.insert(new AccountShare(AccountId=testOpp.Dealer__c, UserOrGroupId=testUser.Id, AccountAccessLevel='Read',OpportunityAccessLevel='Read'));
        Test.startTest();
        List<GC_CVA_DocusignEnvelope__e> testItems = new List<GC_CVA_DocusignEnvelope__e>{
            new GC_CVA_DocusignEnvelope__e(
                OpportunityId__c = testOpp.Id,
                AccountId__c = testOpp.AccountId,
                SellingDealer__c = testOpp.Dealer__c,
                OnBehalfOf__c = dealerUser.Id
            )
        };
        System.runAs(testUser){
            GC_CVA_DocusignEnvelopeTriggerHandler.handleInserts(testItems);
        }
        Test.stopTest();
        Assert.isNotNull(testQueue, 'the testQueue variable should have been assigned');
    }

    @IsTest
    static void handleInsertsTestNegative1(){
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        testQueue = null;
        Opportunity testOpp = [
            SELECT Id, AccountId, Dealer__c, CVA_Dealer_Code__c, Docusign_Envelope_Complete__c, Quote_Expiration_Date__c
            FROM Opportunity
            WHERE RecordType.DeveloperName = :aftermarketRecTypeDevName
            WITH USER_MODE LIMIT 1
        ];
        User dealerUser = [
            SELECT Id FROM User WHERE AccountId = :testOpp.Dealer__c WITH USER_MODE LIMIT 1
        ];
        Database.insert(new AccountShare(AccountId=testOpp.AccountId, UserOrGroupId=testUser.Id, AccountAccessLevel='Read',OpportunityAccessLevel='Read'));
        Database.insert(new AccountShare(AccountId=testOpp.Dealer__c, UserOrGroupId=testUser.Id, AccountAccessLevel='Read',OpportunityAccessLevel='Read'));
        Database.update(new Account(Id=testOpp.Dealer__c, Dealer_Code_del__c=null), System.AccessLevel.USER_MODE);
        try{
            Test.startTest();
            List<GC_CVA_DocusignEnvelope__e> testItems = new List<GC_CVA_DocusignEnvelope__e>{
                new GC_CVA_DocusignEnvelope__e(
                    OpportunityId__c = testOpp.Id,
                    AccountId__c = testOpp.AccountId,
                    SellingDealer__c = testOpp.Dealer__c,
                    OnBehalfOf__c = dealerUser.Id
                )
            };
            System.runAs(testUser){
                GC_CVA_DocusignEnvelopeTriggerHandler.handleInserts(testItems);
            }
            Test.stopTest();
            Assert.isFalse(true, 'the test should throw an exception');
        } catch(AuraHandledException e){
            Assert.isTrue(true, 'should throw an exception');
        }
        Assert.isNull(testQueue, 'the testQueue variable should not have been assigned');
    }
    
    @IsTest
    static void handleInsertsTestNegative2(){
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        testQueue = null;
        Opportunity testOpp = [
            SELECT Id, AccountId, Dealer__c, CVA_Dealer_Code__c, Docusign_Envelope_Complete__c, Quote_Expiration_Date__c
            FROM Opportunity
            WHERE RecordType.DeveloperName = :aftermarketRecTypeDevName
            WITH USER_MODE LIMIT 1
        ];
        User dealerUser = [
            SELECT Id FROM User WHERE AccountId = :testOpp.Dealer__c WITH USER_MODE LIMIT 1
        ];
        Database.insert(new AccountShare(AccountId=testOpp.AccountId, UserOrGroupId=testUser.Id, AccountAccessLevel='Read',OpportunityAccessLevel='Read'));
        Database.insert(new AccountShare(AccountId=testOpp.Dealer__c, UserOrGroupId=testUser.Id, AccountAccessLevel='Read',OpportunityAccessLevel='Read'));
        Database.update(new Opportunity(Id=testOpp.Id, Dealer__c=null, CVA_Dealer_Code__c=null, Docusign_Envelope_Complete__c=true));
        try{
            Test.startTest();
            List<GC_CVA_DocusignEnvelope__e> testItems = new List<GC_CVA_DocusignEnvelope__e>{
                new GC_CVA_DocusignEnvelope__e(
                    OpportunityId__c = testOpp.Id,
                    AccountId__c = testOpp.AccountId,
                    SellingDealer__c = testOpp.Dealer__c,
                    OnBehalfOf__c = dealerUser.Id
                )
            };
            System.runAs(testUser){
                GC_CVA_DocusignEnvelopeTriggerHandler.handleInserts(testItems);
            }
            Test.stopTest();
            Assert.isFalse(true, 'the test should throw an exception');
        } catch(AuraHandledException e){
            Assert.isTrue(true, 'should throw an exception');
        }
        Assert.isNull(testQueue, 'the testQueue variable should not have been assigned');
        
    }
}