@isTest(seeAllData=false)
public class CreateCaseonAssetTrigger_Test {
    
    static testMethod void testInserts() {
       
    //Insert Asset with Drop_off_Dealer_Inspection_Cancelled__c as TRUE 
   

    Account jecco = new Account ();
            jecco.Name = 'test12345';
            jecco.CurrencyIsoCode = 'USD';
            jecco.Dealer_Account_Type__c = 'Customer Account Type';
            //insert jecco;
    // Insert Asset
    Asset__c a1 = new Asset__c();
        a1.Name = '00000000002000000000255';
        //a1.Account__c = jecco.Id;
        a1.Drop_off_Dealer_Inspection_Cancelled__c = TRUE;
        insert a1;
    
    
}
}