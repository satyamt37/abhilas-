/*
- @author  CAT FI Perficient
- @date    4 April 2021
- @group 
-
- @description
- Test class for GC_CA_DomainLayer 
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 4 April 2021     CAT FI Perficient(Amol)          Initial Creation 
*/
@isTest
public class GC_CA_DomainLayerTest {
    @TestSetup
    static void setupTestData() {
        
        List<Account> accountData = new List<Account>();
        
        Account testAccountCust = GC_TestUtil.createCustomerAccount('XX Test Account');
        User testCustomer = GC_TestUtil.createUser(testAccountCust);
        Account testAccountCommercial=new Account(
            Name='Test Account 2',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Source__c = 'TSYS_US',
            Account_Country__c = 'US',
            status__c='BK',
            SIC_Code__c='IBU',
            Cust_Type_of_Business__c='C',
            Legal__c=false,
            CCAN__c='1234730543270000',
            Outstanding_Balance__c=25000,
            Credit_Limit__c=40000,
            Minimum_Payment_Date__c=date.today(),
            Available_Credit__c=23344,
            Past_Due_Total__c=12300,
            Minimum_Payment_Due__c=1300,
            Next_Due_Date__c=date.today(),
            Previous_Balance__c=4335,
            GC_CA_MCF_Custom_Title__c=''
            
        );
        accountData.add(testAccountCommercial);
        insert accountData;
    }
    
    static testMethod void queryEditorMethod() {
        String qs='SELECT ';
        String queryField='Name ';
        String className='TestClass';
        String methodName='methodClass';
        String errorDetails='Null Pointer error';
        String interfaceName='TestInterface';
        String objectName='Account';
        
        List <Account> accountList = new List <Account> ();
        List<Account> accListOne=[SELECT Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c FROM Account WHERE Name='XX Test Account' LIMIT 1];
        Test.startTest();
        GC_CA_DomainLayer.QueryEditor accountQueryResult1 = new GC_CA_DomainLayer.QueryEditor(objectName, ' WHERE CCAN__c =  \'' + accListOne[0].CCAN__c + '\' AND Name Like \'%' + accListOne[0].Name + '%\'');
        
        GC_CA_DomainLayer.QueryEditor accountQueryResult2 = new GC_CA_DomainLayer.QueryEditor(objectName, ' WHERE CCAN__c =  \'' + accListOne[0].CCAN__c + '\' AND Name Like \'%' + accListOne[0].Name + '%\'',qs,true);
        
        GC_CA_DomainLayer.QueryEditor accountQueryResult3 = new GC_CA_DomainLayer.QueryEditor(objectName, ' WHERE CCAN__c =  \'' + accListOne[0].CCAN__c + '\' AND Name Like \'%' + accListOne[0].Name + '%\'',qs,queryField);
        
        GC_CA_DomainLayer.ErrorHandler accountErrorHandlerResult = new GC_CA_DomainLayer.ErrorHandler(className,methodName,errorDetails,interfaceName,objectName,accListOne[0].Id);
        
        accountList = (List <Account> ) accountQueryResult1.ResultSet;
        System.assert(accountList !=null);
        Test.stopTest();
    }
    
    static testMethod void getSobjectsRecordtypeIdMethod() {
        String objectName='Account';
        List<Account> accListOne=[SELECT Name,RecordTypeId,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c FROM Account WHERE Name='Test Account 2' LIMIT 1];
        List<RecordType> recordtypeName=[SELECT Name FROM RecordType WHERE DeveloperName ='Commercial_Account_Type' LIMIT 1];
        Test.startTest();
        String recordTypeResult = GC_CA_DomainLayer.getSobjectsRecordtypeId(objectName,recordtypeName[0].Name);
        System.assertEquals(accListOne[0].RecordTypeId,recordTypeResult);
        Test.stopTest();
    }
    static testMethod void otherMethod() {
        String functionalityName='Test functionality';
        String errorMessage='Test Custom error message';
        Set <String> mapKeySet=new Set <String>();
        mapKeySet.add('A');
        mapKeySet.add('B');
        List<Account> accListOne=[SELECT Name,RecordTypeId,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c FROM Account WHERE Name='Test Account 2' LIMIT 1];
        
        Test.startTest();
        GC_CA_DomainLayer.logError(functionalityName,errorMessage);
        String newSetStr =GC_CA_DomainLayer.setToString(mapKeySet);
        User user= GC_CA_DomainLayer.retrieveUserInfo();
        System.assert(newSetStr.length()>0);
        Test.stopTest();
    }
    
}