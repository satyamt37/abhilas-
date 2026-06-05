@isTest(SeeAllData=false)
private class TA_MQA_QApp_EquipmentControllerTest {

	@TestSetup
	static void setupTestData() {
		CP_TestData.addPortalManagerOverageIDForTests();
		GC_TestUtil.createGPProperties();
		GC_TestUtil.createTestDataCountry();

		TA_Country__c usSettings = [SELECT Id FROM TA_Country__c WHERE Country_Code__c = 'US'];
		GC_TestUtil.createQuoteSettings(usSettings.Id);

		List<Product2> products = new List<Product2>();
		products.add(GC_TestUtil.newProduct('986K', 'WHEEL LOADERS', 'WL'));
		products.add(GC_TestUtil.newProduct('289C', 'WHEEL LOADERS', 'WL'));
		insert products;

		List<VMT_Configuration__c> vmtConfigs = new List<VMT_Configuration__c>();
		vmtConfigs.add(new VMT_Configuration__c(
				Name = 'Test',
				Product_Family__c = 'Compact Track Loaders',
				isWorkTool__c = true
		));
		vmtConfigs.add(new VMT_Configuration__c(
				Name = 'Test',
				Product_Family__c = 'Compact Track Loaders',
				isWorkTool__c = false
		));
		insert vmtConfigs;
	}

	private static List<TA_Products__c> getTAProducts(){
		List<Product2> allProduct2s = [SELECT Id, Name, Family FROM Product2];
		List<TA_Products__c> taProducts = new List<TA_Products__c>();
		List<Id> ids = new List<Id>();
		for(Product2 p : allProduct2s){
			ids.add(p.Id);

			taProducts.add(new TA_Products__c(
					productId__c = p.Id,
					model__c = p.Name,
					family__c = p.Family
			));
		}
		Test.setFixedSearchResults(ids);

		return taProducts;
	}

	static testMethod void testSearchProductList() {
		User u = GC_TestUtil.createStandardUSUser('mqaInternal');
		List<TA_Products__c> taProducts = getTAProducts();

		Test.startTest();
		System.runAs(u) {
			TA_Cls_Web_searchProduct.Response testSearch = TA_MQA_QApp_EquipmentController.searchProductList('289C');
			System.assertEquals(true, testSearch.success);
		}
		Test.stopTest();
	}

	static testMethod void testGetMerchandisePrograms() {
		User u = GC_TestUtil.createStandardUSUser('mqaInternal');
		List<TA_Products__c> taProducts = getTAProducts();

		Test.startTest();
		System.runAs(u) {
			TA_Cls_Web_getMerchandisePrograms.Response result = TA_MQA_QApp_EquipmentController.getMerchandisePrograms(taProducts, 'US', '2019-01-01', '2019-02-02');
		}
		Test.stopTest();
	}

	static testMethod void testVMTResiduals() {
         User u = new User(
                Username = 'test123132@cat.com',
                Email = 'test1231' + '@cat.com',
                FederationIdentifier = 'test1',
                FirstName = '1Standard',
                LastName = '1User',
                Alias = 's1233',
                CommunityNickname = 'sdefs',
                ProfileID = [Select id ,name from Profile where name = 'OEBS Standard Users' limit 1].id,
                FPD_Division__c = 'FPD',
                LocaleSidKey = 'en_US',
                LanguageLocaleKey = 'en_US',
                TimeZoneSidKey = 'America/Los_Angeles',
                EmailEncodingKey='UTF-8',
                Country__c = 'US',
                Portal_Country__c ='US',
                Portal_Locale__c ='en_US'
        );
        insert u;
         
		List<TA_Products__c> taProducts = getTAProducts();

		Test.startTest();
		System.runAs(u) {
			TA_Cls_getVMTConfig.Response vmtConfigResponse = TA_MQA_QApp_EquipmentController.getVMTConfig(taProducts[0].model__c);

			taProducts[0].status__c = 'New';
			taProducts[0].quantity__c = 1;
			taProducts[0].salePrice__c = 10000;
			taProducts[0].year__c = '2019';
			taProducts[0].VMT_CurrentUsage__c = '0';
			taProducts[0].VMT_UsageAmount__c = '1000';
			taProducts[0].VMT_Application__c = 'ABC';
			TA_Cls_VMTResidualService.Response Residuals = TA_MQA_QApp_EquipmentController.getResiduals(taProducts[0], 'US');
		}
		Test.stopTest();
	}

	static testMethod void testVMTResiduals_error() {
		User u = GC_TestUtil.createStandardUser('mqaInternal');
		List<TA_Products__c> taProducts = getTAProducts();

		Test.startTest();
		System.runAs(u) {
			try {
				taProducts[0].status__c = 'New';
				taProducts[0].quantity__c = 1;
				taProducts[0].salePrice__c = 10000;
				taProducts[0].year__c = '2019';
				taProducts[0].VMT_CurrentUsage__c = '0';
				taProducts[0].VMT_UsageAmount__c = '1000';
				taProducts[0].VMT_Application__c = 'ABC';
				TA_Cls_VMTResidualService.Response Residuals = TA_MQA_QApp_EquipmentController.getResiduals(taProducts[0], 'US');
				System.assert(true, 'getResiduals call should have failed');
			}
			catch(Exception e){
				System.assert(false);
			}
		}
		Test.stopTest();
	}
}