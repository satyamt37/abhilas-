public with sharing class GP_HomeController {
/*
 public GP_HomeController(GP_ContractsController controller) {

 }

 public boolean isLeaseLoan {
  get;
  set;
 }

 //Method to occasionally refresh whether or not the user is a CA and/or LL user

 public void updateUserData() {
    //rmeda ca changes starts. This will add data of logged in commercial account portal users to commercial account field in session data .
      //integer userCount = [select count() from Contract_c__c];
  //system.debug('# of contracts user can see: ' + userCount);
  if (GP_Utility.isCustomerPortalUser() || Test.isRunningTest()) {
   try {
    GP_Session_Data__c userData = GP_Session_Data__c.getInstance();
    userData.isCommAcctUser__c = false;
    userData.isLeaseLoanUser__c = false;
    
    
    if ([select count() from account where recordtypeid = 
                :AdminUtility.getAccountRecordTypeId('Commercial_Account_Type') limit 1] > 0){
                system.debug('Commercial Acct detected. so isCommAcctUser__c in GP Session Data is true.');
                userdata.isCommAcctUser__c = true;
                //isCommAcct = true;
                GP_Utility.updateCAUserSharing();
            }
    //rmeda ca changes ends.
    if ([select count() from account where recordtypeid != : AdminUtility.getAccountRecordTypeId('Commercial_Account_Type') limit 1] > 0) {
     system.debug('Lease/Loan acct detected. Check for permission updates...');
     userdata.isLeaseLoanUser__c = true;
     isLeaseLoan = true;
     GP_Utility.updateLLUserSharing();
    }
    upsert userdata;
   } catch (Exception e) {
    string error = 'CP Home: ' + e.getMessage() + ' Trace: ' + e.getStackTraceString();
    system.debug('Error: ' + error);
    GP_Utility.sendEmail(error);
   }
  }

 }*/
}