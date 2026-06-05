@isTest
public with sharing class GP_ExceptionController_UT {
    
    static testmethod void testException(){
        insert new GP_Properties__c(name = 'Send Exception Emails', checkbox_value__c = true);
        insert new GP_Properties__c(name = 'Global_Registeration_URL', Long_Value__c = 'test');
        insert new Admin_Setting__c(name='Global_Registeration_URL', text_value__c='test');
        
        GP_TestData.addLVLSettingsForTests();
        Test.startTest();
        insert new TA_country__c(Enable_Dealer_Access__c = TRUE, Country_Code__c = 'CN'); //Suprotim
        PageReference pageRef = Page.GP_Exception;
        pageRef.getParameters().put('contractId', '12345');
        Test.setCurrentPage(pageRef);
        apexPages.currentPage().getHeaders().put('USER-AGENT','Mobile');
        Cookie localeCookie = new Cookie('localeCookie', 'zh_CN', null, 1999990000, false);
        pageRef.setCookies(new Cookie[]{localeCookie});
        Test.setCurrentPage(pageRef);        
        GP_ExceptionController cont = new GP_ExceptionController();
        System.assertEquals('GP_ContactUs', cont.referer);
        try{
            cont.sendBack();
        }catch(Exception e){
                System.debug('e.getTypeName():'+e.getTypeName());
                Boolean expectedExceptionThrown =  e.getTypeName().equals('System.EmailException') ? true : false;
                System.assertEquals(true, expectedExceptionThrown);
            }
         try{
            cont.sendContactLL();
        }catch(Exception e){
                System.debug('e.getTypeName():'+e.getTypeName());
                Boolean expectedExceptionThrown =  e.getTypeName().equals('System.EmailException') ? true : false;
                System.assertEquals(true, expectedExceptionThrown);
            }
        Test.stopTest();
    }
    
    static testmethod void testException1(){
        insert new GP_Properties__c(name = 'Send Exception Emails', checkbox_value__c = true);
        insert new GP_Properties__c(name = 'Global_Registeration_URL', Long_Value__c = 'test');
        insert new Admin_Setting__c(name='Global_Registeration_URL', text_value__c='test');
        
        GP_TestData.addLVLSettingsForTests();
        Test.startTest();
        insert new TA_country__c(Enable_Dealer_Access__c = TRUE, Country_Code__c = 'CN'); //Suprotim
        PageReference pageRef = Page.GP_Exception;
        pageRef.getParameters().put('contractId', '12345');
        Test.setCurrentPage(pageRef);
        apexPages.currentPage().getHeaders().put('Referer','test');
        Cookie localeCookie = new Cookie('localeCookie', 'zh_CN', null, 1999990000, false); //Suprotim
        pageRef.setCookies(new Cookie[]{localeCookie});
        Test.setCurrentPage(pageRef);
        GP_ExceptionController cont = new GP_ExceptionController();
        System.assertNotEquals('GP_ContactUs', cont.referer);
        try{
            cont.sendBack();
        }catch(Exception e){
                System.debug('e.getTypeName():'+e.getTypeName());
                Boolean expectedExceptionThrown =  e.getTypeName().equals('System.EmailException') ? true : false;
                System.assertEquals(true, expectedExceptionThrown);
            }
         try{
            cont.sendContactLL();
        }catch(Exception e){
                System.debug('e.getTypeName():'+e.getTypeName());
                Boolean expectedExceptionThrown =  e.getTypeName().equals('System.EmailException') ? true : false;
                System.assertEquals(true, expectedExceptionThrown);
            }
        Test.stopTest();
    }
}