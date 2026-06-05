@isTest
public with sharing class GC_CVA_ProductBuilderControllerTest {
    @isTest
    public static void testCheckDealerAccount() {
        Id unisonDealerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE).getRecordTypeId();
        Account testAcc = new Account(
				Name='Test Dealer',
				CurrencyIsoCode = 'USD', 
				RecordTypeId = unisonDealerAccountTypeId,
				Dealer_Code_del__c = 'B420',
				Account_Country__c = 'US',
				SOURCE__c = 'US_CFAS_OU',
				GC_Record_Type__c = FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE
			);
        insert testAcc;
        Dealer_Preference_Profile__c testDPP = new Dealer_Preference_Profile__c(
					CVA_Participant__c = true, 
					Machine_Status_New__c = true, 
					Machine_Status_Used__c = true, 
					Machine_Status_Rental_Conversion__c = true, 
					BCP_Core__c = true, 
					CCE__c = true, 
					GCI__c = true, 
                	With_Labor_Offer__c = true, 
					With_EPP_Offers__c = true, 
					With_Labor_And_TTM__c = false,
					Dealer__c = testAcc.Id
				);
        insert testDPP;
        Test.startTest();
        Id recType = GC_CVA_ProductBuilderController.checkAccount(testDPP.Id);
        Id dppRecType = Schema.SObjectType.gc_CVA_Dealer_Default_Offer__c.getRecordTypeInfosByDeveloperName().get('CVA_Dealer_Offer').getRecordTypeId();
        Test.stopTest();
        System.assertEquals(dppRecType, recType);
    }

    @isTest
    public static void testCheckMasterAccount() {
        Id unisonDealerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE).getRecordTypeId();
        Account testAcc = new Account(
				Name='CVA PRODUCT BUILD REQUEST MASTER',
				CurrencyIsoCode = 'USD', 
				RecordTypeId = unisonDealerAccountTypeId,
				Dealer_Code_del__c = 'B420',
				Account_Country__c = 'US',
				SOURCE__c = 'US_CFAS_OU',
				GC_Record_Type__c = FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE
			);
        insert testAcc;
        Dealer_Preference_Profile__c testDPP = new Dealer_Preference_Profile__c(
					CVA_Participant__c = true, 
					Machine_Status_New__c = true, 
					Machine_Status_Used__c = true, 
					Machine_Status_Rental_Conversion__c = true, 
					BCP_Core__c = true, 
					CCE__c = true, 
					GCI__c = true, 
                	With_Labor_Offer__c = true, 
					With_EPP_Offers__c = true, 
					With_Labor_And_TTM__c = false,
					Dealer__c = testAcc.Id
				);
        insert testDPP;
        Test.startTest();
        Id recType = GC_CVA_ProductBuilderController.checkAccount(testDPP.Id);
        Id pbRecType = Schema.SObjectType.gc_CVA_Dealer_Default_Offer__c.getRecordTypeInfosByDeveloperName().get('CVA_Product_Build').getRecordTypeId();
        Test.stopTest();
        System.assertEquals(pbRecType, recType);
    }
}