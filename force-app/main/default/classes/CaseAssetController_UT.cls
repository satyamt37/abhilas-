/*****************************************************************************************************
*  Description: Test code coverage for CaseAsset,CaseContractHandler 
*  Created By: Ankit Gupta  03/11/2014  
*  Revision Log:
*  Date            Modified by     Modification Details
*  03/11/2014      Ankit Gupta     Test class created
*  17/10/2017      Raghavendra     Improvisation of assertion
*******************************************************************************************************/
@IsTest
public class CaseAssetController_UT {
    //  Variables declaration.
    static User user1;
    static UserRole userRole1;
    static UserRole userRole2;
    static Account newAccount;
    static Account newDealer;
    static Case newCase;
    static list<Contract_c__c> lstContract = new list<Contract_c__c>();
    static list<Asset__c> lstAsset = new list<Asset__c>();
    static List<Account> lstAccount = new List<Account>();
    static List<UserRole> lstRoles = new List<UserRole>();

    @TestSetup
    static void setup() {
        //  Create bulk test data
        //newAccount = utilTestCRMService.createAccount('Test Account', 'USD');
        newAccount = new Account(Name = 'Test Account', CurrencyIsoCode = 'USD') ;
        lstAccount.add(newAccount);

        //newDealer = utilTestCRMService.createAccount('Test Dealer', 'USD');
        newDealer = new Account(Name = 'Test Dealer', CurrencyIsoCode = 'USD') ;
        lstAccount.add(newDealer);

        insert lstAccount;

        //newCase =  utilTestCRMService.createCase(newAccount.Id);
        newCase = new Case(status = 'New', Type = 'Audit Letter', Origin = 'Web', AccountId = newAccount.Id);
        insert newCase;

        generateContract();
        insert lstContract;

        generateAsset(lstContract.get(0).Id, date.today());
        generateAsset(lstContract.get(1).Id, null);
        insert lstAsset;
    }

    /*  
    *  Main Test method.
    *  This method makes call to test data creation method to create/update test data.
    *  Execute APEX testing.
    */
    @isTest
    public static void controllerTest() {
        //  Call method to insert test data.     
        insertTestData();
        //  Execute test as Admin user.  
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
            CaseAssetController cAssetObj=new CaseAssetController(sc);
            cAssetObj.init();
            system.debug('list size :::' + cAssetObj.aList.size());
            
            // Included by Raghavendra - Improvement of assertions
            System.assertEquals(50, cAssetObj.aList.size(), 'Actual List of Assets ==> '+cAssetObj.aList.size());
            
            cAssetObj.getActiveList();
            
            // Included by Raghavendra - Improvement of assertions
            System.assertEquals(25, cAssetObj.aListActive.size(), 'Actual active List of Assets ==> '+cAssetObj.aListActive.size());
            
            cAssetObj.getInactiveList();
            
            // Included by Raghavendra - Improvement of assertions
            System.assertEquals(25, cAssetObj.aListInactive.size(), 'Actual inActive List of Assets ==> '+cAssetObj.aListInactive.size());
            
            cAssetObj.Next();
            cAssetObj.End();
            cAssetObj.Previous();
            cAssetObj.Beginning();
            
            cAssetObj.SaveCaseAsset();
            
            // Included by Raghavendra - Improvement of assertions
            ApexPages.Message[] pageMessages = ApexPages.getMessages();
            System.assertNotEquals(0, pageMessages.size());
            
            Boolean emptySave = false;
            
            for(ApexPages.Message message : pageMessages) {
                if(message.getSeverity() == ApexPages.Severity.ERROR) {
                       emptySave = true;        
                   }
            }
            
            System.assertEquals(TRUE, emptySave, 'Message shown');
            
            for(integer i = 0; i < 3; i++) {
                cAssetObj.aList.get(i).selected = true;
            }
            cAssetObj.SaveCaseAsset();
            
            for(integer i = 3; i < cAssetObj.aList.size(); i++) {
                cAssetObj.aList.get(i).selected = true;
            }
            cAssetObj.SaveCaseAsset();
            
            // Included by Raghavendra - Improvement of assertions
            ApexPages.Message[] pageMessages2 = ApexPages.getMessages();
            System.assertNotEquals(0, pageMessages2.size());
            
            Boolean messageFound = false;
            
            for(ApexPages.Message message : pageMessages2) {
                if(message.getSeverity() == ApexPages.Severity.ERROR) {
                       messageFound = true;
                   }
            }
            
            System.assertEquals(TRUE, messageFound);
            
            
            cAssetObj.cancel();
            
            // Included by Raghavendra - Improvement of assertions
            Boolean disablePrevious = cAssetObj.getDisablePrevious();
            System.assert(disablePrevious);
            
            // Included by Raghavendra - Improvement of assertions
            Boolean disableNext = cAssetObj.getDisableNext();
            System.assert(!disableNext);
            
            // Included by Raghavendra - Improvement of assertions
            Integer pageNumber = cAssetObj.getPageNumber();
            System.assertEquals(1, pageNumber, 'Actual Number ==> '+pageNumber);
            
            // Included by Raghavendra - Improvement of assertions
            Integer totalPages = cAssetObj.getTotalPages();
            System.assertEquals(3, totalPages, 'Actual Number ==> '+totalPages);
            
            cAssetObj.getInactiveList();
            cAssetObj.NextIn();
            cAssetObj.EndIn();
            cAssetObj.PreviousIn();
            cAssetObj.BeginningIn();
            
            // Included by Raghavendra - Improvement of assertions
            Boolean disablePreviousIn = cAssetObj.getDisablePreviousIn();
            System.assert(disablePreviousIn);
            
            // Included by Raghavendra - Improvement of assertions
            Boolean disableNextIn = cAssetObj.getDisableNextIn();
            System.assert(!disableNextIn);
            
            // Included by Raghavendra - Improvement of assertions
            Integer pageNumberIn = cAssetObj.getPageNumberIn();
            System.assertEquals(1, pageNumberIn, 'Actual Number ==> '+pageNumberIn);
            
            // Included by Raghavendra - Improvement of assertions
            Integer totalPagesIn = cAssetObj.getTotalPagesIn();
            System.assertEquals(3, totalPagesIn, 'Actual Number ==> '+totalPagesIn);
            
            //Create class instance after add all Assets added.
            CaseAssetController cac=new CaseAssetController(sc);
            cac.init();
            ApexPages.currentPage().getParameters().put('srtColumn','AssetType');
            cAssetObj.sortByField();
            ApexPages.currentPage().getParameters().put('srtColumn','SerialNumber');
            cAssetObj.sortByField();
            ApexPages.currentPage().getParameters().put('srtColumn','AssetModel');
            cAssetObj.sortByField();
            ApexPages.currentPage().getParameters().put('srtColumn','AssetName');
            cAssetObj.sortByField();
            ApexPages.currentPage().getParameters().put('srtColumn','ContractName');
            cAssetObj.sortByField();
            Test.stopTest();
        }
    }
    
    //  Create bulk Contract recrods.
    static void generateContract() {
        for(integer i = 0; i < 50; i++) {    // Active Contract creation.
            Contract_c__c c = new Contract_c__c(Name = 'CON-0001', Account__c = newAccount.Id, Active_Assets__c = 2);
            lstContract.add(c);
        }
        
        for(integer i = 0; i < 50; i++) {    //  Inactive Contract creation.
            Contract_c__c c = new Contract_c__c(Name = 'CON-0001', Account__c = newAccount.Id, Active_Assets__c = 0);
            lstContract.add(c);
        }
    }
    
    //  Create bulk Asset records.
    static void generateAsset(Id cId, date dispDate) {
        for(integer i = 0; i < 25; i++) {
            Asset__c a = new Asset__c(Contract_Number__c = cId, Account__c = newAccount.Id, Disposition_Date__c = dispDate);
            lstAsset.add(a);
        }
        CaseContract__c cc = new CaseContract__c(contract__c = cId, case__c = newCase.Id);
        insert cc;
        
    }
    
    // Test data creation method.
    static void insertTestData() {
    /*
        userRole1 = utilTestCRMService.createRole('Manager All', null);
        userRole2 = utilTestCRMService.createRole('User Standard', userRole1.Id);
    */
        userRole1 = new UserRole(Name = 'Manager All', ParentRoleId = null);
        userRole2 = new UserRole(Name = 'User Standard', ParentRoleId = userRole1.Id);

        lstRoles.add(userRole1);
        lstRoles.add(userRole2);
        insert lstRoles;

        user1 = utilTestCRMService.CreateUser('test','Test', 'UserData', 'testUser@cat.com', 'TestUser1@cat.com', 'Test Company', userRole2, 'System Administrator');
    }    
}