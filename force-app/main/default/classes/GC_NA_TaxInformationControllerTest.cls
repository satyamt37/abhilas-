@isTest
private class GC_NA_TaxInformationControllerTest {

	private static testMethod void testGetContract() {
		System.assertEquals(null, GC_NA_TaxInformationController.getContract(null));
		
		Account acc = new Account();
		acc.Name = 'Test Account';
		insert acc;
		
		Contract_c__c cont = new Contract_c__c();
		cont.Account__c = acc.Id;
		insert cont;
		
		Test.startTest();
		
		Contract_c__c queryContract = GC_NA_TaxInformationController.getContract(cont.Id);
		
		Test.stopTest();
		
		System.assertEquals(cont.Id, queryContract.Id);
		System.assertEquals(acc.Id, queryContract.Account__c);
		System.assertEquals(acc.Name, queryContract.Account__r.Name);
	}
	
	private static testMethod void testGetTaxInformation() {
		//This method simply piggybacks off of an existing one that has coverage from another unit test
		GC_NA_TaxInformationController.getTaxInformation(null, null, null, null);
	}
	@isTest
    static void testIsNRLACountry_True() {
		User testUSer = new User(Id = UserInfo.getUserId());
        testUSer.Country__c = 'MX';
        testUSer.Portal_Country__c = 'MX';
        update testUSer;
        
        System.runAs(testUSer){
			Test.startTest();
			GC_NA_TaxInformationController.NRLAWrapper result = GC_NA_TaxInformationController.isNRLACountry();
			Test.stopTest();
			Assert.isTrue(result.isMX, 'Expected true for Mexico');
			Assert.isTrue(result.isNRLA, 'Expected true for an NRLA country.');
        }
    }
    @isTest
    static void testIsNRLACountry_False() {
        User testUSer = new User(Id = UserInfo.getUserId());
        testUSer.Country__c = 'US';
        testUSer.Portal_Country__c = 'US';
        update testUSer;
        
        System.runAs(testUSer){
			Test.startTest();
			GC_NA_TaxInformationController.NRLAWrapper result = GC_NA_TaxInformationController.isNRLACountry();
			Test.stopTest();
			Assert.isFalse(result.isMX, 'Expected false for Mexico');
			Assert.isFalse(result.isNRLA, 'Expected false for an NRLA country.');
        }
    }    

}