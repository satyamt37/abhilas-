/**********************************************************
 * Modification Details : Included System.assert - Suprotim
 **********************************************************/
@istest
public class TA_updatePricingQuotes_Test{
static Opportunity opp;
         static Account acc;
           static{
        //setting up Account
        insertAccount(); 
        
        //setting up Opportunity
        insertOpportunity(); 
        }
        static void insertOpportunity(){
        opp= new Opportunity();
        opp.Name='QuoteClose';
        opp.CurrencyIsoCode='USD';
        opp.Account=acc;
        opp.AccountId = acc.Id;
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
        
    }    
  static void insertAccount(){
        //Id accountRecordTypeId = [select Id from RecordType where DeveloperName = 'Dealer_Account_Type' Limit 1].Id;
        //Id accountRecordTypeId1 = [select Id from RecordType where DeveloperName = 'Prospect_Account_Type' Limit 1].Id;

        acc= new Account();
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
        //acc.RecordTypeId=accountRecordTypeId;
        insert acc;    
        System.debug('***inserted account:'+acc);
    }
public static testmethod void testMethod1(){

        Test.startTest();
        Attachment attach=new Attachment();     
        attach.Name='Unit Test Attachment';
        Blob bodyBlob=Blob.valueOf('Unit Test Attachment Body');
        attach.body=bodyBlob;
        attach.parentId=opp.id;    	
        insert attach;  
    	//adding test cases to verify result - Suprotim.
    	Schema.DescribeSObjectResult r = IST__SuperTRUMP_Pricing_Quote__c.sObjectType.getDescribe();
    	String keyPrefix = r.getKeyPrefix();
    	system.debug('keyPrefix------>' + keyPrefix);
    	Attachment a = [SELECT ID, Name, parentId FROM Attachment];
    	System.debug('Attachment Info----->' + a);
    	System.assertNotEquals(keyPrefix,String.valueOf(a.ParentId));
        Test.stopTest();

        
    }
}