@IsTest
public with sharing class GC_DeleteMyAccountControllerTest {
 
    @IsTest
    static void getLogoutUrlTest(){
        GP_Properties__c gpProperties = new GP_Properties__c();
        gpProperties.Name = 'GC_logouturl';
        gpProperties.Long_Value__c = 'https://signin.cat.com/';
        insert gpProperties;
        
        try{

            String checklogoutURL = GC_DeleteMyAccountController.getLogoutUrl();
            system.debug('checklogoutURL: '+checklogoutURL);

            User user = GC_TestUtil.createStandardUser('testInternal');
            
            Test.startTest();
            //System.runAs(user) {
                System.assert(checklogoutURL != null);
            //}
            Test.stopTest(); 
        }
        catch(NullPointerException e){
            System.debug(e.getMessage());
        }    

    }
    
}