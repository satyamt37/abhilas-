/******
@@ Name : TA_Trg_DupTranslation
@@ Description : Trigger to Prevent Entry of Duplicate Quote Translation Records with the combination of English Field Name, Language, Country
@@ Author : Infosys Limited 
******/
trigger TA_Trg_DupQuoteTranslation on TA_QuoteTranslation__c (before insert,before update) {


  List<String> englishFieldNameList = new List<String>();
  List<String> languageList = new List<String>();
  List<String> quoteSettingList = new List<String>();
  List<String> translationId = new List<String>();
  

try{
  for(TA_QuoteTranslation__c qt : Trigger.New){
    englishFieldNameList.add(qt.English_Field_Name__c);
    languageList.add(qt.Language__c);
    quoteSettingList.add(qt.QuoteSetting__c);
    translationId.add(qt.Id);
  

    }
  



if(Trigger.isInsert){

 System.debug('****before insert trigger');
List<TA_QuoteTranslation__c> quoteTranslationList = new List<TA_QuoteTranslation__c>([select Id,language__c, Name from TA_QuoteTranslation__c 
  where QuoteSetting__c =: quoteSettingList AND Language__c =: languageList AND English_Field_Name__c =: englishFieldNameList ]);



System.debug('*****list of existing quote translation'+quoteTranslationList );

/*if(quoteTranslationList.size() >0) {
for(TA_QuoteTranslation__c qtr :  Trigger.New){

            qtr.addError('Duplicate Record : Already there is a Quote Translation Record  for this Quote Settings with same English Field Name and Language');
         }
    }*/
  for(TA_QuoteTranslation__c qtr :  Trigger.New){
       System.debug('*****for loop');
    if(!quoteTranslationList.isEmpty()){
          System.debug('***condition true');
          qtr.addError('Duplicate Record : Already there is a Quote Translation Record  for this Quote Settings with same English Field Name and Language');

     }
  }   
}

if(Trigger.isUpdate) {

  List<TA_QuoteTranslation__c> quoteTranslationList = new List<TA_QuoteTranslation__c>([select Id,Language__c,Name from TA_QuoteTranslation__c 
  where QuoteSetting__c =: quoteSettingList AND Language__c =: languageList AND English_Field_Name__c =: englishFieldNameList and Id !=:translationId ]);

 
 for(TA_QuoteTranslation__c qtr :  Trigger.New){
     if(quoteTranslationList.size() >0) {
                 
             qtr.addError('Duplicate Record : Already there is a Quote Translation Record for this Quote Settings with same English Field Name and Language');
         }

    }

}

}
Catch(Exception e) {
System.debug('*****Exception occured'+e);

}

}