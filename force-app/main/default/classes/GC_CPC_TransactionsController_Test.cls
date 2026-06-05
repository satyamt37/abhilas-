@isTest
public class GC_CPC_TransactionsController_Test {
       @isTest
    static void getLocationtest() {
        Account acc= New Account();
        acc.Name='Test account';
        insert acc;
        
        Contact c= New Contact();
        c.firstName = 'Test';
        c.lastName ='contact';
        c.AccountId=acc.Id;
        c.Contact_Type__c='Dealer';
        insert c;
       Test.StartTest();
       GC_CPC_TransactionsController.getLocation(c.Id);
        Test.stopTest();
         List<Contact> conlist =[select id from Contact];
         System.assertEquals(1,conlist.size());
    }
     @isTest
    static void getTransactionsRecordtest() {
           Account acc = new Account();
        acc.RecordTypeID = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type');
        acc.name = 'Account test';
        acc.GC_Record_Type__c = 'Prepaid_Credit_Account_Type';
        acc.SOURCE__c ='AU_CPC';
        acc.Country__c='AU';
        acc.AccountNumber = '7036659661760322';
        insert acc;
          CPC_Prepaid_Program__c cpcprogram = New CPC_Prepaid_Program__c();
        cpcprogram.Name = 'Test Program';
        cpcprogram.Source__c ='AU_CPC';
        cpcprogram.Country__c = 'Australia';
        insert cpcprogram;
        
         CPC_Prepaid_Credit__c cpcpc = new CPC_Prepaid_Credit__c();
        cpcpc.Source__c ='AU_CPC';
        cpcpc.CPC_Status__c = 'New';
        cpcpc.Account__c=acc.Id;
        cpcpc.CPC_Prepaid_Program__c = cpcprogram.Id;
        cpcpc.CPC_Effective_Start_Date__c=System.today();
        cpcpc.CPC_Amount_Issued__c =600.00;
        //cpcpc.CPC_Amount_Spent__c=
        //cpcpc.CPC_Amount_Remaining__c='10000';
        cpcpc.CPC_Expiration_Date__c =Date.newInstance(2023, 07, 31);
        insert cpcpc;
        
          CPC_Prepaid_Credit_POS_Order__c cpcpos = New CPC_Prepaid_Credit_POS_Order__c();
        cpcpos.Source__c='AU_CPC';
        cpcpos.CPC_Transacting_Account_Number__c='123456';
        cpcpos.CPC_Dealer_Customer_Number__c='4258';
        cpcpos.CPC_Dealer_Invoice_Number__c='76374758';
        cpcpos.CPC_Dealer_Location_Code__c='cpc';
        cpcpos.CPC_Dealer_Code__c='new';
        cpcpos.Account__c=acc.Id;
         insert cpcpos;
        
        CPC_Prepaid_Credit_Transaction__c cpctran=new CPC_Prepaid_Credit_Transaction__c();
        cpctran.CPC_Prepaid_Credit_POS_Order__c=cpcpos.Id;
        cpctran.CPC_Prepaid_Credit__c=cpcpc.Id;
        cpctran.Source__c='AU_CPC';
        cpctran.CPC_Transaction_Date__c=System.today();
        cpctran.CPC_Transaction_Amount__c= -500.00;
        //cpcpos.CPC_Transaction_Date__c =Date.newInstance(2023, 07, 31);
        insert cpctran;
         Map<String, Object> tokenData = new Map<String, Object>{
            'orderNumber' => cpcpos.Name,
            'transactingAccountNumber' => cpcpos.CPC_Transacting_Account_Number__c,
            'dealerCustomerNumber' => cpcpos.CPC_Dealer_Customer_Number__c,
            'dealerInvoiceNumber' => cpcpos.CPC_Dealer_Invoice_Number__c,
            'myLocation' => cpcpos.CPC_Dealer_Location_Code__c,
            'allLocation' => cpcpos.CPC_Dealer_Code__c,
            'startDate' => cpctran.CPC_Transaction_Date__c,
            'endDate' => cpctran.CPC_Transaction_Date__c
        };
		String base64Encoded = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(tokenData)));
        String token = MCF_EncryptionUtility.getsignedEncryption(base64Encoded);
        
           Test.StartTest();
       GC_CPC_TransactionsController.getTransactionsRecord(token);
        /*
         cpcpos.Name,cpcpos.CPC_Transacting_Account_Number__c,
         cpcpos.CPC_Dealer_Customer_Number__c,cpcpos.CPC_Dealer_Invoice_Number__c,cpcpos.CPC_Dealer_Location_Code__c,
         cpcpos.CPC_Dealer_Code__c, cpctran.CPC_Transaction_Date__c, cpctran.CPC_Transaction_Date__c
		*/
         
        Test.stopTest();
          List<CPC_Prepaid_Credit_Transaction__c> translist =[select id from CPC_Prepaid_Credit_Transaction__c];
         System.assertEquals(1,translist.size());
       
    }

}