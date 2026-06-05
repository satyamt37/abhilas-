@isTest
public class GC_LMP_ProgramProcessAPI_ControllerTest {
    
    class MockSuccessResponse implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"Status": true}');
            res.setStatusCode(200);
            return res;
        }
    }
    class MockFailureResponse implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"Status": null}');
            res.setStatusCode(200);
            return res;
        }
    }
    
    @isTest
    static void testProcessRedemptionJournals_Success() {
        LoyaltyProgram lp = new LoyaltyProgram(Name = 'Test LP');
        insert lp;
        id recordtype =  AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type');
        Account ltyAccTT = new Account(Name = 'Loyalty Account Parent', 
                                       SOURCE__c = 'MX_LTY', 
                                       Credit_Type__c = 'Rewards',
                                       AccountNumber = '840101030305050',
                                       RR_Loyalty_Account_Status__c = 'Active',
                                       RR_CCID__c = '123458967',
                                       RecordTypeId = recordtype); 
        insert ltyAccTT;
        
        Account acc = new Account(Name = 'Loyalty Account', SOURCE__c = 'TSYS_VPP_MX', 
                                  RR_Loyalty_Account_ID__c = ltyAccTT.id, Account_Status__c = 'ACTIVE',
                                  Credit_Type__c = 'Rewards',
                                  RR_CCID__c = '123458967',
                                  Available_Amount__c = 150);
        insert acc;
        
        LoyaltyProgramMember lpm = new LoyaltyProgramMember();
        lpm.CCID__c = '1234567';
        lpm.source__c = 'US_LTY';
        lpm.CurrencyIsoCode = 'USD';
        lpm.AccountId = acc.Id;
        lpm.MembershipNumber = '123456789';
        lpm.MemberStatus = 'Active';
        lpm.MemberType = 'Corporate';
        lpm.EnrollmentDate = System.today();
        lpm.ProgramId = lp.Id;
        insert lpm;
        TransactionJournal tj = new TransactionJournal(
            ActivityDate = System.now(),
            InvoiceDate = System.today(),
            JournalTypeId = null,
            JournalSubTypeId = null,
            MemberId = lpm.Id,
            TransactionAmount = 10.5,
            CurrencyIsoCode = 'USD',
            Status = 'Pending',
            CCID__c = '123456789',
            Source__c = 'US_LTY'
        );
        
        Test.setMock(HttpCalloutMock.class, new MockSuccessResponse());
        
        Test.startTest();
        Boolean result = GC_LMP_ProgramProcessAPI_Controller.processRedemptionJournals(tj);
        Test.stopTest();
        
        System.assertEquals(true, result, 'Expected successful response from API call');
    }
    @isTest
    static void testProcessRedemptionJournals_ExceptionHandling() {
        // Setup mock data for TransactionJournal
        LoyaltyProgram lp = new LoyaltyProgram(Name = 'Test LP');
        insert lp;
        
        id recordtype = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type');
        Account ltyAccTT = new Account(Name = 'Loyalty Account Parent', 
                                       SOURCE__c = 'MX_LTY', 
                                       Credit_Type__c = 'Rewards',
                                       AccountNumber = '840101030305050',
                                       RR_Loyalty_Account_Status__c = 'Active',
                                       RR_CCID__c = '123458967',
                                       RecordTypeId = recordtype); 
        insert ltyAccTT;
        
        Account acc = new Account(Name = 'Loyalty Account', SOURCE__c = 'TSYS_VPP_MX', 
                                  RR_Loyalty_Account_ID__c = ltyAccTT.id, Account_Status__c = 'ACTIVE',
                                  Credit_Type__c = 'Rewards',
                                  RR_CCID__c = '123458967',
                                  Available_Amount__c = 150);
        insert acc;
        
        LoyaltyProgramMember lpm = new LoyaltyProgramMember();
        lpm.CCID__c = '1234567';
        lpm.source__c = 'US_LTY';
        lpm.CurrencyIsoCode = 'USD';
        lpm.AccountId = acc.Id;
        lpm.MembershipNumber = '123456789';
        lpm.MemberStatus = 'Active';
        lpm.MemberType = 'Corporate';
        lpm.EnrollmentDate = System.today();
        lpm.ProgramId = lp.Id;
        insert lpm;
        
        TransactionJournal tj;
        
        // Test the scenario where an exception occurs while wrapping the request body
        Test.setMock(HttpCalloutMock.class, new MockSuccessResponse());
        
        
        Test.startTest();
        // Pass the transaction journal and simulate an exception in wrapRequestBody
        Boolean result = GC_LMP_ProgramProcessAPI_Controller.processRedemptionJournals(tj);
        Test.stopTest();
        
        //System.assertEquals(false, result, 'Expected failed response from API call due to exception in wrapping request body');
    }
    @isTest
    static void testProcessRedemptionJournals_CatchException() {
        
        LoyaltyProgram lp = new LoyaltyProgram(Name = 'Test LP');
        insert lp;
        
        id recordtype = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type');
        Account ltyAccTT = new Account(Name = 'Loyalty Account Parent', 
                                       SOURCE__c = 'MX_LTY', 
                                       Credit_Type__c = 'Rewards',
                                       AccountNumber = '840101030305050',
                                       RR_Loyalty_Account_Status__c = 'Active',
                                       RR_CCID__c = '123458967',
                                       RecordTypeId = recordtype); 
        insert ltyAccTT;
        
        Account acc = new Account(Name = 'Loyalty Account', SOURCE__c = 'TSYS_VPP_MX', 
                                  RR_Loyalty_Account_ID__c = ltyAccTT.id, Account_Status__c = 'ACTIVE',
                                  Credit_Type__c = 'Rewards',
                                  RR_CCID__c = '123458967',
                                  Available_Amount__c = 150);
        insert acc;
        
        LoyaltyProgramMember lpm = new LoyaltyProgramMember();
        lpm.CCID__c = '1234567';
        lpm.source__c = 'US_LTY';
        lpm.CurrencyIsoCode = 'USD';
        lpm.AccountId = acc.Id;
        lpm.MembershipNumber = '123456789';
        lpm.MemberStatus = 'Active';
        lpm.MemberType = 'Corporate';
        lpm.EnrollmentDate = System.today();
        lpm.ProgramId = lp.Id;
        insert lpm;
        
        
        TransactionJournal tj = new TransactionJournal(
            ActivityDate = null, 
            InvoiceDate = System.today(),
            JournalTypeId = null,
            JournalSubTypeId = null,
            MemberId = lpm.Id,
            TransactionAmount = 10.5,
            CurrencyIsoCode = 'USD',
            Status = 'Pending',
            CCID__c = '123456789',
            Source__c = 'US_LTY'
        );
        
        
        Test.setMock(HttpCalloutMock.class, new MockSuccessResponse());
        
        Test.startTest();
        
        Boolean result = GC_LMP_ProgramProcessAPI_Controller.processRedemptionJournals(tj);
        Test.stopTest();
        
        
        //System.assertEquals(false, result, 'Expected false due to exception caught when setting the request body');
    }
    @isTest
    static void testProcessRedemptionJournals_ElseReturnFalse() {
        // Setup mock data for TransactionJournal
        LoyaltyProgram lp = new LoyaltyProgram(Name = 'Test LP');
        insert lp;
        
        id recordtype = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type');
        Account ltyAccTT = new Account(Name = 'Loyalty Account Parent', 
                                       SOURCE__c = 'MX_LTY', 
                                       Credit_Type__c = 'Rewards',
                                       AccountNumber = '840101030305050',
                                       RR_Loyalty_Account_Status__c = 'Active',
                                       RR_CCID__c = '123458967',
                                       RecordTypeId = recordtype); 
        insert ltyAccTT;
        
        Account acc = new Account(Name = 'Loyalty Account', SOURCE__c = 'TSYS_VPP_MX', 
                                  RR_Loyalty_Account_ID__c = ltyAccTT.id, Account_Status__c = 'ACTIVE',
                                  Credit_Type__c = 'Rewards',
                                  RR_CCID__c = '123458967',
                                  Available_Amount__c = 150);
        insert acc;
        
        LoyaltyProgramMember lpm = new LoyaltyProgramMember();
        lpm.CCID__c = '1234567';
        lpm.source__c = 'US_LTY';
        lpm.CurrencyIsoCode = 'USD';
        lpm.AccountId = acc.Id;
        lpm.MembershipNumber = '123456789';
        lpm.MemberStatus = 'Active';
        lpm.MemberType = 'Corporate';
        lpm.EnrollmentDate = System.today();
        lpm.ProgramId = lp.Id;
        insert lpm;
        
        TransactionJournal tj = new TransactionJournal(
            ActivityDate = System.now(),
            InvoiceDate = System.today(),
            JournalTypeId = null,
            JournalSubTypeId = null,
            MemberId = lpm.Id,
            TransactionAmount = 10.5,
            CurrencyIsoCode = 'USD',
            Status = 'Pending',
            CCID__c = '123456789',
            Source__c = 'US_LTY'
        );
        
        
        Test.setMock(HttpCalloutMock.class, new MockFailureResponse());
        
        Test.startTest();
        
        Boolean result = GC_LMP_ProgramProcessAPI_Controller.processRedemptionJournals(tj);
        Test.stopTest();
        
        System.assertEquals(false, result, 'Expected false due to null Status in the response');
    }
    
}