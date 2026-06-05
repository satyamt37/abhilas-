@isTest
private class LEX_TA_QuoteSetting_Config_ControlerTest {
	
	@testsetup
	static void setupTestData(){


     	Map<String,String> mapRType = TA_Cls_GenericUtility.getRTypesBySobjName('TA_QuoteSetting__c');
        
      	//Insert country record
        TA_Country__c country = new TA_Country__c();
        country.Name = 'US';
        country.Country_code__c = 'US';
        insert country; 
   
        List<TA_QuoteSetting__c> qtStngsList = new List<TA_QuoteSetting__c>();
        //create a term rate Quote setting

        TA_QuoteSetting__c termRateQuoteSetting = new TA_QuoteSetting__c();
        termRateQuoteSetting.RecordTypeId = mapRType.get('TA_RT_Term_Rate_Record_Type');
        termRateQuoteSetting.Country_Field__c = country.id;
        termRateQuoteSetting.Partnership_Level__c = 'test';
        qtStngsList.add(termRateQuoteSetting);

	    //Insert data for TA_QuoteSetting with record type as 'Quote Input Record type'
	    TA_QuoteSetting__c quoteInSetting = new TA_QuoteSetting__c();
	    quoteInSetting.RecordTypeId = mapRType.get('TA_RT_Quote_Input_Record_Type');
	    quoteInSetting.Database_Field__c = 'PartnershipLevel';
	    quoteInSetting.English_field_Name__c = 'PartnershipLevel';
	    quoteInSetting.Field_Type__c = 'Choice';
	    quoteInSetting.Default_value__c = 'Gold';
	    quoteInSetting.Choices__c = 'Gold,Silver';
	    quoteInSetting.Country_Field__c = country.id;
	    qtStngsList.add(quoteInSetting);
	    

	    //Insert data for TA_QuoteSetting with record type as 'Quote Input Record type'
        TA_QuoteSetting__c currencySetting = new TA_QuoteSetting__c(Country_Field__c = country.id,
        										RecordTypeId = mapRType.get('TA_RT_Quote_Input_Record_Type'),
                                                Database_Field__c = 'Currency',
                                                English_field_Name__c = 'Currency',
                                                Field_Type__c = 'Choice',
                                                Default_value__c = 'USD',                                
                                                Choices__c = 'USD,AUD,EUR,GBP');
        qtStngsList.add(currencySetting);
    

     
    	//Insert data for TA_QuoteSetting with record type as 'Financial Product Record Type'
    	TA_QuoteSetting__c finPrdSetting = new TA_QuoteSetting__c();        
    	finPrdSetting.RecordTypeId = mapRType.get('TA_RT_Financial_Product_Record_Type');
    	finPrdSetting.Database_Field__c = 'Loan';
    	finPrdSetting.English_field_Name__c = 'Loan';
    	finPrdSetting.BOR_Field_Type__c = 'Free Form-Amount';
    	finPrdSetting.BOR_Default_value__c = '12';
    	finPrdSetting.Country_Field__c = country.id;    
    	qtStngsList.add(finPrdSetting);
    
     
     	insert qtStngsList;    
    }
	
	@isTest 
	static void testgetDefaultInitializationDataWithNoConfigRecord() {
		TA_QuoteSetting__c testTermRateQuoteSetting = [Select Id 
													   from TA_QuoteSetting__c 
													   where RecordType.DeveloperName =: 'TA_RT_Term_Rate_Record_Type' 
													   limit 1];
		List<LEX_TA_QuoteSetting_Config_Controller.ConfigSetWrapper> response = LEX_TA_QuoteSetting_Config_Controller.getInitializationData(testTermRateQuoteSetting.Id, true);
		System.assert(response.size() == 1);
	}

	@isTest 
	static void testgetDefaultInitializationDataWithConfigRecord() {
		TA_QuoteSetting__c testTermRateQuoteSetting = [Select Id 
													   from TA_QuoteSetting__c 
													   where RecordType.DeveloperName =: 'TA_RT_Term_Rate_Record_Type' 
													   limit 1];

		TA_Quotesetting_Config__c quoteConfigRecord = new TA_Quotesetting_Config__c();
		quoteConfigRecord.DefaultSetting__c = true;
		quoteConfigRecord.Quotesetting__c = testTermRateQuoteSetting.Id;
		insert quoteConfigRecord;

		List<LEX_TA_QuoteSetting_Config_Controller.ConfigSetWrapper> response = LEX_TA_QuoteSetting_Config_Controller.getInitializationData(testTermRateQuoteSetting.Id, true);
		System.assert(response.size() == 1);
	}
	
	@isTest 
	static void testsaveSettings() {
		TA_QuoteSetting__c testTermRateQuoteSetting = [Select Id 
													   from TA_QuoteSetting__c 
													   where RecordType.DeveloperName =: 'TA_RT_Term_Rate_Record_Type' 
													   limit 1];
		TA_Quotesetting_Config__c quoteConfigRecord = new TA_Quotesetting_Config__c();
		quoteConfigRecord.DefaultSetting__c = true;
		quoteConfigRecord.Quotesetting__c = testTermRateQuoteSetting.Id;
		insert quoteConfigRecord;

		List<LEX_TA_QuoteSetting_Config_Controller.ConfigSetWrapper> configList = LEX_TA_QuoteSetting_Config_Controller.getInitializationData(testTermRateQuoteSetting.Id, true);
		configList[0].partnerList[0].selected = true;
		configList[0].finPrdcts[0].selected = true;
		configList[0].crncyList[0].selected = true;
		Test.startTest();
		LEX_TA_QuoteSetting_Config_Controller.ResponseWrapper response = LEX_TA_QuoteSetting_Config_Controller.saveSettings(
																	JSON.serialize(configList));
		Test.stopTest();
		System.assert(response.isSuccess);
	}

	@isTest 
	static void testdeleteQuoteSettings() {
		TA_QuoteSetting__c testTermRateQuoteSetting = [Select Id 
													   from TA_QuoteSetting__c 
													   where RecordType.DeveloperName =: 'TA_RT_Term_Rate_Record_Type' 
													   limit 1];
		TA_Quotesetting_Config__c quoteConfigRecord = new TA_Quotesetting_Config__c();
		quoteConfigRecord.DefaultSetting__c = false;
		quoteConfigRecord.Quotesetting__c = testTermRateQuoteSetting.Id;
		insert quoteConfigRecord;

		List<LEX_TA_QuoteSetting_Config_Controller.ConfigSetWrapper> configList = LEX_TA_QuoteSetting_Config_Controller.getInitializationData(testTermRateQuoteSetting.Id, false);

	
		LEX_TA_QuoteSetting_Config_Controller.ResponseWrapper response = LEX_TA_QuoteSetting_Config_Controller.deleteQuoteSettings(quoteConfigRecord.Id, JSON.serialize(configList));
		System.assert(response.isSuccess);
	}


	@isTest 
	static void testinitializeOptionQuoteSettings() {
		TA_QuoteSetting__c testTermRateQuoteSetting = [Select Id 
													   from TA_QuoteSetting__c 
													   where RecordType.DeveloperName =: 'TA_RT_Term_Rate_Record_Type' 
													   limit 1];
		LEX_TA_QuoteSetting_Config_Controller.ConfigSetWrapper configWrapper = LEX_TA_QuoteSetting_Config_Controller.initializeOptionQuoteSettings(testTermRateQuoteSetting.Id);
		System.assert(configWrapper != null);
		System.assert(configWrapper.quoteSet.Quotesetting__c == testTermRateQuoteSetting.Id);

	}

}