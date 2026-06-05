public with sharing class SB_CreditLetterUtil {
	public static String DEFAULT_DATE_FORMAT = 'MM/dd/yyyy';
	private SB_CreditQueryUtil queryUtil = new SB_CreditQueryUtil();

	public salesforcerequestdocumentSfcreditreques.SFCreditRequest getXMLRequest(SB_Credit_Letter__c creditLetter)
	{
		salesforcerequestdocumentSfcreditreques.SFCreditRequest result = null;
		system.debug('the asset letter type is: ' + creditLetter.Letter_Type__c);
		
		result = CommonXMLRequest(creditLetter);
		
		return result;
	}
	
	public salesforcerequestdocumentSfcreditreques.SFCreditRequest CommonXMLRequest(SB_Credit_Letter__c creditLetter)
	{
		salesforcerequestdocumentSfcreditreques.SFCreditRequest result = new salesforcerequestdocumentSfcreditreques.SFCreditRequest();
		salesforcerequestdocumentSfcreditreques.SFLetters sfletter = new salesforcerequestdocumentSfcreditreques.SFLetters();
		salesforcerequestdocumentSfcreditreques.Letter letterClass = new salesforcerequestdocumentSfcreditreques.Letter();
		
		try 
		{
			Letter_Reference_Table__mdt letterDetails = [select Letter_Name__c, Country_Code__c, Company_Code__c, Letter_Code__c, Letter_Description__c, Class__c
											from Letter_Reference_Table__mdt where Letter_Name__c =: creditLetter.Letter_Type__c with User_Mode limit 1];
			if (letterDetails != null)
			{
				queryUtil.populateCreditClass(creditLetter, sfletter);
			}
			
			letterClass.CompanyCode = letterDetails.Company_Code__c;
			letterClass.CountryCode = letterDetails.Country_Code__c;
			letterClass.LetterCode = letterDetails.Letter_Code__c;
			letterClass.LetterDescription = letterDetails.Letter_Description__c;
			letterClass.RequestId = '' + System.currentTimeMillis();
			sfletter.Letter = letterClass;
		
		}
		catch(Exception e)
		{
			System.debug(e.getMessage());
		}
		
		system.debug ('the class result you get is: ' + sfletter);
		
		result.SFLetters = sfletter;
		
		return result;  
	}
}