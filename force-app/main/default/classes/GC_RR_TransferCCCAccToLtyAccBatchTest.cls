@isTest class GC_RR_TransferCCCAccToLtyAccBatchTest {

    @testSetup static void testDataSetup(){
        String ccid ='1234567890';
        Account CCCacc = new Account();
        CCCacc.RecordTypeID = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type');
        CCCacc.name = 'Test Account';
        CCCacc.SOURCE__c = 'US_CPC';
        CCCacc.Country__c='US';
        CCCacc.RR_CCID__C =ccid;
        insert CCCacc;
        
        Account virtualAcc = new Account();
        virtualAcc.RecordTypeID = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type');
        virtualAcc.name = 'Test Account';
        virtualAcc.SOURCE__c = 'US_CPC';
        virtualAcc.Country__c='US';
        virtualAcc.RR_CCID__C =ccid;
        virtualAcc.Cat_Credit_Account_ID__c = CCCacc.Id;
        insert virtualAcc;
        
        Account ltyAcc = new Account();
        ltyAcc.RecordTypeID = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type');
        ltyAcc.name = 'Test Account';
        ltyAcc.SOURCE__c = 'US_LTY';
        ltyAcc.Country__c='US';
        ltyAcc.RR_CCID__C =ccid;
		ltyAcc.AccountNumber ='123445555';
        ltyAcc.RR_Loyalty_Account_Status__c = 'Active';
        insert  ltyAcc;
        
        Contact con = new Contact(LastName ='Hii');
        con.email= 'abc@fgs.com';
        con.AccountId= CCCacc.Id;
        insert con;
        
        Contact con1 = new Contact(LastName ='Hii');
        con1.email= 'abc@fgs.com';
        con1.AccountId= ltyAcc.Id;
        insert con1;
        
        
    }
    @isTest static void test(){
        
        User portal = [SELECT ID FROM USER WHERE CONTACTID <> null AND ISACTIVE = TRUE LIMIT 1 ];
        AccountShare newAccShare = new AccountShare();
        String cccACCID= [SELECT Id FROM Account WHERE RecordTypeID =:AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type')].Id;
        String ltyACCID= [SELECT Id FROM Account WHERE RecordTypeID =:AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type')].Id;
        Map<String,Set<String>> dataMap= new Map<String,Set<String>>();
        dataMap.put('1234567890',new Set<String>{'abc@fgs.com'});
        new GC_RR_TransferCCCAccToLtyAccBatch().checkForEmailMatching('1234567890',dataMap,dataMap);
        
        new GC_RR_TransferCCCAccToLtyAccBatch().checkForEmailMatching('13234567890',dataMap,dataMap);
        GC_RR_TransferCCCAccToLtyAccBatch batch = new GC_RR_TransferCCCAccToLtyAccBatch();
        database.executeBatch(batch);
        String CRON_EXP = '0 0 * * * ?';
        Id jobId = System.schedule('GC_CVA_Web_ReimbursementCalloutBatch', CRON_EXP, batch);
        
    }
    
   
    
    
}