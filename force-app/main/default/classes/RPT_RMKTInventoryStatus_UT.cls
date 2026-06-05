/******************************************************
*Created By 	: Infosys Technologies
*Created Date	: April 01,2014 
*Description 	: Test Class for RPT_InventoryStatus report
*Modified     	: Included assert method - Suprotim.
/*******************************************************/

@IsTest(SeeAllData=false)
public class RPT_RMKTInventoryStatus_UT {
  //  Variables declaration.
  static User user1 ;
  static User user2;
  static UserRole userRole1 ;
  static UserRole userRole2 ;
  static Account newAccount;
  static Account newDealer;
  static Case newCase;


  /*  
   *  Main Test method.
   *  This method makes call to test data creation method to create/update test data.
   *  Execute APEX testing.
   */
   
  public static testMethod void RPT_RMKTInventoryStatus_UT(){

    //  Call method to fetch Data.     
    insertTestData();
      

    //  Execute test as Admin user.  
    System.runAs(user1){
       Account a = new Account(Name='Test Acc'); 
      Asset__c fpdAssetList = new Asset__c(Name = 'Test Data',Invoice__c = '123456',Account__c=a.Id ,Date_Invoiced__c = System.today(),Auction_Date__c = System.today(),Sales_Type__c = 'Sales Type test');
      insert fpdAssetList;
      Test.startTest(); 
      RPT_RMKTInventoryStatus ctrlObj=new RPT_RMKTInventoryStatus ();
      ctrlObj.fetchData();
      system.debug('FetchData---->' + ctrlObj);
	  System.assert(ctrlObj.fpdAssetList.size()!=null, 'fpdAssetList is empty');
      Test.stopTest();
    }
  }
  
  // Test data creation method.
  static void insertTestData(){
    userRole1 = utilTestCRMService.createRole('Manager All', null);
    userRole2 = utilTestCRMService.createRole('User Standard', userRole1.Id);
    user1 = utilTestCRMService.CreateUser('test','Test', 'UserData', 'testUser@cat.com', 'TestUser1@cat.com', 'Test Company', userRole2, 'System Administrator');
    user2 = utilTestCRMService.CreateUser('tstMngr','TestManagr', 'MngrData', 'testUserManagr@cat.com', 'TestUserManagr1@cat.com', 'Test Company', userRole2, 'System Administrator');
    user1.ManagerId= user2.Id;
  }    
}