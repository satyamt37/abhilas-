public with sharing class LabelTranslator {

public static String translate(String labelName, String language){
            Pagereference r = Page.LabelTranslatorPage;
            r.getParameters().put('label_lang', language);
            r.getParameters().put('label', labelName);  
            //String labelValue = r.getContent().toString();
            String labelValue = Test.isRunningTest() ? 'UNIT.TEST' : r.getContent().toString();
            return labelValue;
       }
       
       
}