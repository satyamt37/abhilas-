@isTest
private class THelper_Case_DeleteUnusedKCPs_UT {
    @isTest
    static void testClosingCase() {
        String endOfTermRecordTypeID = Schema.getGlobalDescribe().get('Case').getDescribe().getRecordTypeInfosByDeveloperName().get('NABC_Origination').getRecordTypeId();

        Account a = new Account(name = 'Account1');
        insert a;

        Case c = new Case(
            subject = 'Case1', AccountId = a.id, status = 'Open', recordTypeID=endOfTermRecordTypeID, 
            Type = 'Country Proposals', FPD_Division__c = 'Nth Am', FPD_Office__c = 'Atlanta', FPD_Department__c = 'Accounting'
        );
        insert c;

        KCP_Activities__c kcp = new KCP_Activities__c(case__c = c.id);
        insert kcp;

        Test.startTest();
        c.status = 'Closed';
        update c;
        Test.stopTest();

        System.assert([SELECT COUNT() FROM KCP_Activities__c WHERE case__c = :c.id] == 0);
    }
}