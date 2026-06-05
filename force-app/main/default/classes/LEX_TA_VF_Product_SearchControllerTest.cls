@isTest
public class LEX_TA_VF_Product_SearchControllerTest {

    @testSetup static void setupTestData() {
        insertmerchPrgrm();
        insertProduct();
        insertProduct1();
        insertProductMerchandise();
    }

    static testMethod void ProductSearch_UT(){
        Test.startTest();

        TA_MerchandiseProgram__c merchPrgrm = [SELECT Id FROM TA_MerchandiseProgram__c LIMIT 1];
        System.assertNotEquals(null, merchPrgrm, 'Merch program not created');

        list<Id>idList = new list<Id>();
        idList.add([SELECT Id FROM Product2 WHERE Name = '320E'].Id);
        idList.add([SELECT Id FROM Product2 WHERE Name = 'test'].Id);
        Test.setFixedSearchResults(idList);

        List<Product2> products = LEX_TA_VF_Product_SearchController.getProductsOfSelectedFamily('320E', merchPrgrm.Id);
        System.assert(products.size() > 0, 'Products search returned no records');

        GC_Utility.DetailedResponse response = LEX_TA_VF_Product_SearchController.save(products, merchPrgrm.Id);
        System.assert(response.isSuccess, 'Save products failed');

        Test.setFixedSearchResults(new List<Id>());
        List<Product2> remainingProducts = LEX_TA_VF_Product_SearchController.getProductsOfSelectedFamily('320E', merchPrgrm.Id);
        System.assert(remainingProducts.size() == 0, 'Products search returned records when it should not');

        GC_Utility.DetailedResponse failureResponse = LEX_TA_VF_Product_SearchController.save(remainingProducts, merchPrgrm.Id);
        System.assert(!failureResponse.isSuccess,'Save succeeded when it should not');
    }

    static void insertProduct(){
        Product2 prod= new Product2();
        prod.Name = '320E';
        prod.ProductCode='424D';
        prod.Family='BACKHOE LOADERS';
        prod.Description = 'test';
        prod.Product_Division_Code__c = '4342';
        prod.IsActive = true;
        prod.Residual_Forty_Eight__c=Null;
        prod.Residual_Sixty__c=Null;
        prod.Residual_Thirty_Six__c=null;
        prod.Residual_Twelve__c=null;
        prod.Residual_Twenty_Four__c=null;
        prod.PRODUCT_EXT_ID__c = '1234';
        prod.VMT_Asset_Id__c = '123';
        insert prod;
    }

    static void insertProduct1(){
        Product2 prod1= new Product2();
        prod1.Name = 'test';
        prod1.ProductCode='424D';
        prod1.Family='BACKHOE LOADERS';
        prod1.Description = 'test';
        prod1.Product_Division_Code__c = '4342';
        prod1.IsActive = true;
        prod1.Residual_Forty_Eight__c=Null;
        prod1.Residual_Sixty__c=Null;
        prod1.Residual_Thirty_Six__c=null;
        prod1.Residual_Twelve__c=null;
        prod1.Residual_Twenty_Four__c=null;
        prod1.PRODUCT_EXT_ID__c = EncodingUtil.convertToHex(Crypto.generateAesKey(128));
        prod1.VMT_Asset_Id__c = '12356';
        insert prod1;
    }

    static void insertProductMerchandise(){
        TA_ProductMerchProgram__c prodMerch = new TA_ProductMerchProgram__c();

        TA_MerchandiseProgram__c merchPrgrm = [SELECT Id FROM TA_MerchandiseProgram__c LIMIT 1];
        Product2 prod1 = [SELECT Id FROM Product2 WHERE Name = '320E' LIMIT 1];

        prodMerch.Offer__c = merchPrgrm.id;
        prodMerch.Product__c =  prod1.id;
        insert prodMerch;
    }
    
    static void insertmerchPrgrm(){
        TA_Country__c cntry= new TA_Country__c();
        cntry.Name='US';
        cntry.Country_Code__c='US';
        cntry.Geo_Region__c='North America';
        insert cntry;
        TA_MerchandiseProgram__c merchPrgrm = new TA_MerchandiseProgram__c(Description__c='Description',Disclaimer__c='Disclaimer',
                End_Date__c=System.Today()+1,Start_Date__c=System.Today(),
                Stackable__c=true,VariancePercent__c = 10.00,USED_NEW__c='USED',
                Name = 'New Merch Prg',Country__c = cntry.Id);
        insert merchPrgrm;
    }
}