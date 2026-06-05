@isTest
public class TA_Cls_Web_getMerchandisePrograms_Test{
    //variable declaration
    static User user1 ;
    static UserRole userRole1 ;
    static UserRole userRole2 ;
    static Account acc;
    static Product2 prod;
    static TA_MerchandiseProgram__c merchProgram;
    static TA_ProductMerchProgram__c prodMerch;
    static TA_DealerMerchProgram__c dealMerch;
    static TA_Country__c countr;
    static TA_DealerCountryMerchProgram__c dealCountMerch;
    static TA_Languagecode__C langCode;
    static CP_Properties__c cpProper;
    
    static{
      //insertUserData();
      //System.runAs(user1){  
      
      //  //setting up TA_Countries
      insertCountries();
      //setting up Account
      insertAccount();
         
      //setting up Product object
      insertProducts();                      
           
      //setting up Parent Object TA_MerchandiseProgram
      insertMerchandisePrograms();
           
           
      //setting up Dealer Merch Program object
      insertDealerMerchandisePrograms();
           
      //setting up Product Merch Program object
      insertProductMerchandisePrograms();    
           
    
      //setting up DealerCountriesMerchandise Programs
      insertDealerCountryPrograms();
      
      
    ///Get the profile id for 'FPD-Portal Partner'
    id profileId = [select id from profile where Name = 'FPD-Dealer Partner'].id; 
//ss 13/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
    CP_Properties__c properties = new CP_Properties__c();
    properties.Name = 'Dealer Logged-In Profile ID'; 
//ss 13/2016 - ALM 667 (Dealer License Migration Project) changed 'Portal Partner Id' to 'Dealer Logged-In Profile ID'
    properties.value__c = profileId;
    insert properties;
        
     //Insert CP_Properties Portal Manager Overage ID 
      
      id prId = [select id from profile where Name = 'FPD-Portal Manager Overage'].id;
      CP_Properties__c prop = new CP_Properties__c();
      prop.Name = 'Portal Manager Overage ID';
      prop.value__c = prId;
      insert prop;     
    
    ID newDealerProfile = [select id from profile where Name = 'FPD-Dealer Partner'].id;
    CP_Properties__c newDealerProperties = new CP_Properties__c();
    newDealerProperties.Name = 'Portal Partner ID';
    newDealerProperties.value__c = newDealerProfile;
    insert newDealerProperties;

        
     
      //setting up TA_Languagecode__C Custom Setting
      insertLangCodeCustomSetting();               
    }
    
    static void insertAccount(){
           acc= new Account();
           acc.Name='testDealer';
           acc.CurrencyIsoCode='USD';
           //acc.ParentId=;           
           insert acc;       
       }
       
       static void insertProducts(){
           prod= new Product2();
           prod.Name = 'PMP 34567';
           prod.ProductCode='424D';
           prod.Family='BACKHOE LOADERS';
           insert prod;       
       }
       
       static void insertMerchandisePrograms(){
           merchProgram= new TA_MerchandiseProgram__c();           
           merchProgram.Description__c='Description';
           merchProgram.Disclaimer__c='Disclaimer';
           merchProgram.End_Date__c=System.Today()+1;           
           merchProgram.Start_Date__c=System.Today();           
           merchProgram.Stackable__c=true;
           merchProgram.USED_NEW__c='USED';
           merchProgram.VariancePercent__c = 10.00;
           merchProgram.Country__c= countr.Id;
           merchProgram.Name = 'New Merch Prg';
           merchProgram.Equipment_Quote_Type__c = 'All';
           insert merchProgram;
           
           TA_ProgramTranslation__c prgrmTrnsltn = new TA_ProgramTranslation__c();
           prgrmTrnsltn.Language__c = 'English';
           prgrmTrnsltn.Disclaimer__c = 'Test Disclaimer';
           prgrmTrnsltn.Description__c = 'Test Description';
           prgrmTrnsltn.Offer__c = merchProgram.id;
           insert prgrmTrnsltn;
           prgrmTrnsltn.Name = 'Test Translation';
           update prgrmTrnsltn;
       }
       
       static void insertDealerMerchandisePrograms(){
           dealMerch= new TA_DealerMerchProgram__c();
           dealMerch.Dealer_Name__c=acc.Id;
           dealMerch.Offer__c=merchProgram.Id;           
           insert dealMerch;
       }
       
       static  void insertProductMerchandisePrograms(){
           prodMerch= new TA_ProductMerchProgram__c();
           
           prodMerch.Offer__c= merchProgram.Id;
           prodMerch.Product__c=prod.Id;           
           insert prodMerch;
       }
      
       static void insertCountries(){
           countr= new TA_Country__c();
           countr.Name='US';
           countr.Country_Code__c='US';
           countr.Geo_Region__c='North America';
           insert countr;
       }
       
       static void insertDealerCountryPrograms(){
           dealCountMerch= new TA_DealerCountryMerchProgram__c();
           dealCountMerch.Merchandise_Program__c = merchProgram.Id;
           dealCountMerch.Country__c = countr.Id;
           insert dealCountMerch;
       }
       
       static void insertLangCodeCustomSetting(){
           langCode = new TA_Languagecode__C();
           langCode.Name='en';
           langCode.Language__c='English';
           insert langCode;
       }
       
       static void insertCPProfileFPD(){
          Id profileId=[SELECT Id from Profile WHERE Name = 'FPD-Dealer Partner'].Id; 
//ss 13/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
          cpProper= new CP_Properties__c();
          cpProper.Name='Dealer Logged-In Profile ID'; 
//ss 13/2016 - ALM 667 (Dealer License Migration Project) changed 'Portal Partner Id' to 'Dealer Logged-In Profile ID'
          cpProper.Value__c=profileId;
          insert cpProper;
       }
       
       public static void insertUserData(){
        userRole1 = utilTestCRMService.createRole('Manager All', null);
        userRole2 = utilTestCRMService.createRole('User Standard', userRole1.Id);
        user1 = utilTestCRMService.CreateUser('test','Test', 'UserData', 'testUser@cat.com', 'TestUser1@cat.com', 'Test Company', userRole2, 'System Administrator');
      }
      
       static testMethod void RESTtestFMPdetails(){ 
       // System.runAs(user1){
     
        TA_Products__c equip = new TA_Products__c();
         equip.model__c='PMP 34567';
         equip.family__c='BACKHOE LOADERS';
        
        //List<TA_Products__c> equipmentDetails= new List<TA_Products__c>();
        
        TA_Cls_Web_getMerchandisePrograms.Request merchRequest= new TA_Cls_Web_getMerchandisePrograms.request();         
         merchRequest.language ='en';
         merchRequest.country = 'US';         
         merchRequest.equipmentDetails=new List<TA_Products__c>();
         merchRequest.equipmentDetails.add(equip);
         
         List<TA_Cls_Web_getMerchandisePrograms.Request> merchRequestlist= new List<TA_Cls_Web_getMerchandisePrograms.request>();
          merchRequestlist.add(merchRequest);
          String JsonMsg=JSON.serialize(merchRequest);
        Test.startTest();    
         RestRequest request = new RestRequest();
         RestResponse response = new RestResponse();
         
         request.requestURI = '/services/apexrest/getMerchPrograms/';  //Request URL
         request.httpMethod = 'POST'; //HTTP Request Type
         request.requestBody = Blob.valueof(JsonMsg);      
         RestContext.request = request;
         RestContext.response= response;      
                
        List<TA_Cls_Web_getMerchandisePrograms.Response> response1 = TA_Cls_Web_getMerchandisePrograms.getMerchandisePrograms(merchRequestlist); 
        //String testFMPDetails=TA_Cls_REST_MerchProgram.getFMPDetails(merchRequest);
        //System.assertEquals(response1.success,true);
        //System.assertEquals(response1.message,'Records retrieved successfully'); 
             
        //List<TA_Cls_REST_MerchProgram.programDetails> prgDetails = new List<TA_Cls_REST_MerchProgram.programDetails>();
        // prgDetails = response1.FMPDetails;
        /* for(TA_Cls_REST_MerchProgram.programDetails pr: prgDetails){
            System.assertEquals(pr.programName,'New Merch Prg');
            System.assertEquals(pr.description,'Description');
            System.assertEquals(pr.startDate,System.Today());
            System.assertEquals(pr.endDate,System.Today()+1);                 
            System.assertEquals(pr.stackable,true);
            System.assertEquals(pr.disclaimer,'Disclaimer');  
         }*/
            Test.stopTest();
        
    }
    
    
    
      static testMethod void RESTtestFMPdetailsdealer(){ 
      Account testAccount = GC_TestUtil.createDealerAccount('Test Account');
        User u = GC_TestUtil.createUSDealerUser(testAccount);
       TA_Products__c equip = new TA_Products__c();
         equip.model__c='PMP 34567';
         equip.family__c='BACKHOE LOADERS';
        Test.startTest();
        System.runAs(u) { 
        TA_Cls_Web_getMerchandisePrograms.Request merchRequest= new TA_Cls_Web_getMerchandisePrograms.request();         
         merchRequest.language ='en';
         merchRequest.country = 'US';         
         merchRequest.equipmentDetails=new List<TA_Products__c>();
         merchRequest.equipmentDetails.add(equip);
         
         List<TA_Cls_Web_getMerchandisePrograms.Request> merchRequestlist= new List<TA_Cls_Web_getMerchandisePrograms.request>();
          merchRequestlist.add(merchRequest);
          String JsonMsg=JSON.serialize(merchRequest);
           
                
        List<TA_Cls_Web_getMerchandisePrograms.Response> response1 = TA_Cls_Web_getMerchandisePrograms.getMerchandisePrograms(merchRequestlist); 
     
            Test.stopTest();
        }
    }
      
      
 }