@isTest
public class GC_Email_Dealer_LocatorTest {
 	@testSetup
    private static void setup(){
        List<GP_CountrySettings__c> countryList = new List<GP_CountrySettings__c>{};
        GP_CountrySettings__c country = new GP_CountrySettings__c(
            Name = 'testCountry',
            GP_EmailID__c = 'test@gmail.com',
            GP_Country_Code__c = 'US'
        );
        countryList.add(country);
        insert countryList;
    }
    
    @isTest
    public static void testGetDealerLocatorURLcheckbox(){
        Test.startTest();
        Boolean result = false;
        Boolean DealerLocatorURLcheckbox;
    	list <GP_CountrySettings__c> vals = GP_CountrySettings__c.getall().values();
        GC_Email_Dealer_Locator objEmailDealer = new GC_Email_Dealer_Locator();
        objEmailDealer.country = 'US';
        objEmailDealer.getLocatorLink = 'testLink';
        objEmailDealer.getDealerLocatorURLcheckbox();

        for(GP_CountrySettings__c con : vals){
            DealerLocatorURLcheckbox = con.GC_Email_Dealer_Locator__c;
            System.assertEquals(result, DealerLocatorURLcheckbox);
        }
        Test.stopTest();
    }
    
    @isTest
    public static void testGetDealerLocatorURL(){
        Test.startTest();
        String result;
        GC_Email_Dealer_Locator objCountry = new GC_Email_Dealer_Locator();
        objCountry.country = 'US';
        GC_Email_Dealer_Locator objEmailDealer = new GC_Email_Dealer_Locator();
        result = objEmailDealer.getDealerLocatorURL();
        Test.stopTest();
    }
}