/******************************************************
*Created By : Infosys Technologies
*Created Date: April 1,2014 
*Description : Test Class for create SPAM Schedule logic 
/*******************************************************/
@IsTest
public class SPAM_CreateSchedule_UT{
  //  Variables declaration.
  static User user1 ;
  static UserRole userRole1 ;
  static UserRole userRole2 ;
  static Account newAccount;
  static Account newDealer;
  static Case newCase;
  static list<Contract_c__c> lstContract = new list<Contract_c__c>();

  /*  
   *  Main Test method.
   *  This method makes call to test data creation method to create/update test data.
   *  Execute APEX testing.
   */
  public static testMethod void SPAM_CreateSchedule_UT(){

    //  Call method to insert test data.     
    insertTestData();

    //  Execute test as Admin user.  

      Test.startTest(); 
     System.runAs(user1){
      //  Create bulk test data
      newAccount = utilTestCRMService.createAccount('Test Account', 'USD');     
      newDealer = utilTestCRMService.createAccount('Test Dealer', 'USD');
      newCase =  utilTestCRMService.createCase(newAccount.Id);
      generateContract();
      insert lstContract;     
      SPAM_Schedule__c  spamsch=new SPAM_Schedule__c (Contract__c=lstContract[0].Id,Payment_Sent__c=true,Notes__c='Test Notes',Perfect_Pay_Payment__c=123456,Perfect_Pay_Date__c=Date.today(),Record_locked__c=false);
      insert spamsch;      
      string retValue = SPAM_CreateSchedule.createAMSchedule(lstContract[0].Id);
      system.debug('Status :::' + retValue );
         System.assertEquals('This contract already has an amortization schedule.', retValue);
      string retValue2 = SPAM_CreateSchedule.createAMSchedule(lstContract[1].Id);
      system.debug('Status 2 :::' + retValue2 );
         System.assertEquals('Amortization Schedule Created Successfully',retValue2);
      string retValue3 = SPAM_CreateSchedule.createAMSchedule(lstContract[50].Id);
      system.debug('Status 3 :::' + retValue3 );     
         System.assertEquals('Amortization Schedule Created Successfully',retValue3);
    }
            Test.stopTest();
  }

  //  Create bulk Contract recrods.
  static void generateContract(){
    for(integer i=0; i<50; i++){  // Active Contract creation.
      Contract_c__c c=new Contract_c__c(Name = 'CON-0001', First_Payment_Date__c=Date.today()-20,Last_Payment_Date__c=Date.today()-10,Final_Payment_Date__c=Date.Today()+90, Perfect_Pay_Date__c = '4', Account__c=newAccount.Id, Active_Assets__c=2,Billing_Cycle__c='YYYYYYYYYYYY', Payment_Amount__c = 100);
      lstContract.add(c);
    }
      Contract_c__c c=new Contract_c__c(Name = 'CON-0001', First_Payment_Date__c=Date.today()-20,Last_Payment_Date__c=Date.today()-10,Final_Payment_Date__c=Date.Today()+90, Perfect_Pay_Date__c = '4', Account__c=newAccount.Id, Active_Assets__c=2,Billing_Cycle__c='YYYYYYYYYYYY');
      lstContract.add(c);    
  }

  // Test data creation method.
  static void insertTestData(){
    userRole1 = utilTestCRMService.createRole('Manager All', null);
    userRole2 = utilTestCRMService.createRole('User Standard', userRole1.Id);
    user1 = utilTestCRMService.CreateUser('test','Test', 'UserData', 'testUser@cat.com', 'TestUser1@cat.com', 'Test Company', userRole2, 'System Administrator');
  }    
}