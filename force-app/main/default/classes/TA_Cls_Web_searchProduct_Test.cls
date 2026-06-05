@IsTest(SeeAllData=true) 
global class TA_Cls_Web_searchProduct_Test{
   static user u;
   static Id [] fixedSearchResults = new Id[1];
   
    
   static {
    insertUser(); 
    insertTestData();   
   }
   
  static testMethod void searchProducts_UT(){
   System.runAs(u){ 
  // Test.startTest(); 
    Test.setFixedSearchResults(fixedSearchResults);
    TA_Cls_Web_searchProduct.Request req = new TA_Cls_Web_searchProduct.Request();   
    req.searchString = null;
    List<TA_Cls_Web_searchProduct.Request> newReq = new List<TA_Cls_Web_searchProduct.Request>();
            newReq.add(req);
    List<TA_Cls_Web_searchProduct.Response> testsearch=TA_Cls_Web_searchProduct.searchProducts(newReq);
     req.searchString = 'Test';
     testsearch=TA_Cls_Web_searchProduct.searchProducts(newReq);                   
    //  Test.stopTest();
   
   }
  }
      static testMethod void searchProducts_UT1(){
   System.runAs(u){ 
  // Test.startTest(); 
    TA_Cls_Web_searchProduct.Request req = new TA_Cls_Web_searchProduct.Request();   
    req.searchString = 'Test';
    List<TA_Cls_Web_searchProduct.Request> newReq = new List<TA_Cls_Web_searchProduct.Request>();
    newReq.add(req);
    List<TA_Cls_Web_searchProduct.Response> testsearch=TA_Cls_Web_searchProduct.searchProducts(newReq);                   
   // Test.stopTest();
   
   }
  }
    static testMethod void searchProducts_UT2(){
   System.runAs(u){ 
  // Test.startTest(); 
  
  Product2 prod1 = new Product2();
prod1.Name = 'product1';
prod1.isActive = true;
prod1.Family = 'test1';
prod1.PRODUCT_EXT_ID__c='12343';
 insert prod1;

    TA_Cls_Web_searchProduct.Request req = new TA_Cls_Web_searchProduct.Request();   
    req.searchString = 'product1';
    List<TA_Cls_Web_searchProduct.Request> newReq = new List<TA_Cls_Web_searchProduct.Request>();
    newReq.add(req);
    List<TA_Cls_Web_searchProduct.Response> testsearch=TA_Cls_Web_searchProduct.searchProducts(newReq);                   
   // Test.stopTest();
   TA_Cls_Web_searchProduct.Request usrRequest =new TA_Cls_Web_searchProduct.Request();
   List<Product2> listProducts23 = new List<Product2>();
   usrRequest .searchString = 'product1';
   List<TA_Cls_Web_searchProduct.Request> newReq1= new List<TA_Cls_Web_searchProduct.Request>();
    newReq1.add(usrRequest );
   List<TA_Cls_Web_searchProduct.Response> testsearch1=TA_Cls_Web_searchProduct.searchProducts(newReq);  
   system.debug('userrequest search' +usrRequest.searchString);
 listProducts23 = [FIND :usrRequest.searchString IN NAME FIELDS RETURNING Product2 (Id, Name,Family WHERE 
                      isActive = true AND Family <> null AND Residual_Forty_Eight__c = NULL AND Residual_Sixty__c = NULL 
                      AND Residual_Thirty_Six__c = NULL AND Residual_Twelve__c = NULL AND Residual_Twenty_Four__c = NULL 
                      AND PRODUCT_EXT_ID__c <> null)][0];
                      
                      system.debug('abcd' +listProducts23);
  
   }
   
   
  }
    
       static void insertUser(){
       
       
       Profile p = [SELECT id, Name FROM Profile where name = 'System Administrator' ].get(0);  
       u = new User(firstname= 'Test',
                    lastname='CAT',
                    Alias='tst',
                    email = 'test@test.com',
                    username= 'fpdtest@catfinancial.com.prod', 
                    profileId= p.id, 
                    emailencodingkey='UTF-8',
                    languagelocalekey='en_US',
                    localesidkey='en_US',
                    timezonesidkey='America/Los_Angeles');
       insert u;    
    }  
    
    static void insertTestData(){
    String searchString = '320E';  
    Product2 prod = new Product2();
List<Product2> listprod = new List<Product2>();
prod.Name = 'product1';
prod.isActive = true;
prod.Family = 'test1';
prod.PRODUCT_EXT_ID__c = 'abs123';

listprod.add(prod);
insert listprod;  
    List<Product2> listProducts = [SELECT Id, Name,Family FROM Product2 WHERE Name LIKE:searchString AND isActive = true 
                                    ];
     system.debug('value' +listProducts );
     for(Product2 p : listProducts){
        fixedSearchResults.add(p.id); 
         }    
         
    }   
}