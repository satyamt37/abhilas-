// Created by Santoshi for new prototype.
/*<!--
- @author  Perficient
- @date    17 Sep 2023
- @group 
-
- @description
- This Component is used for OCA CatCard Application Utils
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 13 JAN 2021     CAT FI Perficient(Santoshi Mishra)          Initial Creation 
-->*/
public with sharing class GC_OCA_CommonUtils {
    public static final string OCA_STATUS_PRELIMINARY_QUESTION = 'Preliminary Questions';
    public static final string CHECKBOX = 'checkbox';
    public static final string CURRENCY_TYPE = 'Currency';
    public static final string RADIO = 'radio';
    public static final string YES = 'Yes';
    public static final string NO = 'No';
    public static final string TRUE_VALUE = 'true';
    public static final string FALSE_VALUE = 'false';
    public static final string CATCARD_RT = 'Cat Card Record Type';
    public static final string RETAIL_RT = 'OCA Retail Record Type';
    public static final string DUAL_RT = 'OCA Dual Record Type';
    public static final string UNISON_ACCOUNT_RECORD_TYPE = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Unison_Customer_Account_Type').getRecordTypeId(); 
    public static final string PROSPECT_ACCOUNT_RECORD_TYPE = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Prospect_Account_Type').getRecordTypeId(); 
    public static final string OCA_OBJECT_NAME = 'Online_Credit_Application__c';
    public static final String CatCard = 'CatCard';
    public static final String Retail = 'retail';
    public static final String Dual = 'dual';
    public static final String Other = 'Other';

    public GC_OCA_CommonUtils() {

    }

    public static Sobject getOCAScreenSettings(String metadataAPIName, String ocaType, String screenName){
        // System.debug('metadataAPIName--'+ metadataAPIName);
        // System.debug('ocaType--'+ ocaType);
        // System.debug('screenName--'+ screenName);
        // System.debug('Portal_Country__c--'+ String.escapeSingleQuotes(GC_Utility.currentUser.Portal_Country__c));

        String portalCountry = GC_Utility.currentUser.Portal_Country__c;
        String escapedScreenName = String.escapeSingleQuotes(screenName);
        string strSOQL = 'SELECT ' + queryAllFields(String.escapeSingleQuotes(metadataAPIName));
        strSOQL  += ' FROM ' + String.escapeSingleQuotes(metadataAPIName);
        strSOQL  += ' WHERE Country_Code__c =: portalCountry ';
        strSOQL  += ' and Screen_Name__c = :escapedScreenName ';
        ocaType = String.escapeSingleQuotes(ocaType);
        system.debug('strSOQL in 31'+strSOQL);

            if(ocaType.containsIgnoreCase('catcard')){
                strSOQL += ' and CatCard__c =' + true;
            }
            else if(!ocaType.containsIgnoreCase('catcard'))
            {
                strSOQL += ' and OCA_Retail__c = true';
            }
            strSOQL += ' LIMIT 1';
            Sobject settings = database.query(String.escapeSingleQuotes(strSOQL));
            system.debug('setting in 35'+settings);
            return settings;
            
    }

    
        //Added by Navaneeth

        public static Sobject getOCAScreenSettingsDual(String metadataAPIName, String ocaType, String screenName, String userLocale){
            
            String escapedUserLocale = String.escapeSingleQuotes(userLocale);
            String escapedScreenName = String.escapeSingleQuotes(screenName);
            
            string strSOQL = 'SELECT ' + queryAllFields(metadataAPIName);
                strSOQL  += ' FROM ' + String.escapeSingleQuotes(metadataAPIName); 
                strSOQL  += ' WHERE Country_Code__c = :escapedUserLocale ' ;
                strSOQL  += ' and Screen_Name__c = :escapedScreenName '  ;

                system.debug('strSOQL in 31'+strSOQL);

                if(ocaType.containsIgnoreCase('catcard')){
                    strSOQL += ' and CatCard__c =' + true;
                }
                else if(!ocaType.containsIgnoreCase('catcard'))
                {
                    strSOQL += ' and OCA_Retail__c = true';
                }
                strSOQL += ' LIMIT 1';
                System.debug('Metadat query='+ strSOQL);
                Sobject settings = database.query(String.escapeSingleQuotes(strSOQL));
                system.debug('setting in 35'+settings);
                return settings;
                
        }
    
        public static List<Sobject> getOCAFieldSettings(String metadataAPIName, String parentId){
            String escapedParentid = String.escapeSingleQuotes(parentId);
            string strSOQL = 'SELECT ' + queryAllFields(String.escapeSingleQuotes(metadataAPIName));
                strSOQL  += ' FROM ' + String.escapeSingleQuotes(metadataAPIName);
                strSOQL  += ' WHERE Credit_App_Screen_Setting__c =:escapedParentid ' + ' order by Field_Sequence__c asc';
                List<Sobject> settings = database.query(String.escapeSingleQuotes(strSOQL));
                return settings;
        }
    
    public static List<Sobject> getOCAFieldSettingsbyRecordType(String metadataAPIName, String parentId, String recordType){
        string escapedParentId = String.escapeSingleQuotes(parentId);
        string strSOQL = 'SELECT ' + queryAllFields(String.escapeSingleQuotes(metadataAPIName));
        strSOQL  += ' FROM ' + String.escapeSingleQuotes(metadataAPIName);
        strSOQL  += ' WHERE Credit_App_Screen_Setting__c = :escapedParentId ' ;   
        if(recordType == CATCARD_RT) {
            strSOQL += ' AND Available_for_Catcard__c = true';
        } else if(recordType == RETAIL_RT) {
            strSOQL += ' AND Available_for_Retaii__c = true';
        }else if(recordType == DUAL_RT) {
            strSOQL += ' AND Available_for_Dual__c = true';
        }
        
        strSOQL += ' order by Field_Sequence__c asc';
        List<Sobject> queryResultResults = database.query(String.escapeSingleQuotes(strSOQL));
        return queryResultResults;
    }  
    
     /*
        Method Name: queryAllFields
        Description: This method is used to return all fields of sObject 
        Parameter  : sObject API Name
    */
    Public static string queryAllFields(String strObjectAPIName){
        DescribeSObjectResult describeResult = Schema.getGlobalDescribe().get(strObjectAPIName).getDescribe();
        List<String> fieldNames = new List<String>( describeResult.fields.getMap().keySet() );
        String queryFields = String.join( fieldNames, ',' );
        return queryFields;
    }// END OF METHOD - queryAllFields

    //Added by Ashwini K Get Industry list from country record.
    public static List <GC_OCA_Screen_Wrapper.SelectOption> getOCAIndustry(String countryName) {
        TA_Country__c settings = GC_Utility.getCountrySettings(countryName);
        // system.debug('>>>>> settings' + settings);
        // system.debug('>>>>> settings.OCA_Industry__c' + settings.OCA_Industry__c);
        List <GC_OCA_Screen_Wrapper.SelectOption> options = new List <GC_OCA_Screen_Wrapper.SelectOption>();
        if(settings!=null){
        String[] ple = settings.OCA_Industry__c.split(';');
        
        system.debug('ple ---'+ple);
        Integer i = 0;
        for (i = 0; i < ple.size(); i++)
            options.add(new GC_OCA_Screen_Wrapper.SelectOption(ple[i], ple[i]));      
            system.debug('options'+options);
            system.debug('@ getOCAIndustry >>> ' + options);
        return options;
        
        }
        return null;
  }

    /* START 66110: This is in use to get SubCIC */
    @AuraEnabled
    public static List <GC_OCA_Screen_Wrapper.SelectOption> getOCASubIndustry(String selectedIndustry) {
        List <GC_OCA_Screen_Wrapper.SelectOption> options = new List <GC_OCA_Screen_Wrapper.SelectOption>();
        if(selectedIndustry != null && selectedIndustry != ''){
            Map<Object,Map<String,String>> getDescriptions = getDependentPicklistValues(TA_Country__c.SubCIC__c);
            Map<String,String> descriptionList = getDescriptions.get(selectedIndustry);
            Set<String> keys = descriptionList.keySet();
            for(String key : keys){
                //Map<String, String> codeMap = new Map<String, String>();
                String optionLabel = key;
                String optionValue = descriptionList.get(key);
                options.add(new GC_OCA_Screen_Wrapper.SelectOption(optionValue,optionLabel));   
            }
        }
            if(options!=null){
                system.debug('@ getOCASubIndustry >>> ' + options);
                return options;
            }
            return null;
    }

    /* This is to get dependent picklist value from Country object */
    public static Map<Object,Map<String,String>> getDependentPicklistValues( Schema.sObjectField dependToken )
        {
            Schema.DescribeFieldResult depend = dependToken.getDescribe();
            Schema.sObjectField controlToken = depend.getController();
            if ( controlToken == null ) return null;
            Schema.DescribeFieldResult control = controlToken.getDescribe();
            List<Schema.PicklistEntry> controlEntries =
            (   control.getType() == Schema.DisplayType.Boolean
            ?   null
            :   control.getPicklistValues()
            );
        
            String base64map = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
            
            Map<Object,Map<String,String>> dependentPicklistValues = new Map<Object,Map<String,String>>();
            for ( Schema.PicklistEntry entry : depend.getPicklistValues() ) if ( entry.isActive() )
            {
                List<String> base64chars =
                    String.valueOf
                    (   ((Map<String,Object>) JSON.deserializeUntyped( JSON.serialize( entry ) )).get( 'validFor' )
                    ).split( '' );
                for ( Integer index = 0; index < (controlEntries != null ? controlEntries.size() : 2); index++ )
                {
                    Object controlValue =
                    (   controlEntries == null
                    ?   (Object) (index == 1)
                    :   (Object) (controlEntries[ index ].isActive() ? controlEntries[ index ].getLabel(): null)
                    );
                    Integer bitIndex = index / 6, bitShift = 5 - Math.mod( index, 6 );
                    if  (   controlValue == null
                        ||  (base64map.indexOf( base64chars[ bitIndex ] ) & (1 << bitShift)) == 0
                        ) continue;
                    if ( !dependentPicklistValues.containsKey( controlValue ) )
                    {
                        dependentPicklistValues.put( controlValue, new Map<String,String>() );
                    }
                    
                    dependentPicklistValues.get( controlValue ).put(entry.getLabel(),entry.getValue());
                }
            }
            
            return dependentPicklistValues;
        }
        
    /* END 66110: This is in use to get SubCIC */
    // Added by Ashwini K to Get Business types for OCA for given country 
    public static List <GC_OCA_Screen_Wrapper.SelectOption> getBusinessTypes(String countryName) {  
        List<OCA_Preliminary_Questions_Business_Type__mdt> businessTypes = GC_OnlineCreditAppController.getOCABusinessTypeSettings(true);  

        List<GC_OCA_Screen_Wrapper.SelectOption> options = new List<GC_OCA_Screen_Wrapper.SelectOption>();
        for(OCA_Preliminary_Questions_Business_Type__mdt picklistItem : businessTypes){ 
            options.add(new GC_OCA_Screen_Wrapper.SelectOption(picklistItem.Business_Type__c,picklistItem.Business_Type__c));
        }
        return options;
    }
    
    // Added by Navaneeth to Get Business types for OCA for given country by RT
    public static List <GC_OCA_Screen_Wrapper.SelectOption> getBusinessTypesByRecordType(String recordType, List<Credit_App_Detail__mdt> fieldSettings) {    
        List<String> picklistLabels = new List<String>();
        for(Credit_App_Detail__mdt cad: fieldSettings) {
            if(cad.picklist_options__c != null && cad.Field_Api_Name__c == 'Business_Type__c' && cad.picklist_options__c != null) {
                picklistLabels = cad.picklist_options__c.split(',');
            }
        }
        
        List<GC_OCA_Screen_Wrapper.SelectOption> options = new List<GC_OCA_Screen_Wrapper.SelectOption>();
        for(String picklistItem : picklistLabels){ 
            options.add(new GC_OCA_Screen_Wrapper.SelectOption(System.Label.get('', picklistItem),System.Label.get('', picklistItem)));
            //options.add(new GC_OCA_Screen_Wrapper.SelectOption(picklistItem,picklistItem));
        }
        System.debug(options);
        return options;
    }

    // Added by Ashwini K to Get Country list for OCA 
    public static List <GC_OCA_Screen_Wrapper.SelectOption> getOCACountryList(String countryName) {
        List<GC_OCA_Screen_Wrapper.SelectOption> options = new List<GC_OCA_Screen_Wrapper.SelectOption>();
        Schema.DescribeFieldResult fieldResult = Contact.Country_of_Residence_Global_Picklist__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();

        for (Schema.PicklistEntry p : ple) {
            options.add(new GC_OCA_Screen_Wrapper.SelectOption(p.getValue(), p.getLabel()));
        }

        return options;
    }

    // Added by Ashwini K to Get State list for OCA 
    public static List <State_or_Territory__c> getOCAStateList(String countryName) {
        list <State_or_Territory__c> stateList = [select Name, Abbreviation__c FROM State_or_Territory__c 
                                                      where Country__r.Country_Code__c =: countryName 
                                                      ORDER BY Name];
        return stateList;
    }


    // Added by Ashwini K to Get any picklist options from certain custom field picklist  - just pass field name & obj name
    public static List<GC_OCA_Screen_Wrapper.SelectOption> getPicklistValues(String objectApiName, String fieldApiName) {
        List<GC_OCA_Screen_Wrapper.SelectOption> picklistValues = new List<GC_OCA_Screen_Wrapper.SelectOption>();
        
        // Retrieve the field describe result
        Schema.DescribeFieldResult fieldResult = Schema.getGlobalDescribe()
            .get(objectApiName).getDescribe().fields.getMap().get(fieldApiName).getDescribe();
        
        // Check if the field is of picklist type
        if (fieldResult.getType() == Schema.DisplayType.Picklist) {
            Schema.PicklistEntry[] entries = fieldResult.getPicklistValues();
            for (Schema.PicklistEntry entry : entries) {
                picklistValues.add(new GC_OCA_Screen_Wrapper.SelectOption(entry.getValue(), entry.getLabel()));
            }
        }
        
        return picklistValues;
    }

    public static Object sanitizeValueRetrieved(GC_OCA_Screen_Wrapper.FieldData details){
        System.debug('check value sanitize--'+details.type+'----'+details.fieldApiName);
        if(!String.isblank(details.fieldValue)) {
            if(details.type.equalsIgnoreCase(CHECKBOX)){
               return Boolean.valueOf(details.fieldValue); 
            } 
            else if(details.type.equalsIgnoreCase(CURRENCY_TYPE) && details.fieldValue != null){
                return Decimal.valueOf(details.fieldValue); 
            }else if(details.type.equalsIgnoreCase(RADIO)){
                if(!String.isblank(details.fieldDataType) && details.fieldDataType == CHECKBOX){
                    if(details.fieldValue.containsIgnoreCase(TRUE_VALUE)){
                        return YES;
                    } else  if(details.fieldValue.containsIgnoreCase(FALSE_VALUE)){
                        return NO;
                    } else {
                       return null;
                    }
                }
                else {
                    return details.fieldValue; 
                }
                
            }
            else if(!String.isblank(details.fieldDataType) && details.fieldDataType.equalsIgnoreCase(CURRENCY_TYPE) && details.isOther != true && isNumeric(details.fieldValue) && (details.fieldValue != null || details.fieldValue != '')){
                return Decimal.valueOf(details.fieldValue);
            }
            else {
               return details.fieldValue; 
            }
       }
       return null;
        
    }

    public static Object sanitizeValue(GC_OCA_Screen_Wrapper.FieldData details){
        System.debug('check value sanitize--'+details.type+'----'+details.fieldApiName);
        System.debug('check value sanitize123--'+details.fieldDataType+'----'+details.fieldDataType);
        if(!String.isblank(details.fieldValue)) {
            if(details.type.equalsIgnoreCase(CHECKBOX)){
               return Boolean.valueOf(details.fieldValue); 
            } 
            else if(details.type.equalsIgnoreCase(CURRENCY_TYPE) && details.fieldValue != null){
                return Decimal.valueOf(details.fieldValue); 
            }else if(details.type.equalsIgnoreCase(RADIO)){
                if(!String.isblank(details.fieldDataType) && details.fieldDataType == CHECKBOX){
                    if(details.fieldValue.containsIgnoreCase(YES)){
                        return true;
                    } else  if(details.fieldValue.containsIgnoreCase(NO)){
                        return false;
                    } else {
                       return null;
                    }
                }
                else {
                    return details.fieldValue; 
                }
                
            }
            //else if(!String.isblank(details.fieldDataType) && details.fieldDataType.equalsIgnoreCase(CURRENCY_TYPE)){
               // return Decimal.valueOf(details.fieldValue);
               else if(!String.isblank(details.fieldDataType) && details.fieldDataType.equalsIgnoreCase(CURRENCY_TYPE) && details.isOther != true && isNumeric(details.fieldValue) && (details.fieldValue != null || details.fieldValue != '')){
                return Decimal.valueOf(details.fieldValue);
            }
            else {
               return details.fieldValue; 
            }
       }
       return null;
        
    }

    public static String sanitizeFieldAPIName(GC_OCA_Screen_Wrapper.FieldData details){
      
        if(!String.isblank(details.fieldApiName)) {
            System.debug('check field Api name--'+details.fieldApiName);
           if(details.fieldApiName.contains('.')){
            String tempText = details.fieldApiName.replace('.',';');
             List<String> splitParentField= tempText.split(';');
             if(!splitParentField.isEmpty() && splitParentField.size()>=2){
                return splitParentField[1];
             }
           } else {
            return details.fieldApiName;
           }
       }
       return details.fieldApiName;
        
    }

// Added by Ashwini K to fetch OCA URLs from custom settings
    @AuraEnabled
    public static ocaUrlResult getOCAUrl() {
        String sitePrefix = Site.getPathPrefix(); // Added by SM for path prefix
        System.debug('sitePrefix--'+sitePrefix);
        ocaUrlResult result = new ocaUrlResult();
        result.retailOCA = !String.isblank(sitePrefix)? sitePrefix + GP_Properties__c.getInstance('GC_OCA_Retail_App_URL').Long_Value__c : GP_Properties__c.getInstance('GC_OCA_Retail_App_URL').Long_Value__c;
        result.catCardOCA = !String.isblank(sitePrefix)? sitePrefix + GP_Properties__c.getInstance('GC_OCA_CatCard_App_URL').Long_Value__c :  GP_Properties__c.getInstance('GC_OCA_CatCard_App_URL').Long_Value__c;
        result.dualOCA = !String.isblank(sitePrefix)? sitePrefix + GP_Properties__c.getInstance('GC_OCA_Dual_App_URL').Long_Value__c : GP_Properties__c.getInstance('GC_OCA_Dual_App_URL').Long_Value__c ;
        return result;
    }

    // Added by harshdeep to redirect the users to application based on tile selection for AU US: 75729
     @AuraEnabled
    public static ocaUrlResult getAUOCAUrl() {
        String sitePrefix = Site.getPathPrefix(); // Added by SM for path prefix
        //System.debug('sitePrefix--'+sitePrefix);
        ocaUrlResult result = new ocaUrlResult();
        result.equipmentOCA = (!String.isBlank(sitePrefix) ? sitePrefix + GP_Properties__c.getInstance('GC_OCA_Dual_App_URL').Long_Value__c : GP_Properties__c.getInstance('GC_OCA_Dual_App_URL').Long_Value__c) + '&tile=equipment';
        result.workToolOCA = (!String.isBlank(sitePrefix) ? sitePrefix + GP_Properties__c.getInstance('GC_OCA_Dual_App_URL').Long_Value__c : GP_Properties__c.getInstance('GC_OCA_Dual_App_URL').Long_Value__c) + '&tile=worktool';
        result.partServiceOCA = (!String.isBlank(sitePrefix) ? sitePrefix + GP_Properties__c.getInstance('GC_OCA_Dual_App_URL').Long_Value__c : GP_Properties__c.getInstance('GC_OCA_Dual_App_URL').Long_Value__c) + '&tile=partservice';
        result.equipmentWorkOCA = (!String.isBlank(sitePrefix) ? sitePrefix + GP_Properties__c.getInstance('GC_OCA_Dual_App_URL').Long_Value__c : GP_Properties__c.getInstance('GC_OCA_Dual_App_URL').Long_Value__c) + '&tile=equipmentwork';   
        result.partWorkOCA = (!String.isBlank(sitePrefix) ? sitePrefix + GP_Properties__c.getInstance('GC_OCA_Dual_App_URL').Long_Value__c : GP_Properties__c.getInstance('GC_OCA_Dual_App_URL').Long_Value__c) + '&tile=partwork';      
        result.equipmentPartOCA = (!String.isBlank(sitePrefix) ? sitePrefix + GP_Properties__c.getInstance('GC_OCA_Dual_App_URL').Long_Value__c : GP_Properties__c.getInstance('GC_OCA_Dual_App_URL').Long_Value__c) + '&tile=equipmentpart';      
        result.allOCA = (!String.isBlank(sitePrefix) ? sitePrefix + GP_Properties__c.getInstance('GC_OCA_Dual_App_URL').Long_Value__c : GP_Properties__c.getInstance('GC_OCA_Dual_App_URL').Long_Value__c) + '&tile=equipmentpartwork';      
        return result;
    }
    
	@AuraEnabled
    public static ocaUrlResult getUSOCAUrl() {
        String sitePrefix = Site.getPathPrefix(); 
        ocaUrlResult result = new ocaUrlResult();
        result.equipmentOCA             = (!String.isblank(sitePrefix)? sitePrefix + GP_Properties__c.getInstance('GC_OCA_Retail_App_URL').Long_Value__c : GP_Properties__c.getInstance('GC_OCA_Retail_App_URL').Long_Value__c) + '&tile=equipment';
	    result.partServiceOCA           = (!String.isblank(sitePrefix)? sitePrefix + GP_Properties__c.getInstance('GC_OCA_CatCard_App_URL').Long_Value__c :  GP_Properties__c.getInstance('GC_OCA_CatCard_App_URL').Long_Value__c) + '&tile=partservice';  		
	    result.workToolOCA              = (!String.isblank(sitePrefix)? sitePrefix + GP_Properties__c.getInstance('GC_OCA_CatCard_App_URL').Long_Value__c :  GP_Properties__c.getInstance('GC_OCA_CatCard_App_URL').Long_Value__c) + '&tile=worktool';     	
	    result.rentalOCA                = (!String.isblank(sitePrefix)? sitePrefix + GP_Properties__c.getInstance('GC_OCA_CatCard_App_URL').Long_Value__c :  GP_Properties__c.getInstance('GC_OCA_CatCard_App_URL').Long_Value__c) + '&tile=rental';     	
	    result.allOCA		            = (!String.isblank(sitePrefix)? sitePrefix + GP_Properties__c.getInstance('GC_OCA_Dual_App_URL').Long_Value__c : GP_Properties__c.getInstance('GC_OCA_Dual_App_URL').Long_Value__c) + '&tile=equipmentpartworkrental';
	    result.equipmentPartOCA    	    = (!String.isblank(sitePrefix)? sitePrefix + GP_Properties__c.getInstance('GC_OCA_Dual_App_URL').Long_Value__c : GP_Properties__c.getInstance('GC_OCA_Dual_App_URL').Long_Value__c) + '&tile=equipmentpart';
	    result.equipmentWorkOCA     	= (!String.isblank(sitePrefix)? sitePrefix + GP_Properties__c.getInstance('GC_OCA_Dual_App_URL').Long_Value__c : GP_Properties__c.getInstance('GC_OCA_Dual_App_URL').Long_Value__c) + '&tile=equipmentwork';
	    result.equipmentRentalOCA   	= (!String.isblank(sitePrefix)? sitePrefix + GP_Properties__c.getInstance('GC_OCA_Dual_App_URL').Long_Value__c : GP_Properties__c.getInstance('GC_OCA_Dual_App_URL').Long_Value__c) + '&tile=equipmentrental';
	    result.equipmentPartWorkOCA 	= (!String.isblank(sitePrefix)? sitePrefix + GP_Properties__c.getInstance('GC_OCA_Dual_App_URL').Long_Value__c : GP_Properties__c.getInstance('GC_OCA_Dual_App_URL').Long_Value__c) + '&tile=equipmentpartwork';
	    result.equipmentPartRentalOCA 	= (!String.isblank(sitePrefix)? sitePrefix + GP_Properties__c.getInstance('GC_OCA_Dual_App_URL').Long_Value__c : GP_Properties__c.getInstance('GC_OCA_Dual_App_URL').Long_Value__c) + '&tile=equipmentpartrental';
	    result.equipmentWorkRentalOCA	= (!String.isblank(sitePrefix)? sitePrefix + GP_Properties__c.getInstance('GC_OCA_Dual_App_URL').Long_Value__c : GP_Properties__c.getInstance('GC_OCA_Dual_App_URL').Long_Value__c) + '&tile=equipmentworkrental';
	    result.partWorkOCA              = (!String.isblank(sitePrefix)? sitePrefix + GP_Properties__c.getInstance('GC_OCA_CatCard_App_URL').Long_Value__c :  GP_Properties__c.getInstance('GC_OCA_CatCard_App_URL').Long_Value__c) + '&tile=partwork';
	    result.partRentalOCA			= (!String.isblank(sitePrefix)? sitePrefix + GP_Properties__c.getInstance('GC_OCA_CatCard_App_URL').Long_Value__c :  GP_Properties__c.getInstance('GC_OCA_CatCard_App_URL').Long_Value__c) + '&tile=partrental';
	    result.partWorkRentalOCA		= (!String.isblank(sitePrefix)? sitePrefix + GP_Properties__c.getInstance('GC_OCA_CatCard_App_URL').Long_Value__c :  GP_Properties__c.getInstance('GC_OCA_CatCard_App_URL').Long_Value__c) + '&tile=partworkrental';
	    result.workRentalOCA			= (!String.isblank(sitePrefix)? sitePrefix + GP_Properties__c.getInstance('GC_OCA_CatCard_App_URL').Long_Value__c :  GP_Properties__c.getInstance('GC_OCA_CatCard_App_URL').Long_Value__c) + '&tile=workrental';
        return result;
    }
    
    public class ocaUrlResult {
        @AuraEnabled
        public String retailOCA { get; set; }
    
        @AuraEnabled
        public String catCardOCA { get; set; }

        @AuraEnabled
        public String dualOCA { get; set; }

         @AuraEnabled
        public String equipmentOCA { get; set; }

         @AuraEnabled
        public String workToolOCA { get; set; }

         @AuraEnabled
        public String partServiceOCA { get; set; }

        @AuraEnabled
        public String partWorkOCA { get; set; }

        @AuraEnabled
        public String equipmentPartOCA { get; set; }

        @AuraEnabled
        public String equipmentWorkOCA { get; set; }

        @AuraEnabled
        public String allOCA { get; set; }
   		
         @AuraEnabled
        public String equipmentRentalOCA { get; set; }

        @AuraEnabled
        public String equipmentPartWorkOCA { get; set; }

        @AuraEnabled
        public String equipmentPartRentalOCA { get; set; }

        @AuraEnabled
        public String equipmentWorkRentalOCA { get; set; }

        @AuraEnabled
        public String partRentalOCA { get; set; }

        @AuraEnabled
        public String partWorkRentalOCA { get; set; }

        @AuraEnabled
        public String workRentalOCA { get; set; }

        @AuraEnabled
        public String rentalOCA { get; set; }
    }

    public static Boolean isNumeric(String s){
        Boolean ReturnValue;
        try{
            Decimal.valueOf(s);
            ReturnValue = TRUE; 
        } catch (Exception e) {
            ReturnValue = FALSE;
        }
        return ReturnValue;
    }

    @AuraEnabled
    public static List<AccountContactRelation> getUserAccountList(){
        List<AccountContactRelation> acrList = new  List<AccountContactRelation>();
        List<String> recordTypeIds = new List<String>{UNISON_ACCOUNT_RECORD_TYPE};
        try {
            User currentUser =  GC_Utility.currentUser;
            acrList =  [SELECT Id,AccountId, Account.Name, Account.RecordTypeId
                            FROM AccountContactRelation 
                            WHERE ContactId =:currentUser.ContactId and Account.RecordTypeId IN : recordTypeIds WITH USER_MODE];

        } catch (Exception e) {
           system.debug('erroMessages'+e.getMessage());
        }
        return (acrList.size() >= 1) ? acrList : new List<AccountContactRelation>();
    }
// all below code is for showing popup to select dealer and create new oca
    @AuraEnabled
    public static void getSelectedAccount(string selectedAccount,string recordType){
       GC_OCA_DetailController.OCAInformationWrapper responseWrapper = createOCA(selectedAccount,recordType);
    }

    @AuraEnabled
    public static Boolean getAccountModelCountrySetting() {
        TA_Country__c taCountry = GC_Utility.getCountrySettings();  
        return taCountry.Enable_Dealer_Account_Model__c;
    }
    // Retrieves the current user's country  for 64213 story 
   @AuraEnabled
   public static String getCurrentUserCountry() {
        return GC_Utility.currentUser?.Portal_Country__c;
   }

    
    public static GC_OCA_DetailController.OCAInformationWrapper createOCA(string selectedAccount, String recordTypeName){
        //system.debug('Cart ID in OnlineCredit App class' + cartId);
        GC_OCA_DetailController.OCAInformationWrapper responseWrapper = new GC_OCA_DetailController.OCAInformationWrapper();
        User currentUser = GetUserByID(Userinfo.getUserId());
        User  userRec = [select id,Portal_Locale__c  from User where id =:currentUser.Id  WITH USER_MODE ]; //user mode added (Security changes)
        Account userAccount = new Account();
        Id accountIdToQuery = (String.isNotBlank(selectedAccount) && selectedAccount != Other) ? Id.valueOf(selectedAccount):currentUser.Contact.AccountId;

        // Added 'Sub_CIC_Code__c' in below query for Bug 80014
        userAccount = [
            SELECT Id, Name, Cust_DBA__C, Account_Country__c, Billing_Country_OCA__c, Cust_Business_Start_Date__c,ShippingState,ShippingPostalCode,
            Registry_ID__c, ShippingCountry,Customer_Classification__c, Description, OCA_Industry__c,ShippingStreet,ShippingCity,Sub_CIC_Code__c,
           Account_AR_Address__c, BillingStreet, BillingCity, BillingState, BillingPostalCode,BillingCountry, BillingLatitude, BillingLongitude
         FROM Account 
                WHERE Id = :accountIdToQuery WITH USER_MODE
            ];
       // }
        contact currentContact = [select id, MailingCountry,Portal_Locale__c from contact where id =: currentUser.ContactId WITH USER_MODE]; //user mode added (Security changes)
      //  System.debug('locale 2='+currentContact.Portal_Locale__c);
        // update currentContact;
        currentContact.Portal_Locale__c = String.isNotBlank(currentUser.Contact.Portal_Locale__c) ? currentUser.Contact.Portal_Locale__c : userRec.Portal_Locale__c;
        if(userAccount.Account_Country__c != ''  && userAccount.Account_Country__c != null){
        if(Schema.sObjectType.Contact.fields.MailingCountry.isAccessible()) currentContact.MailingCountry = userAccount.Account_Country__c;
        }else{
            currentContact.MailingCountry = userAccount.Billing_Country_OCA__c;
         }
        Sobject cont = GC_OCA_ApplicantInformation_SytemContext.executeDML(currentContact, false,false,true);

        
        //initializing new oca
        Online_Credit_Application__c newocaApplication = new Online_Credit_Application__c();
        newocaApplication.Dual_Design_OCA__c = true; // need to revisit here
        newocaApplication.Business_Contact__c = currentUser.ContactId;
        newocaApplication.OCA_Locale__c = String.isNotBlank(currentUser.Contact.Portal_Locale__c) ? currentUser.Contact.Portal_Locale__c : userRec.Portal_Locale__c;
        newocaApplication.recordtypeId = getRecTypeId(recordTypeName);     
        newocaApplication.Last_Saved_Step__c = OCA_STATUS_PRELIMINARY_QUESTION;
     //   System.debug('current  account'+selectedAccount);

        //checking if user selected Account  assign it to account of oca or else create new prospectAccount
        if(selectedAccount != null && selectedAccount !='' && selectedAccount != Other ){
            Id accId = Id.valueOf(selectedAccount);
            //Account accRec = new Account(Id=accId);
            newocaApplication.Account__c = userAccount.Id;
            newocaApplication.Account__r = userAccount;
            newocaApplication.Existing_Account__c = true;
            newocaApplication.Retail_Account__c = accId;
            //System.debug('current  account414'+selectedAccount);
            if(recordTypeName != 'retail'){
                newocaApplication = GC_OCA_Utils.processAccountUpdate(newocaApplication);
            }
            //newocaApplication = GC_OCA_Utils.processAccountUpdate(newocaApplication);
            //System.debug('current  account'+newocaApplication.Account__c);
        }else if(selectedAccount == null || selectedAccount =='' || selectedAccount == Other ) {
            newocaApplication.Existing_Account__c = false;
            newocaApplication.Account__c = userAccount.Id;

         //   System.debug('current  account423'+selectedAccount);
            newocaApplication.Account__r = userAccount;
         //   System.debug('current  account425'+newocaApplication.Account__r);

            if(recordTypeName == Dual){
            newocaApplication = GC_OCA_Utils.processAccountUpdate(newocaApplication);
            newocaApplication.Retail_Account__c = GC_OCA_Utils.proccessAccountFlowDual(newocaApplication);
            newocaApplication.Account__r = newocaApplication.Account__r;

            }else
             if(recordTypeName == Retail){
             newocaApplication.Retail_Account__c = GC_OCA_Utils.proccessAccountFlowDual(newocaApplication);
             Account acc = new Account(id=newocaApplication.Retail_Account__c);
              newocaApplication.Account__c = acc.Id;
             newocaApplication.Account__r = acc; 

            }
            else{
                newocaApplication = GC_OCA_Utils.processAccountUpdate(newocaApplication);
                 newocaApplication.Retail_Account__c = newocaApplication.Account__c;

            }
        }
         List<Online_Credit_Application__c> newocaApplicationList = new List<Online_Credit_Application__c>{ newocaApplication };
          SObjectAccessDecision securityDecisionInsert = Security.stripInaccessible(AccessType.CREATABLE, newocaApplicationList);
          insert securityDecisionInsert.getRecords(); //changes end
     //   insert newocaApplication;  
        Sobject accR = GC_OCA_ApplicantInformation_SytemContext.executeDML(newocaApplication.Account__r, false,false,true);
        responseWrapper.oca = newocaApplication;
        return responseWrapper;
    }

     private static String getRecTypeId (String recordTypeName){
        String rectypeId = '';
        if(recordTypeName.equalsIgnoreCase(CatCard)){
            rectypeId = GC_CA_DomainLayer.getSobjectsRecordtypeId(OCA_OBJECT_NAME,CATCARD_RT);
         } else if(recordTypeName.equalsIgnoreCase(Dual)){
            rectypeId = GC_CA_DomainLayer.getSobjectsRecordtypeId(OCA_OBJECT_NAME,DUAL_RT);

         } else {
            rectypeId = GC_CA_DomainLayer.getSobjectsRecordtypeId(OCA_OBJECT_NAME,RETAIL_RT);
         }

         return rectypeId;
     }
         public static User GetUserByID(ID userID){
    
            User theUser = [
                    SELECT Id, ContactId, Contact.FirstName, Contact.LastName, Contact.Title, Contact.Email,
                            Contact.Phone, Contact.Fax, Contact.Account.RecordType.Name,
                            Contact.AccountId, Contact.Account.Industry, Contact.Account.Cust_Business_Start_Date__c,
                            Contact.Account.State_Incorporated__c,Contact.Account.Country_of_incorporation__c, Contact.Account.ShippingCountry, Contact.Account.ShippingStreet,
                            Contact.Account.ShippingCity, Contact.Account.ShippingState, Contact.Account.ShippingPostalCode,
                            Contact.Account.Shipping_County__c, Contact.Account.BillingCountry, Contact.Account.BillingStreet,Contact.Account.Registry_ID__c,
                            Contact.Account.BillingCity, Contact.Account.BillingState, Contact.Account.BillingPostalCode, Contact.Account.Billing_Country_OCA__c,
                            Contact.Account.Billing_County__c, Contact.Account.Name, Contact.Account.Doing_Business_As_if_any__c,
                            Contact.Account.Description, Contact.Account.Business_Type__c, Contact.Account.Customer_Classification__c, Contact.Account.Cust_DBA__c,
                            Contact.Account.CIC_Code__c, Contact.Account.OCA_Industry__c, Contact.Portal_Locale__c
                    FROM User
                    WHERE Id = :userID WITH USER_MODE
            ];
    
            return theUser;
         }

    //Added By ashwini K to get the setup of tiles display for landing page
    @AuraEnabled(cacheable=true)
    public static List<RecordTypeWrapper> getSupportedRecordTypes(String screenName,String ocaType) {
        List<RecordTypeWrapper> resultList = new List<RecordTypeWrapper>();
        User currentUser =  GC_Utility.currentUser;
        String supportedRecordTypes = GC_Utility.getCountrySettings(currentUser.Portal_Country__c).OCA_Supported_Record_Types__c;
        Credit_App_Screen_Setting__mdt screenSettings = 
        (Credit_App_Screen_Setting__mdt)GC_OCA_CommonUtils.getOCAScreenSettings('Credit_App_Screen_Setting__mdt', ocaType, screenName);
        System.debug('screenSettings -- ' + screenSettings);
        String recordType;
        List<String> supportedTiles = new List<String>();
        if (String.isNotBlank(supportedRecordTypes)) {
            supportedTiles = supportedRecordTypes.split(';');
        } 
        // Query field settings
        List<Credit_App_Detail__mdt> fieldSettings = (List<Credit_App_Detail__mdt>) 
            GC_OCA_CommonUtils.getOCAFieldSettingsbyRecordType('Credit_App_Detail__mdt', screenSettings.Id, '');
            System.debug('screenSettings -- ' + fieldSettings);

            // Fetch the static resource metadata
            StaticResource staticResource = [
                SELECT Name, SystemModstamp
                FROM StaticResource
                WHERE Name = 'GC_OCA_Images' WITH USER_MODE
                LIMIT 1 
            ];

            // Get the versioned timestamp from the SystemModstamp
            Long version = ((DateTime)staticResource.get('SystemModstamp')).getTime();

            // Building the full path to the resource 
            String pathPrefix = Site.getPathPrefix().removeEnd('/s');
        	//System.debug('check pathPrefix ='+ pathPrefix);
            String staticPath = pathPrefix + '/resource/' + version + '/' + staticResource.Name + '/images/';
            //String staticPath = '/mycatfinancial/resource/' + version + '/' + staticResource.Name + '/images/';
            Integer seqNumber = 0;

            if(!fieldSettings.isEmpty()){
                for (Credit_App_Detail__mdt fieldSetting : fieldSettings) {
                    RecordTypeWrapper wrapper = new RecordTypeWrapper();
                    wrapper.isRetail = supportedTiles.contains('Retail');
                    wrapper.isCatCard = supportedTiles.contains('CatCard');
                    wrapper.isDual = supportedTiles.contains('Dual');
                    wrapper.retailImageUrl = String.isNotBlank(fieldSetting.Retail_Image_File__c) ? staticPath + fieldSetting.Retail_Image_File__c : null;
                    wrapper.catCardImageUrl = String.isNotBlank(fieldSetting.Cat_Card_Image_File__c) ? staticPath + fieldSetting.Cat_Card_Image_File__c : null;
                    wrapper.dualImageUrl = String.isNotBlank(fieldSetting.Dual_Image_File__c) ? staticPath + fieldSetting.Dual_Image_File__c : null;
                    wrapper.catLogoUrl = String.isNotBlank(fieldSetting.Cat_Logo_File__c) ? staticPath + fieldSetting.Cat_Logo_File__c : null;
                    wrapper.equipmentLogoUrl = String.isNotBlank(fieldSetting.Equipment_Logo_File__c) ? staticPath + fieldSetting.Equipment_Logo_File__c : null;
                    wrapper.partsServicesLogoUrl = String.isNotBlank(fieldSetting.Parts_Services_Logo_File__c) ? staticPath + fieldSetting.Parts_Services_Logo_File__c : null;
                    wrapper.workToolUrl = String.isNotBlank(fieldSetting.Work_Tool_Logo_File__c) ? staticPath + fieldSetting.Work_Tool_Logo_File__c : null;
                    wrapper.rentalUrl = String.isNotBlank(fieldSetting.Rental_Logo_File__c) ? staticPath + fieldSetting.Rental_Logo_File__c : null;
                    wrapper.displayTypeSection = fieldSetting.Display_Type_Section__c;
                    wrapper.displayTypeHeader = fieldSetting.Display_Type_Header__c;
                    wrapper.displayTypeSubHeader = fieldSetting.Display_Type_Sub_Header__c;
                    wrapper.displayTextLabel = fieldSetting.is_HTML_Label__c;
                    wrapper.recordTypeDevName = fieldSetting.DeveloperName;
                    wrapper.customLabel = System.Label.get(null, fieldSetting.Field_Label_Name__c, currentUser.Portal_Locale__c);
                    wrapper.hasRetailAndCatCardImages = String.isNotBlank(wrapper.retailImageUrl) && String.isNotBlank(wrapper.catCardImageUrl);
                    wrapper.hasCatLogoImage = String.isNotBlank(wrapper.catLogoUrl);
                    wrapper.hasequipmentLogoImage = String.isNotBlank(wrapper.equipmentLogoUrl);
                    wrapper.hasPartsServicesLogoImage = String.isNotBlank(wrapper.partsServicesLogoUrl);
                    wrapper.hasWorkToolsLogoImage = String.isNotBlank(wrapper.workToolUrl);
                    wrapper.hasRentalLogoImage = String.isNotBlank(wrapper.rentalUrl);
                    wrapper.displaySequence = Integer.valueof(fieldSetting.Field_Sequence__c)-1;
                    wrapper.fieldSequence = seqNumber++;
                    wrapper.availableForRetail = fieldSetting.Available_for_Retaii__c;
                    wrapper.availableForDual= fieldSetting.Available_for_Dual__c;
                    wrapper.availableForCatCard= fieldSetting.Available_for_CatCard__c;
                    wrapper.displayButton = String.isNotBlank(fieldSetting.Button_Name__c);
                    wrapper.productTypeAU = fieldSetting.Product_Type_AU__c;
                    wrapper.showSelectAll = fieldSetting.Show_Select_All__c; 
                    wrapper.showSelectAllTooltip = fieldSetting.Show_Select_All_Tooltip__c;                   
                    wrapper.selectAllTooltipText = fieldSetting.Show_Select_All_Tooltip_Text__c;

                    // if supportedRecordTypes are empty at country level then all 3 tile will displayed
                    // if (String.isEmpty(supportedRecordTypes)) {
                    //     wrapper.isRetail = true;
                    //     wrapper.isCatCard = true;
                    //     wrapper.isDual = true;
                    //     wrapper.availableForRetail = true;
                    //     wrapper.availableForDual= true;
                    //     wrapper.availableForCatCard= true;
                    //     wrapper.hasRetailAndCatCardImages = true;
                    // }
                    resultList.add(wrapper);
                }
            }


        return resultList;
    }
        
        
    
        public class RecordTypeWrapper {
            @AuraEnabled 
            public Boolean isRetail { get; set; }
            @AuraEnabled 
            public Boolean isCatCard { get; set; }
            @AuraEnabled 
            public Boolean isDual { get; set; }
            @AuraEnabled 
            public Boolean displayTypeSection { get; set; }
            @AuraEnabled 
            public Boolean displayTypeHeader { get; set; }
            @AuraEnabled 
            public Boolean displayTypeSubHeader { get; set; }
            @AuraEnabled 
            public Boolean displayTextLabel { get; set; }
            @AuraEnabled 
            public String retailImageUrl { get; set; }
            @AuraEnabled 
            public String catCardImageUrl { get; set; }
            @AuraEnabled 
            public String dualImageUrl { get; set; }
            @AuraEnabled 
            public String catLogoUrl { get; set; }
            @AuraEnabled 
            public String equipmentLogoUrl { get; set; }
            @AuraEnabled 
            public String partsServicesLogoUrl { get; set; }
            @AuraEnabled 
            public String workToolUrl { get; set; }
            @AuraEnabled 
            public String rentalUrl { get; set; }
            @AuraEnabled 
            public String recordTypeDevName { get; set; }
            @AuraEnabled 
            public String customLabel { get; set; }
            @AuraEnabled 
            public Boolean hasRetailAndCatCardImages { get; set; }
            @AuraEnabled 
            public Boolean hasCatLogoImage { get; set; }
            @AuraEnabled 
            public Boolean hasequipmentLogoImage{ get; set; }
            @AuraEnabled 
            public Boolean hasPartsServicesLogoImage{ get; set; }
            @AuraEnabled 
            public Boolean hasWorkToolsLogoImage{ get; set; }
            @AuraEnabled
            public Boolean hasRentalLogoImage{ get; set; }
            @AuraEnabled
            public Integer fieldSequence {get;set;}
            @AuraEnabled
            public Integer displaySequence {get;set;}
            @AuraEnabled 
            public Boolean availableForRetail { get; set; }
            @AuraEnabled 
            public Boolean availableForDual { get; set; }
            @AuraEnabled 
            public Boolean availableForCatCard { get; set; }
            @AuraEnabled 
            public Boolean displayButton { get; set; }
            
            @AuraEnabled 
            public Boolean showSelectAll { get; set; } 
            @AuraEnabled 
            public String selectAllLabel { get; set; } 
            @AuraEnabled 
            public Boolean showSelectAllTooltip { get; set; } 
            @AuraEnabled 
            public String selectAllTooltipText { get; set; } 
            @AuraEnabled 
            public String productTypeAU{ get; set; }
        }
}