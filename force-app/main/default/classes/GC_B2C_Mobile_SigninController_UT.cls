@IsTest
public class GC_B2C_Mobile_SigninController_UT {
   
    @isTest
    static void GC_B2C_Signin_Tests() {
        Cookie portaltypeStore = new Cookie('userLocale', 'en_US', null, 900, true);
        ApexPages.currentPage().setCookies(new Cookie[] {
            portaltypeStore
        });
        
        // Set the page in order to be able to set page's parameters
        PageReference vfTestPage = ApexPages.currentPage();
        Test.setCurrentPage(vfTestPage);

        // Put Language into the current page Parameters
        ApexPages.currentPage().getParameters().put('language','en_US');

        GC_B2C_Mobile_SigninController gc = new GC_B2C_Mobile_SigninController();
        String signuplanguage = 'en_US';

        gc.email = 'test@cat.com';
        gc.lname = 'test';
        gc.fname = 'cat';
        gc.localeSelect = 'en_US';
        gc.langSelect = 'English';
        gc.phoneNum = '12345';
        gc.isLegalChk = true;
        gc.phoneCode = '+1';
        gc.isOCAEnabled = true;
        gc.promoTargetURL = 'locale';
        gc.login();
        gc.MyCatFinancialInternal();
        gc.closeGWModal();
        gc.closeSignUpMod();
        gc.getPromoSettings();
        gc.promoNavigate();
        gc.setIsGWVisible();
        gc.getLocaleRegions();
        gc.closeSignUpModal();
        gc.openGWModal();
        gc.openSignUpModal();
        gc.closeIsBannerVisible();
        gc.getlegaltermsURL();
        gc.getprivacypolicyurl();
        gc.getwebsiteppurl();
        gc.getlegalstatementurl();
        gc.getcookienoticeurl();
        gc.setIsRegrFormValid();
        gc.setIsRegrFormValid();
        gc.getIsRegrFormValid();
        gc.setIsRegrFormocaValidoca();
        gc.getIsRegrFormValidoca();
       
        
        try {
            gc.submitSignUp();
        } catch (Exception e) {
            GC_B2C_Mobile_SigninController.jsonWrapper js = new GC_B2C_Mobile_SigninController.jsonWrapper();
            js.email = '';
            js.givenname= '';
            js.signinname = '';
            js.surname = '';
            js.displayname = '';
            js.country= '';
            js.language= '';
            js.telephonenumber= '';
            js.disallowedit= '';
            js.preferredLanguage = '';
            
        }
        
        try {
            gc.submitapplynow();
        } catch (Exception e) {
            GC_B2C_Mobile_SigninController.jsonWrapper js = new GC_B2C_Mobile_SigninController.jsonWrapper();
            js.email = '';
            js.givenname= '';
            js.signinname = '';
            js.surname = '';
            js.displayname = '';
            js.country= '';
            js.language= '';
            js.telephonenumber= '';
            js.disallowedit= '';
            js.preferredLanguage = '';
            js.company = '';
            
        }
        
        GC_B2C_Mobile_SigninController.authCallResponse ac = new GC_B2C_Mobile_SigninController.authCallResponse();
    }
    
    @isTest
    static void handleSignUpLogic_ShouldSucceed() {
        
        QueueHttpMock mock = new QueueHttpMock();
        
        HttpResponse res1 = new HttpResponse();
        String authorizationResp= '{"token":"eyJhbGciOiJSUzI1NiJ9.eyJjb3VudHJ5IjoiVVMiLCJkaXNhbGxvd2VkaXQiOiJ0cnVlIiwicHJlZmVycmVkTGFuZ3VhZ2UiOiJlbiIsInRlbGVwaG9uZW51bWJlciI6IlVTICgrMSkoMjAxKSA2NTctMTIwNiIsImlzcyI6ImlhbXdnFVayOlqnIXNGf08-WPwgbz2tpxD6ZpUfMJYgjPDw"}';
        res1.setBody(authorizationResp);
        res1.setStatusCode(200);
        
        HttpResponse res2 = new HttpResponse();
        String stmtResp= '{"token":"eyJhbGciOiJSUzI1NiJ9.eyJjb3VudHJ5IjoiVVMiLCJkaXNhbGxvd2VkaXQiOiJ0cnVlIiwicHJlZmVycmVkTGFuZ3VhZ2UiOiJlbiIsInRlbGVwaG9uZW51bWJlciI6IlVTICgrMSkoMjAxKSA2NTctMTIwNiIsImlzcyI6ImlhbXdnFVayOlqnIXNGf08-WPwgbz2tpxD6ZpUfMJYgjPDw"}';
        res2.setBody(stmtResp);
        res2.setStatusCode(200);
        
        mock.addResponse(res1);
        mock.addResponse(res2);
        
        Test.setMock(HttpCalloutMock.class, mock);
        Test.startTest();
        
        Map <String, String> values = new Map <String, String> ();
        
        values.put('email', 'abc@gmail.com');
        values.put('signinname', 'abc@gmail.com');
        values.put('surname', 'abc@gmail.com');
        values.put('givenname','abc@gmail.com');
        values.put('displayname', ('' + 'abc' + ' ' + 'bdg'));
        values.put('country', 'US');
        values.put('language', 'en_US');
        
        
        GC_B2C_Mobile_SigninController.handleSignUpLogic(values);

        Test.stopTest();
        //assert();
    }
    
     @isTest
    static void handleSignUpLogicoca_ShouldSucceed() {
        
        QueueHttpMock mock = new QueueHttpMock();
        
        HttpResponse res1 = new HttpResponse();
        String authorizationResp= '{"token":"eyJhbGciOiJSUzI1NiJ9.eyJjb3VudHJ5IjoiVVMiLCJkaXNhbGxvd2VkaXQiOiJ0cnVlIiwicHJlZmVycmVkTGFuZ3VhZ2UiOiJlbiIsInRlbGVwaG9uZW51bWJlciI6IlVTICgrMSkoMjAxKSA2NTctMTIwNiIsImlzcyI6ImlhbXdnFVayOlqnIXNGf08-WPwgbz2tpxD6ZpUfMJYgjPDw"}';
        res1.setBody(authorizationResp);
        res1.setStatusCode(200);
        
        HttpResponse res2 = new HttpResponse();
        String stmtResp= '{"token":"eyJhbGciOiJSUzI1NiJ9.eyJjb3VudHJ5IjoiVVMiLCJkaXNhbGxvd2VkaXQiOiJ0cnVlIiwicHJlZmVycmVkTGFuZ3VhZ2UiOiJlbiIsInRlbGVwaG9uZW51bWJlciI6IlVTICgrMSkoMjAxKSA2NTctMTIwNiIsImlzcyI6ImlhbXdnFVayOlqnIXNGf08-WPwgbz2tpxD6ZpUfMJYgjPDw"}';
        res2.setBody(stmtResp);
        res2.setStatusCode(200);
        
        mock.addResponse(res1);
        mock.addResponse(res2);
        
        Test.setMock(HttpCalloutMock.class, mock);
        Test.startTest();
        
        Map <String, String> values = new Map <String, String> ();
        
        values.put('email', 'abc@gmail.com');
        values.put('signinname', 'abc@gmail.com');
        values.put('surname', 'abc@gmail.com');
        values.put('givenname','abc@gmail.com');
        values.put('displayname', ('' + 'abc' + ' ' + 'bdg'));
        values.put('country', 'US');
        values.put('company', 'US');
        values.put('language', 'en_US');
        
        
        GC_B2C_Mobile_SigninController.handleSignUpLogicoca(values);

        Test.stopTest();
    }
}