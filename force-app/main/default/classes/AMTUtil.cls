public with sharing class AMTUtil {

    public static String DEFAULT_DATE_FORMAT = 'MM/dd/yyyy';
    public static String DEFAULT_TIME_FORMAT = 'hh:mm';
    private AMTQueryUtil amtUtil = new AMTQueryUtil();
    public String getAttachment(String response)
    {
        String result = null;
        XMLDom xmlParser = new XMLDom(response);
        XMLDom.Element element = xmlParser.getElementByTagName('documentResponse');
        if(element != null)
        {
            result = element.getValue('pdfRequest');
        }
        return result;
    }
    
    public String getError(String response)
    {
        String result = null;
        XMLDom xmlParser = new XMLDom(response);
        XMLDom.Element rootElement = xmlParser.getElementByTagName('documentResponse');
        XMLDom.Element errorElement = null;
        if(rootElement != null)
        {
            errorElement = rootElement.getElementByTagName('Error');
            system.debug('Error response: '+errorElement);
        }
        if(errorElement != null)
        {
            String errorCode = errorElement.getValue('ErrorCode');
            if(errorCode != null && errorCode.length() > 0)
            {
                String errorDesc = errorElement.getValue('ErrorDescription');
                result = errorCode+'-'+errorDesc;   
            }
        }
        
        return result;
    }
    
    public salesforcerequestdocumentAmt.AMT getAMTRequest (Account_Mgmt__c acctMgmt)
    {
        salesforcerequestdocumentAmt.AMT amtRequest = new salesforcerequestdocumentAMT.AMT();
        salesforcerequestdocumentAMT.Letter letterClass = new salesforcerequestdocumentAMT.Letter();
        system.debug('the language is: ' + acctMgmt.Document_Language__c);
        system.debug('acct mgmt in question is: ' + acctMgmt.Name);
        
        try 
        {
            Letter_Reference_Table__mdt letterDetails = [select Letter_Name__c, Letter_Code__c, Letter_Description__c
                                            from Letter_Reference_Table__mdt where Object__c = 'AMT' and Letter_Name__c =:acctMgmt.Document_Language__c with User_Mode limit 1];
                                            
            system.debug('ref table result is: ' + letterDetails.Letter_Name__c);
            if (letterDetails != null)
            {
                amtUtil.populateAMT(acctMgmt, amtRequest);
            }
            
            letterClass.DocName = letterDetails.Letter_Code__c;
            letterClass.LetterCode = letterDetails.Letter_Code__c;
            letterClass.LetterDescription = letterDetails.Letter_Description__c;
            letterClass.RequestId = '' + System.currentTimeMillis();
            amtRequest.Letter = letterClass;
        
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }
        
        system.debug ('the final result you get is: ' + amtRequest);

        return amtRequest;
    }
    
    public salesforcerequestdocumentSalesforcecall.SFCallPlanRequest getCPRequest (Call_Plan__c callplan)
    {
        salesforcerequestdocumentSalesforcecall.SFCallPlanRequest callRequest = new salesforcerequestdocumentSalesforcecall.SFCallPlanRequest();
        salesforcerequestdocumentSalesforcecall.Letter letterClass = new salesforcerequestdocumentSalesforcecall.Letter();
        system.debug('the language is: ' + callplan.Document_Language__c);
        
        try
        {
            Letter_Reference_Table__mdt letterDetails = [select Letter_Name__c, Letter_Code__c, Letter_Description__c
                                            from Letter_Reference_Table__mdt where Object__c = 'Call_Plan' and Letter_Name__c =:callplan.Document_Language__c with User_Mode limit 1];
            system.debug('ref table result is: ' + letterDetails.Letter_Name__c);
            if (letterDetails != null)
            {
                amtUtil.populateCallPlan(callplan, callRequest);
            }
            
            letterClass.DocName = letterDetails.Letter_Code__c;
            letterClass.LetterCode = letterDetails.Letter_Code__c;
            letterClass.LetterDescription = letterDetails.Letter_Description__c;
            letterClass.RequestId = '' + System.currentTimeMillis();
            callRequest.Letter = letterClass;
        
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }
        
        system.debug ('the class result you get is: ' + callRequest);

        return callRequest;
    }
}