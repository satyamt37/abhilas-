/****
*	Title: FE_CreditApp_WebService_UT
*	Description: Test code coverage for FE_CreditApp_WebService
*	Created By: Shannon Daniels
*	Created Date: 04/15/2014
*	Revision History:
*	Date        Modified by     Modification Details 
*	
****/ 
@isTest
public class FE_CreditApp_WebService_UT {
	//	variable declaration.
	FE_CreditApp_WebService.Response_Status status = new FE_CreditApp_WebService.Response_Status();
		
		static FE_CreditApp_WebService.Credit_Decision_Error creditDecError = new FE_CreditApp_WebService.Credit_Decision_Error();
    	static FE_CreditApp_WebService.FECreditApp creditApp = new FE_CreditApp_WebService.FECreditApp();
    	static List<FE_CreditApp_WebService.FECreditApp> lstCreditApp = new List<FE_CreditApp_WebService.FECreditApp>();
    	static FE_CreditApp_WebService.FECreditAssets creditAsset = new FE_CreditApp_WebService.FECreditAssets();
    	static List<FE_CreditApp_WebService.FECreditAssets> lstCreditAsset = new List<FE_CreditApp_WebService.FECreditAssets>();
    	static FE_CreditApp_WebService.FECreditDecision creditDecision = new FE_CreditApp_WebService.FECreditDecision();

    /*	
    *	Main Test method.
    *	This method makes call to test data creation method to create/update test data.
    *	Execute APEX testing.
    */
    static testMethod void myUnitTest() {
       //	Call test data creation method.
       
    	insertTestData();
        Account acc = new Account();
        acc.name = 'test';
        acc.SOURCE__c = 'FCC';
        acc.Dealer_Code_del__c = '00N0300000';
        insert acc;
    	Test.startTest();
    	lstCreditApp.add(creditapp);
    	FE_CreditApp_WebService.createCreditApp(lstCreditApp);
    	test.stopTest();
    	
    }
    
    static testMethod void myUnitTest1() {
       //   Call test data creation method.
       
       Credit_App_Dealer_Codes__c cappDealerCodes = new Credit_App_Dealer_Codes__c();
       cappDealerCodes.name= '00N0300000';
       insert cappDealerCodes;
        insertTestData();

        Test.startTest();
        lstCreditApp.add(creditapp);
        FE_CreditApp_WebService.createCreditApp(lstCreditApp);
        test.stopTest();
        
    }
    
    static testMethod void myUnitTest2() {
       //   Call test data creation method.
       
       
        insertTestData();

        Test.startTest();
        creditapp.Division = 'AMF';
        lstCreditApp.add(creditapp);
        FE_CreditApp_WebService.createCreditApp(lstCreditApp);
        test.stopTest();
        
    }
    
    // Test data creation method.
    static void insertTestData(){
    	insert new FE_Email_List__c(name = 'IS CRM Admin', Email__c = 'abc@test.com');
    	creditapp.Customer_Name = 'Test';
    	creditapp.CCAN = '202770';
    	creditapp.Role_Type = 'Dealer';
    	creditapp.Amount_Requested = 200000;
    	creditapp.FE_Credit_App_Created_Date = System.Now();
    	creditapp.Credit_App_Requested_Date = System.Today();
    	creditapp.FE_Credit_App_Region = 'CA-East';
    	creditapp.CreditAppNum = '2111111';
    	creditapp.Credit_App_Ext_ID = '2111111';
    	creditapp.Dealer_Name = 'ATLANTIC TRACTORS & EQUIPMENT';
    	creditapp.Dealer_Code = '00N0300000';
    	creditapp.Division = 'CA - OPERATIONS';
    	creditapp.Finance_Type = 'CSC';
    	creditapp.Country = 'CA';
    	creditapp.GPF_Industry_Type = 'General';
    	creditapp.Prospect = 'Test Class';
    	creditapp.Sale_Price = 150000;
    	creditapp.Secretary_of_State = 'Data Load';
    	creditapp.CurrencyISOCode = 'CAD';
    	
    	creditdecision.Conditions = 'Test';
    	//creditdecision.Decision_By = 'daniesr';
    	creditdecision.Credit_Decision = 'Approved';
    	creditdecision.Decision_Date = System.Now();
    	
    	creditdecision.FE_Auto_Decision = false;
    	creditdecision.Decision_Amount = 150000;
    	creditdecision.Finance_Type = 'CSC';
    	creditdecision.Lien_Search_Required = true;
    	creditdecision.Term = 60;
    	creditdecision.Decision_By = 'daniesr';
    	creditdecision.Credit_Decision_Ext_ID = 'FE12345';
    	creditapp.Finance_Type = creditdecision.Finance_Type;
    	creditapp.vFECreditDecision = creditdecision;
    	
    	creditasset.Credit_Asset_Ext_ID = '12345';
    	creditasset.Equipment_Type = 'Heavy Construction';
    	creditasset.GST = 1;
    	creditasset.HST = 2;
    	creditasset.Manufacturer = 'Caterpillar';
    	creditasset.Model = 'D120';
    	creditasset.PST = 3;
    	creditasset.Serial_Number = 'ZY12453';
    	creditasset.VIN = '325890';
    	creditasset.Year = '2010';
    	
    	lstCreditAsset.add(creditasset);
    	
    	creditapp.vFECreditAssets = lstCreditAsset;
    	
    	
    
    }
    
}