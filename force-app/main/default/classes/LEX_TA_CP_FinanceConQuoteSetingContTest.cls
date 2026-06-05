@isTest
private class LEX_TA_CP_FinanceConQuoteSetingContTest {
	@testsetup
	static void setupTestData(){


     	Map<String,String> mapRType = TA_Cls_GenericUtility.getRTypesBySobjName('TA_QuoteSetting__c');
        
      	//Insert country record
        TA_Country__c country = new TA_Country__c();
        country.Name = 'US';
        country.Country_code__c = 'US';
        insert country; 
   
        List<TA_QuoteSetting__c> qtStngsList = new List<TA_QuoteSetting__c>();

	    //Insert data for TA_QuoteSetting with record type as 'Quote Input Record type'
	    TA_QuoteSetting__c quoteInSetting = new TA_QuoteSetting__c();
	    quoteInSetting.RecordTypeId = mapRType.get('TA_RT_Quote_Input_Record_Type');
	    quoteInSetting.Database_Field__c = 'TermSpecificCharges';
	    quoteInSetting.English_field_Name__c = 'TermSpecificCharges';
	    quoteInSetting.Field_Type__c = 'Choice';
	    quoteInSetting.Default_value__c = 'Gold';
	    quoteInSetting.Choices__c = 'Gold,Silver';
	    quoteInSetting.Country_Field__c = country.id;
	    qtStngsList.add(quoteInSetting);    
     
     	insert qtStngsList;    
    }

	@isTest 
	static void testgetInitializationData() {
		TA_QuoteSetting__c testQuoteSetting = [Select Id 
											   from TA_QuoteSetting__c 
											   where RecordType.DeveloperName =: 'TA_RT_Quote_Input_Record_Type' 
											   limit 1];
		List<TA_Quote_FinanceSetting__c>  rateList = LEX_TA_CP_FinanceConfigQuoteSettingCont.getInitializationData(testQuoteSetting.Id);
		System.assert(rateList.size() == 0);
	}
	
	@isTest 
	static void testgetDatabaseField() {
		TA_QuoteSetting__c testQuoteSetting = [Select Id 
											   from TA_QuoteSetting__c 
									           where RecordType.DeveloperName =: 'TA_RT_Quote_Input_Record_Type' 
											   limit 1];

		System.assert(LEX_TA_CP_FinanceConfigQuoteSettingCont.getDatabaseField(testQuoteSetting.Id) == 'TermSpecificCharges');
	}

	@isTest 
	static void testsetupValues() {
		TA_QuoteSetting__c testQuoteSetting = [Select Id 
											   from TA_QuoteSetting__c 
											   where RecordType.DeveloperName =: 'TA_RT_Quote_Input_Record_Type' 
											   limit 1];

		LEX_TA_CP_FinanceConfigQuoteSettingCont.ResponseWrapper response = LEX_TA_CP_FinanceConfigQuoteSettingCont.setupValues(testQuoteSetting.Id);
		System.assert(response.isSuccess);
		System.assert([select count() from TA_Quote_FinanceSetting__c where QuoteSetting__c =: testQuoteSetting.Id] == 6);

		//call setup values again after settings are created
		response = LEX_TA_CP_FinanceConfigQuoteSettingCont.setupValues(testQuoteSetting.Id);
		System.assert(response.isSuccess);
		System.assert([select count() from TA_Quote_FinanceSetting__c where QuoteSetting__c =: testQuoteSetting.Id] == 6);
	}

    @isTest 
	static void testcheckCalculationConfig() {
		TA_QuoteSetting__c testQuoteSetting = [Select Id 
											   from TA_QuoteSetting__c 
											   where RecordType.DeveloperName =: 'TA_RT_Quote_Input_Record_Type' 
											   limit 1];

		 
		GC_Utility.DetailedResponse calculationResponse = LEX_TA_CP_FinanceConfigQuoteSettingCont.checkCalculation('120000', '12', testQuoteSetting.Id);
		System.assert(calculationResponse.isSuccess);
	}
    
    
	@isTest 
	static void testsaveAndCalculationConfig() {
		TA_QuoteSetting__c testQuoteSetting = [Select Id 
											   from TA_QuoteSetting__c 
											   where RecordType.DeveloperName =: 'TA_RT_Quote_Input_Record_Type' 
											   limit 1];

		LEX_TA_CP_FinanceConfigQuoteSettingCont.ResponseWrapper rateListResponse = LEX_TA_CP_FinanceConfigQuoteSettingCont.setupValues(testQuoteSetting.Id);
		for(Integer i=0; i < rateListResponse.rateList.size(); i++){
			rateListResponse.rateList[i].Start_Term__c = i;
			rateListResponse.rateList[i].End_Term__c = i + 1;
			rateListResponse.rateList[i].Rate__c = 1 + (i * .01);
		}

		GC_Utility.DetailedResponse saveResponse = LEX_TA_CP_FinanceConfigQuoteSettingCont.saveConfig(rateListResponse.rateList);
		GC_Utility.DetailedResponse calculationResponse = LEX_TA_CP_FinanceConfigQuoteSettingCont.checkCalculation('120000', '12', testQuoteSetting.Id);
		System.assert(calculationResponse.isSuccess);
	}	
}