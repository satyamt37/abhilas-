@isTest
public class TA_Cls_Web_QuoteSettingDetails_test{
    static CP_Properties__c cpProper;
    static Account acc; 
    static User u;
    static Contact testContact;
    static Contact testContact1;
    //Set up test data
    static{
        insertData();    
        insertContact();   
    
    //Insert CP_Properties
    ///Get the profile id for 'FPD-Dealer Partner'
    id profileId = [select id from profile where Name = 'FPD-Dealer Partner'].id;//kjhb 6/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
    CP_Properties__c properties = new CP_Properties__c();
    properties.Name = 'Dealer Logged-In Profile ID';//kjhb 6/2016 - ALM 667 (Dealer License Migration Project) changed 'Portal Partner Id' to 'Dealer Logged-In Profile ID'
    properties.value__c = profileId;
    insert properties;  
    
    }

 static void insertData(){
     Map<String,String> mapRType = TA_Cls_GenericUtility.getRTypesBySobjName('TA_QuoteSetting__c');
    //insert Account
    acc= new Account();    
    acc.Name='CompTest';    
    acc.CurrencyIsoCode='USD';    
    acc.Contact_Email__c='test@abc.com';    
    acc.phone='9999966666'; 
    acc.RecordTypeId = TA_Cls_GenericUtility.getRTypesBySobjName('Account').get('Dealer_Account_Type');
    insert acc;   
        
      //Insert country record
        TA_Country__c country = new TA_Country__c();
        country.Name = 'US';
        country.Country_code__c = 'US';
        insert country; 
    
        //Insert language
        TA_LanguageCode__c langCode = new TA_LanguageCode__c();
        langCode.Name = 'en';
        langCode.language__c = 'English';
        insert langCode;
        
    //Insert data for TA_QuoteSetting with record type as 'Quote Input Record type'
    TA_QuoteSetting__c quoteInSetting = new TA_QuoteSetting__c();
    quoteInSetting.RecordTypeId = mapRType.get('TA_RT_Quote_Input_Record_Type');
    quoteInSetting.Database_Field__c = 'Down Payment';
    quoteInSetting.English_field_Name__c = 'Down Payment';
    quoteInSetting.Field_Type__c = 'Free Form-Amount';
    quoteInSetting.Default_value__c = '12';
    quoteInSetting.Country_Field__c = country.id;
    insert quoteInSetting;
    
    //Add translation for Quote input setting
    TA_QuoteTranslation__c quoteInTrans = new TA_QuoteTranslation__c();
     quoteInTrans.English_Field_Name__c = 'Down Payment'; 
     quoteInTrans.Translated_Value__c = 'Down Pay';
     quoteInTrans.Language__c = 'English';
     quoteInTrans.QuoteSetting__c = quoteInSetting.id;
     insert quoteInTrans;
    
    //Insert data for TA_QuoteSetting with record type as 'Quote Result Record Type'
    TA_QuoteSetting__c quoteOutSetting = new TA_QuoteSetting__c();
    quoteOutSetting.RecordTypeId = mapRType.get('TA_RT_Quote_Result_Record_Type');
    quoteOutSetting.Database_Field__c = 'Customer Rate';
    quoteOutSetting.English_field_Name__c = 'Customer Rate';
    quoteOutSetting.Field_Type__c = 'Free Form-Amount';
    quoteOutSetting.Default_value__c = '12';
    quoteOutSetting.Country_Field__c = country.id;
    
    insert quoteOutSetting;
    
    //Add translation for Quote input setting
    TA_QuoteTranslation__c quoteOutTrans = new TA_QuoteTranslation__c();
     quoteOutTrans.English_Field_Name__c = 'Customer Rate'; 
     quoteOutTrans.Translated_Value__c = 'Cust Rate';
     quoteOutTrans.Language__c = 'English';
     quoteOutTrans.QuoteSetting__c = quoteOutSetting.id;
     insert quoteOutTrans;
     
    //Insert data for TA_QuoteSetting with record type as 'Financial Product Record Type'
    TA_QuoteSetting__c finPrdSetting = new TA_QuoteSetting__c();        
    finPrdSetting.RecordTypeId = mapRType.get('TA_RT_Financial_Product_Record_Type');
    finPrdSetting.Database_Field__c = 'Loan';
    finPrdSetting.English_field_Name__c = 'Loan';
    finPrdSetting.BOR_Field_Type__c = 'Free Form-Amount';
    finPrdSetting.BOR_Default_value__c = '12';
     finPrdSetting.Country_Field__c = country.id;
    
    insert finPrdSetting;
    
    //Add translation for Quote input setting
    TA_QuoteTranslation__c finPrdTrans = new TA_QuoteTranslation__c();
     finPrdTrans.English_Field_Name__c = 'Loan'; 
     finPrdTrans.Translated_Value__c = 'Loan';
     finPrdTrans.Language__c = 'English';
     finPrdTrans.QuoteSetting__c = finPrdSetting.id;
     insert finPrdTrans; 
        
    TA_QuoteSetting__c quoteTrmSetting = new TA_QuoteSetting__c();
    quoteTrmSetting.RecordTypeId = mapRType.get('TA_RT_Term_Rate_Record_Type');
    quoteTrmSetting.Rate__c = 20.0;
    quoteTrmSetting.Term__c = 10.0;
    quoteTrmSetting.Partnership_Level__c = 'D';
    quoteTrmSetting.Country_Field__c = country.id;
    insert quoteTrmSetting;   
    
    TA_QuoteSetting__c quoteDlrSetting = new TA_QuoteSetting__c();
    quoteDlrSetting.RecordTypeId = mapRType.get('TA_RT_Dealer_Quote_Settings_Record_Type');
    quoteDlrSetting.Database_Field__c = 'DealerSpecificTax1';
    quoteDlrSetting.English_field_Name__c = 'Dealer specific Tax';
    quoteDlrSetting.Field_Type__c = 'Free Form-Amount';
    quoteDlrSetting.Default_value__c = '12';
    quoteDlrSetting.Country_Field__c = country.id;
    quoteDlrSetting.Dealer_Account__c= acc.id;
    insert quoteDlrSetting;    
        
    
    }
    
     static void insertContact() {
           testContact = new Contact(FirstName='Test',LastName= 'Contact',AccountId = acc.Id, Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online' );
           //contacts.add(testContact);
           insert testContact;
           System.debug('***Inserted Contacts:'+testContact);
    
           testContact1 = new Contact(FirstName='Test1',LastName= 'Contact1',AccountId = acc.Id, Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online' );
           //contacts.add(testContact);
           insert testContact1;
            System.debug('***Inserted Contacts:'+testContact1);
       }
static testMethod void testQuoteSettingDetails(){
    Profile p = [SELECT Id FROM Profile WHERE Name='FPD-Dealer Partner']; //ss 13/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
    User user = new User(Alias = 'standt',Email='standarduser@testorg.com', 
                    EmailEncodingKey='UTF-8', LastName='TestClassUser', LanguageLocaleKey='en_US', contactId =testContact.Id,
                    LocaleSidKey='en_US', ProfileId = p.Id,TimeZoneSidKey='America/Los_Angeles', 
                    UserName='TestTestUser555@TestClass.com');
          insert user;     
       System.runAs(user){

 //Get the country quote setting details from the the REST API getQuoteSettings
    RestRequest req = new RestRequest(); 
    RestResponse res = new RestResponse();

    req.requestURI = '/services/apexrest/getQuoteSettings/*';  
    req.httpMethod = 'POST';
    req.params.put('country','US');
    req.params.put('lang','en');
    RestContext.request = req;
    RestContext.response = res;   
    String countryCode = 'US';
    String language = 'en';
    
    TA_Cls_Web_QuoteSettingDetails.Request quoRequest= new TA_Cls_Web_QuoteSettingDetails.Request();
    quoRequest.countryCode='US';
    quoRequest.language='en';
    
    List<TA_Cls_Web_QuoteSettingDetails.Request> quoRequestlist= new List<TA_Cls_Web_QuoteSettingDetails.Request>();
    quoRequestlist.add(quoRequest);
    
    List<TA_Cls_Web_QuoteSettingDetails.TA_QuoteSettingResult> quoteSettingResponselist = TA_Cls_Web_QuoteSettingDetails.getQuoteSettingDetails(quoRequestlist);
    
    for(TA_Cls_Web_QuoteSettingDetails.TA_QuoteSettingResult quoteSettingResponse:quoteSettingResponselist){
    //system.assertEquals(quoteSettingResponse.success,true);
    //system.assertEquals(quoteSettingResponse.message, 'success');
    
    List<TA_FinancialProduct__c> financialProductList1 = new   List<TA_FinancialProduct__c>();
    financialProductList1 = quoteSettingResponse.financialProduct;
    
    for(TA_FinancialProduct__c finPrd : financialProductList1){
        system.assertEquals(finPrd.DatabaseField__c,'Loan');
        system.assertEquals(finPrd.FieldLabel__c,'Loan');
        system.assertEquals(finPrd.BorType__c,'Free Form-Amount');
        system.assertEquals(finPrd.BorDefaultValue__c,'12');
    }
    
    List<TA_FinancialProduct__c> quoteInputList = new List<TA_FinancialProduct__c>();
    quoteInputList = quoteSettingResponse.quoteInput;
    for(TA_FinancialProduct__c qi : quoteInputList ){
        //system.assertEquals(qi.DatabaseField__c,'Down Payment');
        //system.assertEquals(qi.FieldLabel__c,'Down Pay');
        //system.assertEquals(qi.FieldType__c,'Free Form-Amount');
        //system.assertEquals(qi.DefaultValue__c,'12');
        
    }
    
    List<TA_FinancialProduct__c> quoteResultList = new List<TA_FinancialProduct__c>(); 
    quoteResultList = quoteSettingResponse.quoteResult;
     
     for(TA_FinancialProduct__c qo : quoteResultList ){
        system.assertEquals(qo.DatabaseField__c,'Customer Rate');
        system.assertEquals(qo.FieldLabel__c,'Cust Rate');
        system.assertEquals(qo.FieldType__c,'Free Form-Amount');
        //system.assertEquals(qo.DefaultValue__c,'12');
        
    }
    
    List<TA_Cls_Web_QuoteSettingDetails.TA_Term> term = new List<TA_Cls_Web_QuoteSettingDetails.TA_Term>();
    term = quoteSettingResponse.ratePerTerm;
    }
    }
}

}