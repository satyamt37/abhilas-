public with sharing class GC_INS_AddressController {
  public static String testDirectCEInsuranceGroup;
  public static Boolean throwException = false;
  @AuraEnabled(cacheable=true)
  public static List<GC_INS_RequestModels.SelectOption> getCountryList() {
      
    List<GC_INS_RequestModels.SelectOption> options = new List<GC_INS_RequestModels.SelectOption>();
      try{
        if(Test.isRunningTest() && throwException){
          throw new AuraHandledException('testing exception');
        }
        Schema.DescribeFieldResult fieldResult = Contact.Country_of_Residence_Global_Picklist__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for (Schema.PicklistEntry p : ple) {
          options.add(new GC_INS_RequestModels.SelectOption(p.getValue(), p.getLabel()));
        }
      } catch (Exception ex) {
      throw new AuraHandledException(ex.getMessage());
    }
    return options;
  }

  @AuraEnabled(cacheable=true)
  public static List<GC_INS_RequestModels.SelectOption> getStateList(String countryName) {
    List<GC_INS_RequestModels.SelectOption> options = new List<GC_INS_RequestModels.SelectOption>();
    try {
      if(Test.isRunningTest() && throwException){
        throw new AuraHandledException('testing exception');
      }
      list<State_or_Territory__c> stateList = [SELECT Name, Abbreviation__c  FROM State_or_Territory__c WHERE Country__r.Country_Code__c = :countryName WITH USER_MODE ORDER BY Name ];
      for (State_or_Territory__c state : stateList) {
        options.add(new GC_INS_RequestModels.SelectOption(state.Name, state.Abbreviation__c));
      }
    } catch (Exception ex) {
      throw new AuraHandledException(ex.getMessage());
    }
    return options;
  }
  
  @AuraEnabled(cacheable=true)
  public static List<GC_INS_RequestModels.SelectOption> getStateLocationList() {
    List<GC_INS_RequestModels.SelectOption> options = new List<GC_INS_RequestModels.SelectOption>();
    try {
      if(Test.isRunningTest() && throwException){
        throw new AuraHandledException('testing exception');
      }
      Schema.DescribeFieldResult fieldResult = Asset__c.State_Location__c.getDescribe();
      List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
      for (Schema.PicklistEntry p : ple) {
        options.add(new GC_INS_RequestModels.SelectOption(p.getValue(), p.getLabel()));
      }
    } catch (Exception ex) {
      throw new AuraHandledException(ex.getMessage());
    }
    return options;
  }

  /*
  * Description : This method is to create a new case when address is changed for the existing account in the 
  * insurance request form
  * @Input param  : Request ID and case description
  * Return Status
  */
  @AuraEnabled(cacheable = false)
  public static String createCaseForAddressChangeRequest(Id Id, String caseDesc, String reqID) {
    Id requestId;
    if(String.isNotBlank(reqID)){
      requestId = (Id) reqID; // when reqID is passed in blank, it breaks if we force reqID to come in as an Id
    }
    GC_INS_AddressController.HandleSave obj = new GC_INS_AddressController.HandleSave();
    Case newCase = new Case();
    try {
      GC_INS_Utility.validateIds validIds = new GC_INS_Utility.validateIds(requestId, null, Id, null);
      String ADDRESS_CHANGE_CASETYPE = GC_INS_Utility.getSetting('Field', 'InsuranceCaseTypeAddressChange');
      String ADDRESS_CHANGE_SUBJECT = GC_INS_Utility.getSetting('Field', 'InsuranceCaseSubjectAddressChange');
      String INS_DIVISION = GC_INS_Utility.getSetting('Field', 'InsuranceFPDDivision');
      String INS_DEPT = GC_INS_Utility.getSetting('Field', 'InsuranceFPDDepartment');
      String INS_OFFICE = GC_INS_Utility.getSetting('Field', 'InsuranceFPDOffice');
      System.debug('ADDRESS_CHANGE_CASETYPE::: '+ADDRESS_CHANGE_CASETYPE);
      if(validIds.reqId != null)
      {
          String reqName = [SELECT Id, Name FROM Request__c WHERE Id =:validIds.reqId WITH USER_MODE ].Name;
          ADDRESS_CHANGE_SUBJECT = ADDRESS_CHANGE_SUBJECT + ' - Req#' + reqName;
      }
          
      Id qId = obj.getInsuranceQueue();
      //System.debug('qId::: '+qId);
      User u = [
        SELECT Id, ContactId , AccountId, FPD_Division__c, Country, Portal_Country__c, FPD_Office__c, CurrencyIsoCode, 
               IsPortalEnabled, Account.IsPartner
        FROM User WHERE Id =: UserInfo.getUserId() WITH USER_MODE
      ];
      
      Boolean isDealer = u.IsPortalEnabled && u.AccountId != null && u.Account.IsPartner;
      String userCountry = (u.Portal_Country__c != null) ? u.Portal_Country__c : u.Country;
      if (userCountry != null) {
          if (userCountry.length() == 2) {
              userCountry = GC_Utility.getCountryName(userCountry);
          }
      }
      newCase = new Case(
          Origin = 'Online',
          Status = 'Open',
          Reason = 'New',
          Priority = 'Medium',
          Subject = ADDRESS_CHANGE_SUBJECT,
          Description = caseDesc,
          Type = ADDRESS_CHANGE_CASETYPE,
          RecordTypeId = GC_INS_Utility.customerServicesRecordTypeId,
          OwnerId = qId,
          FPD_Division__c = INS_DIVISION,
          FPD_Office__c = INS_OFFICE,
            FPD_Department__c = INS_DEPT,
          AccountId = validIds.accId,
          ContactId = u.ContactId,
          Country__c = userCountry,
          CurrencyISOCode = u.CurrencyISOCode
      );
      System.debug('newCase::: '+newCase);
      List<Database.SaveResult> svr = obj.saveCase(newCase);
      System.debug('result::: '+svr[0]);
      Database.SaveResult dsr = svr[0];
        if(dsr.isSuccess()){
          Case updateCaseRec = new Case(
            Id = dsr.getId(),
            FPD_Division__c = INS_DIVISION,
            FPD_Office__c = INS_OFFICE,
            FPD_Department__c = INS_DEPT
          );
          obj.updateCase(updateCaseRec);
        }
  
      return 'Success';
    } catch (Exception e) {
      System.debug('case creation failed :::: ' + e.getMessage());
      System.debug('case creation failed :::: ' + e.getLineNumber());
      //return 'Failed';
      throw new AuraHandledException(e.getMessage());
    }
  }
  private without sharing class HandleSave { //using without sharing so we don't have to grant edit on assets
    GC_INS_Utility.SecureSave ssv = new GC_INS_Utility.SecureSave(AccessLevel.USER_MODE);
    private Id getInsuranceQueue() {
      String directCEInsuranceGroup = GC_INS_Utility.getSetting('Setting', 'Direct CE Insurance Group');
      if(Test.isRunningTest() && String.isNotBlank(testDirectCEInsuranceGroup)){
        directCEInsuranceGroup = testDirectCEInsuranceGroup;
      }
      Id directCEInsuranceId;
      try {
        directCEInsuranceId = [SELECT Id  FROM Group WHERE DeveloperName = :String.escapeSingleQuotes(directCEInsuranceGroup) LIMIT 1].Id;
      } catch (Exception e) {
        System.debug('getMessage ' + e.getMessage());
        System.debug('getLineNumber ' + e.getLineNumber());
        throw new AuraHandledException(e.getMessage());
      }
      return directCEInsuranceId;
    }
    private List<Database.SaveResult> saveCase(Case newCase){
      List<Database.SaveResult> svr = ssv.doInsert(newCase);
      return svr;
    }
    private void updateCase(Case newCase){
      ssv.doUpdate(newCase);
    }
  }
}