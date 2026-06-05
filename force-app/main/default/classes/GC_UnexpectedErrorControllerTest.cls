/* @description
* Summary:      
* Test Class:   
*
* @changes
* -----------------------------------------------------------------------------
* Date         Developer           Description
* -----------------------------------------------------------------------------
* 22/06/22      perficient     
*/

@isTest
public class GC_UnexpectedErrorControllerTest {
    static testMethod void getSupportPhoneNumberTest(){
        string phoneNumber;
        string isSupportPhoneNumber;
        phoneNumber = GC_UnexpectedErrorController.getSupportPhoneNumber('en_US');
        
        Test.startTest();
        try{
            TA_Country__c currentSettings = GC_Utility.getCountrySettings(GC_Utility.getCountryCode('en_US'));
            isSupportPhoneNumber = currentSettings.GP_SupportPhone__c;
            System.assertEquals(null, phoneNumber);
            //System.assertNotEquals(phoneNumber, isSupportPhoneNumber);
        }catch (Exception e) {
            System.debug(e.getMessage());
        }
        Test.stopTest();
    }
    
    static testMethod void getB2CLoginUrlTest(){
        Test.startTest();
            String loginUrlB2C = GC_UnexpectedErrorController.getLoginUrl();
            B2C_Login__mdt gpLogin = B2C_Login__mdt.getInstance('Login_URL');
            String loginURL = gpLogin.value__c;
            
            System.assertEquals(loginURL, loginUrlB2C);
        Test.stopTest();
    }
}