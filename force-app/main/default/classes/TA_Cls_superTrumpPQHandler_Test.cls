/*
 * Modification Details - Class methods are verified with System.assert methods - Suprotim.
 * */

@isTest
public class TA_Cls_superTrumpPQHandler_Test{
    static String oppId;
    static Account acc;
    static Opportunity opp;
    static IST__SuperTRUMP_Pricing_Quote__c superTrumpPrice;
    static {
    //setting up Account
    insertAccount();     
    //setting up Opportunity
    insertOpportunity();
    //setting up IST__SuperTRUMP_Pricing_Quote__c
    insertSuperTrumpPricing();
    }
    
    public static testMethod void pqHandlerTest(){
    Map<Id,IST__SuperTRUMP_Pricing_Quote__c> mpQuotes= new Map<Id,IST__SuperTRUMP_Pricing_Quote__c>();
    //TA_Cls_REST_QuoteManage.QuoteResults quoResl= new TA_Cls_REST_QuoteManage.QuoteResults();
    List<Id> tml = new List<Id>();
    mpQuotes.put(superTrumpPrice.id, superTrumpPrice);
    tml.addAll(mpQuotes.keyset());
//    tml.add(superTrumpPrice.id);
    
    List<Attachment> listAtt = new List<Attachment>(); 
    Attachment a = new Attachment();
    a.Name = 'Quote';
    //a.Body = Blob.valueof(quoResl.NewTransactionState);
    if(!tml.isEmpty()) 
       a.ParentId = tml[0];
    a.ContentType = 'prm';
    listAtt.add(a);

    TA_Cls_superTrumpPQHandler.updateQuotes(opp.id);
    
    List<TA_QuoteDetails__c> rslts1 = new List<TA_QuoteDetails__c>();
    TA_QuoteDetails__c qd = new TA_QuoteDetails__c();
    qd.NewTransactionState__c ='test';
    rslts1.add(qd);
    
    /*List<TA_Cls_REST_QuoteManage.QuoteResults> rslts= new List<TA_Cls_REST_QuoteManage.QuoteResults>();
    //Map<Id,IST__SuperTRUMP_Pricing_Quote__c> mpQuotes= new Map<Id,IST__SuperTRUMP_Pricing_Quote__c>();
    TA_Cls_REST_QuoteManage.QuoteResults quoReslt1= new TA_Cls_REST_QuoteManage.QuoteResults();
    TA_Cls_REST_QuoteManage.QuoteResults quoReslt2= new TA_Cls_REST_QuoteManage.QuoteResults();
    quoReslt1.NewTransactionState='New Transaction';
    quoReslt1.quoteType='abc';
    quoReslt1.quoteTerm='5';
    quoReslt1.quotePymntTimeFrame='12';
    quoReslt1.quotePayment='Dollar';
    quoReslt1.quoteWeeklyPymnt='8';
    quoReslt1.quoteHrlyPymnt='50';
    quoReslt1.quoteDealerDiscount='5.0';
    quoReslt1.quoteStdRate='5.0';
    quoReslt1.quotecustRate='10.0';
    quoReslt1.quoteCISOvrPymntRate='15.0';
    quoReslt1.quoteMiddleEastRate='5.0';
    quoReslt1.quoteMiddleEastRedRate='10.0';
    quoReslt1.quoteAnnualFlatRate='15.0';
    quoReslt1.quoteAPRUK='abcd';
    quoReslt1.quoteTotalinterestPaid='5';
    quoReslt1.quoteTotalinterestRate='5.0';
    quoReslt1.quoteBalloonPymnt='Dollar';
    quoReslt1.quoteOptions='abcd';
    quoReslt1.quoteResidualVal='Dollar';
    quoReslt1.quoteSendEmail=false;
    rslts.add(quoReslt1);
    
    TA_Cls_REST_QuoteManage.QuoteRequest quoteRequest = new TA_Cls_REST_QuoteManage.QuoteRequest();
    TA_Cls_REST_QuoteManage.QuoteResults quoteResults = new TA_Cls_REST_QuoteManage.QuoteResults();
    
    List<TA_Cls_REST_QuoteManage.QuoteResults> quoteResultsList = new List<TA_Cls_REST_QuoteManage.QuoteResults>();
    quoteRequest.quotes = quoteResultsList;
    system.debug('#############'+rslts);
        system.debug('#############'+tml);
    
    TA_Cls_superTrumpPQHandler.insertPrmAtchmnt(rslts, tml);*/
        
//Added assert method to check attachments - Suprotim.
    TA_Cls_superTrumpPQHandler.insertPrmAtchmntWeb(rslts1, tml);
    List<Attachment> attachments=[select id, name from Attachment where parent.id=: a.ParentId];
        System.debug('ATTACHMENT_TEST--->' + attachments);
        System.assertEquals(1, attachments.size());
    try{
    //TA_Cls_superTrumpPQHandler.updateQuotesXML(mpQuotes);
        
// Added System.assert method for Xmlstreamwriter - Suprotim.
        
        String HandlerRes = TA_Cls_superTrumpPQHandler.updateQuotesXML(mpQuotes);
        String Result = '<?xml version="1.0" encoding="utf-8"?>' +
		'<Quotes><Quote><RecordID>a2A1F0000001WadUAE</RecordID>' +
		'<QuoteBlob>test</QuoteBlob>' +
		'<LastModified>2018-01-17 14:38:30</LastModified></Quote></Quotes>';
        
        System.assertEquals(Result, HandlerRes);
        
    }catch(Exception e){}
    }
    static void insertAccount(){
    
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
    static void insertSuperTrumpPricing(){
    superTrumpPrice= new IST__SuperTRUMP_Pricing_Quote__c(); 
    superTrumpPrice.CurrencyIsoCode='USD';
        //dynamically detect field name 
        String opportunityField = Schema.getGlobalDescribe()
            .get('IST__SuperTRUMP_Pricing_Quote__c')
            .getDescribe()
            .fields.getMap()
            .containsKey('IST__Opportunity__c') 
            ? 'IST__Opportunity__c' 
            : 'Opportunity__c';
        superTrumpPrice.put(opportunityField, opp.Id);
    //superTrumpPrice.Opportunity__c=opp.Id;
    superTrumpPrice.LastModifiedDate = superTrumpPrice.CreatedDate;
    /*superTrumpPrice
    superTrumpPrice
    superTrumpPrice
    superTrumpPrice
    superTrumpPrice
    superTrumpPrice
    superTrumpPrice*/
    insert superTrumpPrice;
   

    
    
    }
}