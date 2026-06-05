/*<!--
- @author  CAT FI Perficient
- @date    01 OCT 2021  
- @group 
-
- @description
- This Controller is used for Modification Request for Component 
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 01 OCT 2021     CAT FI Perficient(Amit Behere)          Initial Creation 
-->*/
public class GC_ModificationRequestController extends GC_CA_DomainLayer{
    
    //This is used to get Contract Assoicated with Account
    @AuraEnabled
    public static ContractAndCountrySettingWrapper  getAssoicatedContractDetails(String accountId){
        try {
            // to get associated contract to Account
            List <Contract_c__c> associatedContractList = new List <Contract_c__c> ();
            String queryFields = ' Id, Name, Active_Assets__c, Oldest_Reportable_Open_Billable_Date__c, Next_Invoice_Date__c, Commencement_Date__c, Balance_Remaining__c, Net_Investment__c ';
            QueryEditor queryResult = new QueryEditor('Contract_c__c', 'WHERE Account__c =\''+String.escapeSingleQuotes(accountId)+'\' AND Active_Assets__c > 0 WITH USER_MODE','Select ', queryFields);
            associatedContractList = (List < Contract_c__c > ) queryResult.ResultSet;
            TA_Country__c logiUsrCountrySettings=GC_Utility.getCountrySettings();
            ContractAndCountrySettingWrapper contCountryObj=new ContractAndCountrySettingWrapper();
            contCountryObj.contractList = associatedContractList;
            contCountryObj.countrySetting = logiUsrCountrySettings;
            
            return contCountryObj;
            
        } catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'getContactAndContractDetails', '');
            system.debug(e.getStackTraceString());
            throw new AuraHandledException(e.getMessage());
        }
        
    }
    /* It gets the current user information and contact details*/
    @AuraEnabled
    public static ModificationContactWrapper getUserInfo() {
        ModificationContactWrapper response = new ModificationContactWrapper();
        try {
            List<User> lstUser=new List<User>();
            String queryFields;
            if(GC_Utility.isInternalPortalUser()){
	            queryFields = ' Name, Id, email, contactId, Portal_Locale__c, Portal_Country__c ';
                response.mobileCountryCode = 'US (+1)';
            }
            else
            {
                queryFields = ' Name, Id, email, contactId, Portal_Locale__c, Contact.MobilePhone, Portal_Country__c,Contact.Mobile_Country_Code__c, Contact.Contact_Type__c, Contact.Role__c, Contact.Complete_Mobile_Number__c ';
            }
            QueryEditor queryAccResult = new QueryEditor('User', 'where Id=\''+UserInfo.getUserId()+'\' WITH USER_MODE','Select ', queryFields);
            lstUser=(List<User> ) queryAccResult.ResultSet;
            response.user = lstUser[0];
            response.confirmEmail = lstUser[0].email;
            response.portalCountry = lstUser[0].Portal_Country__c;
            response.primaryLocSelect = UserInfo.getLocale();
            
            if(!GC_Utility.isInternalPortalUser()){
                response.mobilePhone = lstUser[0].Contact.MobilePhone;
                response.mobileCountryCode = lstUser[0].Contact.Mobile_Country_Code__c;
                response.completeMobileNumber = lstUser[0].Contact.Complete_Mobile_Number__c;
                response.contactId = lstUser[0].contactId;
            }
        }
        catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getUserInfo','');
            throw new AuraHandledException(e.getMessage());
        }
        
        return response;
    }
    
    //This is used to create the case for Modification Request
    @AuraEnabled
    public static String createModificationRequestCase(List<String> modificationContractIdList, String modificationRequestData) {
        try {
            // iterate over the list of contract Ids and check for access, if they have access to all the contracts then create a case
            for(String contractId : modificationContractIdList){
                List<sObject> accCheck = AccessControllUtil.AccessCheck(contractId);
                if(accCheck.size() == 0){
                    throw new AuraHandledException('Insufficient Access');
                }
            }
   
            return GC_CA_Utility.createModificationCaseRequest(modificationContractIdList, modificationRequestData);
                
            
        }catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'createModificationRequestCase','');
            throw new AuraHandledException(e.getMessage());
        }
    }
            
    public class ModificationContactWrapper{
        
        @AuraEnabled public User user { get; set; }
        @AuraEnabled public string confirmEmail { get; set; }
        @AuraEnabled public string mobilePhone { get; set; }
        @AuraEnabled public string portalCountry { get; set; }
        @AuraEnabled public string mobileCountryCode { get; set; }
        @AuraEnabled public string primaryLocSelect { get; set; }
        @AuraEnabled public string completeMobileNumber { get; set; }
        @AuraEnabled public string contactId { get; set; }
    }
    
     public class ContractAndCountrySettingWrapper{
        
        @AuraEnabled public List<Contract_c__c> contractList { get; set; }
        @AuraEnabled public TA_Country__c countrySetting { get; set; } 
    }
}