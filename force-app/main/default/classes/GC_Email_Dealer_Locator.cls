public with sharing class GC_Email_Dealer_Locator { 
    public String getLocatorLink { get; set; }
   
    public string country  { get; set; }
    
    
    public Boolean getDealerLocatorURLcheckbox(){
       Boolean DealerLocatorURLcheckbox = false;
      system.debug('country' + country);

        list <GP_CountrySettings__c> vals = GP_CountrySettings__c.getall().values();

        for (GP_CountrySettings__c con : vals) {
            if (con.GP_Country_Code__c.equalsIgnoreCase(country)) {

                
                    DealerLocatorURLcheckbox = con.GC_Email_Dealer_Locator__c;
                
            }
                  system.debug('DealerLocatorURLcheckbox' + DealerLocatorURLcheckbox);

        }
        return DealerLocatorURLcheckbox;
    }
    
    
    public String getDealerLocatorURL() {
        string DealerLocatorURL;

        list <GP_CountrySettings__c> vals = GP_CountrySettings__c.getall().values();

        for (GP_CountrySettings__c con : vals) {
            if (con.GP_Country_Code__c.equalsIgnoreCase(country)) {
               
                    DealerLocatorURL = con.GP_Dealer_Locator_Link__c;              
            }
        }
        return DealerLocatorURL;
    }
}