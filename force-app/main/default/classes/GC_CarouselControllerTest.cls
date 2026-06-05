/*<!--
- @author  CAT FI Perficient
- @date    16 FEB 2022
- @group 
-
- @description
- This is test class used for gc_carousel lwc component
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 16 FEB 2022     CAT FI Perficient(Prajakta Themdeo)     Initial Creation 
-->*/

@isTest
public class GC_CarouselControllerTest {
     
    /*@testVisible static List<GC_Carousel_Setting__mdt> customMetadata { 
    get {
        if ( customMetadata == null )
            customMetadata = [ SELECT Id, DeveloperName, Background_Image__c, Body__c, Card_Image__c, Order__c, Title__c, TextCSS__c, Button_CSS__c,
                        Apply_Button__c, CatCard_Div__c, CatCard_Image_CSS__c, CatCard_Position__c, HR_CSS__c, Title_Div_CSS__c, Body_CSS__c, Text_class__c, Language__c FROM GC_Carousel_Setting__mdt ]; 
            return customMetadata;
    } set; } */
    
    @TestSetup
    static void setupTestData() {
        List<TA_Country__c> countryList=new List<TA_Country__c>();
        TA_Country__c country1 = new TA_Country__c(
            name = 'CHINA',
            Country_Code__c = 'CN',
            Display_Carousel__c = 'CatCard;Fraud'
        );
        countryList.add(country1);
        
        TA_Country__c country2 = new TA_Country__c(
            name = 'US',
            Country_Code__c = 'US',
            Display_Carousel__c = 'CatCard;Fraud'
        );
        countryList.add(country2);
        insert countryList;

        List<Account> accounts = new List<Account>();
        Account testUSAccount = createAccount('Test US Account', '11111', 'US', 'USD', 'TSYS_US', 'Customer_Account_Type', null, UserInfo.getUserId());
        accounts.add(testUSAccount);
        insert accounts;

        List<Contact> contacts = new List<Contact>();
        Contact testUSContact = createContact('test', 'US_Customer', 'testUSCusomer@test.com', testUSAccount.Id, 'View Full Account Numbers Info Modal: Clicked Learn More');
        contacts.add(testUSContact);
        insert contacts;

        /* Query Customer User Profile */
        Id profileId = [Select Id From Profile Where Name = 'FPD-Global Portal Manager Overage'].Id;

        List<User> users = new List<User>();
        User testUSUser = createUser(profileId, testUSContact.Id, testUSContact.FirstName, testUSContact.LastName, 'US');
        users.add(testUSUser);
        insert users;

        List<Account> commercialAccounts = new List<Account>();
        Account testCommercialAccount = createAccount('Test US Commercial Account', '22222', 'US', 'USD', 'TSYS_US', 'Commercial_Account_Type', 'C', users[0].Id);
        commercialAccounts.add(testCommercialAccount);
        insert commercialAccounts;
    }
    
    @isTest
    static void getCarouselSettingDetails() {
        List<GC_Carousel_Setting__mdt> carouselList = new List<GC_Carousel_Setting__mdt>();
        User testUser = [SELECT Id, FirstName FROM User WHERE LastName = 'US_Customer'];
        System.runAs (testUser){
            Test.startTest();
                carouselList = GC_CarouselController.getCarouselSetting('Experience Site Footer');
            Test.stopTest();
            system.debug('carouselList-->'+carouselList);
        }
        Assert.isNotNull(carouselList);
    }

    @isTest
    static void getCarouselSettingDetailsTwo() {
        List<GC_Carousel_Setting__mdt> carouselList = new List<GC_Carousel_Setting__mdt>();
        User testUser = [SELECT Id, FirstName FROM User WHERE LastName = 'US_Customer'];
        Account commercialAccount = [SELECT Id FROM Account Where Name = 'Test US Commercial Account'];
        delete commercialAccount; //need to delete the commerical account so that the else conditional in GC_CarouselController for number of commercial accounts runs
        System.runAs (testUser){
            Test.startTest();
                carouselList = GC_CarouselController.getCarouselSetting('Experience Site Footer');
            Test.stopTest();
            system.debug('carouselList-->'+carouselList);
        }
        Assert.isNotNull(carouselList);
    }

    private static Account createAccount(String name, String accountNumber, String country, String currencyCode, String source, String recordTypeName, String typeOfBusiness, String ownerId){
        Account testAccount = new Account(
            Name = name,
            AccountNumber = accountNumber,
            Account_Country__c = country,
            CurrencyIsoCode = currencyCode,
            Source__c = source,
            RecordTypeID = AdminUtility.getAccountRecordTypeId(recordTypeName),
            Legal__c = false,
            Cust_Type_of_Business__c = typeOfBusiness,
            OwnerId = ownerId
        );
        return testAccount;
    }

    private static Contact createContact(String firstName, String lastName, String email, String accountId, String modalInteractions){
        Contact testContact = new Contact(
            FirstName = firstName,
            LastName = lastName,
            Email = email,
            AccountId = accountId, 
            Portal_Country__c = 'US',
            New_Feature_Modal_Interactions__c = modalInteractions
        );
        return testContact;
    }

    private static User createUser(Id profileId, Id contactId, String firstName, String lastName, String portalCountry) {  
        String orgId = UserInfo.getOrganizationId();  
        String dateString = String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','');  
        Integer randomInt = Integer.valueOf(math.rint(math.random()*1000000));  
        String uniqueName = orgId + dateString + randomInt;  
        User testUser = new User(  
            FirstName = firstName,  
            LastName = lastName,  
            email = uniqueName + '@sfdc' + orgId + '.org',  
            Username = uniqueName + '@sfdc' + orgId + '.org',  
            EmailEncodingKey = 'ISO-8859-1',  
            Alias = uniqueName.substring(18, 23),  
            TimeZoneSidKey = 'America/Los_Angeles',  
            LocaleSidKey = 'en_US',  
            Country__c = portalCountry,
            Portal_Country__c = portalCountry,
            LanguageLocaleKey = 'en_US',  
            ProfileId = profileId,
            ContactId = contactId
        );    
        return testUser;  
    }
}