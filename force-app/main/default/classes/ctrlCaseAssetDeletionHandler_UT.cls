/**************************************************
*Created By 	: Infosys Limited
*Created Date 	: Jun 11,2014
*Description 	: This class is called by Delete Contracts button on the Case record Contracts related List
*              	  which deletes the Case Contracts and related Case Assets on the case record.
*Modified		: Included System.assert method - Suprotim.
**************************************************/
@IsTest
public class ctrlCaseAssetDeletionHandler_UT{
    //Variable Declaration
    static User user1 ;
    static UserRole userRole1 ;
    static UserRole userRole2 ;
    static Account newAccount;
    static Case newCase;
    static list<Contract_c__c> lstContract = new list<Contract_c__c>();
    static list<Asset__c> lstAsset = new list<Asset__c>();
    static list<CaseContract__c> lstCaseContract = new list<CaseContract__c>();
    static list<Id> lstCaseContractId = new list<Id>();

    @TestSetup static void methodName() {        
        newAccount = utilTestCRMService.createAccount('Test Account', 'USD');
        newCase =  utilTestCRMService.createCase(newAccount.Id);
        
        Contract_c__c c1 = new Contract_c__c(Name = 'CON-0001', Account__c=newAccount.Id, Active_Assets__c=2);
        Contract_c__c c2 = new Contract_c__c(Name = 'CON-0002', Account__c=newAccount.Id, Active_Assets__c=2);
        lstContract.add(c1);
        lstContract.add(c2);
        insert lstContract;
        
        generateAsset(lstContract.get(0).Id);
        generateAsset(lstContract.get(1).Id);
        insert lstAsset;
        
        CaseContract__c cc1 = new CaseContract__c(contract__c = c1.id, case__c = newCase.Id);
        CaseContract__c cc2 = new CaseContract__c(contract__c = c2.id, case__c = newCase.Id);
        lstCaseContract.add(cc1);
        lstCaseContract.add(cc2);
        insert lstCaseContract;
	}
    
    public static testmethod void deleteAsset(){
        insertTestData();
        System.runAs(user1){
            Test.startTest();
            
            newAccount = [
                SELECT id
                FROM Account
                WHERE Name = 'Test Account'
                LIMIT 1
            ];
            
            newCase = [
                SELECT id
                FROM Case
                WHERE AccountId =: newAccount.Id
                LIMIT 1
            ];
            
            lstCaseContract = [
                SELECT id
                FROM CaseContract__c
                WHERE Case__c =: newCase.Id
                LIMIT 1
            ];
            
            for (CaseContract__c cc : lstCaseContract) {
                lstCaseContractId.add(cc.id);
            }
            
            String result = ctrlCaseAssetDeletionHandler.deleteCaseAssets(lstCaseContractId); 
            System.assertEquals('Contracts Successfully Removed From Case', result);
            Test.stopTest();
        }  
    }
    
    public static testmethod void cntrctsPymntMade(){
        insertTestData();
        System.runAs(user1){ 
            
            Test.startTest();    
            newAccount = [
                SELECT id
                FROM Account
                WHERE Name = 'Test Account'
                LIMIT 1
            ];
            
            newCase = [
                SELECT id
                FROM Case
                WHERE AccountId =: newAccount.Id
                LIMIT 1
            ];
            
            lstCaseContract = [
                SELECT id
                FROM CaseContract__c
                WHERE Case__c =: newCase.Id
                LIMIT 1
            ];
            
            for (CaseContract__c cc : lstCaseContract) {
                lstCaseContractId.add(cc.id);
            }

            String result = ctrlCaseAssetDeletionHandler.setContractsToPaymentMade(lstCaseContractId);  
            System.assertEquals('Contracts Successfully Removed From Case', result);
            Test.stopTest();
        }  
    }
    
    //  Create bulk Contract recrods.
    static void generateContract(){
        for(integer i=0; i<50; i++){
            Contract_c__c c=new Contract_c__c(Name = 'CON-0001', Account__c=newAccount.Id, Active_Assets__c=2);
            lstContract.add(c);
        }
        
        for(integer i=0; i<50; i++){
            Contract_c__c c=new Contract_c__c(Name = 'CON-0001', Account__c=newAccount.Id, Active_Assets__c=0);
            lstContract.add(c);
        }
    }
    
    //  Create bulk Asset records.
    static void generateAsset(Id cId){
        for(integer i=0; i<25; i++){
            Asset__c a = new Asset__c(Contract_Number__c = cId, Account__c=newAccount.Id);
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