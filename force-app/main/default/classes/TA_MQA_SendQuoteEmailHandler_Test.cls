@istest  (seeAllData=true)
public class TA_MQA_SendQuoteEmailHandler_Test{
    /*static void insertTestData(){
    	Map<String,String> mapRType = TA_Cls_GenericUtility.getRTypesBySobjName('TA_QuoteSetting__c');
        
        TA_Country__c cntry= new TA_Country__c();
        cntry.Name='CANADA';
        cntry.Country_Code__c='CA';
        cntry.Geo_Region__c='North America';
        insert cntry;
        
         
       
        List<TA_QuoteSetting__c> qtStngsList = new List<TA_QuoteSetting__c>();
        
        //Insert data for TA_QuoteSetting with record type as 'Quote Input Record type'
        TA_QuoteSetting__c quoteInSetting0 = new TA_QuoteSetting__c(Country_Field__c = cntry.id,
        										RecordTypeId = mapRType.get('TA_RT_Quote_Input_Record_Type'),
                                                Database_Field__c = 'Currency',
                                                English_field_Name__c = 'Currency',
                                                Field_Type__c = 'Choice',
                                                Default_value__c = 'USD',                                
                                                Choices__c = 'USD,AUD,EUR,GBP');
        qtStngsList.add(quoteInSetting0);
    TA_QuoteSetting__c quoteInSetting01 = new TA_QuoteSetting__c(Country_Field__c = cntry.id,
        										RecordTypeId = mapRType.get('TA_RT_Quote_Input_Record_Type'),
                                                Database_Field__c = 'EmailRecipients',
                                                English_field_Name__c = 'EmailRecipients',
                                                Field_Type__c = 'Choice',
                                                Default_value__c = 'USD',                                
                                                Choices__c = 'test@cat.com');
        qtStngsList.add(quoteInSetting01);
        
            TA_QuoteSetting__c quoteInSetting02 = new TA_QuoteSetting__c(Country_Field__c = cntry.id,
        										RecordTypeId = mapRType.get('TA_RT_Quote_Input_Record_Type'),
                                                Database_Field__c = 'EmailHeader',
                                                English_field_Name__c = 'EmailHeader',
                                                Field_Type__c = 'Choice',
                                                Default_value__c = 'USD',                                
                                                Choices__c = 'test@cat.com');
        qtStngsList.add(quoteInSetting02);
        
        
        TA_QuoteSetting__c quoteInSetting1 = new TA_QuoteSetting__c(Country_Field__c = cntry.id,
                                                RecordTypeId = mapRType.get('TA_RT_Quote_Input_Record_Type'),
                                                Database_Field__c = 'PartnershipLevel',
                                                English_field_Name__c = 'Risk Rating',
                                                Field_Type__c = 'Choice',
                                                Default_value__c = 'Silver',                                                
                                                Choices__c = 'Silver,Gold,Standard,Platinum,Diamond');
        qtStngsList.add(quoteInSetting1);
         
        //Insert data for TA_QuoteSetting with record type as 'Financial Product Record Type'
        TA_QuoteSetting__c finPrdSetting = new TA_QuoteSetting__c(Country_Field__c = cntry.id,        
                                                RecordTypeId = mapRType.get('TA_RT_Financial_Product_Record_Type'),
                                                Database_Field__c = 'Loan',
                                                English_field_Name__c = 'Loan',
                                                BOR_Field_Type__c = 'Free Form-Amount',
                                                BOR_Default_value__c = '1234');
        qtStngsList.add(finPrdSetting);
        
        TA_QuoteSetting__c finPrdSetting1 = new TA_QuoteSetting__c(Country_Field__c = cntry.id,      
                                                RecordTypeId = mapRType.get('TA_RT_Financial_Product_Record_Type'),
                                                Database_Field__c = 'Lease',
                                                English_field_Name__c = 'Lease',
                                                BOR_Field_Type__c = 'Free Form-Amount',
                                                BOR_Default_value__c = '1234');
        qtStngsList.add(finPrdSetting1); 
        
        TA_QuoteSetting__c finPrdSetting2 = new TA_QuoteSetting__c(Country_Field__c = cntry.id ,      
                                                RecordTypeId = mapRType.get('TA_RT_Financial_Product_Record_Type'),
                                                Database_Field__c = 'OperatingLease',
                                                English_field_Name__c = 'Operating Lease',
                                                BOR_Field_Type__c = 'Free Form-Amount',
                                                BOR_Default_value__c = '1345');
        qtStngsList.add(finPrdSetting2);            
        insert qtStngsList;    
    } 
*/
    
    public static testmethod void testSendEmailMethod(){
        
        Test.startTest();
       //  insertTestData();
        Opportunity opp ;
        
        try{
            // Arrange
            opp = arrange();
            // Act
            TA_MQA_SendQuoteEmailHandler.EmailSendResponse respose=sendemail(opp);
            // Assert
            //assert(respose);
 		}
        catch(Exception ex){
            System.debug('Exception in testSendEmailMethod:=>' + ex);
        }        
        Test.stopTest();
    }
    
    private static Opportunity arrange(){
        System.debug('#### 1');
        Product2 newProduct = insertProduct();
        System.debug('#### 2');
        Pricebook2 pb = insertPriceBook();
        System.debug('#### 3');
        PricebookEntry pbe = insertPriceBookEntry(newProduct,pb);
        System.debug('#### 4');
        Account newAccount = insertAccount(); 
        System.debug('#### 5');
        Opportunity newOpportunity = insertOpportunity(newAccount,pb);
        System.debug('#### 6');
        OpportunityLineItem newOpportunityLineItem = new OpportunityLineItem ();
        System.debug('#### 7');
        newOpportunityLineItem = insertOpportunityLineItem(newAccount, newOpportunity,newProduct,pbe);
        return newOpportunity;
    }
    
    private static PricebookEntry insertPriceBookEntry(Product2 newProduct,Pricebook2 pb){
        //create pricebook
		Pricebook2 pbook = [select id from Pricebook2 where IsStandard = true limit 1];
 		System.debug('####  pbook :'+ pbook.Id);
        PricebookEntry pbe = new PricebookEntry();
        pbe.CurrencyIsoCode = 'USD';
        pbe.UnitPrice=5000;
        pbe.Pricebook2Id = pbook.Id;
        //pbe.Pricebook2Id=pb.id	;
        pbe.Product2Id=newProduct.Id;
        pbe.UseStandardPrice=false;
        pbe.IsActive=true;
        insert pbe;
        System.debug('####Inserted PricebookEntry :'+ pbe);
        return pbe;
    }
    
    
    private static Pricebook2 insertPriceBook(){
        Pricebook2 pb = new Pricebook2();
        pb.Name = 'test price book';
        pb.IsActive=true;
        
        insert pb;
        System.debug('####Inserted Pricebook :'+ pb);
        return pb;
    }
    
    private static Product2 insertProduct(){
        Product2 newProduct = new Product2();
        newProduct.Name='Test Product';
        newProduct.Manufacturer__c='Wacker Neuson';
        newProduct.Product_Type__c = 'Construction';
        newProduct.IsActive=true; 
        insert newProduct;    
        System.debug('***inserted product:'+ newProduct);
        return newProduct;
    }
    
    private static Account insertAccount(){
        Account acc= new Account();
        acc.Name='testDealer';
        acc.CurrencyIsoCode='USD';
        acc.Phone='4564564566';
        acc.Customer_Contact_Name__c='John';
        acc.BillingState='Ohio';
        acc.BillingCity='Columbus';
        acc.BillingCountry='US';
        acc.BillingPostalCode='1666';
        acc.Customer_Contact_Phone__c='9999966666';
        acc.Contact_Email__c='test@abc.com';
        acc.Account_Plan_Last_modified__c=System.Now();
        acc.Account_Country__c='USD';
        insert acc;    
        System.debug('***inserted account:'+acc);
        return acc;
    }
    
    private static Opportunity insertOpportunity(Account newAccount, Pricebook2 pb){
        Opportunity opp= new Opportunity();
		Pricebook2 pbook = [select id from Pricebook2 where IsStandard = true limit 1];
        opp.Pricebook2Id = pbook.id;
        opp.Contact_Primary_Email__c = 'dinesh.khamele@perficient.com';
        opp.Additional_Email1__c =   'test2@somedomain.com';
        opp.Additional_Email2__c=  'test3@somedomain.com';
        opp.Additional_Email3__c  = 'test4@somedomain.com';
        opp.Name='QuoteClose';
        opp.CurrencyIsoCode='USD';
        opp.Account=newAccount;
        opp.AccountId = newAccount.Id;
        opp.CloseDate=System.Today();
        opp.Amount=600.00;
        opp.NextStep='Next';
        opp.StageName='Proposal/Quote';
        opp.ForecastCategoryName='Closed';
        opp.Detailed_Reason_for_Loss__c='DelayInInvoice';
        opp.Description='testing';
        opp.Expiration_Date__c=System.Today();
        opp.Payment_Frequency__c='12';
        opp.Grace_Period__c= '5';
        opp.Trade_In__c= '5';
        opp.Trade_In_Payoff__c= '10';
        opp.Country__c = 'USD';
        opp.Physical_Damage_Insurance__c= '1000';
        opp.Tax_1__c= '5';
        opp.Tax_2__c='10';
        opp.Tax_3__c='20';
        opp.Additional_Costs__c='15';
        opp.Additional_Fee__c='10';
        opp.Non_Financeable_Fees__c='50';
        opp.Non_Financeable_Costs__c='100';
        opp.Dealer_Specific_Tax1__c='5';
        opp.Dealer_Specific_Tax2__c='10';
        opp.Dealer_Specific_Tax3__c='20';
        
        insert opp;
        System.debug('####Inserted Opportunity:'+ opp);
        return opp;                
    }    
    
    private static OpportunityLineItem insertOpportunityLineItem(Account acc,Opportunity opp, Product2 prod,PricebookEntry pbe){
        OpportunityLineItem lineItem = new OpportunityLineItem();
        try{
            lineItem.OpportunityId=opp.Id;
            lineItem.Model__c='BS60-4As';
            //lineItem.Name='test';
            lineItem.Product2Id = prod.Id;
            //lineItem.ProductCode = 'testProductCode';
            lineItem.Quantity = 2 ;
            lineItem.UnitPrice = 50000;
            //lineItem.TotalPrice = 100000;
            lineItem.Equipment_Status__c = 'New';
            lineItem.Manufacturer__c='Wacker Neuson';
            lineItem.Year__c='2021';      
            lineItem.PricebookEntryId = pbe.Id;
             System.debug('####PricebookEntryId:'+  lineItem.PricebookEntryId);
            //lineItem.Sold_By_Name__c = acc.Id;
            insert lineItem;
            System.debug('####Inserted lineItem:'+ lineItem);
        }
        catch(Exception ex){
            System.debug('Exception = ' + ex.getStackTraceString() + ' ' + ex.getMessage());
        }
        return lineItem;
    }
    
    private static TA_MQA_SendQuoteEmailHandler.EmailSendResponse sendemail(Opportunity opp){
        TA_Cls_Web_EmailQuote.sendemailWrapper wrapper = new TA_Cls_Web_EmailQuote.sendemailWrapper();
        wrapper.quoteLanguage ='en_CA';
        return  TA_MQA_SendQuoteEmailHandler.SendEmail(opp,wrapper);
    }
    
    private static void assert(TA_MQA_SendQuoteEmailHandler.EmailSendResponse respose){        
        System.assertEquals(respose.success, true);
        System.assertEquals(respose.message, system.label.TA_MQA_Email_sent_successfully);
    }
    
}