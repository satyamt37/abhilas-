@isTest
private class LEX_CalculateBuyoutTest {
    
    private static testMethod void runTest() {
        //insert accounts 
        Account a = new Account();
        a.Name = 'Test Account';
        insert a;
        
        //insert a contract
        Contract_c__c c = new Contract_c__c();
        c.Name = '005-0072071-002';
        c.Account__c = a.Id;
        insert c;
        
        Buyout__c b = new Buyout__c();
        b.Contract__c = c.Id;
        b.Good_Through_Date__c = date.today();
        b.BO_Man_Net_Present__c = 100000;
        b.BO_Man_Interest_Rate__c = 3.5;
        b.Late_Charges_Due__c = 1000;
        b.Number_of_Payments_Due__c = 30;
        b.BO_Man_Additional_Days_Interest__c = 45;
        b.Partial_Payment__c = 2000;
        b.Buyout_Fee__c = 1000;
        b.Sales_Tax_OR_GST_HST_Rate__c = 1.25;
        insert b;
        
        LEX_CalculateBuyout cb = new LEX_CalculateBuyout();
        System.assertEquals(LEX_CalculateBuyout.calculateBuyout(b.id), BuyoutFormulas.calculateBuyout(b.id));
    }
}