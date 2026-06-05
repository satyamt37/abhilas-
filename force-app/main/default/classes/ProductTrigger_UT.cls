@IsTest
public with sharing class ProductTrigger_UT {
    static testMethod void RunTest() {
    	integer currencyCount = [select count() from CURRENCYTYPE where isactive = true];
    	Product2 newProduct = new Product2 (name = 'test',
    										VMT_Asset_Id__c = '12345',
    										isActive = true);
    	Pricebook2 newPB2 = new Pricebook2(Id = Test.getStandardPricebookId(),IsActive = true);
    	update newPB2;
    	test.startTest();
    	insert newProduct;
    	Integer PBCount = [select count() from PricebookEntry where product2.Name = 'test' and isActive = true];
    	system.assertEquals(currencyCount, PBCount);
    	test.stopTest();
    }
}