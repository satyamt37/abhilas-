@isTest
public class TA_Cls_PushQuote_Test {
    static Account acc;
    static IST__SuperTRUMP_Pricing_Quote__c newQuoteTemplatePricing;
    static Product2 prod;
    static Contact testContact;
    static Opportunity opp;
    static List<IST__SuperTRUMP_Pricing_Quote__c> newQuoteTemplatePricingList;
    static TA_QuoteTemplate__c newQuoteTemplate; 
    
    static List<TA_QuoteTemplate__c> newQuoteTemplateList;
    static List<TA_TemplateProduct__c> newTemplateProductList;
    
    
    static {
        
        //setting up Account
        insertAccount();          
        //inserting a contact
        insertContact();             
        //inserting the product
        insertProducts();       
        insertOpportunity();   
        insertQuoteTemplatePricing();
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
        
        System.debug('****inserting quote template pricing method invoked');
        newQuoteTemplatePricingList = new List<IST__SuperTRUMP_Pricing_Quote__c>();
        integer i;
        System.debug('******Inserted Opportunity:'+opp.Id);
        for(TA_QuoteTemplate__c qtr : newQuoteTemplateList  ) {
            i =1;
            System.debug('****for loop to insert quote template list : '+i);
            newQuoteTemplatePricing = new IST__SuperTRUMP_Pricing_Quote__c();
            
            newQuoteTemplatePricing.IST__Payment__c  = 2000;
            newQuoteTemplatePricing.IST_Customer_Rate__c = 5;
            newQuoteTemplatePricing.IST_Standard_Rate__c = 10;
            newQuoteTemplatePricing.IST__Balloon__c = 500;
            newQuoteTemplatePricing.Quote_Type__c='Final';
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
    static testMethod void  testPushQuote()
    {
        
        Integer zeroRecord =0;
        List<IST__SuperTRUMP_Pricing_Quote__c> pqLst =TA_Cls_PushQuote.getQuoteDetails(opp.id);
        //System.assertNotEquals(pqLst.size(),zeroRecord);         
        String result = TA_Cls_PushQuote.pushQuoteAction(opp.id,newQuoteTemplatePricingList[0].id);    
        System.assertEquals(result, system.label.CS_Opp_Update_Success);
    }
    
}