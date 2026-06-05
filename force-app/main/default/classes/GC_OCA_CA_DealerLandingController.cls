public with sharing class GC_OCA_CA_DealerLandingController {
    public static final String APPROVED = 'Approved';
    public static final String DECLINED = 'Declined';
    public static final String APPROVED_WITH_CONDITIONS = 'Approved with Conditions';
    public static final string[] DEALER_VIEW_OCA_STATUSES = new String[]{'Submitted','Approved','Declined','Primary Application', 'Waiting on Co-Applicants'};

    public static final string[] AU_DEALER_VIEW_OCA_STATUSES = new String[]{'Submitted','Approved','Approved with Conditions','Declined'};
   // public static final stirng[] ocaRecordType = { label: 'Sí', value: 'Yes' },
   public static final string OCA_OBJECT_RECORDTYPE_CATCARD = 'Cat_Card_Record_Type';
   public static final string OCA_OBJECT_RECORDTYPE_RETAIL = 'OCA_Retail_Record_Type';
   public static final string OCA_OBJECT_RECORDTYPE_DUAL = 'OCA_Dual_Record_Type';
   public static final string OCA_OBJECT_RECORDTYPE_PAPER = 'Paper_App_Cat_Card'; // added OCA type as part of #89631
   public static final string CATCARD = 'Cat Card';
   public static final string RETAIL = 'Retail';
   public static final string DUAL = 'Dual';
   public static final string EN_US = 'en_US';

      
     public class OCAWrapper{
         
         @AuraEnabled public string customerName {get; set;}
         @AuraEnabled public string ocaName {get; set;}
         @AuraEnabled public string recordType {get; set;}
         @AuraEnabled public string status {get; set;}
         @AuraEnabled public Date submittedOn {get; set;}
         @AuraEnabled public string cssClassName{get;set;}
         @AuraEnabled public string ID{get;set;} 
         @AuraEnabled public string primaryName{get;set;}
         @AuraEnabled public string address{get;set;}
         @AuraEnabled public string phoneNumber{get;set;}
         @AuraEnabled public string email{get;set;}
         @AuraEnabled public Boolean isJoint{get;set;}
         @AuraEnabled public string DealertermsAccepted{get;set;} //Adding this as part of story #56454
         @AuraEnabled public string businessType{get;set;}
         @AuraEnabled public List<Online_Credit_Application_Owner__c> coowners {get; set;} //Added for US 41536
         //@AuraEnabled public Boolean disableCoApp{get;set;} //Added for US 41536
         @AuraEnabled public Boolean hasLicenseFile{get; set;} //Added for US #62492
         @AuraEnabled public String ocaType{get; set;}
       
     }
    
     @AuraEnabled
     public static List<OCAWrapper> getApplicationsByDealerAccountId(){
         return getAndFilterApplicationsByDealerAccountId(null,null);
     }

    @AuraEnabled
    public static user getUserInfo() {
        return GC_Utility.currentUser;
    }
    // Added as part of UserStory#88191
     @AuraEnabled
    public static List<Dealer_Location__c> getDealerLocation(){
            try{
                User dept = [select Department from User where id = :UserInfo.getUserId()  ];
                String deptCode = dept.Department;
                //system.debug('@@@dept@@@@'+deptCode);
                //Dealer_Location__c parentCode = [SELECT  Dealer_Code__c from Dealer_Location__c WHERE name =:deptCode with system_mode];
                //system.debug('@@@dept@@@@'+parentCode);
                //List<Dealer_Location__c> dealerCode = [SELECT  name from Dealer_Location__c WHERE Dealer_Code__c =:parentCode.Dealer_Code__c with system_mode];
                //system.debug('@@@dealerCode@@@@'+dealerCode);
                //if(!dealerCode.isEmpty()){return dealerCode;}
                GC_OCA_CA_DealerLandingController.QueryUtility qr = new GC_OCA_CA_DealerLandingController.QueryUtility();
				List<Dealer_Location__c> dl = qr.getDealerLocation(deptCode);
                return dl;
            }catch(Exception e){
                System.debug(e.getMessage());
                throw new AuraHandledException(e.getMessage());
            }
        //return null;
    } 
    

    @AuraEnabled
    public static List<OCAWrapper> getAndFilterApplicationsByDealerAccountId(String datePeriod,String dealerCode) {
        try {
            List<OCAWrapper> response = new List<OCAWrapper>();
            User loginUserObj = GC_Utility.currentUser;
            Id dealerAccountId = loginUserObj.AccountId;
            TA_Country__c taCountry = GC_OnlineCreditAppController.getCountrySettingvalue();
            Boolean isDualEnable = taCountry.Enable_Dual_Design__c;
    
            String query = 'SELECT Id, Name, ToLabel(Status__c) statusLabel, Business_Contact__r.Name, OCA_Locale__c, Customer_name__c, Account__r.Business_Type__c, Status__c, OCA_Submitted_Date__c, RecordType.DeveloperName,';
            query += ' Account__r.BillingAddress, Business_Phone__c, isJointApp__c, Business_Contact__c, Primary_Applicant_Email__c, Dealer_Terms_Accepted__c, Equipment__c, Work_Tools__c, Parts_Sevices__c,Rental__c,';
            query += ' (SELECT Id, Contact__r.Name, Contact__r.Email, Business_Email__c, Business_Name__c, First_Name__c, Last_Name__c, Co_Applicant_Type__c, Signed__c, Is_Primary__c FROM Online_Credit_Application_Owners__r)';
            query += ' FROM Online_Credit_Application__c';

            if(loginUserObj.Portal_Country__c == 'AU')
                query += ' WHERE Status__c IN :AU_DEALER_VIEW_OCA_STATUSES AND isJointApp__c = TRUE AND Dealer_Name__c = :dealerAccountId';
            else
                //query += ' WHERE Status__c IN :DEALER_VIEW_OCA_STATUSES AND isJointApp__c = TRUE AND Dealer_Name__c = :dealerAccountId';
                query += ' WHERE Status__c IN :DEALER_VIEW_OCA_STATUSES';
                //removed isJointApp__c = true condition as a part of 97801 user story;
            
            if (datePeriod == 'LAST_N_MONTHS:6' || datePeriod == 'LAST_N_MONTHS:3' || datePeriod == 'LAST_WEEK' || datePeriod == 'THIS_WEEK' || datePeriod == 'LAST_MONTH' || datePeriod == 'THIS_MONTH' || datePeriod == 'TODAY') {
                query += ' AND OCA_Submitted_Date__c = ' + datePeriod;
            } else if (datePeriod == 'notSubmitted') {
                query += ' AND OCA_Submitted_Date__c = NULL';
            }
            if(dealerCode != null && dealerCode !='All')
            {
                query += ' AND Dealer_Name__r.Dealer_Code_del__c =:dealerCode'; 
            }
    
            query += ' WITH USER_MODE ORDER BY OCA_Submitted_Date__c DESC, Id DESC NULLS LAST';
            List<Online_Credit_Application__c> applications = Database.query(String.escapeSingleQuotes(query)); // US: 105822

            // 72769 : Return empty respone if no OCA found
            if( applications == null || applications.isEmpty() ) {
                return  new  List<OCAWrapper>();
            }
    
            Set<Id> ocaIds = new Set<Id>();
            for (Online_Credit_Application__c app : applications) {
                ocaIds.add(app.Id);
            }
    
            // 1. Query related doc links
            Map<Id, Set<Id>> ocaToDocIds = new Map<Id, Set<Id>>();
            List<ContentDocumentLink> docLinks = [
                SELECT ContentDocumentId, LinkedEntityId
                FROM ContentDocumentLink
                WHERE LinkedEntityId IN :ocaIds
            ];
            for (ContentDocumentLink link : docLinks) {
                if (!ocaToDocIds.containsKey(link.LinkedEntityId)) {
                    ocaToDocIds.put(link.LinkedEntityId, new Set<Id>());
                }
                ocaToDocIds.get(link.LinkedEntityId).add(link.ContentDocumentId);
            }
    
            // 2. Query only license-related ContentVersions
            Set<Id> allDocIds = new Set<Id>();
            for (Set<Id> docSet : ocaToDocIds.values()) {
                allDocIds.addAll(docSet);
            }
    
            Set<Id> docsWithLicense = new Set<Id>();
            if (!allDocIds.isEmpty()) {
                List<ContentVersion> licenseVersions = [
                    SELECT ContentDocumentId
                    FROM ContentVersion
                    WHERE ContentDocumentId IN :allDocIds
                    AND OCA_Category__c = 'OCA ID'
                    AND FileType IN ('PNG', 'JPG', 'JPEG', 'GIF', 'PDF')
                ];
                for (ContentVersion v : licenseVersions) {
                    docsWithLicense.add(v.ContentDocumentId);
                }
            }
    
            // 3. Build map of OCAId → hasLicenseFile
            Map<Id, Boolean> ocaHasLicense = new Map<Id, Boolean>();
            for (Id ocaId : ocaToDocIds.keySet()) {
                for (Id docId : ocaToDocIds.get(ocaId)) {
                    if (docsWithLicense.contains(docId)) {
                        ocaHasLicense.put(ocaId, true);
                        break;
                    }
                }
            }
    
            for (Online_Credit_Application__c app : applications) {
                OCAWrapper record = new OCAWrapper();
                record.ID = app.Id;
                record.customerName = app.Customer_name__c;
                record.businessType = app?.Account__r?.Business_Type__c;
                record.ocaName = app.Name;
                record.DealertermsAccepted = app.Dealer_Terms_Accepted__c;
                record.status = (String) app.get('statusLabel');
                record.isJoint = app.isJointApp__c;
                if (record.status == 'Primary Application') {
                    record.status = System.Label.GC_OCA_InProcess;
                }
                record.submittedOn = app.OCA_Submitted_Date__c;
    
                // RecordType mapping
                if (app.RecordType.DeveloperName == OCA_OBJECT_RECORDTYPE_CATCARD) {
                    record.recordType = System.Label.GC_OCA_CatCard;
                } else if (app.RecordType.DeveloperName == OCA_OBJECT_RECORDTYPE_RETAIL) {
                    record.recordType = System.Label.GC_OCA_Equipment;
                } else if (app.RecordType.DeveloperName == OCA_OBJECT_RECORDTYPE_DUAL) {
                    record.recordType = System.Label.GC_OCA_Equipment_Financing;
                } else if (app.RecordType.DeveloperName == OCA_OBJECT_RECORDTYPE_PAPER) {
                    record.recordType = System.Label.GC_OCA_Paper;
                }
    
                record.coowners = new List<Online_Credit_Application_Owner__c>();
                //record.disableCoApp = true;
                system.debug('owners ~~~ : '+app.Online_Credit_Application_Owners__r.isEmpty());
                if (!app.Online_Credit_Application_Owners__r.isEmpty()) {
                    for (Online_Credit_Application_Owner__c coowner : app.Online_Credit_Application_Owners__r) {
                        system.debug('owners ~~~11 : '+coowner);
                        if (coowner.Is_Primary__c == true) {
                            record.primaryName = coowner.Contact__r.Name;
                            record.email = coowner.Contact__r.Email;
                        } else {
                            record.coowners.add(coowner);
                            //record.disableCoApp = false;
                        }
                    }
                } else {
                    record.primaryName = app.Business_Contact__r.Name;
                    record.email = app.Primary_Applicant_Email__c;
                }
    
                record.address = app.Account__r?.BillingAddress?.getStreet() + ', ' +
                                 app.Account__r?.BillingAddress?.getCity() + ', ' +
                                 app.Account__r?.BillingAddress?.getState() + ', ' +
                                 app.Account__r?.BillingAddress?.getPostalCode() + ', ' +
                                 app.Account__r?.BillingAddress?.getCountry();
    
                record.phoneNumber = app.Business_Phone__c;
                record.cssClassName = app.Status__c == APPROVED ? 'rowGreen' :
                                      app.Status__c == APPROVED_WITH_CONDITIONS ? 'rowGreen' :
                                      (app.Status__c == DECLINED ? 'rowRed' : 'rowBlack');
    
                record.hasLicenseFile = ocaHasLicense.containsKey(app.Id) && ocaHasLicense.get(app.Id);

                List<String> categories = new List<String>();
                if (app.Equipment__c) categories.add('Equipment');
                if (app.Work_Tools__c) categories.add('Work Tools');
                if (app.Parts_Sevices__c) categories.add('Parts & Services');
                if (app.Rental__c) categories.add('Rental');
                record.ocaType = String.join(categories, '\n');
    
                // Filter
                if (isDualEnable && app.OCA_Locale__c == EN_US) {
                    response.add(record);
                } else if (app.isJointApp__c) {
                    response.add(record);
                }
            }
    
            return response;
    
        } catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());
            return new List<OCAWrapper>();
        }
    }

     @AuraEnabled
     public static GC_OCALandingController.userResponse getRunningUser() {
        
        return GC_OCALandingController.getRunningUser();
     }
     
     @AuraEnabled
     public static GC_OCA_DetailController.OCAInformationWrapper getApplicationByID(ID ocaID) {
        list<sobject> ocaRec = AccessControllUtil.AccessCheck(ocaID);
        if (ocaRec.size() == 0)
            throw new AuraHandledException('Access denied');
        return GC_OnlineCreditAppController.getApplicationByID(ocaID);
     }
    
    @AuraEnabled
     public static GC_OCALandingController.downloadedDocWrapper generateDealerPdf(ID ocaID, string locale){ // If dealer will not have access to OCAID Pdf will not be generated, the check is done is the generateopportunityletter class.
        list<sobject> oppRec = AccessControllUtil.AccessCheck(ocaID);
        if (oppRec.size() == 0){
            throw new AuraHandledException('Access denied'); 
        }
        Online_Credit_Application__c oca =  GC_OCA_Utils.getOcaApplication(ocaID);
         //Commenting this code for story 56454 as it is no longer used on OCA and we cannot have dependency on this field.
      //  if (!oca.isJointApp__c){
      //      throw new AuraHandledException('Access denied'); 
      //  }
         String letterNameDescription = GC_OCALandingController.DEALER_LETTER;
              string result = '';
        // User currentUser = GetUserByID(userinfo.getUserId());
         if(oca == null || (oca != null && (!String.isBlank(oca.opportunity__c) || !String.isBlank(oca.ownerId)))){
             oca = GC_OCA_Utils.getOcaApplication(oca.id);
             System.Debug('check Owner id'+oca.ownerId + 'opp'+oca.opportunity__c);
             
            
         }
     
         User userlang = GC_Utility.currentUser;
         system.debug('userlang=='+userlang);
        // userObject = userlang;
         System.Debug('Opp id = ' + oca.Opportunity__c);
         GC_OCALandingController.downloadedDocWrapper docWrap = new GC_OCALandingController.downloadedDocWrapper ();
         list<QuoteLineItem> QLI = new list<QuoteLineItem>();//[select id from QuoteLineItem where quoteId =: q.id];
         string pdfLanguage = 'en_AU';
        
         if (userlang != null && userlang.Portal_Language__c != null & userlang.Portal_Language__c != ''){
           
             pdfLanguage = userlang.Portal_Language__c;
             System.debug('pdfLanguage '+pdfLanguage);
               System.debug('test1');
         }
         else if( userlang != null && userlang.Portal_Locale__c != null & userlang.Portal_Locale__c != '') {
               System.debug('test2');
             pdfLanguage = userlang.Portal_Locale__c;
         }
         
        System.Debug('==> pdfLanguage' + pdfLanguage);
        System.Debug('==> letterNameDescription' + letterNameDescription);

        string letterName = '';
        if(oca.Dealer_Name__c != null){
           oca = [SELECT id,Opportunity__c,Dealer_Name__r.Enrolled_in_Pilot_Program__c
                   FROM Online_Credit_Application__c where id = :ocaID
                    WITH USER_MODE 
                   limit 1 ];
            
            list<Account> accounts = new list<Account>();
            string query = '';
            Id dealerId = oca.Dealer_Name__c;
                   
            query = 'SELECT Id, Enrolled_in_Pilot_Program__c';
            query = query + ' FROM Account WHERE Id =: dealerId';
                   
            accounts = GC_OCA_ApplicantInformation_SytemContext.executeDealerPilotQuery(query, dealerId);     
                   
            if (accounts.size() > 0) {              
                if(accounts[0].Enrolled_in_Pilot_Program__c == true){
                    string dealerPilot = GC_OCALandingController.DEALER_PILOT;
                    letterName = letterNameDescription + dealerPilot + pdfLanguage;
                }
                else{
                        letterName = letterNameDescription + pdfLanguage;
                    }
                }          
            }
            else{
                letterName = letterNameDescription + pdfLanguage; 
        }
         
         System.Debug(' ==> letterName' + letterName);

        List<SB_Ref_Table__c> ocaLetters = new List<SB_Ref_Table__c>();
        ocaLetters = [select Name, Class__c, Letter_Code__c, Country_Code__c, Company_Code__c, 
                                         Letter_Description__c, Manual_Fields__c from SB_Ref_Table__c where Letter_Description__c =: letterName WITH SECURITY_ENFORCED];
        
        try{
            if( ocaLetters.size() > 0 ){
                System.Debug('letter ref = ' + ocaLetters[0]);
                GC_Utility.DetailedResponse response = generateOppController.generateOpportunityLetter('OCA Customer Letter', ocaId, null, QLI, ocaLetters[0]);
                result = response.message;
            }
        }catch(Exception e)
        {
            System.Debug('checkk 111'+e.getStackTraceString());
            System.Debug('getMessage '+e.getMessage()); System.Debug('getLineNumber '+e.getLineNumber());
        }
 
         if(result !='' ){
              List<ContentDocument> documents;
              documents = [SELECT Id, Title FROM ContentDocument WHERE Id =:result ];
         
             if(documents != null && documents.size()>0 ){
                // US:101111
                // US: 106461 reverting the contentdowloadurl as the scan is blocking users from opening dealer pdf
                 docWrap.docPublicUrl = [SELECT Id, DistributionPublicUrl from ContentDistribution where ContentDocumentId =:documents[0].id].DistributionPublicUrl;
                 docWrap.isSuccess = true;
                 
                 System.Debug(' docWrap.docPublicUrl' + docWrap.docPublicUrl+ '&type=invoice_pdf');
             } 
         }  
         return docWrap;
 }
    
    //Adding this new method as part of story #56454
    @AuraEnabled
    public static string getPathPrefix() { 
        String sitePrefix = Site.getPathPrefix().removeEnd('/s');
        System.debug('sitePrefix: '+sitePrefix);
      //  String pathprefix = Site.getPathPrefix().removeEnd('/s');
        return sitePrefix;
    }
    //Ending this new method as part of story #56454

     
    @AuraEnabled
    public static string dealerResendCoApEmail (Online_Credit_Application_Owner__c owner){
       // return GC_OCALandingController.resendCoApEmail(owner);
       DealerResendEmail dealerEmail = new DealerResendEmail();
        return dealerEmail.executeResendCoApEmail(owner);
    }

    // 2. THE PRIVATE INNER CLASS 
    // -------------------------------------------------------------------------
    private without sharing class DealerResendEmail {
        
        public string executeResendCoApEmail(Online_Credit_Application_Owner__c owner) {
             // System.Debug('owner  owner' + owner);
        string result = '';
        Online_Credit_Application__c oca = [select id, Expiration_Timestamp__c, Mexico_Business_type__c from Online_Credit_Application__c where id IN (select Online_Credit_Application__c from Online_Credit_Application_Owner__c where id =:owner.Id)
                                            with USER_MODE
                                           ];
        list<Online_Credit_Application_Owner__c> owners =  new list<Online_Credit_Application_Owner__c>();
        owners.add(owner);
        
        //System.debug('oca'+oca);
        try{            
            // update the encrypted string so the email link expiration date is reset
            updateOwnerEncryptedString(owners, oca);     
            
            owner.Activated_Flag__c = true;
            owner.Activated_Timestamp__c = system.now();
           // System.debug('owner.id'+owner.id);
            //update owner;
            
                // Checkmarx changes for US21808 -- START               
                List<Online_Credit_Application_Owner__c> listOwnerUpdate = new List<Online_Credit_Application_Owner__c>{ owner };
                SObjectAccessDecision securityDecisionOwnerUpdate = Security.stripInaccessible(AccessType.UPDATABLE, listOwnerUpdate);
                update securityDecisionOwnerUpdate.getRecords();                
                // Checkmarx changes for US21808 -- END            
            
            owner.Activated_Flag__c = false;  
            //update owner;
            securityDecisionOwnerUpdate = Security.stripInaccessible(AccessType.UPDATABLE, listOwnerUpdate);
            update securityDecisionOwnerUpdate.getRecords();                            
            oca.Expiration_Timestamp__c = null;
            //update oca;
            
                // Checkmarx changes for US21808 -- START               
                List<Online_Credit_Application__c> listOCAUpdate = new List<Online_Credit_Application__c>{ oca };
                SObjectAccessDecision securityDecisionOCAUpdate = Security.stripInaccessible(AccessType.UPDATABLE, listOCAUpdate);
                update securityDecisionOCAUpdate.getRecords();   
                     
                // Checkmarx changes for US21808 -- END               
            
            oca.Expiration_Timestamp__c = system.now().addhours(48);
           // update oca;
            securityDecisionOCAUpdate = Security.stripInaccessible(AccessType.UPDATABLE, listOCAUpdate);
            update securityDecisionOCAUpdate.getRecords();             
            result = 'success';
        }
        catch (Exception e){
            result = 'update failed';
        }
        return result;
        }

        private void updateOwnerEncryptedString(list<Online_Credit_Application_Owner__c> ocaOwners, Online_Credit_Application__c ocaData) {
            
            // if submitter is the first owner, mark owner as signed before updating oca status to prevent additional email
            if(!ocaOwners.isEmpty()){
                list<Online_Credit_Application_Owner__c> updatedOwner = new list<Online_Credit_Application_Owner__c>();
                    for (Online_Credit_Application_Owner__c o: ocaOwners){
                        string primeName = '';
                        if (o.Is_Primary__c == true){
                            o.Signed__c = true;
                            primeName = o.Contact__r.Name;
                            updatedOwner.add(o);
                        }
                        // added condition for mx so that additional owner can be signed before submitted.
                        else 
                        if((o.Is_Primary__c == false && o.Related_Party_Type__c != '' 
                        && (o.Co_Applicant_Type__c == '' || o.Co_Applicant_Type__c == null)) 
                        && ocaData.Mexico_Business_type__c == true)
                        {
                            o.Signed__c = true;
                            updatedOwner.add(o); 
                        }
                        else{
                            o.Encrypted_String__c = GC_OnlineCreditAppController.encryptString(o);
                            o.Primary_Applicant_Name__c =  primeName;
                            o.User_Locale__c = GC_Utility.currentUser.Portal_locale__c;
                            //Generate Encrypted String Link 
                            o.Encrypted_String_Link__c = GC_OCA_ApplicantInformationController.getEncryptedStringLink(o.Encrypted_String__c, o.User_Locale__c);
                            updatedOwner.add(o);
                        }
                    }
              //  update updatedOwner;//comment later
                // Checkmarx changes for US21809 -- START        
                Database.update(updatedOwner, true, AccessLevel.SYSTEM_MODE); //without sharing so that Encrypted_String__c which is not allowed to the customer user can be written for oca co applicant
                // Checkmarx changes for US21809 -- END
            }
        }
    }
    // -------------------------------------------------------------------------
    
    //Adding this new method as part of story #62492 Krishna Sanka
    /**     @AuraEnabled
        public static List<String> getLicenseImageBase64Urls(Id ocaId) {
            List<String> imageUrls = new List<String>();
            String docExpId;
            // Getting linked ContentDocuments 
            List<ContentDocumentLink> links = [
                SELECT ContentDocumentId
                FROM ContentDocumentLink
                WHERE LinkedEntityId = :ocaId
                WITH USER_MODE
            ];
        
            if (links.isEmpty()) return imageUrls;
        
            Set<Id> docIds = new Set<Id>();
            for (ContentDocumentLink link : links) {
                docIds.add(link.ContentDocumentId);
            }
        
            // Get image versions with 'OCA ID' category
            List<ContentVersion> versions = [
                SELECT Id, VersionData, FileType,isCVADocument__c,Doc_Express_Id__c 
                FROM ContentVersion
                WHERE ContentDocumentId IN :docIds
                AND OCA_Category__c = 'OCA ID'
                AND FileType IN ('PNG', 'JPG', 'GIF')
                WITH USER_MODE
                ORDER BY LastModifiedDate DESC
            ];
            String docExpMimeType ='image/png';
            for (ContentVersion version : versions) {
                String mimeType = 'image/png';
                if (version.FileType == 'JPG') mimeType = 'image/jpeg';
                if (version.FileType == 'GIF') mimeType = 'image/gif';
                if(!version.isCVADocument__c){
                    String base64 = EncodingUtil.base64Encode(version.VersionData);
                    String dataUrl = 'data:' + mimeType + ';base64,' + base64;
            
                    imageUrls.add(dataUrl);
                }else if(String.isNotBlank(version.Doc_Express_Id__c) && version.isCVADocument__c){
                    docExpId = version.Doc_Express_Id__c;
                    docExpMimeType = mimeType;
                }
            }
            if(String.isNotBlank(docExpId)){
                String dataUrl = getFileFromDocExpress(docExpId,ocaId, docExpMimeType);
                System.debug('>>>>>>>>>>dataUrl'+dataUrl);
                if(String.isNotBlank(dataUrl)){
                    imageUrls.add(dataUrl);
                }
            }
            
            return imageUrls;
        } 
    
    // Replace the existing getLicenseImageBase64Urls method with this one
@AuraEnabled
public static List<String> getLicenseImageUrls(Id ocaId) {
    List<String> imageUrls = new List<String>();

    try {
        String pathPrefix = Site.getPathPrefix().removeEnd('/s');

        List<ContentDocumentLink> links = [
            SELECT ContentDocumentId
            FROM ContentDocumentLink
            WHERE LinkedEntityId = :ocaId
            WITH USER_MODE
        ];
        if (links.isEmpty()) return imageUrls;

        Set<Id> docIds = new Set<Id>();
        for (ContentDocumentLink link : links) {
            docIds.add(link.ContentDocumentId);
        }

        List<ContentVersion> versions = [
            SELECT Id, FileType, ContentDocumentId, Uploaded_to_DocExpress__c, Doc_Express_Id__c
            FROM ContentVersion
            WHERE ContentDocumentId IN :docIds
              AND OCA_Category__c = 'OCA ID'
              AND FileType IN ('PNG', 'JPG', 'JPEG', 'GIF')
            WITH USER_MODE
            ORDER BY LastModifiedDate DESC
        ];

        for (ContentVersion version : versions) {
            if (!version.Uploaded_to_DocExpress__c) {
                // File is still in Salesforce
                String url = pathPrefix + '/sfc/servlet.shepherd/version/download/' + version.Id;
                imageUrls.add(url);
            } else if (String.isNotBlank(version.Doc_Express_Id__c) && version.Uploaded_to_DocExpress__c) {
                // File was uploaded to DocExpress — get base64-encoded data URL
                String mimeType = 'image/png';
                if (version.FileType == 'JPG' || version.FileType == 'JPEG') mimeType = 'image/jpeg';
                else if (version.FileType == 'GIF') mimeType = 'image/gif';

                String dataUrl = getFileFromDocExpress(version.Doc_Express_Id__c, ocaId, mimeType);
                System.debug('@@@dataUrl' +dataUrl);
                if (String.isNotBlank(dataUrl)) {
                    imageUrls.add(dataUrl); // Already a full "data:image/..." URI
                }
                
            }
        }

    } catch (Exception e) {
        System.debug('Error retrieving image URLs: ' + e.getMessage());
    }

    return imageUrls;
} */

    //End of Changes #62492

    /* 
        * Ticket 41533 
        * To fetch the driver's licence from doc express
        * date 16/4/2025

   public static String getFileFromDocExpress(String docExpId, Id ocaId, String docExpMimeType) {
    String fileDownloadUrl;
    try {
        List<Online_Credit_Application__c> lstOCA = [
            SELECT Business_Contact__r.MailingCountry 
            FROM Online_Credit_Application__c 
            WHERE Id = :ocaId 
            WITH USER_MODE
        ];

        String country = lstOCA[0].Business_Contact__r.MailingCountry;

        HttpRequest req = new HttpRequest();
        HttpResponse res;
        Http http = new Http();

        req.setMethod('POST');
        req.setTimeout(120000);
        req.setEndpoint('callout:GISDataPower_FPDMiddleware_FN_GetDocument');

        String body = '<GetDocument>' +
                      '<Id>' + docExpId + '</Id>' +
                      '<UserId>CRMSupport</UserId>' +
                      '<Source>DocuSign</Source>' +
                      '<Country>' + country + '</Country>' +
                      '</GetDocument>';
        req.setBody(body);

        res = http.send(req);
        Dom.Document doc = res.getBodyDocument();
        Dom.XmlNode rootElement = doc.getRootElement();

        Dom.XmlNode respStatusElement = rootElement.getChildElement('RESPONSE_STATUS', null);
        String responseMessage = respStatusElement.getChildElement('RESPONSE_MESSAGE', null).getText();
        String responseSeverity = respStatusElement.getChildElement('RESPONSE_SEVERITY', null).getText();

        if (responseMessage == 'SUCCESS' && responseSeverity == 'INFO') {
            // Instead of returning base64, parse for file location URL from response (assumed structure update)
            Dom.XmlNode docUrlNode = rootElement.getChildElement('DocumentUrl', null);
            if (docUrlNode != null) {
                fileDownloadUrl = docUrlNode.getText();
            }
        }

        System.debug('>>> DocExpress direct file URL: ' + fileDownloadUrl);
    } catch (Exception ex) {
        System.debug('Error retrieving file from DocExpress: ' + ex.getMessage());
    }

    return fileDownloadUrl;
} */
    
        public class LicenseImageResponse {
            @AuraEnabled public List<String> imageUrls { get; set; }
            @AuraEnabled public Map<String, String> documentSourceMap { get; set; }
            @AuraEnabled public List<String> missingDocExpressIds { get; set; }
            @AuraEnabled public Boolean hasMissingDocExpressFiles { get; set; }
            @AuraEnabled public Boolean isError { get; set; }
            @AuraEnabled public String errorMessage { get; set; }
            @AuraEnabled public Boolean isHeapSizeError { get; set; } 
            @AuraEnabled public Boolean isImageNotFound { get; set; } 

            

            public LicenseImageResponse() {
                imageUrls = new List<String>();
                documentSourceMap = new Map<String, String>();
                missingDocExpressIds = new List<String>();
                hasMissingDocExpressFiles = false;
                isError = false;
                errorMessage = '';
                isHeapSizeError = false;
                isImageNotFound = false;
            }
        }


    @AuraEnabled
    public static LicenseImageResponse getLicenseImageUrls(Id ocaId) {
        LicenseImageResponse result = new LicenseImageResponse();
    
        try {
            String pathPrefix = Site.getPathPrefix().removeEnd('/s');
    
            // Step 1: Get linked ContentDocumentIds
            List<ContentDocumentLink> links = [
                SELECT ContentDocumentId
                FROM ContentDocumentLink
                WHERE LinkedEntityId = :ocaId
                WITH USER_MODE
            ];
            if (links.isEmpty()) return result;
    
            Set<Id> docIds = new Set<Id>();
            for (ContentDocumentLink link : links) {
                docIds.add(link.ContentDocumentId);
            }
    
            // Step 2: Query relevant ContentVersions
            List<ContentVersion> versions = [
                SELECT Id, FileType, ContentDocumentId, Uploaded_to_DocExpress__c, Doc_Express_Id__c
                FROM ContentVersion
                WHERE ContentDocumentId IN :docIds
                  AND OCA_Category__c = 'OCA ID'
                  AND FileType IN ('PNG', 'JPG', 'JPEG', 'GIF')
                WITH USER_MODE
                ORDER BY LastModifiedDate DESC
            ];
    
            for (ContentVersion version : versions) {
                String mimeType = 'image/png';
                if (version.FileType == 'JPG' || version.FileType == 'JPEG') mimeType = 'image/jpeg';
                else if (version.FileType == 'GIF') mimeType = 'image/gif';
    
                if (!version.Uploaded_to_DocExpress__c) {
                    // File is hosted in Salesforce
                    String sfUrl = pathPrefix + '/sfc/servlet.shepherd/version/download/' + version.Id;
                    result.imageUrls.add(sfUrl);
                    result.documentSourceMap.put(sfUrl, 'SF');
    
                } else if (String.isNotBlank(version.Doc_Express_Id__c)) {
                    // File is in DocExpress
                    String docUrl = getFileFromDocExpress(version.Doc_Express_Id__c, ocaId, mimeType);
                    if (String.isNotBlank(docUrl)) {
                        result.imageUrls.add(docUrl);
                        result.documentSourceMap.put(docUrl, 'DocExpress');
                    } else {
                        result.hasMissingDocExpressFiles = true;
                        result.missingDocExpressIds.add(version.Doc_Express_Id__c);
                        result.isImageNotFound = true;
                        result.errorMessage = Label.GC_OCA_Image_Not_Found; // Optional label
                    }
                }
            }
    
        } catch (Exception e) {
            if (e.getMessage() != null && e.getMessage().toLowerCase().contains('heap')) {
                result.isHeapSizeError = true;
                result.errorMessage = Label.GC_OCA_Image_Too_Large; // Optional label
            } else {
                result.isError = true;
                result.errorMessage = e.getMessage();
            }
        }
    
        return result;
    }

    
        public static String getFileFromDocExpress(String docExpId, Id ocaId, String docExpMimeType) {
            String dataUrl;
            try {
                List<Online_Credit_Application__c> lstOCA = [
                    SELECT Business_Contact__r.MailingCountry 
                    FROM Online_Credit_Application__c 
                    WHERE Id = :ocaId 
                    WITH USER_MODE
                ];
                String country = lstOCA[0].Business_Contact__r.MailingCountry;
        
                HttpRequest req = new HttpRequest();
                req.setMethod('POST');
                req.setTimeout(120000);
                req.setEndpoint('callout:GISDataPower_FPDMiddleware_FN_GetDocument');
        
                String body = '<GetDocument>' +
                              '<Id>' + docExpId + '</Id>' +
                              '<UserId>CRMSupport</UserId>' +
                              '<Source>DocuSign</Source>' +
                              '<Country>' + country + '</Country>' +
                              '</GetDocument>';
                req.setBody(body);
        
                Http http = new Http();
                HttpResponse res = http.send(req);
                Dom.Document doc = res.getBodyDocument();
                Dom.XmlNode root = doc.getRootElement();
        
                Dom.XmlNode statusNode = root.getChildElement('RESPONSE_STATUS', null);
                String responseCode = statusNode.getChildElement('RESPONSE_CODE', null)?.getText();
                String responseMessage = statusNode.getChildElement('RESPONSE_MESSAGE', null)?.getText();
                String responseSeverity = statusNode.getChildElement('RESPONSE_SEVERITY', null)?.getText();
        
                // Check for success
                if (responseMessage == 'SUCCESS' && responseSeverity == 'INFO') {
                    Dom.XmlNode docBytesNode = root.getChildElement('DocumentBytes', null);
                    if (docBytesNode != null) {
                        String documentBytes = docBytesNode.getText();
                        if (String.isNotBlank(documentBytes)) {
                            dataUrl = 'data:' + docExpMimeType + ';base64,' + documentBytes;
                        }
                    }
                } 
                else if (responseCode == 'FNI-399999' || String.valueOf(responseMessage).toLowerCase().contains('not found')) {
                    // Optional logging or fallback
                    System.debug('DocExpress file not found.');
                }
        
            } catch (Exception e) {
                System.debug('DocExpress callout failed: ' + e.getMessage());
            }
        
            return dataUrl;
        }
 private without sharing class QueryUtility {
        private QueryUtility(){}
        private list<Dealer_Location__c> getDealerLocation(string deptCode){
			Dealer_Location__c parentCode = [SELECT  Dealer_Code__c from Dealer_Location__c 
                    WHERE name =:deptCode with system_mode];
                //system.debug('@@@dept@@@@'+parentCode);
            List<Dealer_Location__c> dealerCode = [SELECT  name from Dealer_Location__c 
                    WHERE Dealer_Code__c =:parentCode.Dealer_Code__c with system_mode];
                //system.debug('@@@dealerCode@@@@'+dealerCode);
                if(!dealerCode.isEmpty()){
                    return dealerCode;
                } 
            return null;
        }
    }
}