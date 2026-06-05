@isTest
public class GC_CA_RewardRedeemControllerTest {
    public static final string CERTIFICATE_SEND='Certificate Send';
    public static final string CERTIFICATE_RESEND='Certificate Resend';
    @TestSetup
    static void setupTestData() {
        List<Account> accList=new List<Account>();
        Account acct1 = new Account(
            AccountNumber = '86753091175309',
            Account_Classification_TSYS__c = 'Corporate',
            CCAN__c = '1234478899874566',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13249',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='Johan World',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            GC_CA_Email_Certificate_Status__c=CERTIFICATE_SEND
        );
        accList.add(acct1);
                
        Account acct2 = new Account(
            AccountNumber = '86753091175308',
            Account_Classification_TSYS__c = 'Individual',
            CCAN__c = '1234478899874565',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13248',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='Johan World2',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            GC_CA_Email_Certificate_Status__c=CERTIFICATE_SEND
        );
        accList.add(acct2);
        insert accList;
        
        Account virtualAcct = new Account(
            AccountNumber = '67753091175005',
            Account_Classification_TSYS__c = 'Virtual',
            ParentId = acct1.Id,
            CCAN__c = '67753091175005',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_94213',
            VAN__c = '123456',
            PAN__c = '123456',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='Joye World',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            GC_CA_Email_Certificate_Status__c=CERTIFICATE_SEND
        );
        insert virtualAcct; 
        
        Transaction_History__c transactionHistory1 = new Transaction_History__c(
            Account__c = acct2.Id,
            VAN__c = '123456',
            Transacting_Account_Number_TSYS__c='123456'
        );
        insert transactionHistory1;
    }
    static testMethod void testGetAccountData() {
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Johan World' LIMIT 1];
        List<Account> accountList = new List<Account>();
        Test.startTest();
        accountList = GC_CA_RewardRedeemController.getAccountData(accList[0].id);
        System.assert(accountList!=null);
        Test.stopTest();
    }
    static testMethod void testGetAccountDataWithNullAccId() {
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Johan World' LIMIT 1];
        List<Account> accountList = new List<Account>();
        Test.startTest();
        try{  
            accountList = GC_CA_RewardRedeemController.getAccountData(null);
            System.assert(accountList==null);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
    
    static testMethod void testgetPrepaidCreditsTestCaseOne() {
        List<Account> accList = [Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Johan World' LIMIT 1];
        Datetime todayDate = System.now();
        Date creditExpDate = date.newinstance(todayDate.addDays(-3).year(), todayDate.addDays(-3).month(), todayDate.addDays(-3).day());// todayDate.addDays(-3);
        Date Effective_Start_DatePrior = date.newinstance(todayDate.addDays(-2).year(), todayDate.addDays(-2).month(), todayDate.addDays(-2).day());// todayDate.addDays(-2);
        Date Effective_Start_DateAfter = date.newinstance(todayDate.addDays(1).year(), todayDate.addDays(1).month(), todayDate.addDays(1).day());// todayDate.addDays(1);
        List<Account> prepiadAccList=new List<Account>();
        Account acct2 = new Account(
            AccountNumber = '1234478899871111',
            CCAN__c = '1234478899871111',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_11144',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='Johan World',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            VAN__c='',
            Available_Amount__c=0,
            Credit_Expiration_Date__c=creditExpDate,
            Account_Status__c='CANCELLED',
            Effective_Start_Date__c=Effective_Start_DatePrior,
            ParentId=accList[0].Id,
            recordTypeId= AdminUtility.getAccountRecordTypeId('Virtual_Account_Type') 
        );
        prepiadAccList.add(acct2);
        Account acct3 = new Account(
            AccountNumber = '1234478899872211',
            CCAN__c = '1234478899872211',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_11150',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='Johan World',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            VAN__c='',
            Available_Amount__c=10,
            Credit_Expiration_Date__c=creditExpDate,
            Account_Status__c='ACTIVE',
            Effective_Start_Date__c=Effective_Start_DateAfter-1,
            ParentId=accList[0].Id,
            recordTypeId= AdminUtility.getAccountRecordTypeId('Virtual_Account_Type')
        );
        prepiadAccList.add(acct3);
        Account acct4 = new Account(
            AccountNumber = '1234478899872222',
            CCAN__c = '1234478899872222',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_122244',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='Johan World',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            VAN__c='',
            Available_Amount__c=0,
            Credit_Expiration_Date__c=creditExpDate.addYears(-3),
            Account_Status__c='CANCELLED',
            Effective_Start_Date__c=Effective_Start_DatePrior.addDays(5),
            ParentId=accList[0].Id,
            recordTypeId= AdminUtility.getAccountRecordTypeId('Virtual_Account_Type') 
        );
        prepiadAccList.add(acct4);
        insert prepiadAccList;
        

        User testUser = GC_TestUtil.createUSUser(accList[0]);
        System.runAs(testUser){
            Test.startTest();
            GC_CA_RewardRedeemController.PrepaidCreditsWrapper accountPrepaidCredits = GC_CA_RewardRedeemController.getPrepaidCreditsData(accList[0].id);
            System.assert(accountPrepaidCredits!=null);
            Test.stopTest();
        }
        
    }
    
    static testMethod void testgetPrepaidCreditsTestCaseTwo() {
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Johan World' LIMIT 1];
        
        Test.startTest();
        
        try{  
            GC_CA_RewardRedeemController.PrepaidCreditsWrapper accountPrepaidCredits = GC_CA_RewardRedeemController.getPrepaidCreditsData(null);
            System.assert(accountPrepaidCredits==null);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
    
    
    
    static testMethod void testRedeem() {
        
        insert new Campaign(Name = GC_CA_RewardRedeemController.CAT_PREPAID_CAMPAIGN_NAME);
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Johan World' LIMIT 1];
        insert new Contact(FirstName = 'FN1', LastName = 'LN1', AccountId = accList[0].Id);
        Test.startTest();
        
        try{  
            GC_CA_RewardRedeemController.redeem(accList[0].Id, 100);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
        accList=[Select Id FROM Account WHERE RecordType.DeveloperName = 'Virtual_Account_Type'];
        System.assertEquals(1, accList.size());
    }
    
    static testMethod void testRedeemError() {
        
        
        Test.startTest();
        
        try{  
            GC_CA_RewardRedeemController.redeem('1234', 100);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
        List<Account> accList=[Select Id FROM Account WHERE RecordType.DeveloperName = 'Virtual_Account_Type'];
        System.assertEquals(0, accList.size());
    }
    
    static testMethod void testUpdateEmailStatusTestCaseOne() {
        List<Account> accList=[Select Name,GC_CA_Email_Certificate_Status__c,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Johan World' LIMIT 1];
        
        Test.startTest();
        
        try{  
            GC_CA_RewardRedeemController.updateEmailCertificateStatus(accList[0].Id);
            List<Account> accListNew=[Select Name,GC_CA_Email_Certificate_Status__c,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Id= : accList[0].Id LIMIT 1];
            System.assertEquals(accListNew[0].GC_CA_Email_Certificate_Status__c, CERTIFICATE_RESEND);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
    //Rewards Balance Web Method
    static testMethod void testgetRewardsBalAndAccountDetailsTestCaseOne() {
        List<Account> accList=[Select Id, Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account LIMIT 1];
        List<Account> accountList = new List<Account>();
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_GetRewardAcctByCard';
        prop2.Long_Value__c = '/getrewardsaccountinfobycard';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
        
        String rewardsBalance ='[{"rewardscurrency":"CAT CARD REWARDS","value":"0.00"}]';
        Test.startTest();
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(rewardsBalance,200));
        try{   GC_CA_RewardRedeemController.RewardsBalAndAccountDetailWrapper rewardsBalAndAccountDetails = GC_CA_RewardRedeemController.getRewardsBalAndAccountDetails(accList[0].Id);
            
            System.assert(rewardsBalAndAccountDetails!=null);
           }catch(Exception e){
               System.debug(e);
           }
        Test.stopTest();
    }
    static testMethod void testgetRewardsBalAndAccountDetailsTestCaseTwo() {
        List<Account> accList=[Select Id, Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account LIMIT 1];
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_GetRewardEarningByCard';
        prop2.Long_Value__c = '/getrewardsaccountinfobycard';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
        
        String rewardsBalance ='[{"rewardscurrency":"CAT CARD REWARDS","value":"0.00"}]';
        Test.startTest();
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(rewardsBalance,200));
        try{   
            
            
            GC_CA_Web_GetRewardBalance.GetRewardAcctResp objRewardResp=new  GC_CA_Web_GetRewardBalance.GetRewardAcctResp();
            GC_CA_Web_GetRewardBalance.BalItem objbalItm=new  GC_CA_Web_GetRewardBalance.BalItem();
            GC_CA_Web_GetRewardBalance.Amount objAmt=new  GC_CA_Web_GetRewardBalance.Amount();
            GC_CA_Web_GetRewardBalance.AttrItem objAttrItemResp=new  GC_CA_Web_GetRewardBalance.AttrItem();
            GC_CA_Web_GetRewardBalance.GetRewardAcctErr objRewardErr=new  GC_CA_Web_GetRewardBalance.GetRewardAcctErr();
            GC_CA_Web_GetRewardBalance.ErrItem objErrItem=new  GC_CA_Web_GetRewardBalance.ErrItem();
            
            GC_CA_RewardRedeemController.RewardsBalAndAccountDetailWrapper rewardsBalAndAccountDetails = GC_CA_RewardRedeemController.getRewardsBalAndAccountDetails(accList[0].Id);
            System.assert(rewardsBalAndAccountDetails!=null);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
    
    //to update rewards balance web service for method updateRewardsBalance();
    static testMethod void testgetRewardTransactionsModelData(){
        List<Account> extectedAcc = [SELECT id, Name, VAN__c,PAN__c, Account_Classification_TSYS__c FROM Account WHERE Account_Classification_TSYS__c = 'Virtual'];
        List<Transaction_History__c> testData = [Select id, Account__c, VAN__c, Dealer_Inv_Number_TSYS__c from Transaction_History__c];
        String mapData='{"vanNumber":"'+extectedAcc[0].VAN__c+'","panNumber":"'+extectedAcc[0].PAN__c+'"}';
        Test.startTest();
        List<Transaction_History__c> transactionHistoryData2 = GC_CA_RewardRedeemController.getRewardTransactionsModelData(mapData);
        Test.stopTest();
        System.assertEquals(testData[0].Dealer_Inv_Number_TSYS__c,transactionHistoryData2[0].Dealer_Inv_Number_TSYS__c); 
    }
    
    static testMethod void testgetRewardTransactionsModelDataTestCaseTwo(){
        List<Transaction_History__c> testData = [Select id, Account__c, VAN__c from Transaction_History__c];
        List<Transaction_History__c> transactionHistoryData ;
        Test.startTest();
        try{
            transactionHistoryData   = GC_CA_RewardRedeemController.getRewardTransactionsModelData(null);
        }
        catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
        System.assert(transactionHistoryData==NULL);
    }
    
    static testMethod void testupdateRewardsBalanceTestCaseOne(){
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_SubmitRedemptionURL';
        prop2.Long_Value__c = '/externallyfulfilledredemptionbycard';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
        
        string rewardsBalance = '{"title":"Account does not have enough balance","status":422,"detail":"Account does not have enough balance","transactionId":"56145500261878991621851924313"}';
        string redeemAmount = '30';
        List<Account> accList=[Select Id, Name, AccountNumber, Available_Credit__c, CCAN__c from Account LIMIT 1];
        
        Test.startTest();
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(rewardsBalance,200));
        
        GC_CA_Web_RedeemPoints.SubmitRedeemResp objSubRewardResp=new  GC_CA_Web_RedeemPoints.SubmitRedeemResp();
        GC_CA_Web_RedeemPoints.RewardsBalance objRewbal=new  GC_CA_Web_RedeemPoints.RewardsBalance();
        GC_CA_Web_RedeemPoints.Identifiers objIdentifiers=new  GC_CA_Web_RedeemPoints.Identifiers();
        GC_CA_Web_RedeemPoints.SubmitRedeemErr objSubRedmErr=new  GC_CA_Web_RedeemPoints.SubmitRedeemErr();
        GC_CA_Web_RedeemPoints.ErrItem objErrItem=new  GC_CA_Web_RedeemPoints.ErrItem();
        GC_CA_Web_RedeemPoints.webResponse expectedResponse = GC_CA_RewardRedeemController.updateRewardsBalance(accList[0].CCAN__c,redeemAmount);
        Test.stopTest();
        
        System.assert(expectedResponse!=NULL);
    }
    
    static testMethod void testupdateRewardsBalanceTestCaseTwo(){
        
        string rewardsBalance = '{"title":"Account does not have enough balance","status":422,"detail":"Account does not have enough balance","transactionId":"56145500261878991621851924313"}';
        string redeemAmount = '30';
        List<Account> accList=[Select Id, Name, AccountNumber, Available_Credit__c, CCAN__c from Account LIMIT 1];
        GC_CA_Web_RedeemPoints.webResponse expectedResponse;
        Test.startTest();
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(rewardsBalance,200));
        try{
            expectedResponse= GC_CA_RewardRedeemController.updateRewardsBalance(accList[0].CCAN__c,redeemAmount);
        }catch(Exception e){
            System.debug(e);
        }
        
        Test.stopTest();
        
        System.assert(expectedResponse==NULL);
    }
    
    /*static testMethod void testupdateRewardsBalanceTestCaseThree(){
        
        string rewardsBalance = '{"title":"Account does not have enough balance","status":200,"detail":"Account does not have enough balance","transactionId":"56145500261878991621851924313"}';
        string redeemAmount = '30';
        List<Account> accList=[Select Id, Name, AccountNumber, Available_Credit__c, CCAN__c from Account LIMIT 1];
        GC_CA_Web_RedeemPoints.webResponse expectedResponse;
        Test.startTest();
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(rewardsBalance,200));
        try{
            expectedResponse= GC_CA_RewardRedeemController.updateRewardsBalance(accList[0].CCAN__c,redeemAmount);
        }catch(Exception e){
            System.debug(e);
        }
        
        Test.stopTest();
        
        System.assert(expectedResponse==NULL);
    } */
    
    //to cover Brad's web service classes
    static testMethod void testgetRewardAcctByCardCaseOne(){
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_GetRewardAcctByCard';
        prop2.Long_Value__c = '/getrewardsaccountinfobycard';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
        GC_CA_Web_GetRewardBalance.WebResponse respObj;
        String rewardsBalance = '{"transactionId":"11623235829156","title":"Account not found","status":404,"detail":"The Resource you requested cannot be found. Please check your inputs"}';
        Test.startTest();
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(rewardsBalance,404));
        Map<String, Object> paraMap=new Map<String, Object>{'cardNumber' => '1'};
            try{
                respObj= GC_CA_Web_GetRewardBalance.getRewardAcctByCard(paraMap);
            }catch(Exception e){
                System.debug(e);
            }
        Test.stopTest();
        
        System.assert(respObj==NULL);
    }
    
    static testMethod void testgetRewardAcctByCardCaseTwo(){
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_GetRewardAcctByCard';
        prop2.Long_Value__c = '/getrewardsaccountinfobycard';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
        GC_CA_Web_GetRewardBalance.WebResponse respObj;
        String rewardsBalance = '{"transactionId":"11623235829156","title":"Account not found","status":200,"detail":"The Resource you requested cannot be found. Please check your inputs"}';
        Test.startTest();
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(rewardsBalance,200));
        Map<String, Object> paraMap=new Map<String, Object>{'cardNumber' => '1'};
            try{
                respObj= GC_CA_Web_GetRewardBalance.getRewardAcctByCard(paraMap);
            }catch(Exception e){
                System.debug(e);
            }
        Test.stopTest();
        
        System.assert(respObj!=NULL);
    }
    
    static testMethod void testsubmitRedemptionTestCaseOne(){
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_SubmitRedemptionURL';
        prop2.Long_Value__c = '/externallyfulfilledredemptionbycard';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
        
        String rewardsBalance = '{"title":"Account not found","status":404,"detail":"The Resource you requested cannot be found. Please check your inputs","transactionId":"56145500322243811623240980071"}';
        String redeemAmount = '20';
        Map<String, Object> paraMap=new Map<String, Object>{'cardNumber' => '56145500322243333','rewardsValue'=>'20','redemptionType'=>'SHOP'};
            GC_CA_Web_RedeemPoints.WebResponse redeemPointObj;
        Test.startTest();
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(rewardsBalance,404));
        try{
            redeemPointObj=GC_CA_Web_RedeemPoints.submitRedemption(paraMap);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
        System.assert(redeemPointObj==NULL);
    }
    
    static testMethod void testsubmitRedemptionTestCaseTwo(){
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_SubmitRedemptionURL';
        prop2.Long_Value__c = '/externallyfulfilledredemptionbycard';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
        
        String rewardsBalance = '{"isSuccess": false,"resp": null,"status": "200","errors": [{"field": "","rejected": "","msg": ""}]}';
        String redeemAmount = '20';
        Map<String, Object> paraMap=new Map<String, Object>{'cardNumber' => '56145500322243333','rewardsValue'=>'20'};
            GC_CA_Web_RedeemPoints.WebResponse redeemPointObj;
        Test.startTest();
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(rewardsBalance,200));
        try{
            redeemPointObj=GC_CA_Web_RedeemPoints.submitRedemption(paraMap);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
        System.assert(redeemPointObj!=NULL);
    }
    
    static testMethod void testsubmitRedemptionTestCaseThree(){
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_SubmitRedemptionURL';
        prop2.Long_Value__c = '/externallyfulfilledredemptionbycard';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
        
        String rewardsBalance = '{"isSuccess": true,"message": "Redeemtion Successfull","statusCode": "200"}';
        String redeemAmount = '20';
        Map<String, Object> paraMap=new Map<String, Object>{'cardNumber' => '56145500322243333','rewardsValue'=>'20'};
            GC_CA_Web_RedeemPoints.WebResponse redeemPointObj;
        Test.startTest();
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(rewardsBalance,200));
        try{
            redeemPointObj=GC_CA_Web_RedeemPoints.submitRedemption(paraMap);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
        System.assert(redeemPointObj!=NULL);
    }
    
    static testMethod void testgetRewardAcctByCardCaseThree(){
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_GetRewardAcctByCard';
        prop2.Long_Value__c = '/getrewardsaccountinfobycard';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
        GC_CA_Web_GetRewardBalance.WebResponse respObj;
        String rewardsBalance = '{"isSuccess": false,"resp": null,"status": 200,"errors": [{"field": "","rejected": "","msg": ""}]}';
        Test.startTest();
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(rewardsBalance,200));
        Map<String, Object> paraMap=new Map<String, Object>{'cardNumber' => '1'};
            try{
                respObj= GC_CA_Web_GetRewardBalance.getRewardAcctByCard(paraMap);
            }catch(Exception e){
                System.debug(e);
            }
        Test.stopTest();
        
        System.assert(respObj!=NULL);
    }
    
    static testMethod void testgetRewardAcctByCardCaseFour(){
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_GetRewardAcctByCard';
        prop2.Long_Value__c = '/getrewardsaccountinfobycard';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
        GC_CA_Web_GetRewardBalance.WebResponse respObj;
        String rewardsBalance = '{"isSuccess": false,"resp": null,"status": null,"errors": [{"field": "","rejected": "","msg": ""}]}';
        Test.startTest();
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(rewardsBalance,200));
        Map<String, Object> paraMap=new Map<String, Object>{'cardNumber' => '1'};
            try{
                respObj= GC_CA_Web_GetRewardBalance.getRewardAcctByCard(paraMap);
            }catch(Exception e){
                System.debug(e);
            }
        Test.stopTest();
        
        System.assert(respObj!=NULL);
    }
    
}