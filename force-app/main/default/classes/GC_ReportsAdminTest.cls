@isTest
private class GC_ReportsAdminTest {

    static testMethod void testBehavior() {
        Account testAccount = GC_TestUtil.createDealerAccount('XX Test Account');
        User dealerUser = GC_TestUtil.createDealerUser(testAccount);
        User communityUser = GC_TestUtil.createUser(testAccount);

        List<Dealer_Region__c> dealerRegions = new List<Dealer_Region__c>();
        dealerRegions.add(new Dealer_Region__c(Name = 'CA-EAST', Value__c = 'CA-EAST'));
        dealerRegions.add(new Dealer_Region__c(Name = 'CA-WEST', Value__c = 'CA-WEST'));
        dealerRegions.add(new Dealer_Region__c(Name = 'DENVER', Value__c = 'DENVER'));
        dealerRegions.add(new Dealer_Region__c(Name = 'PEORIA', Value__c = 'PEORIA'));
        insert dealerRegions;

        Test.startTest();
        System.Runas(dealerUser) {
            System.assertEquals(true, GC_ReportsAdmin.isDealerUser());
            // result will be one more than the number of dealer regions due to the "All" option
            System.assertEquals(5, GC_ReportsAdmin.getDealerRegions().size());
            System.assertEquals(5, GC_ReportsAdmin.getDealerRegion().size());            
        }
        System.Runas(communityUser) {
            System.assertEquals(false, GC_ReportsAdmin.isDealerUser());
        }
        Test.stopTest();
    }
}