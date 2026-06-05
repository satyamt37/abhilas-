@isTest
private class OCAOwnerTriggerHelperTest{

    @testSetup
    static void setupTestData(){
        Account testAccount = GC_TestUtil.createAccount('OCATestAccount', 'Customer_Account_Type');
        insert testAccount;
        
        Contact testContact1 = GC_TestUtil.createContact(testAccount);
        Contact testContact2 = GC_TestUtil.createContact(testAccount);
        Contact testContact3 = GC_TestUtil.createContact(testAccount);
        Contact testContact4 = GC_TestUtil.createContact(testAccount);
        
        // insert a new OCA and verify Account OCA status is set
       /* Online_Credit_Application__c oca = new Online_Credit_Application__c(
                Account__c = testAccount.Id,
                Status__c = 'In Progress',
                Dealer_Email__c = 'test@abc.com',
                Business_Contact__c = testContact1.id
        );
        insert oca; */
         Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getNewInstanceOfOCARecord();
         oca.Status__c = GC_OnlineCreditAppController.OCA_STATUS_IN_REVIEW;
         oca.Account__c = testAccount.Id;
         oca.Business_Contact__c = testContact1.Id;
         oca.Dealer_Email__c = 'test@abc.com';
         insert oca;
    } 
    
    static testMethod void unitTestmethod1() {
        Account testAccount = [SELECT Id FROM Account LIMIT 1];
        
        List<Contact> lstCon = [SELECT Id FROM Contact];
        
        Online_Credit_Application__c oca = [SELECT Id, Name, Account__c FROM Online_Credit_Application__c LIMIT 1];
         
        List<Online_Credit_Application_Owner__c> ocaOwners = new List<Online_Credit_Application_Owner__c>();
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = lstCon[0].Id
        ));
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = lstCon[1].Id
        ));
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = lstCon[2].Id
        ));
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = lstCon[3].Id
        ));
        insert ocaOwners;
        
        ocaOwners[0].Signed__c = true;
         ocaOwners[0].Is_Primary__c = true;
        
        update ocaOwners;
        
        ocaOwners[0].Signed__c = false;
        update ocaOwners;
        
        for(Online_Credit_Application_Owner__c ocao: ocaOwners){
            ocao.Signed__c = true;
            
        }
        update ocaOwners;
    }
           
     static testMethod void unitTestMethod2()
        {
        Account testAccount = [SELECT Id FROM Account LIMIT 1];
        
        List<Contact> lstCon = [SELECT Id FROM Contact];
        
        Online_Credit_Application__c oca = [SELECT Id, Name, Account__c FROM Online_Credit_Application__c LIMIT 1];
         
        List<Online_Credit_Application_Owner__c> ocaOwners = new List<Online_Credit_Application_Owner__c>();
             ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = lstCon[0].Id
        ));
      for(Online_Credit_Application_Owner__c ocao: ocaOwners){
            
                ocao.Online_Credit_Application__c = oca.Id;
                ocao.Contact__c = lstCon[0].Id;
                ocao.Is_Primary__c = true;
                   
                    }
            insert ocaOwners;
            
        }
}