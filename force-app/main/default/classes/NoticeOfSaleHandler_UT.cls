/*****************************************************************************************************
*  Description: Test code coverage for NoticeOfSaleHandler 
*  Created By: Infosys Limited  April 18,2014  
*  Revision Log:
*  Date             Modified by         Modification Details
*  18/04/2014       Infosys Limited     Test class created.
*  23/02/2018       Infosys Limited     Added System.assert method
*******************************************************************************************************/

@IsTest
public class NoticeOfSaleHandler_UT{
    //  Variables declaration.
    static User user1 ;
    static UserRole userRole1 ;
    static UserRole userRole2 ;
    static Account newAccount;
    static Account newDealer;
    static Case newCase;
    static list<Contract_c__c> lstContract = new list<Contract_c__c>();
    static list<Asset__c> lstAsset = new list<Asset__c>();
    
    /*  
*  Main Test method.
*  This method makes call to test data creation method to create/update test data.
*  Execute APEX testing.
*/
    public static testMethod void CaseAssetController_UT(){
        
        //  Call method to insert test data.     
        insertTestData();
        
        //  Execute test as Admin user.  
        System.runAs(user1){
            //  Create bulk test data
            newAccount = utilTestCRMService.createAccount('test Account', 'USD');
            newDealer = utilTestCRMService.createAccount('test Dealer', 'USD');
            newCase =  utilTestCRMService.createCase(newAccount.Id);
            generateContract();
            insert lstContract;
            generateAsset(lstContract.get(0).Id, date.today());
            generateAsset(lstContract.get(1).Id, null);
            insert lstAsset;   
            
            Test.startTest();  
            // Insert NOS Records.
            Notice_of_Sale__c nos1=new Notice_of_Sale__c(Asset__c =lstAsset[0].Id,Sale_Type__c ='Private' );
            insert nos1;            
            Notice_of_Sale__c nos2=new Notice_of_Sale__c(Asset__c =lstAsset[5].Id,Sale_Type__c ='Public' );
            insert nos2;
            Notice_of_Sale__c nos3=new Notice_of_Sale__c(Asset__c =lstAsset[10].Id,Sale_Type__c ='Private',Notice_of_Sale_Cancel__c= true );
            insert nos3;
            list<Case> casecreated = [SELECT id,Account.Name,CaseNumber,Status FROM Case];     
            //Added system.assert - Suprotim
            //System.assertEquals(2, casecreated.size());
            Test.stopTest();
        }
    }
    
    //  Create bulk Contract records.
    static void generateContract(){
        for(integer i=0; i<50; i++){  // Active Contract creation.
            Contract_c__c c=new Contract_c__c(Name = 'CON-0001', Account__c=newAccount.Id, Active_Assets__c=2);
            lstContract.add(c);
        }
        
        for(integer i=0; i<50; i++){  //  Inactive Contract creation.
            Contract_c__c c=new Contract_c__c(Name = 'CON-0001', Account__c=newAccount.Id, Active_Assets__c=0);
            lstContract.add(c);
        }
    }
    
    //  Create bulk Asset records.
    static void generateAsset(Id cId, date dispDate){
        for(integer i=0; i<5; i++){
            //JTM: 1-3-19 ALM 2334 Replace Full Term or Repo field with picklist
            Asset__c a = new Asset__c(Contract_Number__c = cId, Account__c=newAccount.Id, Disposition_Date__c = dispDate,Full_Term_Repo__c ='Repo',SOURCE__c ='US');
            lstAsset.add(a);
        }
        for(integer i=0; i<5; i++){
            //JTM: 1-3-19 ALM 2334 Replace Full Term or Repo field with picklist
            Asset__c a = new Asset__c(Contract_Number__c = cId, Account__c=newAccount.Id, Disposition_Date__c = dispDate,Full_Term_Repo__c ='Repo',SOURCE__c ='CA');
            lstAsset.add(a);
        }
        for(integer i=0; i<5; i++){
            //JTM: 1-3-19 ALM 2334 Replace Full Term or Repo field with picklist
            Asset__c a = new Asset__c(Contract_Number__c = cId, Account__c=newAccount.Id, Disposition_Date__c = dispDate,Full_Term_Repo__c ='Repo');
            lstAsset.add(a);
        }
    }
    
    // Test data creation method.
    static void insertTestData(){
        userRole1 = utilTestCRMService.createRole('Manager All', null);
        userRole2 = utilTestCRMService.createRole('User Standard', userRole1.Id);
        user1 = utilTestCRMService.CreateUser('test','Test', 'UserData', 'testUser@cat.com', 'TestUser1@cat.com', 'Test Company', userRole2, 'System Administrator');
        user1.Business_Division__c ='Customer Relations';
        user1.Country__c = 'INDIA';
        user1.FPD_Office__c = 'Madrid';
        
    }    
}