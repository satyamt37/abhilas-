@isTest
public class TA_Cls_Web_SelectedQuoteEmail_Test{
    public static testMethod void updateOpp(){
       //get the recordType ID for the 'Prospect Account type' and 'Dealer Account Type'
        Id prospectId = [select id from recordType where Name = 'Prospect Account Type'].id; 
        Id dealerTypeId = [select id from recordType where Name = 'Dealer Account Type'].id; 
       
       Account accCustomer = new Account();
       accCustomer.Name= 'Test Customer';
       accCustomer.RecordTypeID= prospectId;
       insert accCustomer;   
       
       Account accDealer = new Account();
       accDealer.Name = 'Test Dealer';
       accDealer.RecordTypeID=dealerTypeId;
       insert accDealer;                  
               
       Opportunity opp = new Opportunity();
       opp.Name = 'Test Opp';
       opp.AccountId=accCustomer.ID;
       opp.Dealer__C = accDealer.ID;
       opp.closeDate = date.today();
       opp.stageName = 'Dealer Quote';  
       opp.Quote_Letter_Language__c = 'en_US';
       insert opp;
       
        IST__SuperTRUMP_Pricing_Quote__c pq = new  IST__SuperTRUMP_Pricing_Quote__c();
        pq.IST__FinanceType__c = 'Loan';
        String opportunityField = Schema.getGlobalDescribe()
            .get('IST__SuperTRUMP_Pricing_Quote__c')
            .getDescribe()
            .fields.getMap()
            .containsKey('IST__Opportunity__c') 
            ? 'IST__Opportunity__c' 
            : 'Opportunity__c';
        pq.put(opportunityField,opp.Id);
        //pq.Opportunity__c = opp.id;
        pq.IST_APR__c = 234;
        pq.IST__Balloon__c = 34;
        pq.CIS_Overpayment_Rate__c = 4.3;
        pq.IST__Cost__c = 2323;
        pq.IST_Customer_Rate__c = 3.2;
        pq.Discount_Amount__c = 234;
        pq.IST_Discount_Rate__c = 3.2;
        pq.IST__IRR_NPT__c  = 5.4;
        pq.Net_Financed_Amount__c = 34356;    
        pq.IST__Payment__c = 2345;
        pq.IST__Payment_Timing__c = 'Advance';
        pq.IST__Periodicity__c = 'Monthly'; 
        pq.IST_Standard_Rate__c = 7.2; 
        pq.Annual_Flat_Interest_Rate__c=3.032;
        pq.IST__Payment_Timing__c='20';
        //pq.Discount_Amount__c='100';
        pq.Hourly_Equivalent__c=20;
        pq.Total_Interest_Paid__c=100;
        pq.IST_Option__c='50';
        pq.IST__Residual__c=100;
        pq.Selected_Email_Quote__c=True;
        pq.CurrencyISOCode = 'USD';
        
        
        //pq.IST__Payment_Timing__c='Arrears';
        insert pq;
       List<String> vLstString = new List<String>();
       vLstString.add(pq.id);
       
       TA_Cls_Web_SelectedQuoteEmail.WebMailRequest mailReq = new TA_Cls_Web_SelectedQuoteEmail.WebMailRequest();
       mailReq.oppId = opp.id;
       mailReq.customerEmail= 'test@test.com';
       mailReq.supertrmpIds = vLstString;
      
       mailReq.sendEmail = false;
 
       List<TA_Cls_Web_SelectedQuoteEmail.WebMailRequest> mailReqlist = new List<TA_Cls_Web_SelectedQuoteEmail.WebMailRequest>();
       mailReqlist.add(mailReq);
       
       List<TA_Cls_Web_SelectedQuoteEmail.Response> resp=TA_Cls_Web_SelectedQuoteEmail.sendMail(mailReqlist);
        
       //Verify if the opportunity record
       Opportunity oppList = [select Additional_Email1__c, Additional_Email2__c, Additional_Email3__c from Opportunity where ID =:opp.id ][0];
        
                    
       }
       
       public static testMethod void updateOpp1(){
       //get the recordType ID for the 'Prospect Account type' and 'Dealer Account Type'
        Id prospectId = [select id from recordType where Name = 'Prospect Account Type'].id; 
        Id dealerTypeId = [select id from recordType where Name = 'Dealer Account Type'].id; 
       
       Account accCustomer = new Account();
       accCustomer.Name= 'Test Customer';
       accCustomer.RecordTypeID= prospectId;
       accCustomer.Account_Country__c= 'US';
       insert accCustomer;   
       
       Account accDealer = new Account();
       accDealer.Name = 'Test Dealer';
       accDealer.RecordTypeID=dealerTypeId;
       insert accDealer;                  
               
       Opportunity opp = new Opportunity();
       opp.Name = 'Test Opp';
       opp.AccountId=accCustomer.ID;
       opp.Dealer__C = accDealer.ID;
       opp.closeDate = date.today();
       opp.stageName = 'Dealer Quote';  
       opp.Quote_Letter_Language__c = 'en_US';
       insert opp;
       
       TA_Cls_Web_SelectedQuoteEmail.WebMailRequest mailReq = new TA_Cls_Web_SelectedQuoteEmail.WebMailRequest();
       mailReq.oppId = opp.id;
       mailReq.customerEmail= 'test@test.com';
       
       mailReq.sendEmail = false;
 
       List<TA_Cls_Web_SelectedQuoteEmail.WebMailRequest> mailReqlist = new List<TA_Cls_Web_SelectedQuoteEmail.WebMailRequest>();
       mailReqlist.add(mailReq);
       
       List<TA_Cls_Web_SelectedQuoteEmail.Response> resp=TA_Cls_Web_SelectedQuoteEmail.sendMail(mailReqlist);
        
       //Verify if the opportunity record
       Opportunity oppList = [select Additional_Email1__c, Additional_Email2__c, Additional_Email3__c from Opportunity where ID =:opp.id ][0];
            
       }

}