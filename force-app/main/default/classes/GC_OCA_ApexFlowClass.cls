/**** CSIRT Changes 24-10-2024 - With Sharing, Access check and user mode added by AK****/

public  with sharing  class GC_OCA_ApexFlowClass {
   public static final String CatCard = 'CatCard';
   //  public static final GC_OCA_Business_Background ='GC_OCA_Business_Background';
    public class inputVariables{
        @InvocableVariable
       public Id ocaObjectId;
          @InvocableVariable
        public String screenComponent;
        @InvocableVariable
        public String CountryCode;
    }
     public class returnVariables{
        @InvocableVariable
       public  Id ocaObjectReturnVal;
           @InvocableVariable
        public String getScreenComponent;
        @InvocableVariable
        public String getCountryCode;
        
    }
    @InvocableMethod(label='update OCA' description='method calling from flow')
    public static list<returnVariables> updateOCA(list<inputVariables> inputVar){

        if(!inputVar.isEmpty()){
            
                Boolean hasAccess = accessChecks(new Online_Credit_Application__c(id = inputVar.get(0).ocaObjectId));
                if(hasAccess == false){
                    System.debug('no access to oca records-');
                    return null;
                }  
        }

    //get input
        Id ocaObjectId = inputVar.get(0).ocaObjectId;
        String getScreenComponentVal = inputVar.get(0).screenComponent;
        String getCountryCodeVal = inputVar.get(0).CountryCode;
        
        Id updatedOcaValId;
        //get output val
        list<returnVariables> returnVarList = new  list<returnVariables>();
        returnVariables returnVar = new returnVariables();
        returnVar.ocaObjectReturnVal = ocaObjectId;
        returnVar.getScreenComponent = ocaObjectId;
        system.debug('inside the flow');
       // String CountryCode = GC_Utility.currentUser.Portal_Country__c;
       // String currentComponent = GC_OCA_Business_Background; 
        Online_Credit_Application__c ocaData = GC_OCA_Utils.getOcaApplicationWithRelations(ocaObjectId);
         List<Online_Credit_Application_Owner__c> ocaOwner = getOwnersByOCAId(ocaObjectId);
        if(getScreenComponentVal == 'GC_OCA_BlazeCallout'){
                   system.debug('call submit application');
               GC_OnlineCreditAppController.submitApplication(ocaData,ocaOwner);
        }
        
        else{
        String CountryCode = GC_OCA_Utils.getLanguageLocale(ocaData.OCA_Locale__c) ;
        system.debug('countrycode' +CountryCode);

        List<GC_OCA_Callout_Mapping__mdt> settings = GC_OCA_Utils.getCallOutSettingByScreenName(CatCard,CountryCode,getScreenComponentVal); 

        //  List < GC_OCA_Callout_Mapping__mdt > settings = new List < GC_OCA_Callout_Mapping__mdt >();
       // List<Online_Credit_Application_Owner__c> ocaOwner = GC_OnlineCreditAppController.getOwnersByOCAId(ocaObjectId);
       //  Online_Credit_Application__c ocaData1 = GC_OCA_Utils.updateOCABackendValues(ocaData, ocaOwner);
        GC_OCA_Utils.invokeCreditCheckCallOuts(ocaData,settings,getScreenComponentVal,ocaOwner); 
        }
        return returnVarList;
    } 
    
     // User Mode added -  24-10-2024
    private static List<Online_Credit_Application_Owner__c> getOwnersByOCAId(String ocaId) {
        List<Online_Credit_Application_Owner__c> allOwners = [
                SELECT Id, Name,Online_Credit_Application__c,Signed_Disclosure__c,Submitter_has_Owner_Information__c, Middle_Name__c, 
                        of_Ownership__c,Second_Last_Name__c, Annual_Income__c, Home_Owner__c, Date_of_Birth__c, Net_Worth__c, Social_Security_Number__c,
                        Drivers_Licence_Number__c, Drivers_License_Country__c, Drivers_License_State__c,Country_of_Birth__c,Gender__c,
                        Mortgage__c,Nationality__c,Position_of_Occupation__c,Previous_Home_City__c,Previous_Home_Country__c,National_ID_Passport__c,
                        Previous_Home_Postal_Code__c,Previous_Home_State__c,Previous_Home_Street__c,Property_Value__c,State_of_Birth__c,Related_Party_Type__c,
                        Total_Net_Personal_Assets__c, Total_Net_Personal_Liabilities__c, Signed__c, Net_Income__c,Screening__c,Consumer_Score__c,
                        Contact__c, Contact__r.Name, Contact__r.FirstName, Contact__r.LastName,Contact__r.Second_Last_Name__c, Contact__r.Email,Individual_Tax_Id__c,
                        Contact__r.Phone, Contact__r.MailingCountry, Contact__r.MailingStreet, Contact__r.MailingCity,Consumer_Evidence_of_Bankruptcy__c,Consumer_Total_Revolving_Accounts__c,
                        Contact__r.MailingState, Contact__r.MailingPostalCode, Contact__r.Years_As_Owner__c,Contact__r.MobilePhone, is_Primary__c,Consumer_Suits_Tax_Liens_Judgments__c,Contact__r.MailingAddress,
                        //Encrypted_String__c, 
            			Primary_Applicant_Name__c,Is_this_a_mobile_phone__c, Are_you_a_Homeowner__c, Have_you_resided_at_this_address_for_3__c, User_Locale__c, Contact__r.Mobile_Country_Code__c,
                        Business_Email__c, CS_Relationship_Type__c,Co_Applicant_Type__c,ID_Check_Complete__c,Clear_ID_eID_Number__c,Politically_Exposed__c,First_Name__c,Last_Name__c,Contact__r.Middle_Name__c
                FROM Online_Credit_Application_Owner__c
                WHERE Online_Credit_Application__c = :ocaId WITH  USER_MODE  
        ];
        return allOwners;
    }

    // Added by AK to find out related access  24-10-2024

    private static Boolean accessChecks(Online_Credit_Application__c ocaDataRec){
        // User currentUser = GetUserByID(Userinfo.getUserId());
        User currentUser = GC_Utility.currentUser;
        Online_Credit_Application__c ocaData = new Online_Credit_Application__c();
        if(ocaDataRec != null && !string.isblank(ocaDataRec.Id)) {
            String ocaDataId = String.escapeSingleQuotes(ocaDataRec.Id);
            
        /* Added for the paper App - LogedIn user and the application getting created behalf of other user will be different.
           Check for Current user's contact not needed here  Date - 24/10/2024 **/
                List<Online_Credit_Application__c> ocaList = [SELECT Id FROM Online_Credit_Application__c WHERE Id =:ocaDataId AND CreatedById = :currentUser.Id 
                    AND Business_Contact__r.CreatedById = :currentUser.Id AND Account__r.CreatedById = :currentUser.Id WITH USER_MODE];
                    if(ocaList.isEmpty()){
                        System.debug('no access OCA');
                        return false;
                    } else {
                        System.debug('Has access OCA');
                        return true;
                    }
        }
        
        return false;
    }
    
}