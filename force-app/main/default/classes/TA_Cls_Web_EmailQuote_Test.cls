@isTest
public class TA_Cls_Web_EmailQuote_Test{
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
       
       TA_Cls_Web_EmailQuote.WebMailRequest mailReq = new TA_Cls_Web_EmailQuote.WebMailRequest();
       mailReq.oppId = opp.id;
       mailReq.customerEmail= 'test@test.com';
       mailReq.dealerEmail = 'dealer@test.com';
       mailReq.email1 = 'email1@test.com';
       mailReq.email2 = 'email2@test.com';
       mailReq.email3 = 'email3@test.com'; 
       mailReq.quoteLanguage ='en_US';
       mailReq.sendEmail = false;
 
       List<TA_Cls_Web_EmailQuote.WebMailRequest> mailReqlist = new List<TA_Cls_Web_EmailQuote.WebMailRequest>();
       mailReqlist.add(mailReq);
       
       List<TA_Cls_Web_EmailQuote.Response> resp=TA_Cls_Web_EmailQuote.sendMail(mailReqlist);
        
       //Verify if the opportunity record
       Opportunity oppList = [select Additional_Email1__c, Additional_Email2__c, Additional_Email3__c from Opportunity where ID =:opp.id ][0];
       System.assertEquals(oppList.Additional_Email1__c,'email1@test.com');
        System.assertEquals(oppList.Additional_Email2__c,'email2@test.com');
         System.assertEquals(oppList.Additional_Email3__c,'email3@test.com');
                    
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
       
       TA_Cls_Web_EmailQuote.WebMailRequest mailReq = new TA_Cls_Web_EmailQuote.WebMailRequest();
       mailReq.oppId = opp.id;
       mailReq.customerEmail= 'test@test.com';
       mailReq.dealerEmail = 'dealer@test.com';
       mailReq.email1 = 'email1@test.com';
       mailReq.email2 = 'email2@test.com';
       mailReq.email3 = 'email3@test.com'; 
       mailReq.quoteLanguage =null;
       mailReq.sendEmail = false;
 
       List<TA_Cls_Web_EmailQuote.WebMailRequest> mailReqlist = new List<TA_Cls_Web_EmailQuote.WebMailRequest>();
       mailReqlist.add(mailReq);
       
       List<TA_Cls_Web_EmailQuote.Response> resp=TA_Cls_Web_EmailQuote.sendMail(mailReqlist);
        
       //Verify if the opportunity record
       Opportunity oppList = [select Additional_Email1__c, Additional_Email2__c, Additional_Email3__c from Opportunity where ID =:opp.id ][0];
       System.assertEquals(oppList.Additional_Email1__c,'email1@test.com');
        System.assertEquals(oppList.Additional_Email2__c,'email2@test.com');
         System.assertEquals(oppList.Additional_Email3__c,'email3@test.com');
                    
       }

}