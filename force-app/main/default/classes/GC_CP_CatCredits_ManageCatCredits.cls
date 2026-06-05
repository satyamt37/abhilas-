public with sharing class GC_CP_CatCredits_ManageCatCredits {
  // Method for checking if Cat Credit International is enabled for the current User's country
  @AuraEnabled
  public static Boolean isInternationalEnabled(String countryCode){
    TA_Country__c countrySettings = GC_Utility.getCountrySettings(countryCode);
    Boolean isIntlEnabled = countrySettings.GC_CP_CatCredits_Intl__c;
    return isIntlEnabled;
  }

  // Method for link Cat Credits from Cat Credit's Tile
  @AuraEnabled
  public static GC_Utility.DetailedResponse linkCatCredit(String token) {

    String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
      
    // Parse the JSON string back to an object if necessary
    Map<String, Object> payloadMap;
    try {
        payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
    } catch (Exception e) {
        return GC_CA_Utility.initialiseResponse(false, Label.GC_CA_AccountNotFound);
    }

    // Extract and cast the values
    String cpcAccNumber = (String) payloadMap.get('cpcAccNumber');
    String cpcAccName = (String) payloadMap.get('cpcAccName');

    List<Account> cpcAccList = new List<Account>();
    User currentUser = new User();
    currentUser.Id = UserInfo.getUserId();
    User userCountry = [SELECT Id, Portal_Country__c, Country__c FROM User WHERE Id =: currentUser.Id WITH USER_MODE LIMIT 1];
    Boolean isNACheck = GC_CP_Countries_Config__mdt.getInstance(userCountry.Portal_Country__c).Is_North_America_Enabled__c;
    GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
    response = GC_CA_Utility.isEligibleCatCreditAccount(cpcAccList, cpcAccNumber, cpcAccName); 

    if (response.isSuccess != null && response.isSuccess && response.message == '') {
    
      if(isNACheck){
        Account cpcAcc = new Account(Id = cpcAccList[0].Cat_Credit_Account_ID__c);
        cpcAccList[0] = cpcAcc; 
      }

      // Add Sharing
      GC_CA_Utility.createAccountShare(currentUser, cpcAccList[0]);
      
      if(!cpcAccList.isEmpty() && cpcAccList!=null){
        GC_CA_Utility.addAccountToAccountContactRelationship(cpcAccList[0].Id);  
      }
    }
    
      return response;
    }
}