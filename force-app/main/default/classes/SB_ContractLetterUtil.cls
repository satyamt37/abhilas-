public with sharing class SB_ContractLetterUtil {
    public static String DEFAULT_DATE_FORMAT = 'MM/dd/yyyy';
    private SB_ContractQueryUtil queryUtil = new SB_ContractQueryUtil();
    
    public salesforcerequestdocumentSfcontractrequ.SFContractRequest getXMLRequest(SB_Contract_Letter__c contractLetter, Letter_Reference_Table__mdt letterDetails, list<Buyout__c> buyoutList, list<Asset__c> assetList, list<Insurance_Coverage__c> insuranceList)
    {
        salesforcerequestdocumentSfcontractrequ.SFContractRequest result = new salesforcerequestdocumentSfcontractrequ.SFContractRequest();
        salesforcerequestdocumentSfcontractrequ.SFLetters sfletter = new salesforcerequestdocumentSfcontractrequ.SFLetters();
        salesforcerequestdocumentSfcontractrequ.Letter letterClass = new salesforcerequestdocumentSfcontractrequ.Letter();
        system.debug('the contract letter type is: ' + contractLetter.Letter_Type__c);
        
        try 
        {
            String userId = UserInfo.getUserId();
            User user = [select Name, Phone, Email from User where Id =: userId];
            if (letterDetails.Class__c == '1')
            {
                queryUtil.populateClassOne(contractLetter, sfletter, assetList);
            }
            
            if (letterDetails.Class__c == '2')
            {
                queryUtil.populateClassTwo(contractLetter, sfletter, buyoutList, assetList);
            }
            
            if (letterDetails.Class__c == '3' || letterDetails.Class__c == '5')
            {
                queryUtil.populateClassThree(contractLetter, sfletter, assetList, insuranceList);
            }
            
            if (letterDetails.Class__c == '4')
            {
                queryUtil.populateClassFour(contractLetter, sfletter, buyoutList, assetList);
            }
            
            letterClass.ExpirationDate = ConverterUtil.toString(contractLetter.Expiration_Date__c, DEFAULT_DATE_FORMAT);
            letterClass.CreatedBy = contractLetter.Created_By__c;
            letterClass.Title = contractLetter.Title__c;
            letterClass.Phone = contractLetter.Phone__c;
            letterClass.Fax = contractLetter.Fax__c;
            letterClass.Email = contractLetter.E_mail__c;
            letterClass.SentDate = ConverterUtil.toString(contractLetter.Letter_Sent_date__c, DEFAULT_DATE_FORMAT);
            letterClass.CompanyCode = letterDetails.Company_Code__c;
            letterClass.CountryCode = letterDetails.Country_Code__c;
            letterClass.LetterCode = letterDetails.Letter_Code__c;
            letterClass.LetterDescription = letterDetails.Letter_Description__c;
            letterClass.RequestId = '' + System.currentTimeMillis();
            letterClass.CurrentUserName = user.Name;
            letterClass.CurrentUserPhone = user.Phone;
            letterClass.CurrentUserEmail = user.Email;
            letterClass.LegalEntity = contractLetter.Legal_Entity__c;
            letterClass.Name = contractLetter.CName__c;//2295
            letterClass.County = contractLetter.County__c;//3057
            letterClass.State = contractLetter.State__c;//3057
            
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