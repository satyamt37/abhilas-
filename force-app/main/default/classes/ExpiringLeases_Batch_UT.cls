@isTest
public class ExpiringLeases_Batch_UT {
    static testMethod void testMethod1() 
    {
        date dateDurationTermination = System.today().addDays(-20);
        string sourceDatabase = 'US_CFSC_OU';
        string contractStatus1 = 'BOOKED';
        String regionalOffice1 = '50';
        String productName1 = 'CFSC.DF.FXD';
        String productDescription = 'Lease';
        String caseType1 = 'End of Term';
        String casestatus = 'Open';
        
        Account account = new Account();
        account.Name = 'Test Account';
        account.Confidentiality_Agmt__c = FALSE;
        insert account;
        List<Contract_c__c> tstCont = new List<Contract_c__c>();
        Contract_c__c contract = new Contract_c__c();
        for(integer i = 0; i < 25; i++) {
            contract = new Contract_c__c(Account__c = account.Id);
            contract.Name = '001-00000-000';
            contract.Contract_Status__c = contractstatus1;
            contract.SOURCE__c = sourceDatabase;
            contract.Regional_Office__c = regionalOffice1;
            contract.Product_Name__c = productName1;
            contract.Product_Description__c = productDescription;
            contract.Account__c = account.Id; 
            contract.Termination_Date__c = dateDurationTermination;
            tstCont.add(contract);
        }
        insert tstCont;
        
        Asset__c asset = new Asset__c();
        asset.Name = 'Test Asset';
        asset.Dealer_Code_new__c = 'D420';
        asset.Option_Balloon__c = 0;
        asset.Contract_Number__c =contract.Id;
        insert asset;
        
        Case case1= new Case();
        case1.AccountId = account.id;
        case1.Type = caseType1;
        case1.Status = casestatus;
        insert case1;
        
        Asset_Location__c assetLocation = new Asset_Location__c();
        assetLocation.Asset__c = asset.Id;
        assetLocation.Install_At_City__c = 'DETROIT';
        assetLocation.Install_At_State_Province__c = 'MI';
        assetLocation.Install_At_Country__c='USA';
        assetLocation.Postal_Code__c = '48209';
        insert assetLocation;
               
        Mapping__c mapping = new Mapping__c();
        mapping.Name = 'US';
        mapping.Manufacturer_Mapping__c = 'Allied (Mfr)=>A50;Allis Chalmers (Mfr)=>ACH';
        mapping.Product_Family_Mapping__c = 'EXCL=>EX;WLL=>WL';
        mapping.Case_SubType_Mapping__c = 'Month to Month (Evergreen)=>Month-to-Month';
        mapping.Dealer_Code_Mapping__c = 'D070=>D070;D090=>D090;';
        mapping.Country_Code_Mapping__c = 'USA=>USA;CANADA=>CA';
        insert mapping;
        
        Test.startTest();
         Test.setMock(HttpCalloutMock.class, new ExpiringLeases_Batch_Mock()); 
        ExpiringLeases_Batch cb = new ExpiringLeases_Batch();
        Database.QueryLocator ql = cb.start(null);
        cb.execute(null,tstCont);
        cb.Finish(null);
       
        Test.stopTest();  
    }
}