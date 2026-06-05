@IsTest
private class GC_CVA_CheckRenewalParticipantsTest {
    
    @testSetup
    static void testData() {
        List<Account> testAccounts = new List<Account>();
        String dealerCode;
        Map<String, Set<String>> dealerCodeMap = GC_CVA_DealerCodeGroupController.getDealerCodeMap();
        for(String dc : dealerCodeMap.keySet()){
            Set<String> codes = dealerCodeMap.get(dc);
            if(dealerCode == null && codes != null && codes.size() > 1){
                dealerCode = dc;
                break;
            }
        }
        Account testAccount = GC_TestUtil.createAccount('XX Test Account CFSC', 'Unison_Dealer_Account_Type');
        testAccount.SOURCE__c = 'US_CFSC_OU';
        testAccount.Dealer_Code_del__c = dealerCode;
        testAccounts.add(testAccount);
        Account testAccount2 = GC_TestUtil.createAccount('XX Test Account CFAS', 'Unison_Dealer_Account_Type');
        testAccount2.SOURCE__c = 'US_CFAS_OU';
        testAccount2.Dealer_Code_del__c = dealerCode;
        testAccounts.add(testAccount2);
		insert testAccounts;
        
        List<Dealer_Preference_Profile__c> testProfiles = new List<Dealer_Preference_Profile__c>();
        Dealer_Preference_Profile__c dpp = new Dealer_Preference_Profile__c(
			CVA_Participant__c = true, 
            CVA_Renewal_Participant__c = true,
			Machine_Status_New__c = false, 
			Machine_Status_Used__c = true, 
			Machine_Status_Rental_Conversion__c = false, 
			BCP_Core__c = false, 
			CCE__c = false, 
			GCI__c = true, 
			With_Labor_Offer__c = false, 
			With_EPP_Offers__c = false, 
			With_Labor_And_TTM__c = false,
			Dealer__c = testAccount.Id
		);
        testProfiles.add(dpp);
		insert testProfiles;
    }
    
    @isTest
    static void testIsRenewalParticipant() {
        Account testAccount = [SELECT Id, Name FROM Account WHERE Name = 'XX Test Account CFAS'];
        List<Id> testIdList = new List<Id>();
        testIdList.add(testAccount.Id);
        List<Boolean> result = GC_CVA_CheckRenewalParticipants.isRenewalParticipant(testIdList);
        
        Assert.IsTrue(result.size() > 0, 'Should get one record');
        Assert.areEqual(result[0], True, 'Should get renewal participant value');
    }
    
    @isTest
    static void testIsRenewalParticipantdCode() {
        Account testAccount = [SELECT Id, Name, Dealer_Code_del__c FROM Account WHERE Name = 'XX Test Account CFAS'];
        String dc = testAccount.Dealer_Code_del__c;
        testAccount.Dealer_Code_del__c = '00' + dc;
        update testAccount;
        List<Id> testIdList = new List<Id>();
        testIdList.add(testAccount.Id);
        List<Boolean> result = GC_CVA_CheckRenewalParticipants.isRenewalParticipant(testIdList);
        
        Assert.IsTrue(result.size() > 0, 'Should get one record');
        Assert.areEqual(result[0], True, 'Should get renewal participant value');
    }
    
    @isTest
    static void testIsRenewalParticipantRelatedCode() {
        Account testAccount = [SELECT Id, Name, Dealer_Code_del__c FROM Account WHERE Name = 'XX Test Account CFAS'];
        String dealerCode = testAccount.Dealer_Code_del__c;
        Map<String, Set<String>> dealerCodeMap = GC_CVA_DealerCodeGroupController.getDealerCodeMap();
        Set<String> relatedCodes = dealerCodeMap.get(dealerCode);
        if(relatedCodes != null && relatedCodes.size() > 1){
            for(String code : relatedCodes){
                if(code != dealerCode){
                    dealerCode = code;
                    break;
                }
            }
        }
        testAccount.Dealer_Code_del__c = dealerCode;
        update testAccount;
        List<Id> testIdList = new List<Id>();
        testIdList.add(testAccount.Id);
        List<Boolean> result = GC_CVA_CheckRenewalParticipants.isRenewalParticipant(testIdList);
        
        Assert.IsTrue(result.size() > 0, 'Should get one record');
        Assert.areEqual(result[0], True, 'Should get renewal participant value');
    }
    
    @isTest
    static void testIsRenewalParticipantWithoutDealerCode() {
        Account testAccount = GC_TestUtil.createAccount('XX Test Account 3', 'Unison_Dealer_Account_Type');
        testAccount.SOURCE__c = 'US_CFSC_OU';
        testAccount.Dealer_Code_del__c = 'C115';
        insert testAccount;
        List<Id> testIdList = new List<Id>();
        testIdList.add(testAccount.Id);
        List<Boolean> result = GC_CVA_CheckRenewalParticipants.isRenewalParticipant(testIdList);
        
        Assert.IsTrue(result.size() > 0, 'Should get one record');
        Assert.areEqual(result[0], False, 'Should get renewal participant value');
    }

}