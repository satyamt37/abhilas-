/*****************************************************************
* Created Date : Oct 21, 2014 
* Created By : Infosys Limited
* Class Name : TA_Cls_DuplicateQuoteSettingTest
* Version : v1.0
* Description : This class is used to test duplicate translation 
*                and duplicate quote setting triggers   
* Modification	 : System.assert method included - 5th June,2018.
******************************************************************/

@isTest
private class TA_Cls_DuplicateQuoteSettingTest{
    static testMethod void checkDuplicateOnInsert(){
    
    //Insert the country record in the TA_country__c object
    System.debug('get country');
    TA_Country__c country = new TA_Country__c();
    country.Name = 'US';
    country.Country_code__c = 'US';    
    insert country;
    
    String countryId = country.id;
    
      
    //Get the recordTypeID for the 'Quote Input Record type'
    List<RecordType> recType = [select id from RecordType where RecordType.DeveloperName = 'TA_RT_Quote_Input_Record_Type'];
    
    String recTypeId = recType[0].id;
    
    TA_QuoteSetting__c qs = new TA_QuoteSetting__c();
    //Insert a record in a Quote Setting object.
    
    
    qs.Database_Field__c = 'Currency';
    qs.English_Field_Name__c = 'Currency';
    qs.Country_field__c = countryId;
    qs.RecordTypeId = recTypeId;
    insert qs;    
    
      
    //insert another similar record
    try{
    
     TA_QuoteSetting__c quoteSetting = new TA_QuoteSetting__c();
    //Insert a record in a Quote Setting object.
    
    
    quoteSetting .Database_Field__c = 'Currency';
    quoteSetting .English_Field_Name__c = 'Currency';
    quoteSetting .Country_field__c = countryId ;
    quoteSetting .RecordTypeId = recTypeId ;
    //insert quoteSetting ;   
       Database.SaveResult result = Database.insert(quoteSetting, false);
       System.assertEquals('There is a similar quote settings record present for the country.', 
                           result.getErrors()[0].getMessage());
    }catch(Exception e){
        System.debug('inside exception');
        
    }
    
     
    //Insert the record in the TA_QuoteTranslation    
    TA_QuoteTranslation__c qt = new TA_QuoteTranslation__c();
    
    qt.English_field_Name__c = 'Currency';
    qt.Language__c = 'Spanish';
    qt.Translated_Value__c = 'Curr';
    qt.QuoteSetting__c = qs.id;
    insert qt;
    
    String quoteSettingId = qs.id;
    
    //insert a similar Quote Translation record
     try{ 
         TA_QuoteTranslation__c qt1 = new TA_QuoteTranslation__c();
    
        qt1.English_field_Name__c = 'Currency';
        qt1.Language__c = 'Spanish';
        qt1.Translated_Value__c = 'Curr';
        qt1.QuoteSetting__c = quoteSettingId;
        //insert qt1;
        Database.SaveResult res = Database.insert(qt1);
        System.assertEquals('Duplicate Record : Already there is a Quote Translation Record for this Quote Settings with same English Field Name and Language',
                            res.getErrors()[0].getMessage());
        
    }catch(Exception e){
        
    }
  
    
    }
    
    
    static testmethod void checkDuplicateOnUpdate(){
    
     //Insert the country record in the TA_country__c object
    System.debug('get country');
    TA_Country__c country = new TA_Country__c();
    country.Name = 'United Kingdom';
    country.Country_code__c = 'UK';
    
    insert country;
    
    String countryId = country.id;
    
     //Get the recordTypeID for the 'Quote Input Record type'
    List<RecordType> recType = [select id from RecordType where RecordType.DeveloperName = 'TA_RT_Quote_Input_Record_Type'];
   
    String recTypeId = recType[0].id;
    
    TA_QuoteSetting__c qs = new TA_QuoteSetting__c();
    //Insert a record in a Quote Setting object.
    
    
    qs.Database_Field__c = 'Down Payment';
    qs.English_Field_Name__c = 'Down Payment';
    qs.Country_field__c = countryId;
    qs.RecordTypeId = recTypeId;
    insert qs; 
    
    String quoteSetId = qs.id;
    
    //Insert another Quote Setting record
    
      TA_QuoteSetting__c qs1 = new TA_QuoteSetting__c();
    qs1.Database_Field__c = 'Skip Payment';
    qs1.English_Field_Name__c = 'Skip Payment';
    qs1.Country_field__c = countryId;
    qs1.RecordTypeId = recTypeId;
    insert qs1; 
    
    
    List<TA_QuoteSetting__c> quoteSetList = [select id from TA_QuoteSetting__c where database_field__c = 'Down Payment'];
    
    List<TA_QuoteSetting__c> updatedQuoteList = new List<TA_QuoteSetting__c>();
    for(TA_QuoteSetting__c quoteSet : quoteSetList){    
    quoteSet.Database_Field__c = 'Skip Payment';
    quoteSet.English_Field_Name__c = 'Skip Payment';
    updatedQuoteList.add(quoteSet);    
    }
    
    try{    
        update updatedQuoteList;
        
    }catch(Exception e){
         
    }
    
    //Insert a record in TA_QuoteTranslation
    TA_QuoteTranslation__c qt = new TA_QuoteTranslation__c();
    
    qt.English_field_Name__c = 'Down Payment';
    qt.Language__c = 'Spanish';
    qt.Translated_Value__c = 'Down Payment';
    qt.QuoteSetting__c = quoteSetId;
    insert qt;
    
    
    //Insert another translation record in TA_QuoteTranslation
     TA_QuoteTranslation__c qt1 = new TA_QuoteTranslation__c();
    
    qt1.English_field_Name__c = 'Down Payment';
    qt1.Language__c = 'Arabic';
    qt1.Translated_Value__c = 'Down Payment';
    qt1.QuoteSetting__c = quoteSetId;
    insert qt1;
    
    
     List<TA_QuoteTranslation__c> quoteTransList = [select id from TA_QuoteTranslation__c where English_field_Name__c = 'Down Payment' and language__c = 'Spanish'];
    
    List<TA_QuoteTranslation__c> updatedTransList = new List<TA_QuoteTranslation__c>();
    for(TA_QuoteTranslation__c quoteTrans : quoteTransList ){    
    quoteTrans.Language__c = 'Arabic';    
    updatedTransList.add(quoteTrans);    
    }
    
    try{    
        update updatedTransList;
    }catch(Exception e){
        
    }
    
    }
    
    
}