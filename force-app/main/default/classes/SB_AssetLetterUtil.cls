public with sharing class SB_AssetLetterUtil {

    public static String DEFAULT_DATE_FORMAT = 'MM/dd/yyyy';
    private SB_AssetQueryUtil queryUtil = new SB_AssetQueryUtil();

    public salesforcerequestdocumentSfassetrequest.SFAssetRequest getXMLRequest(SB_Asset_Letter__c assetLetter)
    {
        salesforcerequestdocumentSfassetrequest.SFAssetRequest result = null;
        system.debug('the asset letter type is: ' + assetLetter.Letter_Type__c);
        
        result = CommonXMLRequest(assetLetter);
        
        return result;
    }
    
    public salesforcerequestdocumentSfassetrequest.SFAssetRequest CommonXMLRequest(SB_Asset_Letter__c assetLetter)
    {
        salesforcerequestdocumentSfassetrequest.SFAssetRequest result = new salesforcerequestdocumentSfassetrequest.SFAssetRequest();
        salesforcerequestdocumentSfassetrequest.SFLetters sfletter = new salesforcerequestdocumentSfassetrequest.SFLetters();
        salesforcerequestdocumentSfassetrequest.Letter letterClass = new salesforcerequestdocumentSfassetrequest.Letter();
        salesforcerequestdocumentSfassetrequest.ManualFields manualFields = new salesforcerequestdocumentSfassetrequest.ManualFields();
        
        try 
        {
             /*SB_Ref_Table__c letterDetails = [select Name, Country_Code__c, Company_Code__c, Letter_Code__c, Letter_Description__c, Class__c
                                            from SB_Ref_Table__c where Name =: assetLetter.Letter_Type__c limit 1];
*/
            
            Letter_Reference_Table__mdt letterDetails = [select Letter_Name__c, Country_Code__c, Company_Code__c, Letter_Code__c, Letter_Description__c, Class__c
                                            from Letter_Reference_Table__mdt where Letter_Name__c =: assetLetter.Letter_Type__c limit 1];
            
            if (letterDetails != null)
            {
                queryUtil.populateAssetClass(assetLetter, sfletter);
            }
            
            manualFields = queryUtil.PopulateManualFields(assetLetter);
            sfletter.ManualFields  = manualFields;
            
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