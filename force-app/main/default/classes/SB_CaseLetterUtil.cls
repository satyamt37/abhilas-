public with sharing class SB_CaseLetterUtil {
    public static String DEFAULT_DATE_FORMAT = 'MM/dd/yyyy';
    private SB_CaseQueryUtil queryUtil = new SB_CaseQueryUtil();
    
    public salesforcedocumentlibSfcaserequest.SFCaseRequest getXMLRequest(SB_Case_Letter__c caseLetter,List <Asset__c> assetList)
    {
        salesforcedocumentlibSfcaserequest.SFCaseRequest result = null;
        system.debug('the case letter type is: ' + caseLetter.Letter_Type__c);
        
        result = CommonXMLRequest(caseLetter,assetList);
        
        return result;
    }
    
     public salesforcedocumentlibSfcaserequest.SFCaseRequest getXMLRequest(SB_Case_Letter__c caseLetter)
    {
        salesforcedocumentlibSfcaserequest.SFCaseRequest result = null;
        system.debug('the case letter type is: ' + caseLetter.Letter_Type__c);
        
        result = CommonXMLRequest(caseLetter, new List<Asset__c>());
        
        return result;
    }
    
    public salesforcedocumentlibSfcaserequest.SFCaseRequest CommonXMLRequest(SB_Case_Letter__c caseLetter,List <Asset__c> assetList)
    {
        salesforcedocumentlibSfcaserequest.SFCaseRequest result = new salesforcedocumentlibSfcaserequest.SFCaseRequest();
        salesforcedocumentlibSfcaserequest.SFLetters sfletter = new salesforcedocumentlibSfcaserequest.SFLetters();
        salesforcedocumentlibSfcaserequest.Letter letterClass = new salesforcedocumentlibSfcaserequest.Letter();
        salesforcedocumentlibSfcaserequest.ManualFields manualFields = new salesforcedocumentlibSfcaserequest.ManualFields();
        try 
        {
            /*SB_Ref_Table__c letterDetails = [select Name, Country_Code__c, Company_Code__c, Letter_Code__c, Letter_Description__c, Class__c
                                            from SB_Ref_Table__c where Name =: caseLetter.Letter_Type__c limit 1];
            */
            Letter_Reference_Table__mdt letterDetails = [select Letter_Name__c, Country_Code__c, Company_Code__c, Letter_Code__c, Letter_Description__c, Class__c
                                            from Letter_Reference_Table__mdt where Letter_Name__c=: caseLetter.Letter_Type__c WITH USER_MODE limit 1];
            
            caseLetter.Class__c = letterDetails.Class__c;
            
            queryUtil.populateToClass(caseLetter,sfletter,assetList);
            manualFields = queryUtil.populateManualFields(caseLetter);
            salesforcedocumentlibSfcaserequest.MultiplePayoffs multiplePayOffWrapper =queryUtil.populatePayoffFields(caseLetter);

            letterClass.CompanyCode = letterDetails.Company_Code__c;
            letterClass.CountryCode = letterDetails.Country_Code__c; 
            letterClass.LetterCode = letterDetails.Letter_Code__c;
            letterClass.LetterDescription = letterDetails.Letter_Description__c;
            letterClass.LetterDate = ConverterUtil.toString(caseletter.Letter_Date__c,DEFAULT_DATE_FORMAT);
            letterClass.RequestId = '' + System.currentTimeMillis();
            sfletter.Letter = letterClass;
            sfletter.ManualFields = manualFields;  
            sfletter.MultiplePayoffs = new List<salesforcedocumentlibSfcaserequest.MultiplePayoffs>();
            sfletter.MultiplePayoffs.add(multiplePayOffWrapper);


        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }
        
        
        result.SFLetters = sfletter;
                     system.debug ('sfletter>>>> ' + result);

        return result;  
    }
    
    
       
}