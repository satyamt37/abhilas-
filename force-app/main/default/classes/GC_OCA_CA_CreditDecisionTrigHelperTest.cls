@isTest
public class GC_OCA_CA_CreditDecisionTrigHelperTest {
   
   public static final String APPROVED = 'Approved';
   public static final String DECLINE = 'Decline';
   public static final String DECLINED = 'Declined';
   public static final string OCA_OBJECT_RECORDTYPE_CATCARD = 'Cat Card Record Type';
   public static final Boolean DO_NOTEXECUTE_LOGIC ;
   public static final string OCA_OBJECT_NAME = 'Online_Credit_Application__c';
   
   
   @TestSetup
    static void testData() {
        List<Credit_Decision__c> creditList = new List<Credit_Decision__c>();
        List<Online_Credit_Application__c> ocaList = new List<Online_Credit_Application__c>();
       
        Account account = GC_TestUtil.createDealerAccount('Test Dealer Account');
        Account acc = GC_TestUtil.createCustomerAccount('Test Account');
        acc.ACCOUNT_EXT_ID__c ='erjh';
        update acc;       
     
        Credit_App__c creditApp = new Credit_App__c(
            Credit_App_Request_Received__c =DateTime.newInstance(2020, 2, 11, 8, 6, 16),
            FE_Credit_App_Created_Date__c =DateTime.newInstance(2021, 2, 11, 8, 6, 16),
            Sale_Price__c = 5000,
            Amount_Requested__c = 4000,
            Term__c = 34,
            Finance_Type__c = 'ISC',
            Industry_Type__c = 'Other',
            Dealer_Name__c = account.Id,
            Credit_App_Number__c = '1234',
            Source_System__c = 'FinancExpress'
        );
        insert creditApp;

        Credit_Decision__c creditDecisinObj = new Credit_Decision__c(
            Credit_App__c = creditApp.Id,
            
            Credit_Decision__c = APPROVED,
            Account_Number_TSYS__c = '12345'
        );
        creditList.add(creditDecisinObj);
        insert creditList;

        Online_Credit_Application__c ocaObj = new Online_Credit_Application__c(
            Status__c = DECLINED,
            Application_ID__c ='1234',
            Account__c = acc.Id,
            Credit_Decision__c = creditDecisinObj.Id,
            RecordTypeId = GC_CA_DomainLayer.getSobjectsRecordtypeId(OCA_OBJECT_NAME,OCA_OBJECT_RECORDTYPE_CATCARD)
        );
        ocaList.add(ocaObj);
        insert ocaList;
    }

    static testMethod void afterInsert() {
         List<Credit_App__c> creditAppList=[SELECT Id,Credit_App_Number__c FROM Credit_App__c];
         List<Account> acc=[SELECT Id FROM Account];
        List<Credit_Decision__c> creditList = new List<Credit_Decision__c>();
        Credit_Decision__c cdObj = new Credit_Decision__c(
           Credit_App__c = creditAppList[0].Id,
          Credit_Decision__c = APPROVED
        );
     
         Test.startTest();
        insert cdObj;
        
        
         cdObj.Credit_Decision__c = DECLINED;
         cdObj.Decline_Reason_1__c = 'Code 1—Credit Characteristics of the Business';
         update cdObj;
        
         Online_Credit_Application__c ocaObj = new Online_Credit_Application__c(
            Status__c = DECLINED,
            Application_ID__c ='1234',
            Account__c = acc[0].Id,
            Credit_Decision__c = cdObj.Id
        );
        Test.stopTest();
    }
   
}