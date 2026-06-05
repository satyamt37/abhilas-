/*****************************************************************************************************
*  Description: Test code coverage for RemarketingHoldHandler 
*  Created By: Infosys Limited  April 18,2014  
*  Revision Log:
*  Date            Modified by         Modification Details
*  18/04/2014      Infosys Limited     Test class created.
*******************************************************************************************************/
@IsTest
public class RemarketingHoldHandler_UT{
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
        system.debug('you got here at least');
        //  Execute test as Admin user.  
        System.runAs(user1){ 
            //  Create bulk test data
            newAccount = utilTestCRMService.createAccount('Test Account', 'USD');
      newDealer = utilTestCRMService.createAccount('Test Dealer', 'USD');
      newCase =  utilTestCRMService.createCase(newAccount.Id);
      system.debug('but did you get here?');
      generateContract();
      insert lstContract;
      system.debug('what about here');
      generateAsset(lstContract.get(0).Id, date.today());
      generateAsset(lstContract.get(1).Id, null);
      insert lstAsset;    
      system.debug('and here?');
      Test.startTest();
            // Insert Remarketing Hold Records.
            Remarketing_Hold__c rmk1=new Remarketing_Hold__c(Start_Date__c = System.Today(),Asset__c =lstAsset[0].Id,
                                                             RecordTypeId=UtilityCRMService.getRecordTypeBySobjAndDevName('Remarketing_Hold__c','Redemption').Id );
            insert rmk1;
            Remarketing_Hold__c rmk2=new Remarketing_Hold__c(Un_Inventory_Date__c = System.Today(),Asset__c =lstAsset[1].Id,
                                                        RecordTypeId=UtilityCRMService.getRecordTypeBySobjAndDevName('Remarketing_Hold__c','Redemption').Id );
            insert rmk2;
            Remarketing_Hold__c rmk3=new Remarketing_Hold__c(Un_Inventory_Date__c = System.Today(),Asset__c =lstAsset[2].Id,Redeem_Cancelled__c =true,
                                                             RecordTypeId=UtilityCRMService.getRecordTypeBySobjAndDevName('Remarketing_Hold__c','Redemption').Id);
            insert rmk3;
            Remarketing_Hold__c rmk4=new Remarketing_Hold__c(Un_Inventory_Date__c = System.Today(),Asset__c =lstAsset[3].Id,Redeem_Cancelled__c =false,
                                                             RecordTypeId=UtilityCRMService.getRecordTypeBySobjAndDevName('Remarketing_Hold__c','Redemption').Id);
            insert rmk4;
            update rmk2;
            //update rmk3;
            rmk4.Redeem_Cancelled__c =true;
            //update rmk4;
            Test.stopTest();
        }
    }


  public static testMethod void CaseAssetController_UT_P2(){
        return;
        
        //Call method to insert test data.     
        insertTestData();
        system.debug('you got here at least');
        //  Execute test as Admin user.  
        System.runAs(user1){ 
      //  Create bulk test data
      newAccount = utilTestCRMService.createAccount('Test Account', 'USD');
      newDealer = utilTestCRMService.createAccount('Test Dealer', 'USD');
      newCase =  utilTestCRMService.createCase(newAccount.Id);
      system.debug('but did you get here?');
      generateContract();
      insert lstContract;
      system.debug('what about here');
      generateAsset(lstContract.get(0).Id, date.today());
      generateAsset(lstContract.get(1).Id, null);
      insert lstAsset;    
      system.debug('and here?');
            // Insert Remarketing Hold Records.
            List<Remarketing_Hold__c> remarks = new List<Remarketing_Hold__c>();
            String recId = UtilityCRMService.getRecordTypeBySobjAndDevName('Remarketing_Hold__c','Redemption').Id;
            Test.startTest();
      Remarketing_Hold__c rmk1=new Remarketing_Hold__c(Start_Date__c = System.Today(),Asset__c =lstAsset[0].Id,
                                                             RecordTypeId=recId );
            remarks.add(rmk1);
            Remarketing_Hold__c rmk2=new Remarketing_Hold__c(Un_Inventory_Date__c = System.Today(),Asset__c =lstAsset[1].Id,
                                                        RecordTypeId=recId );
            remarks.add(rmk2);
            Remarketing_Hold__c rmk3=new Remarketing_Hold__c(Un_Inventory_Date__c = System.Today(),Asset__c =lstAsset[2].Id,Redeem_Cancelled__c =true,
                                                             RecordTypeId=recId);
            remarks.add(rmk3);
            Remarketing_Hold__c rmk4=new Remarketing_Hold__c(Un_Inventory_Date__c = System.Today(),Asset__c =lstAsset[3].Id,Redeem_Cancelled__c =false,
                                                             RecordTypeId=recId);
            remarks.add(rmk4);
            insert remarks;
            //update rmk2;
            update rmk3;
            rmk4.Redeem_Cancelled__c =true;
            update rmk4;
            Test.stopTest();
        }
    }
    
    //  Create bulk Contract records.
    static void generateContract(){
        for(integer i=0; i<1; i++){  // Active Contract creation.
            Contract_c__c c=new Contract_c__c(Name = 'CON-0001', Account__c=newAccount.Id, Active_Assets__c=2);
            lstContract.add(c);
        }
        
        for(integer i=0; i<1; i++){  //  Inactive Contract creation.
            Contract_c__c c=new Contract_c__c(Name = 'CON-0001', Account__c=newAccount.Id, Active_Assets__c=0);
            lstContract.add(c);
        }
    }
    
    //  Create bulk Asset records.
    static void generateAsset(Id cId, date dispDate){
        for(integer i=0; i<1; i++){
            //JTM: 1-3-19 ALM 2334 Replace Full Term or Repo field with picklist
            Asset__c a = new Asset__c(Contract_Number__c = cId, Account__c=newAccount.Id, Disposition_Date__c = dispDate,Full_Term_Repo__c ='Repo',SOURCE__c ='US');
            lstAsset.add(a);
        }
        for(integer i=0; i<1; i++){
            //JTM: 1-3-19 ALM 2334 Replace Full Term or Repo field with picklist
            Asset__c a = new Asset__c(Contract_Number__c = cId, Account__c=newAccount.Id, Disposition_Date__c = dispDate,Full_Term_Repo__c ='Repo',SOURCE__c ='US');
            lstAsset.add(a);
        }
        for(integer i=0; i<1; i++){
            //JTM: 1-3-19 ALM 2334 Replace Full Term or Repo field with picklist
            Asset__c a = new Asset__c(Contract_Number__c = cId, Account__c=newAccount.Id, Disposition_Date__c = dispDate,Full_Term_Repo__c ='Repo',SOURCE__c ='CA');
            lstAsset.add(a);
        }
        for(integer i=0; i<1; i++){
            //JTM: 1-3-19 ALM 2334 Replace Full Term or Repo field with picklist
            Asset__c a = new Asset__c(Contract_Number__c = cId, Account__c=newAccount.Id, Disposition_Date__c = dispDate,Full_Term_Repo__c ='Repo',SOURCE__c ='US');
            lstAsset.add(a);
        }
    }
    
    // Test data creation method.
    static void insertTestData(){
    userRole1 = utilTestCRMService.createRole('Manager All', null);
    userRole2 = utilTestCRMService.createRole('User Standard', userRole1.Id);
    user1 = utilTestCRMService.CreateUser('test','Test', 'UserData', 'testUser@cat.com', 'TestUser1@cat.com', 'Test Company', userRole2, 'System Administrator');
    }    
}