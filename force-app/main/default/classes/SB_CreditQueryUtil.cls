public with sharing class SB_CreditQueryUtil {

    public static String DEFAULT_DATE_FORMAT = 'MM/dd/yyyy';
    public static String DEFAULT_DATETIME = 'MM/dd/yyyy HH:mm:ss';
    
	public Credit_App__c getCredit(SB_Credit_Letter__c serviceLetter)
	{
		Credit_App__c result = null;
		try{
			String id = serviceLetter.Credit__c;

			result = [select id, Dealer_Name__r.Name, Dealer_Name__r.Customer_Contact_Name__c, Customer_Name__r.Name, Customer_Name__r.CCAN__c,
							Credit_App_Request_Received__c,  Name, Amount_Requested__c, LOC_Decision__c, Total_LOC_Amount__c, CFCS_LOC_Amount__c,
							FCC_LOC_Amount__c, New_Max_Term__c, CVO__c, FMV__c, FPO__c, Flex_Lease__c, Govt__c, ISC_NEW__c, Pnote__c, Window_Lease_New__c,
							All_New__c, Used_Max_Term__c, CVO_Used_Units__c, FMV_Used_Units__c, FPO_Used_Units__c, Flex_Lease_Used_Units__c, 
							Govt_Used_Units__c, ISC_USED__c, Pnote_Used_Units__c, Window_Lease_Old__c, All_Used__c, LOC_Expiration__c, Request_Recieved__c,
							Decision_Date__c, Decision_By__r.Name, Cond_Rej_Info__c, User_Comments__c, Decision_By__r.Phone, FLOP__c, FLOP_Used_Units__c, 
							Lien_search_Required__c, Comments__c, Finance_Type__c, Prospect__c, credit_app_number__c, Customer_Name__r.Cust_Legal_Name__c
							
						from Credit_App__c where  id=:id];
		}
		catch(Exception e)
		{
			System.debug(e.getMessage());
		}
		return result;
	}
	
	public list<Credit_Decision__c> getDecisionList (Credit_App__c credit)
	{
	    list<Credit_Decision__c> result = new list<Credit_Decision__c>();
	    
	    try{
	        result = [select id, Credit_App__c, Conditions__c, User_Comments__c, Credit_Decision__c, Decision_Amount__c, Down_Payment_Trade_In__c,
	                        Term__c, Finance_Type__c, Decision_By__r.Name, Decision_By__r.Phone, Decision_By__r.Fax, Decision_Date__c, Lien_search_Required__c
	                    from Credit_Decision__c where Credit_App__c =: credit.Id order by CreatedDate desc limit 1];
	                        
	    }
	    catch(Exception e)
	    {
	        System.debug(e.getMessage());
	    }
	    
	    return result;
	}
	
	public list<Credit_Asset__c> getAssetList (Credit_App__c credit)
	{
	    list<Credit_Asset__c> result = new list<Credit_Asset__c>();
	    
	    try{
	        result = [select id, Credit_App__c, Model__c
	                    from Credit_Asset__c where Credit_App__c =: credit.Id];
	                        
	    }
	    catch(Exception e)
	    {
	        System.debug(e.getMessage());
	    }
	    
	    return result;
	}
	
	public salesforcerequestdocumentSfcreditreques.CreditApp populateCreditInfo (Credit_App__c credit)
	{
		salesforcerequestdocumentSfcreditreques.CreditApp result = new salesforcerequestdocumentSfcreditreques.CreditApp();
		
		result.AllNew = ConverterUtil.toString(credit.All_New__c);
		result.AllUsed = ConverterUtil.toString(credit.All_used__c);
		result.AmountRequested = ConverterUtil.toString(credit.Amount_Requested__c);
		result.AppNumber = credit.Credit_App_Number__c;
		result.CCAN = credit.Customer_Name__r.CCAN__c;
		result.CFSCLOCAmount = ConverterUtil.toString(credit.CFCS_LOC_Amount__c);
		result.Comments = credit.Comments__c;
		result.CondRejInfo = credit.Cond_Rej_Info__c;
		if (credit.Customer_Name__r.Cust_Legal_Name__c != null){
			result.Customer = credit.Customer_Name__r.Cust_Legal_Name__c;
		}
		else{
			result.Customer = credit.Customer_Name__r.Name;
		}
		result.CVO = ConverterUtil.toString(credit.CVO__c);
		result.CVOUsed = ConverterUtil.toString(credit.CVO_Used_Units__c);
		result.DateSubmitted = ConverterUtil.toString(credit.Credit_App_Request_Received__c, DEFAULT_DATETIME);
		result.DealerContact = credit.Dealer_Name__r.Customer_Contact_Name__c;
		result.DealerName = credit.Dealer_Name__r.Name;
		result.DecisionBy = credit.Decision_By__r.Name;
		result.DecisionDate = ConverterUtil.toString(credit.Decision_Date__c, DEFAULT_DATETIME);
		result.FCCLOCAmount = ConverterUtil.toString(credit.FCC_LOC_Amount__c);
		result.FlexLease = ConverterUtil.toString(credit.Flex_Lease__c);
		result.FlexLeaseUsed = ConverterUtil.toString(credit.Flex_Lease_Used_Units__c);
		result.FMV = ConverterUtil.toString(credit.FMV__c);
		result.FMVUsed = ConverterUtil.toString(credit.FMV_Used_Units__c);
		result.FPOUsed = ConverterUtil.toString(credit.FPO_Used_Units__c);
		result.FPO = ConverterUtil.toString(credit.FPO__c);
		result.Gov = ConverterUtil.toString(credit.Govt__c);
		result.GovUsed = ConverterUtil.toString(credit.Govt_Used_Units__c);
		result.ISCNEW = ConverterUtil.toString(credit.ISC_NEW__c);
		result.ISCUsed = ConverterUtil.toString(credit.ISC_USED__c);
		result.LOCDecision = credit.LOC_Decision__c;
		result.LOCExpiration = ConverterUtil.toString(credit.LOC_Expiration__c, DEFAULT_DATE_FORMAT);
		result.MaxUsedTerm = ConverterUtil.toString(credit.Used_Max_Term__c);
		result.NewMaxTerm = ConverterUtil.toString(credit.New_Max_Term__c);
		result.Pnote = ConverterUtil.toString(credit.Pnote__c);
		result.PnoteUsed = ConverterUtil.toString(credit.Pnote_Used_Units__c);
		result.RequestReceived = ConverterUtil.toString(credit.Request_Recieved__c, DEFAULT_DATE_FORMAT);
		result.TotalLOCAmount = ConverterUtil.toString(credit.Total_LOC_Amount__c);
		result.WindowLeaseNew = ConverterUtil.toString(credit.Window_Lease_New__c);
		result.WindowLeaseOld = ConverterUtil.toString(credit.Window_Lease_Old__c);
		result.LienSearch = credit.Lien_search_Required__c;
		result.FLOP = ConverterUtil.toString(credit.FLOP__c);
		result.FLOPUsed = ConverterUtil.toString(credit.FLOP_Used_Units__c);
		result.Prospect = credit.Prospect__c;
		result.UserComments = credit.User_Comments__c;
		
		return result;
	}
	
	public salesforcerequestdocumentSfcreditreques.CreditDecision populateDecisionInfo (Credit_Decision__c decision)
	{
	    salesforcerequestdocumentSfcreditreques.CreditDecision result = new salesforcerequestdocumentSfcreditreques.CreditDecision();
	    
	    result.AmountApproved = ConverterUtil.toString(decision.Decision_Amount__c);
	    result.Comments = decision.User_Comments__c;
	    result.Conditions = decision.Conditions__c;
	    result.CreditDecision = decision.Credit_Decision__c;
	    result.DecisionBy = decision.Decision_By__r.Name;
	    result.DecisionDate = ConverterUtil.toString(decision.Decision_Date__c, DEFAULT_DATETIME);
	    result.DecisionFax = decision.Decision_By__r.Fax;
	    result.DecisionPhone = decision.Decision_By__r.Phone;
	    result.DownPayment = ConverterUtil.toString(decision.Down_Payment_Trade_In__c);
	    result.FinanceTypeDecision = decision.Finance_Type__c;
	    result.Term = ConverterUtil.toString(decision.Term__c);
	    result.LienSearch = decision.Lien_search_Required__c;
	    
	    return result;
	}
	
	public salesforcerequestdocumentSfcreditreques.CreditAsset populateAssetInfo (Credit_Asset__c asset)
	{
	    salesforcerequestdocumentSfcreditreques.CreditAsset result = new salesforcerequestdocumentSfcreditreques.CreditAsset();
	    
	    result.Model = asset.Model__c;
	    
	    return result;
	}
	
	public salesforcerequestdocumentSfcreditreques.CreditApp buildCreditInfo (SB_Credit_Letter__c serviceLetter)
	{
	    salesforcerequestdocumentSfcreditreques.CreditApp result = new salesforcerequestdocumentSfcreditreques.CreditApp();
	    Credit_App__c credit = this.getCredit(serviceLetter);
	    list<Credit_Decision__c> decisionList = this.getDecisionList(credit);
	    list<Credit_Asset__c> assetList = this.getAssetList(credit);
	    
	    result = populateCreditInfo(credit);
	    result.CreditDecisions = new salesforcerequestdocumentSfcreditreques.CreditDecisions();
	    result.CreditDecisions.CreditDecision = new list<salesforcerequestdocumentSfcreditreques.CreditDecision>();
	    
	    for (Credit_Decision__c d: decisionList)
	    {
	        salesforcerequestdocumentSfcreditreques.CreditDecision dVO = new salesforcerequestdocumentSfcreditreques.CreditDecision();
	        dVO = this.populateDecisionInfo(d);
	        result.CreditDecisions.CreditDecision.add(dVO);
	    }
	    
	    result.CreditAssets = new salesforcerequestdocumentSfcreditreques.CreditAssets();
	    result.CreditAssets.CreditAsset = new list<salesforcerequestdocumentSfcreditreques.CreditAsset>();
	    
	    for (Credit_Asset__c a: assetList)
	    {
	        salesforcerequestdocumentSfcreditreques.CreditAsset aVO = new salesforcerequestdocumentSfcreditreques.CreditAsset();
	        aVO = this.populateAssetInfo(a);
	        result.CreditAssets.CreditAsset.add(aVO);
	    }
	    
	    return result;
	}
	
	public void populateCreditClass(SB_Credit_Letter__c serviceLetter, salesforcerequestdocumentSfcreditreques.SFLetters requestVO)
	{
	    requestVO.CreditApp = new salesforcerequestdocumentSfcreditreques.CreditApp();
	    requestVO.CreditApp = this.buildCreditInfo(serviceLetter);
	}

}