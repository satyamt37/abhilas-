@isTest(SeeAllData=false)
private class GP_ContractController_UT {

static testMethod void testMethod1() {
  
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.createCountrySettingsForChina();
       Account commercialAccount = new Account();
       commercialAccount.name = 'Bob Smith';
       commercialAccount.CCAN__c = '123456';
       commercialAccount.SOURCE__c = '572F0000000CaRW123';
 	   commercialAccount.Account_Country__c = 'CN';			//Added test data - Suprotim.
       insert commercialAccount;

      Contract_c__c con = new Contract_c__c();
       con.Account__c = commercialAccount.id;
       con.name = '12345678';
       con.Contract_Zip_Postal_Code__c = '12345';
       con.Branch_Code__c = '11';
       con.source__c = 'CN_CCFL_OU';
       insert con; 
    
    Contact contact = new Contact();
     contact.LastName = 'Bob';
     contact.FirstName = 'Smith';
     contact.AccountId = commercialAccount.Id;
     contact.Email = 'bob@example.com';
     contact.Phone = '555-123-1234';
     contact.Reason_for_No_Email__c ='Does not have email address';
     contact.Reason_for_No_Mobile_Number__c ='Does not have mobile number.';
     contact.Contact_Type__c ='Customer';
     contact.Country_of_Residence__c ='United States';
     contact.Contact_Source__c ='Online';    
     insert contact;
     PageReference pageRef = Page.GP_ContractSummary;
    pageRef.getParameters().put('contractId', contact.Id);
    Test.setCurrentPage(pageRef);
 GP_ContractController ct = new GP_ContractController();
  }
 }