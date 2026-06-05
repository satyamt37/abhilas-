/*****************************************************************************************************
 *  Description: Test code coverage for CaseContract 
 *  Created By: Ankit Gupta  03/11/2014  
 *  Revision Log:
 *  Date            Modified by     Modification Details
 *  03/11/2014      Ankit Gupta     Test class created
 *******************************************************************************************************/
@IsTest
public class CaseContract_UT{
    //Variables declaration
    static User user1 ;
    static UserRole userRole1 ;
    static UserRole userRole2 ;
    static Account newAccount;
    static Case newCase;
    static list<Contract_c__c> lstContract = new list<Contract_c__c>();
    static list<Asset__c> lstAsset = new list<Asset__c>();
    
    @TestSetup static void testSetUp() {
        //  Create bulk test data
        newAccount = utilTestCRMService.createAccount('Test Account', 'USD');
        newCase =  utilTestCRMService.createCase(newAccount.Id);
        generateContract();
        insert lstContract;
        
        generateAsset(lstContract.get(0).Id);
        generateAsset(lstContract.get(1).Id);
        insert lstAsset;    
    }
    
    /*  
     *  Main Test method.
     *  This method makes call to test data creation method to create/update test data.
     *  Execute APEX testing.
     */
    public static testMethod void CaseContract_UT(){
        insertTestData();
        //Execute test as Admin user.
		System.runAs(user1){
            Test.startTest(); 
            // Query limits reset, query for inserted data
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
            
            //  Set current page parameters.
            ApexPages.currentPage().getParameters().put('caseId', newCase.Id);
            ApexPages.standardController sc = new ApexPages.standardController(newCase);

            //  Create class instance and execute all the methods.
            CaseContract caseConObj=new CaseContract(sc);
            caseConObj.init();
             caseConObj.Beginning();
            system.debug('list size :::' + caseConObj.aListActive.size());
            caseConObj.getActiveList();
            caseConObj.getInactiveList();
            caseConObj.Next();
            caseConObj.End();
            caseConObj.Previous();
            
            caseConObj.SaveCaseContract();
            if(!caseConObj.aListActive.isEmpty()){
                for(integer i=0; i<5; i++){
                    caseConObj.aListActive.get(i).selected = true;
                }
            }
            caseConObj.SaveCaseContract();
            if(!caseConObj.aListActive.isEmpty()){
                for(integer i=5; i<caseConObj.aListActive.size(); i++){
                    caseConObj.aListActive.get(i).selected = true;
                }
            }
       		
            //Test.stopTest();
            caseConObj.SaveCaseContract();    
        	//caseConObj.executeSearch();
            caseConObj.cancel();
            caseConObj.getDisablePrevious();
            caseConObj.getDisableNext();
            caseConObj.getPageNumber();
            caseConObj.getTotalPages();
			//Test.stopTest();
            caseConObj.getDisablePreviousIn();
            caseConObj.getDisableNextIn();
            caseConObj.getPageNumberIn();
            caseConObj.getTotalPagesIn();
            caseConObj.NextIn();
            caseConObj.EndIn();
            caseConObj.PreviousIn();
            caseConObj.BeginningIn();            
            ApexPages.currentPage().getParameters().put('srtColumn','ContractType');
            caseConObj.sortByField();
            ApexPages.currentPage().getParameters().put('srtColumn','NextDueDate');
            caseConObj.sortByField();
            ApexPages.currentPage().getParameters().put('srtColumn','ActiveAssets');
            caseConObj.sortByField();
            ApexPages.currentPage().getParameters().put('srtColumn','TotalPastDue');
            caseConObj.sortByField();
            ApexPages.currentPage().getParameters().put('srtColumn','CollectionCaseStatus');
            caseConObj.sortByField();
           
            ApexPages.currentPage().getParameters().put('srtColumn','BalanceRemaining');
            caseConObj.sortByField();
            
            caseConObj.mySearch = 'CON-0001';
            caseConObj.init();
            caseConObj.queryContracts(caseConObj.mySearch);
            if(!caseConObj.aListActive.isEmpty()){
                for(integer i=0; i<5; i++){
                    caseConObj.aListActive.get(i).selected = true;
                }
            }
            caseConObj.SaveCaseContract();
            if(!caseConObj.aListActive.isEmpty()){
                for(integer i=5; i<caseConObj.aListActive.size(); i++){
                    caseConObj.aListActive.get(i).selected = true;
                }
            }
            caseConObj.SaveCaseContract();
            caseConObj.executeSearch();
            Test.stopTest();
        }
    }
     public static testMethod void CaseContract_UT1(){
         Test.startTest(); 
         newCase = new Case();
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
         newCase.FPD_Division__c ='AP';
         newCase.FPD_Office__c  ='AME';
         newCase.Status = 'Closed';
         update newCase;
         ApexPages.currentPage().getParameters().put('caseId', newCase.Id);
         ApexPages.standardController sc = new ApexPages.standardController(newCase);
         CaseContract caseConObj=new CaseContract(sc);
         caseConObj.mySearch = 'CON-0001';
         caseConObj.init();
         ApexPages.currentPage().getParameters().put('srtColumn','ContractType');
         caseConObj.sortByField();
         caseConObj.queryContracts(caseConObj.mySearch);
         if(!caseConObj.aListActive.isEmpty()){
             for(integer i=0; i<5; i++){
                 caseConObj.aListActive.get(i).selected = true;
             }
         }
         caseConObj.SaveCaseContract();
         if(!caseConObj.aListActive.isEmpty()){
             for(integer i=5; i<caseConObj.aListActive.size(); i++){
                 caseConObj.aListActive.get(i).selected = true;
             }
         }
         caseConObj.SaveCaseContract();
         ApexPages.currentPage().getParameters().put('srtColumn','ContractType');
         caseConObj.sortByField();
         caseConObj.queryContracts(caseConObj.mySearch);
         ApexPages.currentPage().getParameters().put('srtColumn','NextDueDate');
         caseConObj.sortByField();
         caseConObj.queryContracts(caseConObj.mySearch);
         ApexPages.currentPage().getParameters().put('srtColumn','ActiveAssets');
         caseConObj.sortByField();
         caseConObj.queryContracts(caseConObj.mySearch);
         ApexPages.currentPage().getParameters().put('srtColumn','TotalPastDue');
         caseConObj.sortByField();
         caseConObj.queryContracts(caseConObj.mySearch);
         ApexPages.currentPage().getParameters().put('srtColumn','ContractName');
         caseConObj.sortByField();
         caseConObj.queryContracts(caseConObj.mySearch);
         ApexPages.currentPage().getParameters().put('srtColumn','CollectionCaseStatus');
         caseConObj.sortByField();
         caseConObj.queryContracts(caseConObj.mySearch);
         
         
         caseConObj.executeSearch();
         Test.stopTest();
     }

     public static testMethod void CaseContract_UT2(){
         Test.startTest(); 
         newCase = new Case();
         ApexPages.currentPage().getParameters().put('caseId', '5004v00002D9fwfAAB');
         ApexPages.standardController sc = new ApexPages.standardController(newCase);
         CaseContract caseConObj=new CaseContract(sc);
         caseConObj.init();
         caseConObj.queryContracts('');
         CaseContract.contractwrapper contWrapper = new CaseContract.contractwrapper(null);
         
         
         Test.stopTest();
     }
    
         
    //  Create bulk Contract recrods.
    static void generateContract(){
        newAccount = [
                SELECT id
                FROM Account
                WHERE Name = 'Test Account'
                LIMIT 1
            ];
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
        CaseContract__c cc = new CaseContract__c(contract__c = cId, case__c = newCase.Id);
        insert cc;

    }

    // Test data creation method.
    static void insertTestData(){
        userRole1 = utilTestCRMService.createRole('Manager All', null);
        userRole2 = utilTestCRMService.createRole('User Standard', userRole1.Id);
        user1 = utilTestCRMService.CreateUser('test','Test', 'UserData', 'testUser@cat.com', 'TestUser1@cat.com', 'Test Company', userRole2, 'System Administrator');
    }    
}