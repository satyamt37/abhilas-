@isTest
public class TA_MQA_TemplateController_Test {
static Account acc;

static Account prospectAccount;
  static Account prospectAccount1;
  static Account custAccount;
  static Account custAccount1;
  static Account dealerAccount;
  static Opportunity prosOpportunity;
  static Opportunity custOpportunity;
  static Lead l;
  static User u;
  static Contract_c__c custContract;
  static Asset__c asset; 
  static map<String,String> mpRType;
  static TA_Accounts__c TA;
  static TA_Accounts__c TA1;
  static TA_Accounts__c TA2;
  


    static TA_QuoteTemplate__c newQuoteTemplate; 
    static TA_TemplateProduct__c newTemplateProduct;
    static IST__SuperTRUMP_Pricing_Quote__c newQuoteTemplatePricing;
    static TA_MerchandiseProgram__c newMerchProg;
    static Product2 prod;
    static Contact testContact;
    static Opportunity opp;
    static String nulllvalue = null;
    static CP_Properties__c cpProper;
    
    static List<TA_QuoteTemplate__c> newQuoteTemplateList;
    static List<TA_TemplateProduct__c> newTemplateProductList;
    static List<IST__SuperTRUMP_Pricing_Quote__c> newQuoteTemplatePricingList;
    
    static {
        insertAccount();
        insertQuoteTemplate();    
        insertProducts();
        insertTemplateProduct();                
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
       static testMethod void testgetQuoteTemplate(){ 
           Test.startTest();
           Id dealerRecordTypeId = [select Id from RecordType where Name = 'Dealer Account Type' Limit 1].Id;
      dealerAccount= new Account();
        dealerAccount.Name = 'Dealer Test Account';
        dealerAccount.RecordTypeId= dealerRecordTypeId ;
        dealerAccount.Customer_Contact_Name__c = 'Jomy';
        dealerAccount.Account_Country__C = 'US';
        
        insert dealerAccount;                    
  //Recordtype ProspectRecordTypeId = [select Id,developername from RecordType where Name = 'Prospect Account Type' Limit 1];
  Recordtype ProspectRecordTypeId = [select Id,developername from RecordType where Name = 'Customer Account Type' Limit 1];  
        ProspectAccount1= new Account();
        ProspectAccount1.Name = 'Prospect Test Account1';
        ProspectAccount1.RecordTypeId= ProspectRecordTypeId.id;
        ProspectAccount1.Customer_Contact_Name__c = 'Jim Thomas';
        ProspectAccount1.Account_Country__C = 'US';
        ProspectAccount1.ParentId=dealerAccount.id;
        ProspectAccount1.Dealer_Account__c=dealerAccount.id;
        
        insert ProspectAccount1;
         
        Profile p = [SELECT Id FROM Profile WHERE Name='FPD-Dealer Partner']; //ss 13/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
        Contact con= new Contact(AccountId = ProspectAccount1.id, lastname = 'lastname' ,Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online' );
        insert con;
        
        
        u = new User(Alias = 'standt', contactId =con.Id , Email='standarduser@testorg.com', 
                     EmailEncodingKey='UTF-8', LastName='TestClassUser', LanguageLocaleKey='en_US', 
                     LocaleSidKey='en_US', ProfileId = p.Id, 
                     TimeZoneSidKey='America/Los_Angeles', UserName='TestTestUser555@TestClass.com', FederationIdentifier='abcd'); //ss changed UserName='TestClassUser@TestClass.com' to UserName='TestUser@TestClass.com'  //ss changed the FederationIdentifier='abc' to FederationIdentifier='abcd'
        insert u;
  // Recordtype ProspectRecordTypeId11 = [select Id,developername from RecordType where Name = 'Prospect Account Type' Limit 1];
         
    Recordtype ProspectRecordTypeId11 = [select Id,developername from RecordType where Name = 'Customer Account Type' Limit 1];            
        Account ProspectAccount2= new Account();
        ProspectAccount2.Name = 'Prospect Test Account1';
        ProspectAccount2.RecordTypeId= ProspectRecordTypeId.id;
        ProspectAccount2.Customer_Contact_Name__c = 'Jim Thomas';
        ProspectAccount2.Account_Country__C = 'US';
        ProspectAccount2.ParentId=dealerAccount.id;
        ProspectAccount2.ownerid=u.id;
        ProspectAccount2.RecordTypeId= ProspectRecordTypeId11.id;
        ProspectAccount2.Dealer_Account__c=dealerAccount.id;        
        insert ProspectAccount2;
        
        prosOpportunity= new Opportunity();
        prosOpportunity.Name = 'New Opportunity';
        prosOpportunity.AccountID=ProspectAccount2.Id;
        prosOpportunity.CloseDate=System.Today()+10;
        prosOpportunity.StageName='Dealer Quote';
        prosOpportunity.ownerid = u.id;
        prosOpportunity.Dealer__c=dealerAccount.id;
        prosOpportunity.CreatedById=u.id;
        
        insert prosOpportunity;
    //Suprotim
        Contract_c__c cont = new Contract_c__c();
        cont.Name = '123456789';
            
        cont.Account__c = ProspectAccount2.Id;
        insert cont;
        //Opportunity p0 = [select id,createdByid from Opportunity where id =: prosOpportunity.id];
                                  
        System.runAs(u){

           CP_Properties__c setting = new CP_Properties__c();
        setting.Name = 'Dealer Logged-In Profile ID';
        setting.value__c = '00eF0000000i6XZIAY';
        insert setting;
   
          insert new CP_Properties__c(name = 'Portal Partner ID', value__c = '00eF0000000FYdOIAW');
         
        
        
           TA_MQA_TemplateController tmp = new TA_MQA_TemplateController();
           TA_MQA_TemplateController.Response resp= TA_MQA_TemplateController.getTemplate('');
	           
           Test.stopTest();
        }
       }
 
    static testMethod void testdelQuoteTemplate(){ 
           Test.startTest();
        Account a = [select Id,Name,ownerId from Account where Id =: acc.Id];
        TA_QuoteTemplate__c quoTemp= new TA_QuoteTemplate__c();
         quoTemp.CurrencyIsoCode='USD';
         quoTemp.Dealer_Account__c=acc.Id;
         quoTemp.Start_Date__c=System.Today();
         quoTemp.Expiration_Date__c=System.Today()+1;
         insert quoTemp;

        
           Boolean status= TA_MQA_TemplateController.deleteTemplate(quoTemp.id+'');
           
           Test.stopTest();
       }
}