public with sharing class CAT_QuoteAppController {

    public String cwsUrlPrefix {
        get { return CAT_Quote_App__c.getInstance('cws-urlPrefix').Value__c; }
    }
    public String sfUrlPrefix {
        get { return CAT_Quote_App__c.getInstance('salesforce-urlPrefix').Value__c; }
    }
    public String secureUrlPrefix {
        get { return CAT_Quote_App__c.getInstance('secureUrlPrefix').Value__c; }
    }
}