/**
 * @author  dbacher, salesforce.com
 * @date    1/22/19
 * @group   
 *
 * @description
 * Summary:      
 * Test Class:   
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 1/22/19      dbacher     
 */

public class TA_MQA_QuoteSettingWrapper {
    @AuraEnabled public Boolean isReadOnly {get; set;}
    @AuraEnabled public Boolean displayInLetter {get; set;}
    @AuraEnabled public Boolean visibleToUser {get; set;}
    @AuraEnabled public String databaseField {get; set;}
    @AuraEnabled public String fieldLabel {get; set;}
    @AuraEnabled public String fieldType {get; set;}
    @AuraEnabled public String fieldSubType {get; set;}
    @AuraEnabled public String borType {get; set;}
    @AuraEnabled public String borDefaultValue {get; set;}
    @AuraEnabled public String defaultPaymentTimeFrame {get; set;}
    @AuraEnabled public String availablePaymentTimeFrame {get; set;}
    @AuraEnabled public String value {get; set;}
    @AuraEnabled public Boolean overrideValue {get; set;}
    @AuraEnabled public Integer maxLength {get; set;}
    @AuraEnabled public List<String> englishChoice {get; set;}
    @AuraEnabled public List<String> translatedChoice {get; set;}
    @AuraEnabled public List<GC_Utility.PicklistOption> choices {get; set;}

    public TA_MQA_QuoteSettingWrapper() {
        englishChoice = new List<String>();
             translatedChoice = new List<String>();
    }

    public TA_MQA_QuoteSettingWrapper(TA_QuoteSetting__c quoteSetting,TA_QuoteTranslation__c qt) {
        this.isReadOnly = GC_Utility.isDealerPortalUser() && !quoteSetting.Override__c;
        this.displayInLetter = quoteSetting.Show_in_Quote_Letter__c;
        this.visibleToUser = GC_Utility.isDealerPortalUser() ? quoteSetting.Visible_to_Dealer__c : quoteSetting.Visible_To_Employee__c;
        this.databaseField = quoteSetting.Database_Field__c;
        this.fieldLabel = quoteSetting.English_Field_Name__c;
        this.fieldType = quoteSetting.Field_Type__c;
        this.overrideValue = quoteSetting.Override__c;
        this.borType = quoteSetting.BOR_Field_Type__c;
        this.borDefaultValue = quoteSetting.BOR_Default_Value__c;
        this.defaultPaymentTimeFrame = quoteSetting.Default_Payment_Time_Frame__c;
        this.availablePaymentTimeFrame = quoteSetting.Available_Payment_Time_Frame__c;
        this.maxLength = quoteSetting.Max_Length__c != null ? (Integer)quoteSetting.Max_Length__c : null;
        this.value = quoteSetting.Database_Field__c == 'AllowableLanguage' ? quoteSetting.TA_Allowed_Languages__c + ';' : quoteSetting.Default_Value__c;
        if(qt!=null)
        {
            if(string.isNotEmpty(qt.Translated_Choices__c)){
	        this.translatedChoice =qt.Translated_Choices__c.split(',');
        	}
            this.fieldLabel = String.isNotBlank(qt.Translated_Value__c) ? qt.Translated_Value__c: qt.Translated_Value__c;
        }
         
        if (String.isNotEmpty(quoteSetting.Choices__c)) {
            this.englishChoice =quoteSetting.Choices__c.split(',');
            this.choices = new List<GC_Utility.PicklistOption>();
            if(String.isNotBlank(this.value) && this.value.contains(',')){
                this.choices.add(new GC_Utility.PicklistOption('DEFAULT', String.format(System.Label.MQA_DefaultSelectOption, new List<String>{this.value})));
                this.value = 'DEFAULT';
            }
            for(Integer cnt=0;cnt<this.englishChoice.size();cnt++)
            {
                try{
                    if(this.translatedChoice !=null && this.translatedChoice[cnt] != null)
                        this.choices.add(new GC_Utility.PicklistOption(this.englishChoice[cnt], this.translatedChoice[cnt]));
                    else
                        this.choices.add(new GC_Utility.PicklistOption(this.englishChoice[cnt],this.englishChoice[cnt]));
                }catch(Exception e)
                {
                    this.choices.add(new GC_Utility.PicklistOption(this.englishChoice[cnt],this.englishChoice[cnt]));
                }
            }
        }
        
        // For Field Type 'Free Form – Amount or Percent', 'Free Form – Amount', 'Free Form – Percent',
        // clear all non-numeric . and , characters from the default value, and set the default subtype to Percent if a %
        // character appears in the default value -- data from the UI will be inputed as a number
        if (String.isNotBlank(quoteSetting.Field_Type__c) && quoteSetting.Field_Type__c.containsIgnoreCase('Free Form') && String.isNotBlank(quoteSetting.Default_Value__c)) {
            this.value = quoteSetting.Default_Value__c.replaceAll('[^0-9,.]', '');
            this.fieldSubType = quoteSetting.Default_Value__c.containsIgnoreCase('%') || quoteSetting.Field_Type__c.containsIgnoreCase('Free Form – Percent')
                    ? System.Label.MQA_Percent : System.Label.MQA_Amount;
        }
        else {
            if (quoteSetting.Field_Type__c == 'Free Form – Amount') {
                this.fieldSubType = System.Label.MQA_Amount;
            }
            else if  (quoteSetting.Field_Type__c == 'Free Form – Percent') {
                this.fieldSubType = System.Label.MQA_Percent ;
            }
        }
        if(qt!=null)
        {
            this.value = String.isNotBlank(qt.Default_Value__c) ? qt.Default_Value__c : this.value; //Userstory12861
        }
    }

}