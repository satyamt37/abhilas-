/**
	 * @author  dbacher, salesforce.com
	 * @date    2/12/19
	 * @group   
	 *
	 * @description
	 * Summary:      
	 * Test Class:   
	 *
	 * @changes
	 * -----------------------------------------------------------------------------
	 * Date         Developer           Description
	 * -----------------------------------------------------------------------------
	 * 2/12/19      dbacher     
	 */

	public class TA_MQA_AccountQuoteWrapper {

	  @AuraEnabled public Date createdDate {get; set;}
	  @AuraEnabled public Decimal amount {get; set;}
	  @AuraEnabled public Decimal payment {get; set;}
	  @AuraEnabled public Decimal termInMonths {get; set;}
	  @AuraEnabled public String accountId {get; set;}
	  @AuraEnabled public String businessType {get; set;}
	  @AuraEnabled public String companyName {get; set;}
	  @AuraEnabled public String contactName {get; set;}
	  @AuraEnabled public String contractNumber {get; set;}
	  @AuraEnabled public String createdBy {get; set;}
	  @AuraEnabled public String customerName {get; set;}
	  @AuraEnabled public String doingBusinessAs {get; set;}
	  @AuraEnabled public String email {get; set;}
	  @AuraEnabled public String financialProduct {get; set;}
	  @AuraEnabled public String lastActivityDate {get; set;}
	  @AuraEnabled public String phone {get; set;}
	  @AuraEnabled public String products {get; set;}
	  @AuraEnabled public String quoteDescription {get; set;}
	  @AuraEnabled public String quoteId {get; set;}
      @AuraEnabled public String quoteNumber {get; set;} //ALM3288 SP
	  @AuraEnabled public String quoteName {get; set;}
	  @AuraEnabled public String quoteStage {get; set;}
	  @AuraEnabled public String quoteTemplateId {get; set;}
	  @AuraEnabled public String quoteType {get; set;}
	  @AuraEnabled public String serialNumber {get; set;}
	  @AuraEnabled public String transactionId {get; set;}
	  @AuraEnabled public String transactionStatus {get; set;}

	  public TA_MQA_AccountQuoteWrapper(){}

	  public TA_MQA_AccountQuoteWrapper(TA_Quotes__c taQuote){
		createdDate = taQuote.CreatedDate__c;
		amount = taQuote.Amount__c;
		termInMonths = taQuote.Term_in_Months__c;
		contactName = taQuote.contact_name__c;
		contractNumber = taQuote.contract_number__c;
		createdBy = taQuote.CreatedBy__c;
		customerName = taQuote.customername__c;
		email = taQuote.Email__c;
		financialProduct = taQuote.Financial_Product__c;
		lastActivityDate = taQuote.lastActivityDate__c;
		phone = taQuote.Phone__c;
		products = taQuote.Products__c;
		quoteDescription = taQuote.Description__c;
		quoteId = taQuote.Id__c;
		quoteName = taQuote.QuoteName__c;
        quoteNumber = taQuote.Quote_Number__c; //ALM3288 SP
		quoteStage = taQuote.QuoteStage__c;
		quoteTemplateId = taQuote.templateId__c;
		serialNumber = taQuote.Serial_number__c;
		transactionId = taQuote.Transaction_ID__c;
		transactionStatus = taQuote.Transaction_Status__c;
	  }

	  public TA_MQA_AccountQuoteWrapper(TA_actQuotes__c taQuote){
		createdDate = taQuote.CreatedDate__c;
		amount = taQuote.Amount__c;
		termInMonths = taQuote.Term_in_Months__c;
		accountId = taQuote.Account_ID__c;
		businessType = taQuote.Business_Type__c;
		companyName = taQuote.Company_Name__c;
		contactName = taQuote.contact_name__c;
		contractNumber = taQuote.contract_number__c;
		createdBy = taQuote.CreatedBy__c;
		customerName = taQuote.customername__c;
		doingBusinessAs = taQuote.Doing_Business_As_if_any__c;
		email = taQuote.Email__c;
		financialProduct = taQuote.Financial_Product__c;
		lastActivityDate = taQuote.lastActivityDate__c;
		phone = taQuote.Phone__c;
		products = taQuote.Products__c;
		quoteDescription = taQuote.actDescription__c;
		quoteId = taQuote.actId__c;
        quoteNumber = taQuote.Quote_Number__c; //ALM3288 SP
		quoteName = taQuote.actQuoteName__c;
		quoteStage = taQuote.actQuoteStage__c;
		quoteType = taQuote.Quote_Type__c;
		serialNumber = taQuote.Serial_number__c;
		transactionId = taQuote.Transaction_ID__c;
		transactionStatus = taQuote.Transaction_Status__c;
	  }

	}