public with sharing class GC_PayoffRequestController {
 public static final String PENDING = 'Pending';
    public static final String QUEUE  ='Queue';
    public static final String CASE_RECORDTYPE ='Standard Case Record Type';  
    public static final String CASE_MANAGE_MANDATES_RECORDTYPE ='Manage_Mandates';
    public static final String CASE_API ='Case';
    public static final String MANAGE_MANDATE = 'Manage Mandate';
    public static final String ONLINE ='Online';
    
    public static final String MANDATE_CANCELLATION_REQUEST ='Mandate Cancellation Request';
    
    public static final String PAYOFF_REQUEST_SUBJECT ='Contract Modification';
    public static final String PAYOFF_REQUEST_TYPE ='Buyout';
    public static final String PAYOFF_REQUEST_PRIORITY = 'Medium';
    public static final String MODIFICATION_REQUEST_SUB_TYPE ='Payment Relief';
    public static final String CASE_PAYOFF_REQUEST_RECORDTYPE = 'Customer_Services';
    public static final String CASE_PAYOFF_REQUEST_FPDDIVISION = 'Customer Services';
    public static final String TERMINATION_FEE_DATE = 'Estimated Date for Termination Fee Payment';
    public static final String PREFERED_DATE_FOR_QUOTATION = 'Preferred Date to Receive the Quotation';
    

    public static final String  PAYOFF_REASON = System.Label.GC_Payoff_Reason;
    public static final String  CUSTOMER_NAME = System.Label.GC_Customer_Name;
    public static final String  CUSTOMER_PHONE_NUMBER = System.Label.GC_Customer_Phone_Number;
    public static final String  CUSTOMER_EMAIL = System.Label.GC_Customer_Email;
    
   
    public static final String GOOD_THROUGH_DATE = System.Label.GC_PayoffgoodthroughdateCase;
    public static final Datetime minimumHoldDate = Datetime.newInstance(
        1900, 1, 7, 0, 0, 0
    );

    @AuraEnabled
    public static PayoffRequestWrapper getUserInfo() {
        PayoffRequestWrapper response = new PayoffRequestWrapper();
        try {
            User u = [
                SELECT Name, Id, Email, contactId, Portal_Locale__c, Contact.MobilePhone, Portal_Country__c,Contact.Mobile_Country_Code__c, Contact.Contact_Type__c, Contact.Role__c, Contact.Complete_Mobile_Number__c
                from User
                where Id = :UserInfo.getUserId() WITH USER_MODE
            ];

            response.confirmEmail = u.Email;
            response.mobilePhone = u.Contact.MobilePhone;
            response.portalCountry = u.Portal_Country__c;
            response.mobileCountryCode = u.Contact.Mobile_Country_Code__c;
            response.primaryLocSelect = UserInfo.getLocale();
            response.completeMobileNumber = u.Contact.Complete_Mobile_Number__c;
            response.contactId = u.contactId;
            
            System.debug('User details: '+ response);
        }
        catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getUserInfo','');
            throw new AuraHandledException(e.getMessage());
        }
        
        return response;
    }
    @AuraEnabled
    public static TA_Country__c getCountrySettings() {
        return GC_Utility.getCountrySettings();
    }
    public static void logError(Exception e, String functionalityName, String recId) {
      
        //  // err = new PRFT_Error(functionalityName,e.getStackTraceString(),String.valueof(e),recId,true);
        System.debug(LOGGINGLEVEL.INFO + 'Logged error in Integration Object' + e.getStackTraceString());

    }
  
    public static Boolean isBusinessDay(Date d) {
        // January 7, 1900 was a Sunday
        Date baseSunday = minimumHoldDate.date();

        // Days of the week rotate every 7 days, so we can
        // derive what day of the week this date represents
        // by finding (number of days between the two) modulus-7
        Integer dayOfWeek = Math.mod(baseSunday.daysBetween(d), 7);

        // We're defining "business days" as Monday-Friday
        return (
            dayOfWeek != 0 && // Not Sunday
            dayOfWeek != 6    // Not Saturday
        );
    }

    public static Datetime addBusinessDays(Datetime dt, Integer days) {
        Date businessDay = dt.date();

        Integer remaining = days;
        while (remaining > 0) {
            businessDay = businessDay.addDays(1);
            if (isBusinessDay(businessDay)) {
                remaining--;
            }
        }

        return Datetime.newInstance(
            businessDay,
            dt.time()
        );
    }
    

    @AuraEnabled
    public static String createPayRequestCase(String payOffRequestData) {
        try {
            Map<String, Object> deserialisedMap = (Map<String, Object>) JSON.deserializeUntyped(payOffRequestData);
            Map<String, String> paraMap = new Map<String, String>();
            for (String key : deserialisedMap.keySet()) {
            // Check if the value is a String and sanitize it, else convert it to String as is.
            if (deserialisedMap.get(key) instanceof String) {
            paraMap.put(key, String.escapeSingleQuotes((String) deserialisedMap.get(key)));
            } else {
            paraMap.put(key, String.valueOf(deserialisedMap.get(key)));
             }
             }
            System.debug('paraMap::'+paraMap);
            // Check the access for Account
            Id accountId = paraMap.get('accountId');
            list<sObject> accountAccess = new list<sObject>();
            accountAccess = AccessControllUtil.AccessCheck(accountId);
            if(accountAccess.size() == 0){
                    throw new AuraHandledException(System.Label.GC_Insufficient_access);
                }
            user loginUserObj = GC_Utility.currentUser;
            String locale = '';
            String userlocale = String.isNotBlank(loginUserObj.Portal_Locale__c) ? loginUserObj.Portal_Locale__c : loginUserObj.LocaleSidKey;
            String currentLocale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey;

            if(String.isNotBlank(userlocale)) {
                locale = userlocale;
            }else{
                locale =  currentLocale;
            }

            String countryCode = GC_Utility.getCountryCode(locale);
            TA_Country__c settings = GC_CA_Utility.getCountrySettings(countryCode);

            Map<String,GC_Payoff_Case_Setting__mdt> countryCodeVsPayoffObjectMap = new Map<String,GC_Payoff_Case_Setting__mdt>();
            
            for(GC_Payoff_Case_Setting__mdt mPayoffCaseSetting: [SELECT id,Developername,Country_Code__c,Subject_Template__c,Case_Origin__c,Office__c, Include_GTD__c FROM GC_Payoff_Case_Setting__mdt WITH USER_MODE  LIMIT 1000]){
                countryCodeVsPayoffObjectMap.put(mPayoffCaseSetting.Developername != 'DEFAULT' ? mPayoffCaseSetting.Country_Code__c : 'DEFAULT', mPayoffCaseSetting);
            }
 
           

            List<Group> queues = [SELECT Id FROM Group WHERE Type =: QUEUE and DeveloperName =: settings.Payoff_Case_Queue__c];//Already added to MX country
            String RecordTypeId = AdminUtility.getAccountRecordTypeId(CASE_PAYOFF_REQUEST_RECORDTYPE);
            
            
            
            GC_Payoff_Case_Setting__mdt mCurrentPayoffSetting = countryCodeVsPayoffObjectMap.get(settings.Country_Code__c) != null ? 
                                                                            countryCodeVsPayoffObjectMap.get(settings.Country_Code__c) : 
                                                                            (countryCodeVsPayoffObjectMap.get('DEFAULT') != null ? countryCodeVsPayoffObjectMap.get('DEFAULT') : null);
            Boolean isCountryNotConfigured = countryCodeVsPayoffObjectMap.get(settings.Country_Code__c) == null;

            System.debug('mCurrentPayoffSetting::'+JSON.serialize(mCurrentPayoffSetting));
            String mSubject;
            String mDescription;

           
            Boolean includeGoodThroughDateInDescription = mCurrentPayoffSetting.Include_GTD__c;

            if(String.isNotEmpty(settings.GC_PayOffView__c) && settings.GC_PayOffView__c.equalsIgnoreCase('View 3')){
                mSubject = mCurrentPayoffSetting.Subject_Template__c.replace('[[CONTRACT]]', (String)paraMap.get('contractNumber')).replace('[[DATE]]', (String)paraMap.get('payoffgoodthroughdate'));
                mDescription = PAYOFF_REASON+': ' + (String)paraMap.get('payoffReason') + 
                    '\n' + CUSTOMER_NAME + ': ' + (String)paraMap.get('contactName') + 
                    '\n' + CUSTOMER_PHONE_NUMBER + ': ' + (String)paraMap.get('contactNumber') + 
                    '\n' + CUSTOMER_EMAIL + ': ' + (String)paraMap.get('contactEmail') +
                    '\n' + PREFERED_DATE_FOR_QUOTATION + ': ' + (String)paraMap.get('payoffgoodthroughdate') +
                    '\n' + TERMINATION_FEE_DATE + ': ' + (String)paraMap.get('dateForTerminationFee');
            }

            else if(includeGoodThroughDateInDescription){
                
                mSubject = mCurrentPayoffSetting.Subject_Template__c.replace('[[CONTRACT]]', (String)paraMap.get('contractNumber'));
                mDescription = PAYOFF_REASON+': ' + (String)paraMap.get('payoffReason') + 
                    '\n' + CUSTOMER_NAME + ': ' + (String)paraMap.get('contactName') + 
                    '\n' + CUSTOMER_PHONE_NUMBER + ': ' + (String)paraMap.get('contactNumber') + 
                    '\n' + CUSTOMER_EMAIL + ': ' + (String)paraMap.get('contactEmail') +
                    '\n' + GOOD_THROUGH_DATE + ': ' + (String)paraMap.get('payoffgoodthroughdate');
            }else{
                
                mSubject = mCurrentPayoffSetting.Subject_Template__c.replace('[[DATE]]', (String)paraMap.get('payoffgoodthroughdate')).replace('[[CONTRACT]]', (String)paraMap.get('contractNumber'));
                mDescription = PAYOFF_REASON+': ' + (String)paraMap.get('payoffReason') + 
                    '\n' + CUSTOMER_NAME + ': ' + (String)paraMap.get('contactName') + 
                    '\n' + CUSTOMER_PHONE_NUMBER + ': '+ (String)paraMap.get('contactNumber') + 
                    '\n' + CUSTOMER_EMAIL + ': ' + (String)paraMap.get('contactEmail');
            }
            
           
           
            String mOrigin = isCountryNotConfigured ? ONLINE : mCurrentPayoffSetting.Case_Origin__c;
            DateTime mKPIDate = addBusinessDays(Datetime.now(), 2);
            String mFPDOffice = isCountryNotConfigured ? null :  mCurrentPayoffSetting.Office__c;
            String mCurrencyISOCode = settings.GP_Currency_Code__c;
    
            System.debug('mSubject::'+mSubject);
            case caseObj = new Case(
                // Getting insufficient privilege
                AccountId = accountId,
                OwnerId = queues[0]?.Id,
                Subject = mSubject,
                Country__c =  settings.name,
                Priority = PAYOFF_REQUEST_PRIORITY,
                Type = PAYOFF_REQUEST_TYPE,
                Origin = mOrigin,
                KPI_Date__c = mKPIDate,
            //  FPD_Division__c = (String)paraMap.get('fpdDivision'),
                FPD_Office__c = mFPDOffice,
                FPD_Department__c = CASE_PAYOFF_REQUEST_FPDDIVISION,
                CurrencyIsoCode = mCurrencyISOCode,
                Description = mDescription,
                recordTypeId = RecordTypeId
            );
            
            //insert caseObj;
            Database.insert(caseObj,System.AccessLevel.System_MODE);
            return 'Case Created Successfully';
         } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, e.getMessage());
            System.debug(LoggingLevel.ERROR, e.getStackTraceString());
            logError(e, 'createPayRequestCase','');
            throw new AuraHandledException(e.getMessage());
         }

    }
    public class PayoffRequestWrapper{
        @AuraEnabled public string confirmEmail { get; set; }
        @AuraEnabled public string mobilePhone { get; set; }
        @AuraEnabled public string portalCountry { get; set; }
        @AuraEnabled public string mobileCountryCode { get; set; }
        @AuraEnabled public string primaryLocSelect { get; set; }
        @AuraEnabled public string completeMobileNumber { get; set; }
        @AuraEnabled public string contactId { get; set; }
    }
}