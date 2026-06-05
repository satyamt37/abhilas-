@IsTest
public with sharing class THelper_FPDAsset_CaseCreator_UT {
    //Variables declaration
    static User user1 ;
    static UserRole userRole1 ;
    static UserRole userRole2 ;
    static Account newAccount;
    static Case newCase;
    static list<Asset__c> lstAsset = new list<Asset__c>();
    static Asset__c assetOne;
    static Asset__c assetTwo;
    static Asset__c assetThree;
    static Asset__c assetFour;
    static Asset__c assetFive;
    static Asset__c assetSix;
    static Asset__c assetSeven;
    static Asset__c assetEight;
    static Asset__c assetNine;
    
    @TestSetup
    public static void setup() {
        //  Call method to insert test data.     
        insertTestData();
        system.runAs(user1) {

            newAccount = new Account(Name = 'Test Account', CurrencyIsoCode = 'USD') ;
            insert newAccount;
            
            newCase = new Case(status = 'New', Type = 'Audit Letter', Origin = 'Web', AccountId = newAccount.Id);
            insert newCase;
            // Regional office uses a snippet of a regional office code checks for contains on the value. 
            Contract_c__c c = new Contract_c__c(Name = 'CON-0001', Profit_Center_Code__c ='768', Account__c=newAccount.Id, Active_Assets__c=2, Branch__c = '930 test', Regional_Office__c = '320');
            insert c;

            createCustomSettings();
            assetOne = new Asset__c(Contract_Number__c = c.Id, Account__c=newAccount.Id,Profit_Center_Code__c ='768', Source__c = 'US');
            lstAsset.add(assetOne);
            assetTwo = new Asset__c(Contract_Number__c = c.Id, Account__c=newAccount.Id, Source__c = 'FCC');
            lstAsset.add(assetTwo);
            assetThree = new Asset__c(Contract_Number__c = c.Id, Account__c=newAccount.Id, Source__c = 'CA');
            lstAsset.add(assetThree);
            assetFour = new Asset__c(Contract_Number__c = c.Id, Account__c=newAccount.Id, Source__c = 'US_CFSC_OU');
            lstAsset.add(assetFour);
            assetFive = new Asset__c(Contract_Number__c = c.Id, Account__c=newAccount.Id, Source__c = '');
            lstAsset.add(assetFive);
            assetSix = new Asset__c(Contract_Number__c = c.Id, Account__c=newAccount.Id, Source__c = 'CA',Overhour_Charges__c=123);
            lstAsset.add(assetSix);
            assetSeven = new Asset__c(Contract_Number__c = c.Id, Account__c=newAccount.Id, Source__c = 'abc',Overhour_Charges__c=123);
            lstAsset.add(assetSeven);
            assetEight =  new Asset__c(Contract_Number__c = c.Id, Account__c=newAccount.Id, Source__c = 'US',Non_Compliant_Adjusted_Invoice__c=true,Overhour_Charges__c=123);
            lstAsset.add(assetEight);

            insert lstAsset;
        }
    }

    static void queryAssets(Integer assetNumber) {
        Contract_c__c c = [
            SELECT id
            FROM Contract_c__c
            WHERE Name = 'CON-0001'
            LIMIT 1
        ];
        switch on assetNumber {
            when 1 {
                assetOne = [
                    SELECT id, Create_Deficiency_SR__c, SOURCE__c, Abuse_Charges__c, Profit_Center_Code__c, 
                            Full_Term_Repo__c, Create_SR__c, Non_Compliant_Adjusted_Invoice__c, 
                            Non_Compliant_Invoice__c, Date_Requested__c 
                    FROM Asset__c 
                    WHERE Contract_Number__c =: c.Id and Profit_Center_Code__c ='768' and Source__c = 'US'
                ];
            }
            when 2 {
                assetTwo = [
                    SELECT id, Create_SR__c, Create_Deficiency_SR__c 
                    FROM Asset__c 
                    WHERE Contract_Number__c =: c.Id and Source__c = 'FCC'
                ];
            }
            when 3 {
                assetThree = [
                    SELECT id, Full_Term_Repo__c, Create_SR__c 
                    FROM Asset__c 
                    WHERE Contract_Number__c =: c.Id and Source__c = 'CA' and Overhour_Charges__c != 123
                ];
            }
            when 4 {
                assetFour = [
                    SELECT id, Create_Deficiency_SR__c, SOURCE__c, Contract_Number__r.Regional_Office__c 
                    FROM Asset__c 
                    WHERE Contract_Number__c =: c.Id and Source__c = 'US_CFSC_OU'
                ];
            }
            when 5 {
                assetFive = [
                    SELECT id, Create_Deficiency_SR__c, SOURCE__c 
                    FROM Asset__c 
                    WHERE Contract_Number__c =: c.Id and Source__c = ''
                ];
            }
            when 6 {
                assetSix = [
                    SELECT id, Abuse_Charges__c, Create_Deficiency_SR__c, Profit_Center_Code__c, 
                        Non_Compliant_Invoice__c, SOURCE__c, Create_SR__c, Full_Term_Repo__c, Non_Compliant_Adjusted_Invoice__c
                    FROM Asset__c 
                    WHERE Contract_Number__c =: c.Id and Source__c = 'CA' and Overhour_Charges__c = 123
                ];
            }
            when 7 {
                assetSeven = [
                    SELECT id, Abuse_Charges__c, Create_Deficiency_SR__c, Profit_Center_Code__c,
                    Full_Term_Repo__c, Create_SR__c, Source__c, Non_Compliant_Invoice__c, Non_Compliant_Adjusted_Invoice__c
                    FROM Asset__c 
                    WHERE Contract_Number__c =: c.Id and Source__c = 'abc' and Overhour_Charges__c = 123
                ];
            }
            when 8 {
                assetEight =  [
                    SELECT id, Full_Term_Repo__c, Create_SR__c 
                    FROM Asset__c 
                    WHERE Contract_Number__c =: c.Id and Source__c = 'US' and Non_Compliant_Adjusted_Invoice__c = true and Overhour_Charges__c = 123
                ];
            }
        }
    }
    @isTest
    public static void checkCaseQueueAssignment() {
        //1. create a contract number, asset record
        //2. populate branch code field & check the checkbox 'cmf contract'
        User user1 = [SELECT Id FROM User WHERE alias = 'test' and firstName = 'Test' and lastName = 'UserData'];
        system.runAs(user1) {
            Test.startTest();
            newAccount = [
                SELECT id
                FROM Account
                WHERE Name = 'Test Account'
                LIMIT 1
            ];

            //creating contract record for case deficiency issue
            Contract_c__c defContract=new Contract_c__c(Name = 'CON-0002', Account__c=newAccount.Id, Active_Assets__c=2,branch_code__C='11');
            insert defContract;

            Asset__c defasset = new Asset__c(Contract_Number__c = defContract.Id, Account__c=newAccount.Id, Source__c = 'US');
            insert defasset;

            defContract.SHARING_CMF__c = true;
            update defContract; //updating contract record

            Asset__c assetrecord = [select id, source__c, account__c,contract_number__c from asset__c where id=:defasset.Id];
            assetrecord.Create_Deficiency_SR__c = TRUE;
            update defasset;

            Test.stopTest();
        }
    }
    @isTest
    public static void checkCaseQueueAssignment1() {
        //1. create a contract number, asset record
        //2. populate branch code field & check the checkbox 'cmf contract'
        User user1 = [SELECT Id FROM User WHERE alias = 'test' and firstName = 'Test' and lastName = 'UserData'];
        system.runAs(user1) {
            Test.startTest();
            newAccount = [
                SELECT id
                FROM Account
                WHERE Name = 'Test Account'
                LIMIT 1
            ];

            //creating contract record for case deficiency issue
            Contract_c__c defContract=new Contract_c__c(Name = 'CON-000232', Account__c=newAccount.Id, Active_Assets__c=2,branch_code__C='11');
            insert defContract;

            Asset__c defasset = new Asset__c(Contract_Number__c = defContract.Id, Account__c=newAccount.Id, Source__c = 'FCC');
            insert defasset;

            defContract.SHARING_CMF__c = true;
            update defContract; //updating contract record

            Asset__c assetrecord = [select id, source__c, account__c,contract_number__c from asset__c where id=:defasset.Id];
            assetrecord.Create_Deficiency_SR__c = TRUE;
            update defasset;

            Test.stopTest();
        }
    }
    @isTest
    public static void checkCaseQueueAssignment2() {
        User user1 = [SELECT Id FROM User WHERE alias = 'test' and firstName = 'Test' and lastName = 'UserData'];
        system.runAs(user1) {
            contract_c__c contractRecord = [Select Id, profit_center_code__c, sharing_cmf__c from contract_c__c LIMIT 1];
            Test.startTest();
            queryAssets(1);

            contractRecord.profit_center_code__C = '';
            contractRecord.SHARING_CMF__c = TRUE;
            update contractRecord;

            assetOne.Create_Deficiency_SR__c = TRUE;
            update assetOne;

            assetOne.Create_Deficiency_SR__c = FALSE;
            update assetOne;

            contractRecord.profit_center_code__C = '33311';
            update contractRecord;

            assetOne.Create_Deficiency_SR__c = TRUE;
            update assetOne;

            Test.stopTest();
        }
    }
    @isTest
    public static void checkCaseQueueAssignment3() {
        User user1 = [SELECT Id FROM User WHERE alias = 'test' and firstName = 'Test' and lastName = 'UserData'];
        system.runAs(user1) {
            contract_c__c contractRecord = [Select Id, profit_center_code__c, sharing_cmf__c from contract_c__c LIMIT 1];
            Test.startTest();
            queryAssets(1);

            assetOne.Create_Deficiency_SR__c = FALSE;
            update assetOne;

            contractRecord.SHARING_CMF__c = TRUE;
            contractRecord.profit_center_code__C = '333';
            update contractRecord;

            Asset__c assetrecord3 = [Select Id,Create_Deficiency_SR__c from asset__c where Id =:assetOne.Id];
            assetrecord3.Create_Deficiency_SR__c = TRUE;
            update assetrecord3;

            Test.stopTest();
        }
    }
    //for source on assets
    @isTest
    public static void checkCaseQueueAssignment4() {
        User user1 = [SELECT Id FROM User WHERE alias = 'test' and firstName = 'Test' and lastName = 'UserData'];
        system.runAs(user1) {
            contract_c__c contractRecord = [Select Id, profit_center_code__c, sharing_cmf__c from contract_c__c LIMIT 1];
            contractRecord.SHARING_CMF__c = False;
            contractRecord.profit_center_code__C = '';
            contractRecord.branch__c = '';

            Test.startTest();
            queryAssets(1);

            update contractRecord;
            assetOne.Create_Deficiency_SR__c = TRUE;
            assetOne.SOURCE__c = 'CA';
            update assetOne;
            Test.stopTest();
        }
    }
    
    @isTest
    public static void checkCaseQueueAssignment44() {
        User user1 = [SELECT Id FROM User WHERE alias = 'test' and firstName = 'Test' and lastName = 'UserData'];
        system.runAs(user1) {
            contract_c__c contractRecord = [Select Id, profit_center_code__c, sharing_cmf__c from contract_c__c LIMIT 1];
            contractRecord.SHARING_CMF__c = False;
            contractRecord.profit_center_code__C = '';
            contractRecord.branch__c = '';

            Test.startTest();
            queryAssets(4);

            update contractRecord;
            assetFour.Create_Deficiency_SR__c = TRUE;
            assetFour.SOURCE__c = 'US_CFSC_OU';
            update assetFour;

            Test.stopTest();
        }
    }
    
    @isTest
    public static void checkCaseQueueAssignment48() {
        User user1 = [SELECT Id FROM User WHERE alias = 'test' and firstName = 'Test' and lastName = 'UserData'];
        system.runAs(user1) {
            contract_c__c contractRecord = [Select Id, profit_center_code__c, sharing_cmf__c from contract_c__c LIMIT 1];
            contractRecord.SHARING_CMF__c = False;
            contractRecord.profit_center_code__C = '';
            contractRecord.branch__c = '';

            Test.startTest();
            queryAssets(5);
            try {
                update contractRecord;
                assetFive.Create_Deficiency_SR__c = TRUE;
                assetFive.SOURCE__c = '';
                update assetFive;
            } catch(exception e) {
                system.debug(e.getMessage());
            }
            Test.stopTest();
        }
    }
    @isTest
    public static void checkCaseQueueAssignment45() {
        User user1 = [SELECT Id FROM User WHERE alias = 'test' and firstName = 'Test' and lastName = 'UserData'];
        system.runAs(user1) {
            contract_c__c contractRecord = [Select Id, profit_center_code__c, sharing_cmf__c from contract_c__c LIMIT 1];
            contractRecord.SHARING_CMF__c = False;
            contractRecord.profit_center_code__C = '';
            contractRecord.branch__c = '';

            Test.startTest();
            queryAssets(4);

            update contractRecord;
            assetFour.Create_Deficiency_SR__c = TRUE;
            assetFour.SOURCE__c = 'FCC';
            update assetFour;

            Test.stopTest();
        }
    }
    //for source on assets
    @isTest
    public static void checkCaseQueueAssignment5() {
        User user1 = [SELECT Id FROM User WHERE alias = 'test' and firstName = 'Test' and lastName = 'UserData'];
        system.runAs(user1) {
            contract_c__c contractRecord = [Select Id, profit_center_code__c, sharing_cmf__c from contract_c__c LIMIT 1];
            contractRecord.SHARING_CMF__c = False;
            contractRecord.profit_center_code__C = '';
            contractRecord.branch__c = '';

            Test.startTest();
            queryAssets(1);

            update contractRecord;
            System.debug('AssetOne ID::'+assetOne.Id);
            assetOne.Create_Deficiency_SR__c = TRUE;
            assetOne.SOURCE__c = 'Test Asset';
            update assetOne;

            Test.stopTest();
        }
    }
    
    @isTest 
    public static void checkCaseQueueAssignment55() {
        User user1 = [SELECT Id FROM User WHERE alias = 'test' and firstName = 'Test' and lastName = 'UserData'];
        system.runAs(user1) {
            contract_c__c contractRecord = [Select Id, profit_center_code__c, sharing_cmf__c from contract_c__c LIMIT 1];
            contractRecord.SHARING_CMF__c = False;
            contractRecord.profit_center_code__C = '';
            contractRecord.branch__c = '';

            Test.startTest();
            queryAssets(6);
            queryAssets(1);

            update contractRecord;
            System.debug('AssetOne ID::'+assetOne.Id);
            assetSix.Create_Deficiency_SR__c = TRUE;
            assetSix.SOURCE__c = 'US';
            update assetSix;
            
            Test.stopTest();
        }
    }
    //for source on assets
    @isTest
    public static void checkCaseQueueAssignment6() {
        User user1 = [SELECT Id FROM User WHERE alias = 'test' and firstName = 'Test' and lastName = 'UserData'];
        system.runAs(user1) {
            contract_c__c contractRecord = [Select Id, profit_center_code__c, sharing_cmf__c from contract_c__c LIMIT 1];
            contractRecord.SHARING_CMF__c = True;
            contractRecord.profit_center_code__C = '333';
            contractRecord.branch__c = '';

            Test.startTest();
            queryAssets(1);

            update contractRecord;
            System.debug('AssetOne ID::'+assetOne.Id);
            assetOne.Create_Deficiency_SR__c = TRUE;
            assetOne.SOURCE__c = 'US';
            update assetOne;

            Test.stopTest();
        }
    }
    @isTest
    public static void checkCaseQueueAssignment9() {
        User user1 = [SELECT Id FROM User WHERE alias = 'test' and firstName = 'Test' and lastName = 'UserData'];
        system.runAs(user1) {
            contract_c__c contractRecord = [Select Id, profit_center_code__c, sharing_cmf__c from contract_c__c LIMIT 1];
            contractRecord.SHARING_CMF__c = True;
            contractRecord.profit_center_code__C = '290';
            contractRecord.branch__c = '';

            Test.startTest();
            queryAssets(4);
            queryAssets(1);
    
            update contractRecord;
            System.debug('AssetOne ID::'+assetOne.Id);
            assetFour.Create_Deficiency_SR__c = TRUE;
            assetFour.SOURCE__c = 'FCC';
            update assetFour;

            Test.stopTest();
        }
    }
    @isTest 
    public static void checkCaseQueueAssignment91() {
        User user1 = [SELECT Id FROM User WHERE alias = 'test' and firstName = 'Test' and lastName = 'UserData'];
        system.runAs(user1) {
            contract_c__c contractRecord = [Select Id, profit_center_code__c, sharing_cmf__c from contract_c__c LIMIT 1];
            contractRecord.SHARING_CMF__c = True;
            contractRecord.profit_center_code__C = '290';
            contractRecord.branch__c = '';

            Test.startTest();
            queryAssets(4);
            queryAssets(1);

            update contractRecord;
            System.debug('AssetOne ID::'+assetOne.Id);
            assetFour.Create_Deficiency_SR__c = TRUE;
            assetFour.SOURCE__c = 'FCC';
            update assetFour;

            Test.stopTest();
        }
    }
    //for source on assets
    @isTest
    public static void checkCaseQueueAssignment7() {
        User user1 = [SELECT Id FROM User WHERE alias = 'test' and firstName = 'Test' and lastName = 'UserData'];
        system.runAs(user1) {
            contract_c__c contractRecord = [Select Id, profit_center_code__c,branch__c, sharing_cmf__c from contract_c__c LIMIT 1];
            contractRecord.SHARING_CMF__c = True;
            contractRecord.profit_center_code__C = '';
            contractRecord.branch__c = '11';

            Test.startTest();
            queryAssets(1);

            update contractRecord;
            assetOne.Create_Deficiency_SR__c = TRUE;
            assetOne.SOURCE__c = 'US';
            update assetOne;

            Test.stopTest();
        }
    }    
    /*  
*  Main Test method.
*  This method makes call to test data creation method to create/update test data.
*  Execute APEX testing.
*/
@isTest    
public static void CaseCreator_UT_01() {
        //Execute test as Admin user.  
        User user1 = [SELECT Id FROM User WHERE alias = 'test' and firstName = 'Test' and lastName = 'UserData'];
        System.runAs(user1) {            
            Test.startTest();
            queryAssets(1);
            
            assetOne.Abuse_Charges__c = 20.00;
            assetOne.Create_Deficiency_SR__c = TRUE;
            assetOne.Profit_Center_Code__c = '768';
            update assetOne;
            //JTM: 1-3-19 ALM 2334 Replace Full Term or Repo field with picklist
            assetOne.Full_Term_Repo__c = 'Strict Foreclosure';
            assetOne.Create_SR__c = TRUE;
            update assetOne;
            Test.stopTest();
        }
    }
    
    @isTest 
    public static void CaseCreator_UT_012() {
        //Execute test as Admin user.  
        User user1 = [SELECT Id FROM User WHERE alias = 'test' and firstName = 'Test' and lastName = 'UserData'];
        System.runAs(user1) {            
            Test.startTest();   
            queryAssets(1);
            queryAssets(7);
            
            assetSeven.Abuse_Charges__c = 20.00;
            assetSeven.Create_Deficiency_SR__c = TRUE;
            assetSeven.Profit_Center_Code__c = '768';
            update assetSeven;
            //JTM: 1-3-19 ALM 2334 Replace Full Term or Repo field with picklist
            assetSeven.Full_Term_Repo__c = 'Full Term';
            assetSeven.Create_SR__c = TRUE;
            update assetOne;
            Test.stopTest();
        }
    }
    
    @isTest  
    public static void CaseCreator_UT_01q1() {
        //Execute test as Admin user.  
        User user1 = [SELECT Id FROM User WHERE alias = 'test' and firstName = 'Test' and lastName = 'UserData'];
        System.runAs(user1) {            
            Test.startTest();   
            queryAssets(6);
            
            assetSix.Abuse_Charges__c = 20.00;
            assetSix.Create_Deficiency_SR__c = TRUE;
            assetSix.Profit_Center_Code__c = '768';
            assetSix.Non_Compliant_Invoice__c = true;
            assetSix.SOURCE__c = 'US';
            update assetSix;
            Test.stopTest();
        }
    }
    
    @isTest 
    public static void CaseCreator_UT_011() {
        //Execute test as Admin user.  
        User user1 = [SELECT Id FROM User WHERE alias = 'test' and firstName = 'Test' and lastName = 'UserData'];
        System.runAs(user1) {            
            Test.startTest(); 
            queryAssets(7);
            
            assetSeven.Abuse_Charges__c = 20.00;
            assetSeven.Create_Deficiency_SR__c =False ;
            assetSeven.Profit_Center_Code__c = '768';
            assetSeven.Non_Compliant_Invoice__c = false;
            update assetSeven;
            Test.stopTest();
        }
    }
    @isTest 
    public static void CaseCreator_UT_01q2() {
        //Execute test as Admin user.  
        User user1 = [SELECT Id FROM User WHERE alias = 'test' and firstName = 'Test' and lastName = 'UserData'];
        System.runAs(user1) {            
            Test.startTest();  
            queryAssets(6);

            assetsix.Non_Compliant_Adjusted_Invoice__c = true;
            update assetSix;
            Test.stopTest();
        }
    }
    @isTest
    public static void CaseCreator_UT_01q3() {
        //Execute test as Admin user.  
        User user1 = [SELECT Id FROM User WHERE alias = 'test' and firstName = 'Test' and lastName = 'UserData'];
        System.runAs(user1) {            
            Test.startTest();  
            queryAssets(6);

            assetSix.Full_Term_Repo__c = 'Full Term';
            assetsix.Create_SR__c = true;
            update assetSix;
            Test.stopTest();
        }
    }
    
    
    
    
    
    @isTest
    public static void CaseCreator_UT_01q4() {
        //Execute test as Admin user.  
        User user1 = [SELECT Id FROM User WHERE alias = 'test' and firstName = 'Test' and lastName = 'UserData'];
        System.runAs(user1) {            
            Test.startTest();  
            queryAssets(7);

            assetSeven.Full_Term_Repo__c = 'NULL';
            assetSeven.Source__c = 'ABC';         
            assetSeven.Non_Compliant_Invoice__c = true;
            update assetSeven;
            Test.stopTest();
        }
    }
    @isTest 
    public static void CaseCreator_UT_01q5() {
        //Execute test as Admin user.  
        User user1 = [SELECT Id FROM User WHERE alias = 'test' and firstName = 'Test' and lastName = 'UserData'];
        System.runAs(user1) {            
            Test.startTest();  
            queryAssets(7);

            assetSeven.Non_Compliant_Adjusted_Invoice__c = true;
            update assetSeven; 
            Test.stopTest();
        }
    }
    @isTest
    public static void CaseCreator_UT_01q6() {
        //Execute test as Admin user.  
        User user1 = [SELECT Id FROM User WHERE alias = 'test' and firstName = 'Test' and lastName = 'UserData'];
        System.runAs(user1) {            
            Test.startTest();  
            queryAssets(7);

            assetSeven.Full_Term_Repo__c = 'Full Term';
            assetSeven.Create_SR__c = true;
            update assetSeven;
            Test.stopTest();
        }
    }
 
    @isTest
    public static void CaseCreator_UT_02() {
        //Execute test as Admin user.  
        User user1 = [SELECT Id FROM User WHERE alias = 'test' and firstName = 'Test' and lastName = 'UserData'];
        System.runAs(user1) {           
            Test.startTest();   
            queryAssets(1);

            assetOne.Abuse_Charges__c = 20.00;
            assetOne.Non_Compliant_Adjusted_Invoice__c = TRUE;
            update assetOne;
            assetOne.Non_Compliant_Invoice__c = TRUE;
            update assetOne;
            Test.stopTest();
        }
    }

 @isTest
    public static void CaseCreator_UT_022() {
        //Execute test as Admin user.  
        User user1 = [SELECT Id FROM User WHERE alias = 'test' and firstName = 'Test' and lastName = 'UserData'];
        System.runAs(user1) {           
            Test.startTest();
            queryAssets(7);
            queryAssets(1);

            assetSeven.Abuse_Charges__c = 20.00;
            assetSeven.Non_Compliant_Adjusted_Invoice__c = TRUE;
            assetSeven.Create_SR__c = true;
            update assetSeven;
            assetOne.Non_Compliant_Invoice__c = TRUE;
            update assetSeven;
            Test.stopTest();
        }
    }    
        
    
    @isTest
    public static void CaseCreator_UT_03() {
        //Execute test as Admin user.  
        User user1 = [SELECT Id FROM User WHERE alias = 'test' and firstName = 'Test' and lastName = 'UserData'];
        System.runAs(user1) {           
            Test.startTest();     
            queryAssets(1);

            assetOne.Date_Requested__c = System.today();
            update assetOne; 
            Test.stopTest();
        }
    }
    
    @isTest
    public static void CaseCreator_UT_04() {
        //Execute test as Admin user.  
        User user1 = [SELECT Id FROM User WHERE alias = 'test' and firstName = 'Test' and lastName = 'UserData'];
        System.runAs(user1) {           
            Test.startTest(); 
            queryAssets(3);
            assetThree.Create_SR__c = TRUE;
            //JTM: 1-3-19 ALM 2334 Replace Full Term or Repo field with picklist
            assetThree.Full_Term_Repo__c = 'Full Term';
            update assetThree;
            Test.stopTest();
        }
    }
    @isTest
    public static void CaseCreator_UT_05() {
        //Execute test as Admin user.  
        User user1 = [SELECT Id FROM User WHERE alias = 'test' and firstName = 'Test' and lastName = 'UserData'];
        System.runAs(user1) {           
            Test.startTest();      
            queryAssets(2);
            
            assetTwo.Create_SR__c = TRUE;
            update assetTwo;
            Test.stopTest();
        }
    }
    @isTest
    public static void CaseCreator_UT_06() {
        //Execute test as Admin user.  
        User user1 = [SELECT Id FROM User WHERE alias = 'test' and firstName = 'Test' and lastName = 'UserData'];
        System.runAs(user1) {           
            Test.startTest();   
            queryAssets(2);
            queryAssets(3);
            
            assetTwo.Create_SR__c = TRUE;
            update assetTwo;
            assetThree.Create_SR__c = TRUE;
            //JTM: 1-3-19 ALM 2334 Replace Full Term or Repo field with picklist
            assetThree.Full_Term_Repo__c = 'Strict Foreclosure';
            update assetThree;
            Test.stopTest();
        }
    }
    
    @isTest   
    public static void CaseCreator_UT_067() {
        //Execute test as Admin user.  
        User user1 = [SELECT Id FROM User WHERE alias = 'test' and firstName = 'Test' and lastName = 'UserData'];
        System.runAs(user1) {           
            Test.startTest(); 
            queryAssets(6);
            queryAssets(3);
            
            assetSix.Create_SR__c = TRUE;
            update assetSix;
            assetSix.Create_SR__c = TRUE;
            //JTM: 1-3-19 ALM 2334 Replace Full Term or Repo field with picklist
            assetThree.Full_Term_Repo__c = 'Strict Foreclosure';
            update assetThree;
            Test.stopTest();
        }
    }
    
    
    @isTest   
    public static void CaseCreator_UT_068() {
        //Execute test as Admin user.  
        User user1 = [SELECT Id FROM User WHERE alias = 'test' and firstName = 'Test' and lastName = 'UserData'];
        System.runAs(user1) {           
            Test.startTest();  
            queryAssets(2);
            queryAssets(7);
            
            assetSeven.Create_SR__c = TRUE;
            update assetTwo;
            assetSeven.Create_SR__c = TRUE;
            //JTM: 1-3-19 ALM 2334 Replace Full Term or Repo field with picklist
            assetSeven.Full_Term_Repo__c = 'Strict Foreclosure';
            update assetSeven;
            Test.stopTest();
        }
    }
    
    @isTest 
    public static void CaseCreator_UT_010() {
        //Execute test as Admin user.  
        User user1 = [SELECT Id FROM User WHERE alias = 'test' and firstName = 'Test' and lastName = 'UserData'];
        System.runAs(user1) {           
            Test.startTest();  
            queryAssets(8);

            assetEight.Create_SR__c = TRUE;
            update assetEight;
            assetEight.Create_SR__c = TRUE;
            //JTM: 1-3-19 ALM 2334 Replace Full Term or Repo field with picklist
            assetEight.Full_Term_Repo__c = '';
            update assetEight;
            Test.stopTest();
        }
    }
    
    // Test data creation method.
    static void insertTestData() {
        userRole1 = utilTestCRMService.createRole('Manager All', null);
        userRole2 = utilTestCRMService.createRole('User Standard', userRole1.Id);
        user1 = utilTestCRMService.CreateUser('test','Test', 'UserData', 'testUser@cat.com', 'TestUser1@cat.com', 'Test Company', userRole2, 'System Administrator');
    }
    
    static void createCustomSettings() {
         
        //list<CRM_RMKT_Cases__c> csList = CRM_RMKT_Cases__c.getall().values();
        list<CRM_RMKT_Cases__c> csList = new list<CRM_RMKT_Cases__c>();
        csList.add(new CRM_RMKT_Cases__c(Name = 'RMKT-DSR-CA', Queue__c = 'SA_DEFCANADA', Case_Type__c = 'Test', Country__c = 'US', Event__c = 'Test'));
        csList.add(new CRM_RMKT_Cases__c(Name = 'RMKT-DSR-FCC', Queue__c = 'SA_DEFCANADA', Case_Type__c = 'Test', Country__c = 'US', Event__c = 'Test'));
        csList.add(new CRM_RMKT_Cases__c(Name = 'RMKT-DSR1121-US', Queue__c = 'SA_DEFCANADA', Case_Type__c = 'Test', Country__c = 'US', Event__c = 'Test'));
        csList.add(new CRM_RMKT_Cases__c(Name = 'RMKT-DSR153141-US', Queue__c = 'SA_DEFCANADA', Case_Type__c = 'Test', Country__c = 'US', Event__c = 'Test'));
        csList.add(new CRM_RMKT_Cases__c(Name = 'RMKT-DSR3707290930-US', Queue__c = 'SA_DEFCANADA', Case_Type__c = 'Test', Country__c = 'US', Event__c = 'Test'));
        csList.add(new CRM_RMKT_Cases__c(Name = 'RMKT-DSR45515557-US', Queue__c = 'SA_DEFCANADA', Case_Type__c = 'Test', Country__c = 'US', Event__c = 'Test'));
        csList.add(new CRM_RMKT_Cases__c(Name = 'RMKT-DSR85-US', Queue__c = 'SA_DEFCANADA', Case_Type__c = 'Test', Country__c = 'US', Event__c = 'Test'));
        csList.add(new CRM_RMKT_Cases__c(Name = 'RMKT-NCAI-CA', Queue__c = 'SA_DEFCANADA', Case_Type__c = 'Test', Country__c = 'US', Event__c = 'Test'));
        csList.add(new CRM_RMKT_Cases__c(Name = 'RMKT-NCAI-USFCC', Queue__c = 'SA_DEFCANADA', Case_Type__c = 'Test', Country__c = 'US', Event__c = 'Test'));
        csList.add(new CRM_RMKT_Cases__c(Name = 'RMKT-NCI-USFCC', Queue__c = 'SA_DEFCANADA', Case_Type__c = 'Test', Country__c = 'US', Event__c = 'Test'));
        csList.add(new CRM_RMKT_Cases__c(Name = 'RMKT-SRFT-CA', Queue__c = 'SA_DEFCANADA', Case_Type__c = 'Test', Country__c = 'US', Event__c = 'Test'));
        csList.add(new CRM_RMKT_Cases__c(Name = 'RMKT-SRFT-USFCC', Queue__c = 'SA_DEFCANADA', Case_Type__c = 'Test', Country__c = 'US', Event__c = 'Test'));
        csList.add(new CRM_RMKT_Cases__c(Name = 'RMKT-SRREPO-CA', Queue__c = 'SA_DEFCANADA', Case_Type__c = 'Test', Country__c = 'US', Event__c = 'Test'));
        csList.add(new CRM_RMKT_Cases__c(Name = 'RMKT-SRREPO-US', Queue__c = 'SA_DEFCANADA', Case_Type__c = 'Test', Country__c = 'US', Event__c = 'Test'));
        csList.add(new CRM_RMKT_Cases__c(Name = 'RMKT-SRREPO-USFCC', Queue__c = 'SA_DEFCANADA', Case_Type__c = 'Test', Country__c = 'US', Event__c = 'Test'));
        csList.add(new CRM_RMKT_Cases__c(Name = 'RMKT-TITLE-USFCC', Queue__c = 'SA_DEFCANADA', Case_Type__c = 'Test', Country__c = 'US', Event__c = 'Test'));
        csList.add(new CRM_RMKT_Cases__c(Name = 'RMKT-TITLE-Global', Queue__c = 'SA_DEFCANADA', Case_Type__c = 'Test', Country__c = 'Global', Event__c = 'Test'));
        csList.add(new CRM_RMKT_Cases__c(Name = 'RMKT-FULL', Queue__c = 'SA_DEFCANADA', Case_Type__c = 'Test', Country__c = 'Global', Event__c = 'Test'));
        csList.add(new CRM_RMKT_Cases__c(Name = 'RMKT-NCAI-Global', Queue__c = 'SA_DEFCANADA', Case_Type__c = 'Test', Country__c = 'Global', Event__c = 'Test'));
        csList.add(new CRM_RMKT_Cases__c(Name = 'RMKT-NCA-Global', Queue__c = 'SA_DEFCANADA', Case_Type__c = 'Test', Country__c = 'Global', Event__c = 'Test'));
        csList.add(new CRM_RMKT_Cases__c(Name = 'RMKT-DSR-Global', Queue__c = 'SA_DEFCANADA', Case_Type__c = 'Test', Country__c = 'Global', Event__c = 'Test'));
        csList.add(new CRM_RMKT_Cases__c(Name = 'RMKT–Converted Inv Deficiency', Queue__c = 'SA_DEFCANADA', Case_Type__c = 'Test', Country__c = 'Global', Event__c = 'Test'));
        csList.add(new CRM_RMKT_Cases__c(Name = 'RMKT-REPO', Queue__c = 'SA_DEFCANADA', Case_Type__c = 'Test', Country__c = 'Global', Event__c = 'Test'));
        csList.add(new CRM_RMKT_Cases__c(Name = 'RMKT-SR-Global', Queue__c = 'SA_DEFCENTRAL', Case_Type__c = 'Test', Country__c = 'Global', Event__c = 'Test'));
        csList.add(new CRM_RMKT_Cases__c(Name = 'RMKT-NCI-CA', Queue__c = 'SA_DEFCENTRAL', Case_Type__c = 'Test', Country__c = 'Global', Event__c = 'Test'));
        csList.add(new CRM_RMKT_Cases__c(Name = 'RMKT-CA-FULL', Queue__c = 'SA_DEFCENTRAL', Case_Type__c = 'Test', Country__c = 'Global', Event__c = 'Test'));
        csList.add(new CRM_RMKT_Cases__c(Name = 'RMKT-CA-REPO', Queue__c = 'SA_DEFCENTRAL', Case_Type__c = 'Test', Country__c = 'Global', Event__c = 'Test'));
        csList.add(new CRM_RMKT_Cases__c(Name = 'CMF-DEF', Queue__c = 'SA_DEFCENTRAL', Case_Type__c = 'Test', Country__c = 'Global', Event__c = 'Test'));
        csList.add(new CRM_RMKT_Cases__c(Name = 'CMF-Deficiency-Collection', Queue__c = 'SA_DEFCENTRAL', Case_Type__c = 'Test', Country__c = 'Global', Event__c = 'Test'));

        User user1 = [SELECT Id FROM User WHERE alias = 'test' and firstName = 'Test' and lastName = 'UserData'];
        System.runAs(user1) {   
            INSERT csList;
        } 
    } 
}