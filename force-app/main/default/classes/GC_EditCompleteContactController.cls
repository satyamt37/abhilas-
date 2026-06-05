/*<!--
- @author  CAT FI Perficient
- @date    5 JAN 2022
- @group 
-
- @description
- This controller is used for GC_EditCompleteContact lwc component.
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 5 JAN 2022     CAT FI Perficient(Prajakta Themdeo)          Initial Creation 
-->*/
public with sharing class GC_EditCompleteContactController extends GC_CA_DomainLayer {
    static final String CUSTOMER_ACCOUNT_TYPE = 'Customer_Account_Type';
    static final String UNISON_CUSTOMER_ACCOUNT_TYPE = 'Unison_Customer_Account_Type';
    static final String OFFSYSTEM_CUSTOMER_ACCOUNT_TYPE = 'OffSystem_Customer_Account_Type';
    static final String COMMERCIAL_ACCOUNT_TYPE = 'Commercial_Account_Type';
    static final String PROSPECT_ACCOUNT_TYPE = 'Prospect_Account_Type';
    static final String DEALER_ACCOUNT_TYPE = 'Dealer_Account_Type';
    static final String MASTER_DEALER_ACCOUNT = 'Master_Dealer_Account';
    static final String UNISON_DEALER_ACCOUNT_TYPE = 'Unison_Dealer_Account_Type';
    
    static final String MCF_CUSTOMER_CONTACT = 'MCF Customer Contact';
    static final String CUSTOMER_CONTACT = 'Customer Contact';
    static final String MCF_PROSPECT_CUSTOMER_CONTACT = 'MCF Prospect Customer Contact';
    static final String PROSPECT_CUSTOMER_CONTACT = 'Prospect Customer Contact';
    static final String MCF_DEALER_CONTACT = 'MCF Dealer Contact';
    static final String DEALER_CONTACT = 'Dealer Contact';
    
    static final String contactQueryFields = ' Id, Email, Phone, Name, FirstName, LastName, Description, Account.Name, Account.RecordType.DeveloperName, MobilePhone, Mobile_Country_Code__c ';
    static final String userQueryFields = ' Id, isActive, FirstName, LastName, Email, ContactId, MobilePhone, Mobile_Country_Code__c ';
    
    //Used to get contact description value
    @AuraEnabled
    public static String getContactDescriptionInfo(string contactRecordId){
        try{
            QueryEditor queryConResult = new QueryEditor('Contact', 'where Id=\''+contactRecordId+'\'','Select ', contactQueryFields);
            QueryEditor queryUserResult = new QueryEditor('User', 'where ContactId=\''+contactRecordId+'\'','Select ', userQueryFields);
            List<Contact> lstContact = (List<Contact> ) queryConResult.ResultSet;
            List<User> lstUser = (List<User> ) queryUserResult.ResultSet; 
            String description;
            if (lstContact.size() > 0) {
                Contact con = lstContact[0];
                if(con.Account.RecordType.DeveloperName == CUSTOMER_ACCOUNT_TYPE || con.Account.RecordType.DeveloperName == UNISON_CUSTOMER_ACCOUNT_TYPE || con.Account.RecordType.DeveloperName == OFFSYSTEM_CUSTOMER_ACCOUNT_TYPE || con.Account.RecordType.DeveloperName == COMMERCIAL_ACCOUNT_TYPE){
                    if(lstUser.size() > 0){
                        description = lstUser[0].isActive ? MCF_CUSTOMER_CONTACT : CUSTOMER_CONTACT;
                    }
                    else{
                        description = CUSTOMER_CONTACT;
                    }
                } 
                else if(con.Account.RecordType.DeveloperName == PROSPECT_ACCOUNT_TYPE){
                    if(lstUser.size() > 0){
                        description = lstUser[0].isActive ? MCF_PROSPECT_CUSTOMER_CONTACT : PROSPECT_CUSTOMER_CONTACT;
                    }
                    else{
                        description = PROSPECT_CUSTOMER_CONTACT;
                    }
                }  
                else if(con.Account.RecordType.DeveloperName == DEALER_ACCOUNT_TYPE || con.Account.RecordType.DeveloperName == MASTER_DEALER_ACCOUNT || con.Account.RecordType.DeveloperName == UNISON_DEALER_ACCOUNT_TYPE){
                    if(lstUser.size() > 0){
                        description = lstUser[0].isActive ? MCF_DEALER_CONTACT : DEALER_CONTACT;
                    }
                    else{
                        description = DEALER_CONTACT;
                    }
                }
            }
            return description;
        }
        catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getContactDescriptionInfo','');
            throw new AuraHandledException(e.getMessage());
        }   
        
    }
    
    //used to update user record 
    @AuraEnabled
    public static void updateUserDetails(string contactRecordId){
        new UserUpdateUtil().updateUserDetails(contactRecordId);
    }
    
    // Trampoline to "bounce" up into "with sharing" context
    without sharing class UserUpdateUtil {
        public void updateUserDetails(string contactRecordId){
            try{
                QueryEditor queryConResult = new QueryEditor('Contact', 'where Id=\''+contactRecordId+'\'','Select ', contactQueryFields);
                QueryEditor queryUserResult = new QueryEditor('User', 'where ContactId=\''+contactRecordId+'\'','Select ', userQueryFields);
                List<Contact> lstContact = (List<Contact> ) queryConResult.ResultSet;
                List<User> lstUser = (List<User> ) queryUserResult.ResultSet; 
                System.debug('Contact Id: ' + lstContact);
                System.debug('User Id: ' + lstUser);
                if (lstContact.size() > 0 && lstUser.size() > 0) {
                    lstUser[0].FirstName = lstContact[0].FirstName;
                    lstUser[0].LastName = lstContact[0].LastName;
                    lstUser[0].Email = lstContact[0].Email; 
                    lstUser[0].Mobile_Country_Code__c = lstContact[0].Mobile_Country_Code__c;
                    lstUser[0].MobilePhone = lstContact[0].MobilePhone;              
                    
                }
                system.debug('user list-->'+lstUser[0]);
                update lstUser; 
            }
            catch(Exception e){
                System.debug(Logginglevel.ERROR, e.getMessage());
                logError(e,'updateUserDetails','');
                throw new AuraHandledException(e.getMessage());
            }  
        }
    }
    
}