/* This is a controller class for GC_OCA_TermsAndConditions Lightning component that is used terms and conditions in various parts of the 
community associated to Online credit Application. The tersm and conditions are stored in TA_Country__c by Country. There is a 
primary TCS as well as a secondary TCS for a given country. If the user language setting matches the secondary TCS's language
code, the secondary TCS is used. Otherwise, the primary TCS is applied.*/
public without sharing class GC_OCA_TermsAndConditionsController {
    private static final string FINANCIAL_DISCLOSURE = 'Financial_Disclosure_';
    private static final string FINANCIAL = 'financial disclosure';
    private static final string SignedAgreementCAFirstLink = 'First Financial Disclosure';
    private static final string SignedAgreementNameCASecondLink = 'Second Financial Disclosure';
    private static final string SignedAgreementNameCATHIRDLink = 'Signed Financial Disclosure';
    private static final string FIRST = 'first';
    private static final string SECOND = 'Second';
    private static final string THIRD = 'third';
    private static final string fr_CA = 'fr_CA';

    private static final string CREDIT_LIMIT = 'Credit Limit';
    private static final string SignedAgreementName = 'Financial Disclosures'; 
    private static final string OCA_First_Financial_Disclosure_en_US = 'OCA_First_Financial_Disclosure_en_US';
    private static final string OCAAttName = 'Create Attachment on OCA';

    @AuraEnabled 
    public static InitializationWrapper getInitializatedData(Id dealerId, string locale){
        return getInitializationDataFromTermsAndCond(dealerId, locale, false, null);
    }
    
    @AuraEnabled 
    public static InitializationWrapper getInitializationDataFromSignAndSubmit(Id dealerId, string locale, Boolean isCatCard){
        return getInitializationDataFromTermsAndCond(dealerId, locale, isCatCard, null);
    }
     
    public static InitializationWrapper getInitializationDataFromGuest(Id dealerId, string locale, Boolean isCatCard, String OcAId){ //guest user should have their own method as we are already decrypting the param in an auraenabled method where this method is called(10/08/2024)
      //  return getInitializationDataFromTermsAndCond(dealerId, locale, isCatCard, null);
      InitializationWrapper initializationData = new InitializationWrapper();
        try{
            Online_Credit_Application__c oca = [SELECT RecordTypeId,OCA_Locale__c from Online_Credit_Application__c WHERE Id =: OcAId WITH SYSTEM_MODE ];//Added SYSTEM_MODE as part of UserStory#60646 for CLI Scan 3/6/25 // removed WITH USER_MODE need to provide access for site guest user+ application can break
            //system.debug ('GC_OCA_TermsAndConditionsController->getInitializationData:dealer id = ' + dealerId);
            TA_Country__c countrySetting = new TA_Country__c();
           // system.debug('locale in terms and conditions'+locale);
            string userLanguageKey = locale;
            if (userLanguageKey == '' || userLanguageKey == null){
                userLanguageKey = GC_Utility.currentUser.LanguageLocaleKey;
                countrySetting = GC_Utility.getCountrySettings();
            }else{
                countrySetting = GC_Utility.getCountrySettings(locale.substringAfter('_'));
                // countrySetting = GC_Utility.getCountrySettings(locale);
            }
            
         
            String langlocale;
          
            if(!String.isblank(locale)&& locale==fr_CA){
               langlocale =locale ;
             
            }else
            if(String.isNotBlank(OcAId)){
                //Online_Credit_Application__c oca = [SELECT OCA_Locale__c from Online_Credit_Application__c WHERE Id =: OcAId];
                langlocale = oca.OCA_Locale__c;
            }
            
           // System.debug('>>>>11111111 LANGUAGE LOCALE - ' + langlocale);
            list<Terms_and_Agreement__c> catTCSList;
            
            
           // if(isCatCard != null && isCatCard){
              if(GC_OCA_Utils.isThisOCAOfCatCardType(oca.recordTypeID)){
                System.debug (' >>>> in true condition');
                //Added SYSTEM_MODE as part of UserStory#60646 for CLI Scan 3/6/25
                catTCSList = [  SELECT Id, Agreement_Body__c, Account__r.name 
                              FROM Terms_and_Agreement__c 
                              WHERE isCatCard__c = true
                              AND is_active__c = true
                              AND (Language__c =: userLanguageKey OR Language_Locale__c =: langlocale)
                              AND Country__c =:countrySetting.Id WITH SYSTEM_MODE
                             limit 1] ; // removed WITH USER_MODE need to provide access for site guest user
            } else if(GC_OCA_Utils.isThisOCAOfDualType(oca.recordTypeID)){
                 catTCSList = [  SELECT Id, Agreement_Body__c, Account__r.name 
                              FROM Terms_and_Agreement__c 
                              WHERE Language__c =: userLanguageKey 
                              AND Country__c =:countrySetting.Id 
                              AND isDual__c = true
                              AND is_active__c = true  WITH SYSTEM_MODE limit 1];//Added SYSTEM_MODE as part of UserStory#60646 for CLI Scan 3/6/25 // removed WITH USER_MODE need to provide access for site guest user
            }
             else{
               // System.debug (' >>>> in false condition');
                catTCSList = [  SELECT Id, Agreement_Body__c, Account__r.name 
                              FROM Terms_and_Agreement__c 
                              WHERE Language__c =: userLanguageKey 
                              AND Country__c =:countrySetting.Id 
                              AND isRetail__c = true
                              AND is_active__c = true WITH SYSTEM_MODE  limit 1];//Added SYSTEM_MODE as part of UserStory#60646 for CLI Scan 3/6/25 // removed WITH USER_MODE need to provide access for site guest user
            }
            //Removing WITH SECURITY_ENFORCED  as have to provide permission to account object for guest users
                //system.debug('cattcslist:' + catTCSList);  
                //system.debug('cattcslist size:' + catTCSList.size());            
            if (catTCSList.size()>0){
               // system.debug('cattcslist 83:' + catTCSList);     
                initializationData.tcs = catTCSList[0].Agreement_Body__c;
                //system.debug('>>>> tcs = ' + catTCSList[0].Agreement_Body__c);
                initializationData.catAgreementId = catTCSList[0].Id;
                initializationData.isSuccess = true;
                if(dealerId != null){
                    //Added SYSTEM_MODE as part of UserStory#60646 for CLI Scan 3/6/25
                    list<Terms_and_Agreement__c> dealerTCSList = [select Id, Agreement_Body__c, Account__r.name from Terms_and_Agreement__c 
                                                                  where Language__c =: userLanguageKey and Account__c =:dealerId and is_active__c = true WITH SYSTEM_MODE limit 1 ]; //Removing WITH SECURITY_ENFORCED as have to provide permission to account object for guest users//Cannot Add USer_MODE as need to provide permissions to guest user
      
                    if(dealerTCSList.size()>0){
                        initializationData.dealerAgreementId = dealerTCSList[0].Id;
                        initializationData.dealerTcs = dealerTCSList[0].Agreement_Body__c;
                        initializationData.dealerName = dealerTCSList[0].Account__r.Name;
                        initializationData.isDealerSuccess = true;
                    }
                    else{
                        initializationData.isDealerSuccess = false;
                    }
                    //Added SYSTEM_MODE as part of UserStory#60646 for CLI Scan 3/6/25
                    List<Account> lstDealerlist = [SELECT Id, Name, Billingstreet, Billingcity, Billingstate, Billingpostalcode, Billingcountry, Dealer_Name__c, Dealer_Main_Phone__c, Dealer_Email__c FROM Account WHERE Id =: dealerId WITH SYSTEM_MODE ];//Removing WITH SECURITY_ENFORCED as have to provide permission to account object for guest users//Cannot Add USer_MODE as need to provide permissions to guest user
      
                    if(!lstDealerlist.isEmpty()){
                        initializationData.dealerTermName = lstDealerlist[0].Name;
                        string strAddress = '';
                        if(lstDealerlist[0].Billingstreet != null){
                            strAddress = lstDealerlist[0].Billingstreet;
                        }
                        if(lstDealerlist[0].Billingcity != null){
                            if(strAddress == ''){
                                strAddress = lstDealerlist[0].Billingcity;                                
                            }else{
                                strAddress += ', ' + lstDealerlist[0].Billingcity;
                            }
                        }
                        if(lstDealerlist[0].Billingstate != null){
                            if(strAddress == ''){
                                strAddress = lstDealerlist[0].Billingstate;                                
                            }else{
                                strAddress += ', ' + lstDealerlist[0].Billingstate;
                            }
                        }
                        if(lstDealerlist[0].Billingcountry != null){
                            if(strAddress == ''){
                                strAddress = lstDealerlist[0].Billingcountry;                                
                            }else{
                                strAddress += ', ' + lstDealerlist[0].Billingcountry;
                            }
                        }
                        if(lstDealerlist[0].Billingpostalcode != null){
                            if(strAddress == ''){
                                strAddress = lstDealerlist[0].Billingpostalcode;                                
                            }else{
                                strAddress += ', ' + lstDealerlist[0].Billingpostalcode;
                            }
                        }
                        initializationData.dealerTermAddress = strAddress;
                        initializationData.dealerTermEmail = lstDealerlist[0].Dealer_Email__c;
                        initializationData.dealerTermPhone = lstDealerlist[0].Dealer_Main_Phone__c;
                        initializationData.isDealerTermSuccess = true;
                    }else{
                        initializationData.isDealerTermSuccess = false;
                    }                 
                }
            }else{
                initializationData.isSuccess = false;
                initializationData.message = 'Cannot find Cat Terms & Conditions';
            }
        }
        catch(Exception ex){
            initializationData.isSuccess = false;
            initializationData.message = ex.getMessage()+' at line '+ex.getStackTraceString();
        }
        
        return initializationData;
    }

    @AuraEnabled 
    public static InitializationWrapper getInitializationDataFromTermsAndCond(Id dealerId, string locale, Boolean isCatCard, String OcAId){
        InitializationWrapper initializationData = new InitializationWrapper();
        try{
            if(!String.isblank(OcAId)){
                Boolean hasAccess = accessChecks(new Online_Credit_Application__c(id = OcAId));
                if(hasAccess == false){
                   //System.debug('no accesss to records-');
                    return null;
                }   
            }
            //system.debug ('GC_OCA_TermsAndConditionsController->getInitializationData:dealer id = ' + dealerId);
            TA_Country__c countrySetting = new TA_Country__c();
            //system.debug('locale in terms and conditions'+locale);
            string userLanguageKey = locale;
            if (userLanguageKey == '' || userLanguageKey == null){
                userLanguageKey = GC_Utility.currentUser.LanguageLocaleKey;
                countrySetting = GC_Utility.getCountrySettings();
            }else{
                countrySetting = GC_Utility.getCountrySettings(locale.substringAfter('_'));
                // countrySetting = GC_Utility.getCountrySettings(locale);
            }
            
         
            String langlocale;
          
            if(!String.isblank(locale)&& locale==fr_CA){
               langlocale =locale ;
             
            }else
            if(String.isNotBlank(OcAId)){
                Online_Credit_Application__c oca = [SELECT OCA_Locale__c from Online_Credit_Application__c WHERE Id =: OcAId WITH SECURITY_ENFORCED];
                langlocale = oca.OCA_Locale__c;
            }
            
           // System.debug('>>>>11111111 LANGUAGE LOCALE - ' + langlocale);
            list<Terms_and_Agreement__c> catTCSList;
            
            
            if(isCatCard != null && isCatCard){
               // System.debug (' >>>> in true condition');
               //Added SYSTEM_MODE as part of CLI Scan 3/27/25
                catTCSList = [  SELECT Id, Agreement_Body__c, Account__r.name 
                              FROM Terms_and_Agreement__c 
                              WHERE isCatCard__c = true
                              AND is_active__c = true
                              AND (Language__c =: userLanguageKey OR Language_Locale__c =: langlocale)
                              AND Country__c =:countrySetting.Id WITH SYSTEM_MODE
                             limit 1] ; //cannot add USER_MODE as this is used for cat card and its breaking application due to permission
            } else {
               // System.debug (' >>>> in false condition');
               //Added SYSTEM_MODE as part of UserStory#60646 for CLI Scan
                catTCSList = [  SELECT Id, Agreement_Body__c, Account__r.name 
                              FROM Terms_and_Agreement__c 
                              WHERE Language__c =: userLanguageKey 
                              AND Country__c =:countrySetting.Id 
                              AND isCatCard__c = false
                              AND is_active__c = true WITH SYSTEM_MODE Limit 1 ]; //Cannot Add WITH USER_MODE need to provide permissions to guest user 
            }
            //Removing WITH SECURITY_ENFORCED  as have to provide permission to account object for guest users
            
            if (catTCSList.size()>0){
                initializationData.tcs = catTCSList[0].Agreement_Body__c;
              //  system.debug('>>>> tcs = ' + catTCSList[0].Agreement_Body__c);
                initializationData.catAgreementId = catTCSList[0].Id;
                initializationData.isSuccess = true;
                if(dealerId != null){
                    //Added SYSTEM_MODE as part of UserStory#60646 for CLI Scan 3/27/25
                    list<Terms_and_Agreement__c> dealerTCSList = [select Id, Agreement_Body__c, Account__r.name from Terms_and_Agreement__c 
                                                                  where Language__c =: userLanguageKey and Account__c =:dealerId and is_active__c = true WITH SYSTEM_MODE  limit 1 ]; //Removing WITH SECURITY_ENFORCED  as have to provide permission to account object for guest users //cannot add USER_MODE need to give permission+breaking Applicantion for DealerInfo
      
                    if(dealerTCSList.size()>0){
                        initializationData.dealerAgreementId = dealerTCSList[0].Id;
                        initializationData.dealerTcs = dealerTCSList[0].Agreement_Body__c;
                        initializationData.dealerName = dealerTCSList[0].Account__r.Name;
                        initializationData.isDealerSuccess = true;
                    }
                    else{
                        initializationData.isDealerSuccess = false;
                    }
                    //Added SYSTEM_MODE as part of UserStory#60646 for CLI Scan 3/6/25
                    List<Account> lstDealerlist = [SELECT Id, Name, Billingstreet, Billingcity, Billingstate, Billingpostalcode, Billingcountry, Dealer_Name__c, Dealer_Main_Phone__c, Dealer_Email__c FROM Account WHERE Id =: dealerId WITH SYSTEM_MODE ];//Removing WITH SECURITY_ENFORCED as have to provide permission to account object for guest users//cannot add USER_MODE need to give permission+breaking Applicantion for DealerInfo
      
                    if(!lstDealerlist.isEmpty()){
                        initializationData.dealerTermName = lstDealerlist[0].Name;
                        string strAddress = '';
                        if(lstDealerlist[0].Billingstreet != null){
                            strAddress = lstDealerlist[0].Billingstreet;
                        }
                        if(lstDealerlist[0].Billingcity != null){
                            if(strAddress == ''){
                                strAddress = lstDealerlist[0].Billingcity;                                
                            }else{
                                strAddress += ', ' + lstDealerlist[0].Billingcity;
                            }
                        }
                        if(lstDealerlist[0].Billingstate != null){
                            if(strAddress == ''){
                                strAddress = lstDealerlist[0].Billingstate;                                
                            }else{
                                strAddress += ', ' + lstDealerlist[0].Billingstate;
                            }
                        }
                        if(lstDealerlist[0].Billingcountry != null){
                            if(strAddress == ''){
                                strAddress = lstDealerlist[0].Billingcountry;                                
                            }else{
                                strAddress += ', ' + lstDealerlist[0].Billingcountry;
                            }
                        }
                        if(lstDealerlist[0].Billingpostalcode != null){
                            if(strAddress == ''){
                                strAddress = lstDealerlist[0].Billingpostalcode;                                
                            }else{
                                strAddress += ', ' + lstDealerlist[0].Billingpostalcode;
                            }
                        }
                        initializationData.dealerTermAddress = strAddress;
                        initializationData.dealerTermEmail = lstDealerlist[0].Dealer_Email__c;
                        initializationData.dealerTermPhone = lstDealerlist[0].Dealer_Main_Phone__c;
                        initializationData.isDealerTermSuccess = true;
                    }else{
                        initializationData.isDealerTermSuccess = false;
                    }                 
                }
            }else{
                initializationData.isSuccess = false;
                initializationData.message = 'Cannot find Cat Terms & Conditions';
            }
        }
        catch(Exception ex){
            initializationData.isSuccess = false;
            initializationData.message = ex.getMessage()+' at line '+ex.getStackTraceString();
        }
        
        return initializationData;
    }


    //Added by Ashwini to get Terms and conditions for dual design - US - 32599
    @AuraEnabled 
    public static InitializationWrapper getInitializationDataDual(Id dealerId, string locale , String OcAId){
        InitializationWrapper initializationData = new InitializationWrapper();
        try{
            if(!String.isblank(OcAId)){
                Boolean hasAccess = accessChecks(new Online_Credit_Application__c(id = OcAId));
                if(hasAccess == false){
                 //  System.debug('no accesss to records-');
                    return null;
                }   
            }
            //system.debug ('GC_OCA_TermsAndConditionsController->getInitializationData:dealer id = ' + dealerId);
            TA_Country__c countrySetting = new TA_Country__c();
           // system.debug('locale in terms and conditions'+locale);
            string userLanguageKey = locale;
            if (userLanguageKey == '' || userLanguageKey == null){

                userLanguageKey = GC_Utility.currentUser.LanguageLocaleKey;
                countrySetting = GC_Utility.getCountrySettings();
              //  System.debug('>>>>  Country__c =:countrySetting.Id if - ' + countrySetting.Id);

            }else{
                countrySetting = GC_Utility.getCountrySettings(locale.substringAfter('_'));
            }
            
        
            String langlocale;
          //  System.debug('>>>> locale = ' + locale);
            if(!String.isblank(locale)&& locale==fr_CA){
               langlocale =locale ;
             //  System.debug('>>>> langlocale = ' + langlocale);
            }else
            if(String.isNotBlank(OcAId)){
                Online_Credit_Application__c oca = [SELECT OCA_Locale__c from Online_Credit_Application__c WHERE Id =: OcAId WITH SECURITY_ENFORCED];
                langlocale = oca.OCA_Locale__c;
            }
            
          //  System.debug('>>>>11111111 LANGUAGE LOCALE - ' + langlocale);
            list<Terms_and_Agreement__c> catTCSList;

            Online_Credit_Application__c ocaData = GC_OnlineCreditAppController.getOCAById(OcAId);

            if(GC_OCA_Utils.isThisOCAOfCatCardType(ocaData.recordTypeID)){

              
                //Added SYSTEM_MODE as part of UserStory#60646 for CLI Scan 3/6/25
                catTCSList = [  SELECT Id, Agreement_Body__c, Account__r.name 
                                FROM Terms_and_Agreement__c 
                                WHERE isCatCard__c = true
                                AND is_active__c = true
                                AND (Language__c =: userLanguageKey OR Language_Locale__c =: langlocale)
                                AND Country__c =:countrySetting.Id WITH SYSTEM_MODE
                                 limit 1] ; //Removing WITH USER_MODE  as have to provide permission to account object for guest users
                                 //system.debug('>>>> isThisOCAOfCatCardType catTCSList = ' + catTCSList);

            }

            if(GC_OCA_Utils.isThisOCAOfDualType(ocaData.recordTypeID)){

                //Added SYSTEM_MODE as part of UserStory#60646 for CLI Scan 3/6/25
                catTCSList = [  SELECT Id, Agreement_Body__c, Account__r.name 
                                FROM Terms_and_Agreement__c 
                                WHERE Language__c =: userLanguageKey 
                                AND Country__c =:countrySetting.Id 
                                AND isDual__c = true 
                                AND is_active__c = true WITH SYSTEM_MODE limit 1];//Removing WITH USER_MODE as have to provide permission to Terms_and_Agreement__c object for guest users
                //System.debug (' >>>> in isThisOCAOfDualType catTCSList'+catTCSList);

            }

            if((!GC_OCA_Utils.isThisOCAOfCatCardType(ocaData.recordTypeID) && (!GC_OCA_Utils.isThisOCAOfDualType(ocaData.recordTypeID)))){

                //System.debug (' >>>> in isThisOCAOfRetailType condition');
                //Added SYSTEM_MODE as part of UserStory#60646 for CLI Scan 3/6/25
                catTCSList = [  SELECT Id, Agreement_Body__c, Account__r.name 
                                FROM Terms_and_Agreement__c 
                                WHERE Language__c =: userLanguageKey 
                                AND Country__c =:countrySetting.Id 
                                AND isRetail__c = true
                                AND is_active__c = true WITH SYSTEM_MODE limit 1];//Removing WITH USER_MODE as have to provide permission to Terms_and_Agreement__c object for guest users
 // system.debug('>>>> catTCSList 378 = ' + catTCSList);
            }
           // system.debug('>>>> catTCSList = ' + catTCSList);

            
            if (catTCSList.size()>0){
                initializationData.tcs = catTCSList[0].Agreement_Body__c;
               // system.debug('>>>> tcs = ' + catTCSList[0].Agreement_Body__c);
                initializationData.catAgreementId = catTCSList[0].Id;
                initializationData.isSuccess = true;
                if(dealerId != null){
                    //Added SYSTEM_MODE as part of UserStory#60646 for CLI Scan 3/6/25
                    list<Terms_and_Agreement__c> dealerTCSList = [select Id, Agreement_Body__c, Account__r.name from Terms_and_Agreement__c 
                                                                  where Language__c =: userLanguageKey and Account__c =:dealerId and is_active__c = true WITH SYSTEM_MODE  limit 1 ];//Cannot Add USER_MODE need to provide permissions breaking application//Removing WITH SECURITY_ENFORCED  as have to provide permission to account object for guest users
      
                    if(dealerTCSList.size()>0){
                        initializationData.dealerAgreementId = dealerTCSList[0].Id;
                        initializationData.dealerTcs = dealerTCSList[0].Agreement_Body__c;
                        initializationData.dealerName = dealerTCSList[0].Account__r.Name;
                        initializationData.isDealerSuccess = true;
                    }
                    else{
                        initializationData.isDealerSuccess = false;
                    }
                    //Added SYSTEM_MODE as part of UserStory#60646 for CLI Scan 3/27/25
                    List<Account> lstDealerlist = [SELECT Id, Name, Billingstreet, Billingcity, Billingstate, Billingpostalcode, Billingcountry, Dealer_Name__c, Dealer_Main_Phone__c, Dealer_Email__c FROM Account WHERE Id =: dealerId WITH SYSTEM_MODE];//Removing WITH SECURITY_ENFORCED as have to provide permission to account object for guest users//cannot add USER_MODE need to give permission+breaking Applicantion for DealerInfo
      
                    if(!lstDealerlist.isEmpty()){
                        initializationData.dealerTermName = lstDealerlist[0].Name;
                        string strAddress = '';
                        if(lstDealerlist[0].Billingstreet != null){
                            strAddress = lstDealerlist[0].Billingstreet;
                        }
                        if(lstDealerlist[0].Billingcity != null){
                            if(strAddress == ''){
                                strAddress = lstDealerlist[0].Billingcity;                                
                            }else{
                                strAddress += ', ' + lstDealerlist[0].Billingcity;
                            }
                        }
                        if(lstDealerlist[0].Billingstate != null){
                            if(strAddress == ''){
                                strAddress = lstDealerlist[0].Billingstate;                                
                            }else{
                                strAddress += ', ' + lstDealerlist[0].Billingstate;
                            }
                        }
                        if(lstDealerlist[0].Billingcountry != null){
                            if(strAddress == ''){
                                strAddress = lstDealerlist[0].Billingcountry;                                
                            }else{
                                strAddress += ', ' + lstDealerlist[0].Billingcountry;
                            }
                        }
                        if(lstDealerlist[0].Billingpostalcode != null){
                            if(strAddress == ''){
                                strAddress = lstDealerlist[0].Billingpostalcode;                                
                            }else{
                                strAddress += ', ' + lstDealerlist[0].Billingpostalcode;
                            }
                        }
                        initializationData.dealerTermAddress = strAddress;
                        initializationData.dealerTermEmail = lstDealerlist[0].Dealer_Email__c;
                        initializationData.dealerTermPhone = lstDealerlist[0].Dealer_Main_Phone__c;
                        initializationData.isDealerTermSuccess = true;
                    }else{
                        initializationData.isDealerTermSuccess = false;
                    }                 
                }
            }else{
                initializationData.isSuccess = false;
                initializationData.message = 'Cannot find Cat Terms & Conditions';
            }
        }
        catch(Exception ex){
            initializationData.isSuccess = false;
            initializationData.message = ex.getMessage()+' at line '+ex.getStackTraceString();
        }
        
        return initializationData;
    }
    
    public class InitializationWrapper implements GC_Aattributeable{
        @AuraEnabled
        public string tcs {get;set;}
        @AuraEnabled
        public string catAgreementId {get;set;}
        @AuraEnabled
        public string dealerTcs {get;set;}
        @AuraEnabled
        public string dealerAgreementId {get;set;}
        @AuraEnabled
        public string dealerName {get;set;}
        @AuraEnabled
        public boolean isDealerSuccess {get;set;}
        @AuraEnabled
        public string message {get;set;}
        @AuraEnabled
        public boolean isSuccess {get;set;}
        
        @AuraEnabled
        public string dealerTermName {get;set;}
        @AuraEnabled
        public string dealerTermAddress{get;set;}
        @AuraEnabled
        public string dealerTermEmail {get;set;}
        @AuraEnabled
        public string dealerTermPhone {get;set;}
        @AuraEnabled
        public boolean isDealerTermSuccess {get;set;}
        
    }

    //Create an attachment and link it to OCA record chetts1 ALM 2581

    @AuraEnabled
    public static void CreateAttachmentOnOCA(String OcAId, string TCSInformation, string title, string daId, string signedName, boolean blnSharebasicInfo){
            GC_OCA_Callout_Mapping__mdt attachmentErrorDetails = new  GC_OCA_Callout_Mapping__mdt ();
            Online_Credit_Application__c ocaRec = new   Online_Credit_Application__c ();
            list<Online_Credit_Application_Owner__c> primeOwner = new list<Online_Credit_Application_Owner__c>();
            try{
            if(!String.isblank(OcAId)){
                Boolean hasAccess = accessChecks(new Online_Credit_Application__c(id = OcAId));
                if(hasAccess == false){
                    // System.debug('no access to records 495-');
                    return ;
                }   
            }
            //Added SYSTEM_MODE as part of UserStory#60646 for CLI Scan 3/7/25
            attachmentErrorDetails =[ Select Id,Error_Queue_Name__c,Functionality_Name__c,CaseSubject__c 
                                                            from GC_OCA_Callout_Mapping__mdt where Inactive__c = false AND Functionality_Name__c =: OCAAttName WITH SYSTEM_MODE];//Cannot Add USER_MODE it will break for co-applicant + We do have access check so its false positive for CLI Scan //Added inactive field by navaneeth for configuring metadata 64482
            ocaRec = GC_OnlineCreditAppController.getOCAById(ocaId);

            Signed_Agreement__c sag = new Signed_Agreement__c();
            if(!String.isBlank(OcAId)){
                primeOwner = [select id, Signed__c, Online_Credit_Application__c from Online_Credit_Application_Owner__c where Online_Credit_Application__c =: OcAId and is_Primary__c = true WITH USER_MODE];
            //    system.debug('@@@ primeOwner' +primeOwner);
            }
            // system.debug('@@@ signedName' +signedName);
            if((!String.isBlank(OcAId) &&  !String.isBlank(TCSInformation))){
                
            //    system.debug('@@@ sag' +sag);
            //    system.debug('@@@ sag Agreement_Body__c' +sag.Agreement_Body__c);
                if(Schema.sObjectType.Signed_Agreement__c.fields.Agreement_Body__c.isAccessible()) sag.Agreement_Body__c = TCSInformation;
                
                Online_Credit_Application__c oca = new Online_Credit_Application__c(id=OcAId);
                
                if (blnSharebasicInfo != null){
                    if(Schema.sObjectType.Online_Credit_Application__c.fields.Share_Co_App_info_with_dealer__c.isAccessible()) oca.Share_Co_App_info_with_dealer__c = blnSharebasicInfo;
                    if(Schema.sObjectType.Online_Credit_Application__c.isUpdateable()) update oca;
                    
                }
                
                if (primeOwner.size()>0){              
                    if(Schema.sObjectType.Signed_Agreement__c.fields.OCA_Related_Party__c.isAccessible()) sag.OCA_Related_Party__c = primeOwner[0].Id;
                    Online_Credit_Application_Owner__c updatedPrimeOwner = new Online_Credit_Application_Owner__c();
                    if(Schema.sObjectType.Online_Credit_Application_Owner__c.fields.id.isAccessible()) updatedPrimeOwner.id = primeOwner[0].id;
                    if(Schema.sObjectType.Online_Credit_Application_Owner__c.fields.Signed__c.isAccessible()) updatedPrimeOwner.Signed__c = true;
                    // commenting by SM 2/28/2025 and moving it down
                    //   if(Schema.sObjectType.Online_Credit_Application_Owner__c.isUpdateable()) update updatedPrimeOwner;
                    
                }else{
                //    system.debug('@@@ sag 1' +OcAId);
                    if(Schema.sObjectType.Signed_Agreement__c.fields.Online_Credit_Application__c.isAccessible()) sag.Online_Credit_Application__c = OcAId;
                    // system.debug('@@@ sag 2' +sag.Online_Credit_Application__c);
                }
                
                if(Schema.sObjectType.Signed_Agreement__c.fields.Name.isAccessible()) sag.Name = title;
                if (daId != '' && daId != null){
                
                    
                    if(Schema.sObjectType.Signed_Agreement__c.fields.Dealer_Agreement__c.isAccessible()) sag.Dealer_Agreement__c = daId;
                }
                
                if(Schema.sObjectType.Signed_Agreement__c.fields.Signed_Name__c.isAccessible()) sag.Signed_Name__c = signedName;
            }
            //    System.debug('sag.Signed_Name__c = ' +  signedName);
            //    System.debug('==> I am above' + sag);
            if(Schema.sObjectType.Signed_Agreement__c.isCreateable()) insert sag;
                if (primeOwner.size()>0){    
                    Online_Credit_Application_Owner__c updatedPrimeOwner = new Online_Credit_Application_Owner__c();
                    if(Schema.sObjectType.Online_Credit_Application_Owner__c.fields.id.isAccessible()) updatedPrimeOwner.id = primeOwner[0].id;
                    if(Schema.sObjectType.Online_Credit_Application_Owner__c.fields.Signed__c.isAccessible()) updatedPrimeOwner.Signed__c = true;
                    // Added by SM 2/28/2025 to update it only after record is created
                    if(Schema.sObjectType.Online_Credit_Application_Owner__c.isUpdateable()) update updatedPrimeOwner;
                }
            //    System.debug('==> I am below' + sag);
            //    System.debug('sag.Signed_Name__c = ' +  signedName);
            }catch (Exception ex) {
            // Added By Ashwini 2/28/2025 to log the error and create case if any exception while inserting signed agreement Record
            system.debug('Create Att Error at '+ex.getMessage()+' at line '+ex.getStackTraceString());
            String ownerId = '';
            if(!primeOwner.isempty()){
                ownerId = primeOwner[0].Id;
            }
            GC_OCA_Utils.logCalloutException('','', 'Error Message: '+ex.getMessage() +'at line: '+ex.getStackTraceString(),'Create Attchment title - '+ title+';' + '  daId - '+daId + ';'+ '  Signed Name - '+ signedName+ +';'+ 'relatedparty-'+ ownerId, 'Create Att error', ocaRec, attachmentErrorDetails);
            }
        
    }


    
    @AuraEnabled
    public static void submitFlagDatabaseUpdate(Id ocaId){
        if(!String.isblank(ocaId)){
            Boolean hasAccess = accessChecks(new Online_Credit_Application__c(id = ocaId));
            if(hasAccess == false){
                //System.debug('no access to records-');
                return ;
            }   
        }
      //  System.debug('in submitFlagDatabaseUpdate ');
        Online_Credit_Application__c ocaRec = GC_OnlineCreditAppController.getOCAById(ocaId);
        if(Schema.sObjectType.Online_Credit_Application__c.fields.Submit_Button_Pressed__c.isAccessible()) ocaRec.Submit_Button_Pressed__c= true;
         
        if(Schema.sObjectType.Online_Credit_Application__c.isUpdateable()) update ocaRec;
    }
    @AuraEnabled
    public static GC_OCALandingController.userResponse getRunningUser() {
        
        return GC_OCALandingController.getRunningUser();
    }
    public class downloadedDocWrapper{
        @AuraEnabled public String docPublicUrl {get;set;}
        @AuraEnabled public Boolean isSuccess {get;set;}
    }
    
    @AuraEnabled
    public static downloadedDocWrapper generatePdfFromSignAndSubmit(ID ocaID,String methodName){
        if(!String.isblank(ocaId)){
            Boolean hasAccess = accessChecks(new Online_Credit_Application__c(id = ocaId));
            if(hasAccess == false){
                //System.debug('no access to records-');
                return null;
            }   
        }
        //  public static  SB_Ref_Table__c generatePdfFromSignAndSubmit(ID ocaID, string locale){
        GC_Utility.DetailedResponse response ;
        //System.Debug(' methodName '+methodName);
        // String response;
        downloadedDocWrapper docWrap = new downloadedDocWrapper ();
        string  result='';
        try {
            Online_Credit_Application__c ocaObj = GC_OCA_Utils.getOcaApplication(ocaID);
           
            string locale = ocaObj.OCA_Locale__c;
            if(ocaObj.Financial_Disclosure__c == true){
                //Online_Credit_Application__c oca = new Online_Credit_Application__c(Id=ocaObj.Id,Financial_Disclosure__c=false);
                Online_Credit_Application__c oca = new Online_Credit_Application__c(Id=ocaObj.Id,Financial_Disclosure__c=false);
                update oca;
             }
         
            
            list<QuoteLineItem> QLI = new list<QuoteLineItem>();
            string letterName = 'OCA'+'_'+methodName+'_'+FINANCIAL_DISCLOSURE+locale;
            //System.Debug('letterName = ' + letterName);
            SB_Ref_Table__c ocaLetter = [select Name, Class__c, Letter_Code__c, Country_Code__c, Company_Code__c, 
                                         Letter_Description__c, Manual_Fields__c from SB_Ref_Table__c where Letter_Description__c =:letterName WITH SECURITY_ENFORCED];
            //System.Debug('letter ref = ' + ocaLetter);
            
            response = GC_OCA_TermsAndConditionsController.generateLetter('OCA Customer Letter',ocaID,null, QLI, ocaLetter, methodName);
           // System.Debug(' generate CVA response:'+response);
            //System.Debug(' ocaID CVA response:'+ocaID);
            
            if(response != null){
                docWrap.isSuccess = true;
            }
            //       ContentDocumentLink conDoc = [Select Id,ContentDocumentId,LinkedEntityId from ContentDocumentLink where LinkedEntityId=:ocaID];
            //    Id conDoc = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:conVer.Id].ContentDocumentId;
            result = response.message;
            //System.Debug('result12'+result);
            if(result !='' ){
                
                List<ContentDocument> documents;
                documents = [SELECT Id, Title FROM ContentDocument WHERE Id =: result WITH SECURITY_ENFORCED];//existing 
                
                if(documents != null && documents.size()>0 ){
                    docWrap.docPublicUrl = [SELECT Id, DistributionPublicUrl from ContentDistribution where ContentDocumentId =:documents[0].id].DistributionPublicUrl;
                    docWrap.isSuccess = true;
                    
                    //System.Debug(' docWrap.docPublicUrl' + docWrap.docPublicUrl+ '&type=invoice_pdf');
                } 
                //     }
            } 
        }
        catch( Exception e)  {
            //system.debug(e.getMessage());
            system.debug('Error at '+e.getMessage()+' at line '+e.getStackTraceString());
        }
        //system.debug('docWrap '+docWrap);
        return docWrap;
        
        
    }
    public static GC_Utility.DetailedResponse   generateLetter(string selectedLetterType,id ocaID,id QuId, List<QuoteLineItem> QItemswraper, SB_Ref_Table__c refClass,String methodName)
    {
       // String response;
        //  GC_Utility.DetailedResponse  response = new GC_Utility.DetailedResponse();
        try{ 
            //System.Debug('This selectedLetterType'+ selectedLetterType);
            //  System.Debug('This is Oppid' + Oppid);
            // System.Debug('This isrefClass '+ refClass);
            // System.Debug('This is OpportunityLetter' + QuId);
            // System.Debug('This is '+ QItemswraper);
            
            
            if (Quid!= null && (QItemswraper== null || QItemswraper.size() == 0)){
                QItemswraper = GenerateOppController.queryQriData(QuId);
            } 
            
           // System.Debug('quote line item = ' +QItemswraper);
            //  system.debug('saveLetter '+saveLetter(selectedLetterType,ocaID, QuId, QItemswraper, refClass, null));
            
            
          //  System.Debug('response item = ' +response);
            //ocaID.Document = documentId;
            
        }
        catch (exception e){
           // system.debug('Error at '+e.getMessage()+' at line '+e.getStackTraceString());
        }
        //   return response; 
        return saveLetter(selectedLetterType,ocaID, QuId, QItemswraper, refClass,null,methodName);
    }
    
    
    public static GC_Utility.DetailedResponse saveLetter (string selectedLetterType,id ocaID,id QuId, List<QuoteLineItem> QItemswraper, SB_Ref_Table__c refClass, String network_Id,String methodName)
    {    
        GC_Utility.DetailedResponse saveResponse= new GC_Utility.DetailedResponse();
        try {
            
            //System.Debug('This is apexclass saveletter method');
            saveResponse.isSuccess = true;
            Opportunity_Letter__c OpportunityLetter = new Opportunity_Letter__c();
            /*if(Schema.sObjectType.Opportunity_Letter__c.fields.Letter_Type__c.isAccessible())*/ OpportunityLetter.Letter_Type__c = selectedLetterType;//should be name MKR
            //  OpportunityLetter.Opportunity__c = '';
            
            SFWSSFrequestOppletter.iib_APP_DOC_getOpportunityLetterSFDCSOAP WSDoc = new SFWSSFrequestOppletter.iib_APP_DOC_getOpportunityLetterSFDCSOAP ();
            
            SFWSSFrequestOppletter.OpportunityLetterRequestType  request1 = new GC_OCA_OppLetterQueryUtil().populateToClass(selectedLetterType,ocaID,QuId,QItemswraper,refClass,OpportunityLetter,methodName);
                        
            SFWSSFrequestOppletter.OpportunityLetterResponse WSResponseXML =  WSDoc.getOCAOpportunityLetter(request1);
            string WSResponse =  WSResponseXML.DocumentResponse;
            
            SB_Utility toolkit = new SB_Utility();
            String error = toolkit.getError(WSResponse);
            //System.Debug('==> error = ' + error );
            String att = toolkit.getAttachment(WSResponse);
            
            if(error == null) {
                
                Online_Credit_Application__c oca = new Online_Credit_Application__c(Id=ocaID);
                if(methodName == FIRST){
                    oca.APR_responseTag__c = WSResponseXML.APR;
                    oca.EstFinCharge_responseTag__c = WSResponseXML.EstFinCharge;
                    oca.EstTotalPay_ResponseTag__c = WSResponseXML.EstTotalPay;
                    oca.Term_ResponseTag__c = WSResponseXML.Term;
                    // system.debug('aprresponse' +oca.APR_responseTag__c);
                    // system.debug('WSResponseXML.Term' +WSResponseXML.Term);
                }
                
                //update oca;
                // Checkmarx changes for US21802 -- START                
                List<Online_Credit_Application__c> listOCAUpdate = new List<Online_Credit_Application__c>{ oca };
                SObjectAccessDecision securityDecisionOCAUpdate = Security.stripInaccessible(AccessType.UPDATABLE, listOCAUpdate);
                update securityDecisionOCAUpdate.getRecords();               
                // Checkmarx changes for US21802 -- END 
                
                //system.debug('aprresponse' +oca.APR_responseTag__c);
                //if(refclass.name == 'CVA Agreement' && QItemswraper.size() == 1){ 
                // System.Debug(' Arrow 5');
                // System.debug('====> point this' + String.valueOf(refclass.name));
                // System.debug('String.valueOf(refclass.name).contains("CVA Agreement")' + String.valueOf(refclass.name).contains('CVA Agreement'));
                // System.debug('QItemswraper.size() == 1' + QItemswraper.size());  
                if(String.valueOf(refclass.name).contains('CVA Agreement') && QItemswraper.size() == 1){
                    //Changes are done by Avinash for INC2487182 as 'CVA agreement' picklist value is not available, ALM2930
                    //System.Debug(' Arrow 6');
                    if(Schema.sObjectType.QuoteLineItem.fields.Customer_Selection__c.isAccessible()) QItemswraper[0].Customer_Selection__c = true;
                    if(Schema.sObjectType.QuoteLineItem.isUpdateable()) {
                        update QItemswraper;
                    }
                }
                
                system.debug('att at 377'+att+'OpportunityLetter 377'+OpportunityLetter+'ocaID  '+ocaID);
                saveResponse = saveAttachment(att, OpportunityLetter,ocaID,network_Id,methodName);
            }
            else
            {
                saveResponse.message = 'Error Occured processing the request ['+error+']';
                saveResponse.isSUccess = false; 
            }
            
            if(!String.isBlank(ocaId)){
                createRecordOnSignAgreement(ocaID,att,methodName);// added by ashwini for sign agrement record & attachment 
            }
            
            // if(refClass.Name == OCA_First_Financial_Disclosure){ 
            //     Online_Credit_Application__c oca = new Online_Credit_Application__c(Id=ocaId,First_link_response__c=WSResponse);
            //     update oca;
            //     system.debug('oca 647'+oca.First_link_response__c);
            //     }
            
        }
        catch( Exception e)  {
            system.debug(e.getMessage());
            //system.debug('Error at '+e.getMessage()+' at line '+e.getStackTraceString());
        }
        //system.debug('saveResponse '+saveResponse);
        return saveResponse;
        
    }
    
    public static GC_Utility.DetailedResponse saveAttachment(String att, Opportunity_Letter__c letterObj ,id ocaID,String network_Id,String methodName)
    {       
        GC_Utility.DetailedResponse result = new GC_Utility.DetailedResponse();
        ContentVersion conVer = new ContentVersion();
        Online_Credit_Application__c oca = GC_OnlineCreditAppController.getOCAById(ocaId);
        
        conVer.ContentLocation = 'S'; // S specify this document is in SF, use E for external files
        conVer.PathOnClient = letterObj.Letter_Type__c+'.pdf'; // The files name, extension is very important here which will help the file in preview.
        conVer.Title = letterObj.Letter_Type__c; // Display name of the files
        conVer.VersionData = EncodingUtil.base64Decode(att); // converting your binary string to Blog
        // system.debug('VersionData 417'+ conVer.PathOnClient);
        // system.debug('VersionData 418'+conVer.VersionData);
        // system.debug('VersionData 419'+EncodingUtil.base64Encode(conVer.VersionData));
        //   conVer.NetworkId = network_Id;
        //system.debug('^^^^^netwoekID'+network_Id+'UserId: '+userInfo.getUserId());
        if(Schema.sObjectType.ContentVersion.isCreateable()) insert conVer;
        system.debug('conVer'+conVer);
        
        Id conDoc = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:conVer.Id WITH SECURITY_ENFORCED].ContentDocumentId;
       // system.debug('Id conDoc'+conDoc);
        
        ContentDistribution cd = new ContentDistribution();
        cd.name = conVer.PathOnClient;
        cd.ContentVersionId = conVer.Id;
        cd.PreferencesAllowOriginalDownload = true;
        cd.PreferencesAllowPDFDownload = true;
        cd.PreferencesAllowViewInBrowser = true;
        cd.PreferencesNotifyOnVisit = false;
        cd.PreferencesPasswordRequired = true;
        //insert cd;
        // Checkmarx changes for US21802 -- START                
        List<ContentDistribution> listCDInsert = new List<ContentDistribution>{ cd };
        SObjectAccessDecision securityDecisionCDInsert = Security.stripInaccessible(AccessType.CREATABLE, listCDInsert);
        insert securityDecisionCDInsert.getRecords();               
        // Checkmarx changes for US21802 -- END
        // Update to remove password requirement while preserving the synchronously populated URL
        ContentDistribution insertedCd = (ContentDistribution) securityDecisionCDInsert.getRecords()[0];
        insertedCd.PreferencesPasswordRequired = false;
        update insertedCd;
       // system.debug('cd insert'+cd);
               
        ContentDocumentLink cde = createContentDocumentLink(conDoc,letterObj,ocaID); // Added by Santoshi to create pdf for Dealers.
        result.isSuccess = true;
        result.message = conDoc;
                
       // System.Debug(' Arrow 6.1.9'+conDoc);
        return result;
    }
    
    public static ContentDocumentLink createContentDocumentLink(String conDoc, Opportunity_Letter__c letterObj,
                                                                Id ocaId) {
                                                                    
                                                                    ContentDocumentLink cDe = new ContentDocumentLink();
                                                                    cDe.ContentDocumentId = conDoc;
                                                                    if (letterObj.Letter_Type__c.contains('OCA')) {
                                                                        cDe.LinkedEntityId = ocaId;
                                                                    }
                                                                                                                                        
                                                                    cDe.ShareType = 'I';
                                                                    if(Schema.sObjectType.ContentDocumentLink.isCreateable()) insert cDe;
                                                                   // System.Debug(' Arrow 460'+cDe);
                                                                    return cDe;
                                                                }
    
    
    public static void savePDFToSignAgreement(String ocaId,String att,String methodName)
    {
        Blob data = EncodingUtil.base64Decode(att);
       // System.Debug(' Arrow data'+data);
       // System.Debug(' Arrow data'+decodingUtil.base64Decode(data));
        System.Debug(' Arrow ocaId'+ocaId);
      //  List<Online_Credit_Application_Owner__c> ocaOwner = GC_OnlineCreditAppController.getOwnersByOCAId(ocaId);
      List<Online_Credit_Application_Owner__c> ocaOwner = new List<Online_Credit_Application_Owner__c>();
      ocaOwner = [select id, Signed__c, Online_Credit_Application__c from Online_Credit_Application_Owner__c where Online_Credit_Application__c =: ocaId and is_Primary__c = true WITH SECURITY_ENFORCED];
       // System.Debug(' ocaOwner 460'+ocaOwner);
        List<Signed_Agreement__c>  sag;
        if(ocaOwner.size()>0){
         sag = [SELECT Id  FROM Signed_Agreement__c 
                                          WHERE OCA_Related_Party__c =:ocaOwner[0].Id WITH SECURITY_ENFORCED];
        }else
        {
            sag = [SELECT Id  FROM Signed_Agreement__c 
            WHERE Online_Credit_Application__c =:ocaId WITH SECURITY_ENFORCED];
        }
        if(sag.size()>0){
        Attachment attachment = new Attachment();
        attachment.Body = data;
        if(methodName == FIRST){
            attachment.Name = SignedAgreementCAFirstLink;
        }else if(methodName == SECOND){
            attachment.Name = SignedAgreementNameCASecondLink;
            
        } else {
            attachment.Name = SignedAgreementNameCATHIRDLink;
        }
        attachment.ContentType = 'application/pdf';
        attachment.IsPrivate = false;
        attachment.ParentId = sag[0].Id;
        if(Schema.sObjectType.Attachment.isCreateable()) insert attachment;
        //System.Debug(' attachment 460'+attachment);
        }
    }
    
    //Create an attachment and link it to OCA owner
    @future
    public static void createRecordOnSignAgreement(String ocaId,String att, String methodName){

        list<Online_Credit_Application_Owner__c> primeOwner = new list<Online_Credit_Application_Owner__c>();
        list<Signed_Agreement__c> SignAgree = new List <Signed_Agreement__c>();
        Online_Credit_Application__c ocaRec = GC_OnlineCreditAppController.getOCAById(ocaId);
       Signed_Agreement__c sag = new Signed_Agreement__c();
        if(!String.isBlank(ocaId)){
            primeOwner = [select id, Signed__c, Online_Credit_Application__c from Online_Credit_Application_Owner__c where Online_Credit_Application__c =: ocaId and is_Primary__c = true WITH SECURITY_ENFORCED];
            //system.debug('511 primeOwner' +primeOwner);
            if(primeOwner.size()>0){
            SignAgree = [SELECT id from Signed_Agreement__c where OCA_Related_Party__c =:primeOwner[0].Id WITH SECURITY_ENFORCED];
            //system.debug('504 SignAgree' +SignAgree);

            }else {  //added by ankita to check pdf from oca object if isprimary is false 
                SignAgree = [SELECT id from Signed_Agreement__c where Online_Credit_Application__c =:ocaId WITH SECURITY_ENFORCED]; 
               // system.debug('506 SignAgree' +SignAgree);
            }
        }

        if(!String.isBlank(ocaId)){
            if (primeOwner.size()>0){ 
                sag.OCA_Related_Party__c = primeOwner[0].Id;
                Online_Credit_Application_Owner__c updatedPrimeOwner = new Online_Credit_Application_Owner__c();
                if(Schema.sObjectType.Online_Credit_Application_Owner__c.fields.id.isAccessible()) updatedPrimeOwner.id = primeOwner[0].id;
                //update updatedPrimeOwner;
                // Checkmarx changes for US21802 -- START                
                List<Online_Credit_Application_Owner__c> listPOwnerUpdate = new List<Online_Credit_Application_Owner__c>{updatedPrimeOwner};
                SObjectAccessDecision securityDecisionPOwnerUpdate = Security.stripInaccessible(AccessType.UPDATABLE, listPOwnerUpdate);
                update securityDecisionPOwnerUpdate.getRecords();               
                // Checkmarx changes for US21802 -- END                             
               // system.debug('517 SignAgree' + updatedPrimeOwner);
                
            }else{
                sag.Online_Credit_Application__c = ocaId;
                //system.debug('520 SignAgree' + sag.Online_Credit_Application__c);
            }
            sag.Name = SignedAgreementName;
        }

        if ((SignAgree == null || SignAgree.isEmpty())) {
            insert sag;
        }
        
        Online_Credit_Application__c ocaData3 = GC_OnlineCreditAppController.getOCAById(ocaId); // remove later

        savePDFToSignAgreement(ocaID,att,methodName); // added for sign agreement attachment
        
    }//end of signAttachment changes


    // Added by Ashwini to check CA Disclosure links are clicked or not
    @AuraEnabled
    public static boolean getSignAgreementRecord(String ocaId){
        if(!String.isblank(ocaId)){
            Boolean hasAccess = accessChecks(new Online_Credit_Application__c(id = ocaId));
            if(hasAccess == false){
                //System.debug('no access to records-');
                return null;
            }   
        }
        list<Online_Credit_Application_Owner__c> primeOwner = new list<Online_Credit_Application_Owner__c>();
        // List<Online_Credit_Application_Owner__c> ocaOwner = GC_OnlineCreditAppController.getOwnersByOCAId(ocaId);
        primeOwner = [select id, Signed__c, Online_Credit_Application__c from Online_Credit_Application_Owner__c where Online_Credit_Application__c =: ocaId and is_Primary__c = true WITH SECURITY_ENFORCED];
        //System.Debug(' ocaOwner 549'+primeOwner);
        List<Signed_Agreement__c> sag = new List<Signed_Agreement__c>();
        if(primeOwner.size()>0){
            sag = [SELECT Id  FROM Signed_Agreement__c 
                   WHERE OCA_Related_Party__c =:primeOwner[0].Id WITH SECURITY_ENFORCED];
            //System.Debug(' sag 556'+sag.size());
        }
        //added by ankita to check pdf from oca object if isprimary is false 
        else {
            sag = [SELECT id from Signed_Agreement__c where Online_Credit_Application__c =:ocaId WITH SECURITY_ENFORCED]; 
            //System.Debug(' sag 560'+sag);
        }
        //List<Attachment> attachment = [SELECT Id,Name FROM attachment WHERE (ParentId =: sag[0].Id) AND (Name =: SignedAgreementCAFirstLink) AND (Name =: SignedAgreementNameCASecondLink)];
        if(sag.size()!=0){
             
            List<Attachment> attachment = [SELECT Id,Name FROM attachment WHERE (ParentId =: sag[0].Id) WITH SECURITY_ENFORCED];
            System.Debug(' attachment 554'+attachment.size());
            String FirstLink;
            String SecondLink;
            if(attachment.size()>0){
                for (attachment att : attachment) {
                    // System.debug('attachment 558'+att);
                    // System.debug('attachment Name'+att.Name);
                    if (att.Name.contains(SignedAgreementCAFirstLink)){
                        FirstLink = SignedAgreementCAFirstLink;
                    }else if (att.Name.contains(SignedAgreementNameCASecondLink)){
                        SecondLink = SignedAgreementNameCASecondLink;
                    }
                }
            }
            
            // System.debug('FirstLink 568'+FirstLink);
            // System.debug('SecondLink 569'+SecondLink);
            
            if (!String.isBlank(FirstLink) && !String.isBlank(SecondLink)){
                // System.debug('In if is not blank');
                return true;
            }
        }
        return false;      
        
    }

    @AuraEnabled
    public static void getSignedDisclosureDoc(String ocaId,string signedValue){
        if(!String.isblank(ocaId)){
            Boolean hasAccess = accessChecks(new Online_Credit_Application__c(id = ocaId));
            if(hasAccess == false){
               // System.debug('no access to records-');
                return ;
            }   
        }
        updateFinancialDisclosure(ocaId);
        //   downloadedDocWrapper docWrap = new downloadedDocWrapper();
        
       // System.debug('In signedValue 580'+signedValue);
        List<Online_Credit_Application_Owner__c> ownerlist =   GC_OnlineCreditAppController.getOwnersByOCAId(ocaId);
        //System.debug('In ownerlist 814 == '+ownerlist);

        if(ownerlist.size()>0){
            ownerlist[0].Signed_Disclosure__c = signedValue;           
            //update ownerlist;
            // Checkmarx changes for US21802 -- START                
            List<Online_Credit_Application_Owner__c> listOwnerUpdate = ownerlist;
            SObjectAccessDecision securityDecisionOwnerUpdate = Security.stripInaccessible(AccessType.UPDATABLE, listOwnerUpdate);
            update securityDecisionOwnerUpdate.getRecords();               
            // Checkmarx changes for US21802 -- END             
            //   docWrap = generatePdfFromSignAndSubmit(ocaId,'First');           
        }
    }
    
    @AuraEnabled
    public static  downloadedDocWrapper getSignDisclosurePdf(String ocaId){
        if(!String.isblank(ocaId)){
            Boolean hasAccess = accessChecks(new Online_Credit_Application__c(id = ocaId));
            if(hasAccess == false){
               // System.debug('no access to records-');
                return null;
            }   
        }
         list<QuoteLineItem> QLI = new list<QuoteLineItem>();
         Opportunity_Letter__c OpportunityLetter = new Opportunity_Letter__c();
         OpportunityLetter.Letter_Type__c = 'OCA Customer Letter';
         SB_Ref_Table__c ocaLetter = [select Name, Class__c, Letter_Code__c, Country_Code__c, Company_Code__c, 
         Letter_Description__c, Manual_Fields__c from SB_Ref_Table__c where Letter_Description__c =:OCA_First_Financial_Disclosure_en_US WITH SECURITY_ENFORCED];
         System.Debug('letter ref = ' + ocaLetter); 

        SFWSSFrequestOppletter.iib_APP_DOC_getOpportunityLetterSFDCSOAP WSDoc = new SFWSSFrequestOppletter.iib_APP_DOC_getOpportunityLetterSFDCSOAP ();
            
        SFWSSFrequestOppletter.OpportunityLetterRequestType  request1 = new GC_OCA_OppLetterQueryUtil().populateToClass('OCA Customer Letter',ocaID,null,QLI,ocaLetter,OpportunityLetter);
        //System.Debug('WSREQUEST = ' + request1 ); 
        string WSResponse =  WSDoc.getOCAOpportunityLetter(request1).DocumentResponse;
        //System.Debug('WSResponse at line 336 = ' + WSResponse ); 
        SB_Utility toolkit = new SB_Utility();
        String error = toolkit.getError(WSResponse);
       // System.Debug('error 623 ' + error );
        String att = toolkit.getAttachment(WSResponse);
      //  System.Debug('att at 625' + att );
        downloadedDocWrapper docWrap = new downloadedDocWrapper ();
        GC_Utility.DetailedResponse saveResponse = new GC_Utility.DetailedResponse();
        
        saveResponse = saveAttachment(att, OpportunityLetter,ocaID,'','');
        //system.debug('i m after callout '+saveResponse);
        List<ContentDocument> documents;
                documents = [SELECT Id, Title FROM ContentDocument WHERE Id =: saveResponse.message WITH SECURITY_ENFORCED];//existing 
                //system.debug('i m after documents '+documents);
                if(documents != null && documents.size()>0 ){
                    docWrap.docPublicUrl = [SELECT Id, DistributionPublicUrl from ContentDistribution where ContentDocumentId =:documents[0].id].DistributionPublicUrl;
                    docWrap.isSuccess = true;
                    
                    //System.Debug(' docWrap.docPublicUrl' + docWrap.docPublicUrl+ '&type=invoice_pdf');
              
                }       
                
   
    savePDFToSignAgreement(ocaID,att,'Third');
   
    //system.debug('after  save pdf ');
    return docWrap;
   
    }
    
    public static void updateFinancialDisclosure(String ocaId){
        Online_Credit_Application__c oca = new Online_Credit_Application__c(Id=ocaId,Financial_Disclosure__c=true);
        update oca;

    }
    @AuraEnabled
    public static List<LabelTranslations> getLabelTranslation(List<string> sfdclabels,string locale){
        //system.debug('~~~ sfdclabels 707'+sfdclabels);
        string allTranlatedLabels = '{';
        List<LabelTranslations> lTs = new List<LabelTranslations>();
        for(String sfdclabel : sfdclabels){
            LabelTranslations lT = new LabelTranslations();
            lT.labelName = sfdclabel;
            lT.localeTranslation = (LabelTranslator.translate(sfdclabel, locale)).trim();
            lTs.add(lT);
            //String labelTranslated = (LabelTranslator.translate(sfdclabel, locale)).trim();
            //allTranlatedLabels += allTranlatedLabels=='{' ? '"'+sfdclabel +'":"' + labelTranslated+'"' : ',"'+sfdclabel +'":"' + labelTranslated+'"';
        }
        //allTranlatedLabels += '}';
        //system.debug('~~~~sfdclabels 719 '+allTranlatedLabels);
        return lTs;
    }
    public class LabelTranslations{
        @AuraEnabled
        public string labelName;
        @AuraEnabled
        public string localeTranslation;
    }    

  public static decimal getCreditAmount(Online_Credit_Application__c ocaData) {
        decimal creditAmount;
       try{ 
        string countryCode = GC_OCA_Utils.getLanguageLocale(ocaData.OCA_Locale__c);
        GC_OCA_Callout_Mapping__mdt getParentRec =[ Select Id,Country_Name__c from  GC_OCA_Callout_Mapping__mdt where Inactive__c = false AND Country_Name__c =:countryCode and Label =:CREDIT_LIMIT WITH SECURITY_ENFORCED]; //Added inactive field by navaneeth for configuring metadata 64482
        List<GC_OCA_Callout_Static_Value__mdt> childRecord = [Select Id,Attribute_Value__c,DeveloperName,Attribute_Name__c From  GC_OCA_Callout_Static_Value__mdt where GC_OCA_Callout_Mapping__c =:getParentRec.Id WITH SECURITY_ENFORCED]; 
        for(GC_OCA_Callout_Static_Value__mdt rec:childRecord){
            if(rec.DeveloperName.contains(ocaData.Account__r.BillingState) || rec.Attribute_Name__c.contains(ocaData.Account__r.BillingState) ){     
                creditAmount = decimal.ValueOf(rec.Attribute_Value__c);
            }
        }
    }
    catch(Exception e){
        system.debug(e.getMessage());
            system.debug('Error at '+e.getMessage()+' at line '+e.getStackTraceString());
    }
       return creditAmount;
    }

    //  New method to save the new mx fields values in Review Submit page US: 41324
    @AuraEnabled
    public static void SubmitFieldsUpdate(Online_Credit_Application__c oca)
    { 
       try
       {
        Boolean hasAccess = accessChecks(oca);
        if(hasAccess == false){
         //   System.debug('no access to records-');
            return ;
        }   
          List<Online_Credit_Application__c> listOCAUpdate = new List<Online_Credit_Application__c>{oca};
          SObjectAccessDecision securityDecisionOCAUpdate = Security.stripInaccessible(AccessType.UPDATABLE, listOCAUpdate);
          //system.debug('listOCAUpdate in submit:' + securityDecisionOCAUpdate);
          update securityDecisionOCAUpdate.getRecords();        
       }
       catch(exception e)
       {
           system.debug('error in SubmitFieldsUpdate '+ e);
       }
    }
    private static Boolean accessChecks(Online_Credit_Application__c ocaDataRec){
        User currentUser = GC_OnlineCreditAppController.GetUserByID(Userinfo.getUserId());
        Online_Credit_Application__c ocaData = new Online_Credit_Application__c();
        system.debug ('check ocaData recrd = ' + ocaDataRec);
        if(ocaDataRec != null && !string.isblank(ocaDataRec.Id)) {
            String ocaDataId = String.escapeSingleQuotes(ocaDataRec.Id);
            
            List<String> accIdset = new List<String>();
            if(!String.isblank(currentUser.ContactId) ) {
                
                
                accIdset = GC_OCA_Utils.getAccContactRelation(currentUser.ContactId);
                //system.debug ('check accIdset recrd = ' + accIdset);
                List<Online_Credit_Application__c> ocaDataList = [Select Id,Business_Contact__c,Account__c From Online_Credit_Application__c Where Id = :ocaDataId and Business_Contact__c = :currentUser.ContactId 
                                                                  and Account__c in :accIdset];
                if(ocaDataList.isEmpty()){
                   // System.debug('no access  OCA-'+ocaDataList);
                    return false;
                } else {
                    //system.debug ('has access ');
                    ocaData = ocaDataList[0];
                }
                // Added check to identify if the logged in user has access to Contact and Account.
                String contactId = String.escapeSingleQuotes(ocaData.Business_Contact__c );
                List<Contact> allowedContacts = [Select Id From Contact where Id = :ocaData.Business_Contact__c and 
                                                 AccountId in:accIdset WITH USER_MODE];
                if(allowedContacts.isEmpty()){ 
                    //System.debug('checking contactlist-'+allowedContacts);
                    return false;
                } else {
                    System.debug('has access contact');
                    return true;
                }
            } else{
                return false;
            }
        }
        //else if(ocaDataRec != null && string.isblank(ocaDataRec.Id)){
        //   return true;
       // }
        
        return false;
    }

    // private static user GetUserByID(String usrId){
    //     String userId = String.escapeSingleQuotes(usrId);
    //     List<User> usrList = [Select Id,ContactId,AccountId,ProfileId,UserType From User WHERE Id = :usrId ];
    //     System.debug('checking user list--'+usrList);
    //     if(!usrList.isEmpty()){
    //         return usrList[0];
    //     }

    //     return new User();
    // }

//Added by AK - US: 49539
@AuraEnabled
public static GC_OCA_TermsAndConditionsController.InitializationWrapper getCatCardCustomerAgreement(String langLocale) {
    GC_OCA_TermsAndConditionsController.InitializationWrapper initializationData = new GC_OCA_TermsAndConditionsController.InitializationWrapper();
    try {
        system.debug('check langLocale --'+ langLocale);
        //Added SYSTEM_MODE as part of UserStory#60646 for CLI Scan 3/7/25
        List<Terms_and_Agreement__c> catTCSList = [
            SELECT Id, Agreement_Body__c
            FROM Terms_and_Agreement__c
            WHERE is_active__c = true
            AND Cat_Card_Customer_Agreement__c = true
            AND Language_Locale__c = :langLocale WITH SYSTEM_MODE // WITH USER_MODE obj owd is private, no sharing rule or sharing settings found for providing record access to Community user's
        ];

        system.debug('check catTCSList --'+ catTCSList);

        if (!catTCSList.isEmpty()) {
            initializationData.tcs = catTCSList[0].Agreement_Body__c;
            initializationData.catAgreementId = catTCSList[0].Id;
            initializationData.isSuccess = true;
        } else {
            initializationData.isSuccess = false;
            initializationData.message = 'No matching Terms & Conditions found.';
        }
    } catch (Exception ex) {
        initializationData.isSuccess = false;
        initializationData.message = ex.getMessage() + ' at line ' + ex.getStackTraceString();
    }

    return initializationData;
}
}