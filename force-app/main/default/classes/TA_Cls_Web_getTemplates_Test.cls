@isTest
public class TA_Cls_Web_getTemplates_Test{
    static Account acc;
    static TA_QuoteTemplate__c newQuoteTemplate; 
    static TA_TemplateProduct__c newTemplateProduct;
    static IST__SuperTRUMP_Pricing_Quote__c newQuoteTemplatePricing;
    static TA_MerchandiseProgram__c newMerchProg;
    static Product2 prod;
    static Contact testContact;
    static Opportunity opp;
    static String nulllvalue = null;
    static CP_Properties__c cpProper;
    static TA_Country__c countr;
    
    static List<TA_QuoteTemplate__c> newQuoteTemplateList;
    static List<TA_TemplateProduct__c> newTemplateProductList;
    static List<IST__SuperTRUMP_Pricing_Quote__c> newQuoteTemplatePricingList;
    
    
    static {
        insertCountries();
        //setting up Account
        insertAccount();          
        //inserting a contact
        insertContact();             
        //inserting the product
        insertProducts();       
        //insert Merchandise Program    
        insertMerchandiseProgram();
        //inserting Quote Template Records
        insertQuoteTemplate();       
        //inserting Quote Template Products
        insertTemplateProduct();                
        //inserting opportunity [Not Required to insert oppt but in the super trump object opportunty has been marked as mandatory
        //so inserting to test the test class]
        insertOpportunity();   
        //inserting Quote Template Pricing
        insertQuoteTemplatePricing();
        ///Get the profile id for 'FPD-Dealer Partner'
        id profileId = [select id from profile where Name = 'FPD-Dealer Partner'].id; //kjhb 6/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
        CP_Properties__c properties = new CP_Properties__c();
        properties.Name = 'Dealer Logged-In Profile ID'; //kjhb 6/2016 - ALM 667 (Dealer License Migration Project) changed 'Portal Partner Id' to 'Dealer Logged-In Profile ID'
        properties.value__c = profileId;
        insert properties;
        
        //Insert CP_Properties Portal Manager Overage ID 
        
        id prId = [select id from profile where Name = 'FPD-Portal Manager Overage'].id;
        CP_Properties__c prop = new CP_Properties__c();
        prop.Name = 'Portal Manager Overage ID';
        prop.value__c = prId;
        insert prop;         
    }
    static void insertAccount(){
        acc = new Account();
        String accrecordtypeId = [select Id from RecordType where DeveloperName = 'Dealer_Account_Type' LIMIT 1].Id;
        acc= new Account();
        acc.Name='testDealer';
        acc.CurrencyIsoCode='USD';
        //acc.RecordTypeId = accrecordtypeId;
        //acc.ParentId=;                     
        insert acc; 
    }
    
    
    
    static void insertContact() {
        testContact = new Contact(FirstName='Test',LastName= 'Contact',AccountId = acc.Id, Reason_for_No_Email__c ='Does not have email address',
                                  Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
                                  Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
                                  Contact_Source__c ='Online' );
        insert testContact ;
        System.debug('***Inserted Contacts:'+testContact );
    }
    
      static void insertCountries(){
           countr= new TA_Country__c();
           countr.Name='US';
           countr.Country_Code__c='US';
           countr.Geo_Region__c='North America';
           insert countr;
       }
    
    static void  insertQuoteTemplate(){
        
        newQuoteTemplateList = new List<TA_QuoteTemplate__c>();  
        for(integer i = 1 ; i< 5; i++){
            newQuoteTemplate = new TA_QuoteTemplate__c();
            newQuoteTemplate.Name = 'Template-'+i;
            newQuoteTemplate.Start_Date__c= System.Today();
            newQuoteTemplate.Expiration_Date__c = System.Today()+2;
            newQuoteTemplate.Dealer_Account__c = acc.Id;
            newQuoteTemplate.Total_Price__c = 20;
            newQuoteTemplate.Tax_1__c = '100';
            newQuoteTemplate.Tax_2__c = '200';
            newQuoteTemplate.Tax_3__c = '300'; 
            newQuoteTemplate.Additional_Costs__c = '1000';  
            newQuoteTemplate.Additional_Fees__c = '5000';          
            newQuoteTemplate.Dealer_Notes__c = 'Example Note';       
            newQuoteTemplate.Description__c = 'Examle Description';      
            newQuoteTemplateList.add(newQuoteTemplate);
            
        }
        insert newQuoteTemplateList;
        
        
        System.debug('*****Inserted quote Template List:'+newQuoteTemplateList);
        System.debug('*****Inserted quote Template List size:'+newQuoteTemplateList.size());
        
    }     
    
    static void insertOpportunity() {
        Schema.DescribeSObjectResult cfrSchema = Schema.SObjectType.Opportunity; 
        Map<String,Schema.RecordTypeInfo> AccountRecordTypeInfo = cfrSchema.getRecordTypeInfosByName(); 
        Id rtId = AccountRecordTypeInfo.get('Partner Opportunity').getRecordTypeId();
        
        opp= new Opportunity();
        opp.RecordTypeId = rtId;
        opp.Name='QuoteClose';
        opp.CurrencyIsoCode='USD';
        opp.Account=acc;
        opp.AccountId = acc.Id;
        opp.CloseDate=System.Today();
        opp.Amount=600.00;
        opp.NextStep='Next';
        opp.StageName='Closed Lost';
        opp.ForecastCategoryName='Closed';
        opp.Detailed_Reason_for_Loss__c='DelayInInvoice';
        opp.Description='testing';
        opp.Expiration_Date__c=System.Today();
        opp.Is_Competitive_Data_Available__c = 'No';//medar test class fix.
        insert opp; 
        System.debug('*******Inserted oppt:'+opp);
        
        
    }
    
    
    static void insertQuoteTemplatePricing() {
        
        System.debug('****inserting quote template pricing method invoked');
        newQuoteTemplatePricingList = new List<IST__SuperTRUMP_Pricing_Quote__c>();
        integer i;
        System.debug('*****Inserted quote Template List in quote template pricing insertion method:'+newQuoteTemplateList );      
        System.debug('******Inserted Opportunity:'+opp.Id);
        for(TA_QuoteTemplate__c qtr : newQuoteTemplateList  ) {
            i =1;
            System.debug('****for loop to insert quote template list : '+i);
            newQuoteTemplatePricing = new IST__SuperTRUMP_Pricing_Quote__c();
            
            newQuoteTemplatePricing.IST__Payment__c  = 2000;
            newQuoteTemplatePricing.IST_Customer_Rate__c = 5;
            newQuoteTemplatePricing.IST_Standard_Rate__c = 10;
            newQuoteTemplatePricing.IST__Balloon__c = 500;
            //newQuoteTemplatePricing.CurrencyIsoCode='USD';
            //newQuoteTemplatePricing.Name = 'QuoteTemplatePricing-'+i;
            //newQuoteTemplatePricing.IST__Template__c= qtr.Id;
            //dynamically detect field name 
            String opportunityField = Schema.getGlobalDescribe()
                .get('IST__SuperTRUMP_Pricing_Quote__c')
                .getDescribe()
                .fields.getMap()
                .containsKey('IST__Opportunity__c') 
                ? 'IST__Opportunity__c' 
                : 'Opportunity__c'; 
            newQuoteTemplatePricing.put(opportunityField,opp.Id);
            //newQuoteTemplatePricing.Opportunity__c = opp.Id;
            newQuoteTemplatePricingList.add(newQuoteTemplatePricing); 
        }
        insert newQuoteTemplatePricingList;
        System.debug('****inserted list of quote template list:'+newQuoteTemplatePricingList);
        System.debug('****inserted list of quote template list size:'+newQuoteTemplatePricingList.size());
        
    }
    
    static void insertProducts(){
        prod= new Product2();
        prod.Name = 'PMP 34567';
        prod.ProductCode='424D';
        prod.Family='BACKHOE LOADERS';
        insert prod;       
    }
    
    static void insertTemplateProduct(){
        
        newTemplateProductList = new List<TA_TemplateProduct__c>();
        integer i=1;
        
        
        for(TA_QuoteTemplate__c qt : newQuoteTemplateList  ) {
            System.debug('*****quotetemplate loop:'+i);
            newTemplateProduct = new TA_TemplateProduct__c();
            
            newTemplateProduct.QuoteTemplate__c = qt.Id; 
            newTemplateProduct.Product__c = prod.Id;
            newTemplateProduct.CurrencyIsoCode='USD';
            newTemplateProductList.add(newTemplateProduct);   
            i = i+1;
        }
        insert newTemplateProductList;
        System.debug('******Inserted Template Product List:'+newTemplateProductList);
        System.debug('******Inserted Template Product List size:'+newTemplateProductList.size());
    }
    
    static void insertMerchandiseProgram(){
        
        newMerchProg = new TA_MerchandiseProgram__c();
        newMerchProg.Name = 'Test Merch';
        newMerchProg.Start_Date__c =  System.today();
        newMerchProg.End_Date__c = System.today() + 1;
        newMerchProg.VarianceAmount__c = 200;
        newMerchProg.Country__c= countr.Id;
        Database.saveResult sr = Database.insert(newMerchProg);
    }
    
    static testMethod void RESTtestgetQuoteTemplate(){ 
        
        System.debug('*****start');
        Profile p = [SELECT Id FROM Profile WHERE Name='FPD-Dealer Partner']; //ss 13/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
        User u = new User(Alias = 'standt', contactId =testContact.Id , Email='standarduser@testorg.com', 
                          EmailEncodingKey='UTF-8', LastName='TestClassUser', LanguageLocaleKey='en_US', 
                          LocaleSidKey='en_US', ProfileId = p.Id, 
                          TimeZoneSidKey='America/Los_Angeles', UserName='TestTestUser555@TestClass.com'); //ss changed UserName='TestClassUser@TestClass.com' to UserName='TestTestUser555@TestClass.com'  
        insert u;
        System.debug('****Inseretd user:'+u);
        
        System.runAs(u){
            
            //Test.startTest();    
            
            //Request without quote template id
            TA_Cls_Web_getTemplates.Request tempRequestid1 = new TA_Cls_Web_getTemplates.Request();
            tempRequestid1.description= null;
            
            List<TA_Cls_Web_getTemplates.Request> tempRequestidlist = new List<TA_Cls_Web_getTemplates.Request>();
            tempRequestidlist.add(tempRequestid1);
            
            RestRequest request = new RestRequest();
            RestResponse response = new RestResponse();
            request.requestURI = '/services/apexrest/getQuoteTemplate/';  //Request URL
            request.httpMethod = 'GET'; //HTTP Request Type
            RestContext.request = request;
            RestContext.response = response ;
            
            
            
            list<TA_Cls_Web_getTemplates.Response> quoteTemplateResponse1 = TA_Cls_Web_getTemplates.getTemplatesDetails(tempRequestidlist);
            
            
            // Test.stopTest();    
        }
        
        
        //Request without quote template id
        TA_Cls_Web_getTemplates.Request tempRequestid1 = new TA_Cls_Web_getTemplates.Request();
        tempRequestid1.description= null;
        
        List<TA_Cls_Web_getTemplates.Request> tempRequestidlist = new List<TA_Cls_Web_getTemplates.Request>();
        tempRequestidlist.add(tempRequestid1);
        
        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
        request.requestURI = '/services/apexrest/getQuoteTemplate/';  //Request URL
        request.httpMethod = 'GET'; //HTTP Request Type
        RestContext.request = request;
        RestContext.response = response ;
        
        //Included system.assert method - Suprotim.     
        list<TA_Cls_Web_getTemplates.Response> quoteTemplateResponse1 = TA_Cls_Web_getTemplates.getTemplatesDetails(tempRequestidlist);
        System.assertNotEquals(NULL, quoteTemplateResponse1);                      
    }
    
}