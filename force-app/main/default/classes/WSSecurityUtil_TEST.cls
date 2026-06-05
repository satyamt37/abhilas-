@isTest
private class WSSecurityUtil_TEST {
    //kjhb ALM 653 GIS datapower integration Nov 2015 - TEST CLASS
    static testMethod void Security_element_Invoke(){
        string security_username = 'uname';
        string security_password = 'upassword';
        WSSecurityUtil.Security_element Security = new WSSecurityUtil.Security_element(security_username,security_password);
        //string userToken = String.valueOf(Security.usernameToken);
        System.assertNotEquals(null, Security.usernameToken);
       // string check_username_token = Security.usernameToken;
    }
    

}