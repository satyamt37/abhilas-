public with sharing class GC_RR_ONETIME_USERMANAGEMENT_BATCH implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts {
    String cycleBatch;

    public GC_RR_ONETIME_USERMANAGEMENT_BATCH(String cycleBatch){
        /* Parameter from 'GC_RR_ProcessAccruals_Scheduler' */
        this.cycleBatch = cycleBatch;
    }
    
    
    public Database.QueryLocator start(Database.BatchableContext bc)
    {
        String GetUserDetails;
        if(!Test.isRunningTest()){
            GetUserDetails = 'SELECT id, FederationIdentifier,Cat_Affiliation_Org_Code__c, RR_Owning_Dealer_Code__c, RR_UserManagement_Batch_Status__c from User where RR_UserManagement_Batch__c = true';
        }else{
            GetUserDetails = 'SELECT id, FederationIdentifier,Cat_Affiliation_Org_Code__c, RR_Owning_Dealer_Code__c, RR_UserManagement_Batch_Status__c from User where RR_UserManagement_Batch__c = true WITH USER_MODE order by CreatedDate desc Limit 1';
        }
       
        return Database.getQueryLocator(GetUserDetails);
    }
    
    public void execute(Database.BatchableContext bc, List<user> userlist)
    {
        String APIStatus = null;
        String adminCatrecid;
        
        List<user> updateForusers = new List<User>();
        Boolean isSandBox = [SELECT IsSandbox FROM Organization LIMIT 1].isSandbox;
        
        for(User user: userlist){
            
            try {
                /* Map Account data for web service parameter */
                
                /* String owningPartyNumber = 'TD00';
String adminCatrecid = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_Admin_Catrec_ID').RR_Value__c;   //MCF login intergation user catrec id
String loggedinUserCatrecid = 'QPS-0000FD64'; //logged in User Catrecid
String customerPartyNumber = '2974356071'; */
                
                
                String owningPartyNumber = user.RR_Owning_Dealer_Code__c;
                if(isSandBox){
                    adminCatrecid = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_Admin_Catrec_ID').Non_Prod_Value__c;   //MCF login intergation user catrec id
                }
                else {
                    adminCatrecid = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_Admin_Catrec_ID').RR_Value__c;   //MCF login intergation user catrec id
                }
                String loggedinUserCatrecid = user.FederationIdentifier;
                String customerPartyNumber = user.Cat_Affiliation_Org_Code__c;  
                
                GC_RR_Web_UserIdentityManagement_API.WebResponse resultusermanagement;
                
                resultusermanagement = GC_RR_Web_UserIdentityManagement_API.UserIdentityManagementAPI(customerPartyNumber, owningPartyNumber, adminCatrecid, loggedinUserCatrecid);
                
                //system.debug(resultusermanagement + 'resultusermanagement  -->  ');
                
                
                Boolean resultusermanagementStatus = resultusermanagement.isSuccess;
                
                system.debug(resultusermanagementStatus + 'resultusermanagementStatus  -->  ');
                
                
                if(resultusermanagementStatus == true){
                    
                    APIStatus = 'true';
                    
                }         
                system.debug(APIStatus + 'APIStatus -->  ');
                
                user.RR_UserManagement_Batch_Status__c = APIStatus;
                user.RR_UserManagement_Batch__c = false;
                
                updateForusers.add(user);
                
            } catch (Exception e) {
                user.RR_UserManagement_Batch_Status__c = e.getMessage();
                updateForusers.add(user);
                
                /*System.debug('caught exception \n'
                             + 'Exception Message: ' + e.getMessage() + '\n'
                             + 'Exception Cause: ' + e.getCause() + '\n'
                             + 'Exception LineNumber: ' + e.getLineNumber() + '\n'
                             + 'Exception TypeName: ' + e.getTypeName() + '\n'
                            );*/
               
            }
        }
        
        update updateForusers;
    }
    
    public void finish(Database.BatchableContext bc)
    {
        /* To send an email   */
        // GC_RR_ONETIME_USERMANAGEMENT_BATCH batch = new GC_RR_ONETIME_USERMANAGEMENT_BATCH();
        // Database.executeBatch(batch, 25);
        
    }
}