@isTest
private class B2CRegistrationHandlerTest {

  @testSetup static void testmethod3() {
    TA_Country__c country = new TA_Country__c();
    country.GP_Currency_Code__c = 'USD';
    country.Country_Code__c = 'US';
    insert country;
      
     TA_Country__c cn_country = new TA_Country__c();
    cn_country.GP_Currency_Code__c = 'CNY';
    cn_country.Country_Code__c = 'CN';
    insert cn_country;

    List < GP_Properties__c > propLst = new List < GP_Properties__c > ();
    GP_Properties__c prop1 = new GP_Properties__c();
    prop1.Name = 'Portal Manager Overage ID';
    prop1.Value__c = '00eF0000001CBsBIAW';
    propLst.add(prop1);
    insert propLst;

  }

  static testMethod void testCreateAndUpdateUser() {

    B2CRegistrationHandler handler = new B2CRegistrationHandler();

    Auth.UserData sampleData = new Auth.UserData('testId', 'testFirst', 'testLast',
      'testFirst testLast', 'testuser@example.org', null, 'testuserlong', 'en_US', 'facebook',
      null, new Map < String, String > {
        'language' => 'en',
        'catloginid' => 'testuserlong@salesforce.com',
        'email' => 'testuserlong@salesforce.com',
        'catrecid' => 'fun2test',
        'sfdc_networkid' => 'test',
        'preferredLanguage' => 'en',
        'company' => 'en',
         'company' => 'en',
         'family_name' => 'testLast',
        'given_name' => 'testFirst'
      });

    User u = handler.createUser(null, sampleData);
    System.assertEquals('fun2test@catportal.com', u.userName);
    System.assertEquals('testuserlong@salesforce.com', u.email);
    System.assertEquals('testLast', u.lastName);
    System.assertEquals('testFirst', u.firstName);
    System.assertEquals('testFirs', u.alias);
    insert(u);
    String uid = u.id;
    String sub = sampleData.attributeMap.get('catrecid');
     }
    
      static testMethod void testCreateUserWithCountry() {

    B2CRegistrationHandler handler = new B2CRegistrationHandler();

    Auth.UserData sampleData = new Auth.UserData('testId', 'testFirst', 'testLast',
      'testFirst testLast', 'testuser@example.org', null, 'testuserlong', 'en_US', 'facebook',
      null, new Map < String, String > {
        'language' => 'en',
        'catloginid' => 'testuserlong@salesforce.com',
        'email' => 'testuserlong@salesforce.com',
        'catrecid' => 'fun2test',
        'sfdc_networkid' => 'test',
        'preferredLanguage' => 'en_zh',
        'company' => 'en',
         'country' => 'CN',
         'family_name' => 'testLast',
        'given_name' => 'testFirst'
      });

    User u = handler.createUser(null, sampleData);
    System.assertEquals('fun2test@catportal.com', u.userName);
    System.assertEquals('testuserlong@salesforce.com', u.email);
    System.assertEquals('testLast', u.lastName);
    System.assertEquals('testFirst', u.firstName);
    System.assertEquals('testFirs', u.alias);
    insert(u);
    String uid = u.id;
    String sub = sampleData.attributeMap.get('catrecid');
     }
    
      static testMethod void testCreateUser() {

    B2CRegistrationHandler handler = new B2CRegistrationHandler();

    Auth.UserData sampleData = new Auth.UserData('testId', 'testFirst', 'testLast',
      'testFirst testLast', 'testuser@example.org', null, 'testuserlong', 'en_US', 'facebook',
      null, new Map < String, String > {
        'language' => 'en',
        'catloginid' => 'testuserlong@salesforce.com',
        'email' => 'testuserlong@salesforce.com',
        'catrecid' => 'fun2test',
        'preferredLanguage' => 'en',
        'company' => 'en',
         'company' => 'en',
         'family_name' => 'testLast',
        'given_name' => 'testFirst'
      });

    User u = handler.createUser(null, sampleData);
    System.assert(u.profileId !=null);
     }
}