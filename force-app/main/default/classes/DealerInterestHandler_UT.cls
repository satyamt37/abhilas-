@isTest
public class DealerInterestHandler_UT {
//Variables declaration.
    static User user1 ;
    static UserRole userRole1 ;
    static UserRole userRole2 ;
    static Account newAccount;
    static Account newDealer;
    static list<Contract_c__c> lstContract = new list<Contract_c__c>();
    static list<Asset__c> lstAsset = new list<Asset__c>();
    
    public static testMethod void validateDealerHold(){
        insertTestData();
        
        //Execute test as Admin user.  
        System.runAs(user1){
            Test.startTest();
            
            newAccount = utilTestCRMService.createAccount('Test Account', 'USD');
            newDealer = utilTestCRMService.createAccount('Test Dealer', 'USD');      
            generateContract();
            insert lstContract;
            generateAsset(lstContract.get(0).Id, date.today());
            generateAsset(lstContract.get(1).Id, null);
            insert lstAsset;
            
            //First Dealer Interest insertion for each Asset. This will fail to insert for incorrect Start Date.
            try{
                List<Dealer_Interest__c> dhList = new List<Dealer_Interest__c>();
                for(Integer i = 0; i < 25;i++){
                    Dealer_Interest__c dh=new Dealer_Interest__c(Asset__c=lstAsset[i].Id, Interest_Opened__c = system.now()-10,Email_Address__c = user1.Email);
                    dhList.add(dh); 
                }
                insert dhList;
            }
            catch(Exception e){
                System.debug('The error for incorrect Start Interest Date 1');
            }  
            
            //First Dealer Interest insertion for each Asset. This will get inserted successfully.
            List<Dealer_Interest__c> dhList3 = new List<Dealer_Interest__c>();
            for(Integer i = 0; i < 25;i++){
                Dealer_Interest__c dh=new Dealer_Interest__c(Asset__c=lstAsset[i].Id, Interest_Opened__c = system.now(),Email_Address__c = user1.Email);
                dhList3.add(dh); 
            }
            insert dhList3;           
                     
            Test.stopTest();
        }
    }
    
    //Create bulk Contract recrods.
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
    
    //Create bulk Asset records.
    static void generateAsset(Id cId, date dispDate){
        for(integer i=0; i<25; i++){
            Asset__c a = new Asset__c(Contract_Number__c = cId, Account__c=newAccount.Id, Disposition_Date__c = dispDate);
            lstAsset.add(a);
        }
    }
    
    //Test data creation method.
    static void insertTestData(){
        userRole1 = utilTestCRMService.createRole('Manager All', null);
        userRole2 = utilTestCRMService.createRole('User Standard', userRole1.Id);
        user1 = utilTestCRMService.CreateUser('test','Test', 'UserData', 'testUser@cat.com', 'TestUser1@cat.com', 'Test Company', userRole2, 'System Administrator');
    } 
}