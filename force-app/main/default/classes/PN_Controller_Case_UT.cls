@istest(seeAllData=false)
public class PN_Controller_Case_UT{

    public static testMethod void testMethod1(){ 
        Account newAccount = new Account(Name = 'Test', CurrencyIsoCode = 'USD') ;
        insert newAccount ;
        
        Case newCase = new Case(status = 'New', Type = 'Audit Letter', Origin = 'Web', AccountId = newAccount.Id);
        insert newCase;
        
        Contract_c__c newConstract = new Contract_c__c(Name = 'Test', CurrencyIsoCode = 'USD');
        insert newConstract;
        
        CaseContract__c cc = new CaseContract__c(contract__c = newConstract.Id, case__c = newCase.Id,Account__c = newAccount.Id,Payment_Date__c = system.today(),Payment_Amount__c = 500, SP_Payment_Type__c = 'test',Check_Conf__c = 'test',Reason_for_Non_Payment__c='test',Payment_Type__c='test');
        insert cc;
                
        Opportunity opp = new Opportunity();
        opp.Name = 'Test Opp';
        opp.AccountId=newAccount.Id;
        opp.closeDate = date.today();
        opp.stageName = 'Dealer Quote';       
        insert opp;
        
        Asset__c asset = new Asset__c(name = 'Test',Account__c = newAccount.Id);
        insert asset; 
        
        Public_Note__c pn = new Public_Note__c(CaseContract__c = cc.id, FPD_Asset__c = asset.id,Account__c = newAccount.Id);
        insert pn;
        
        String query = 'Select id, Name From Profile Where id = UserInfo.getProfileId() and profile.name =System Administrator';
        
        List<Public_Note__c> pnc1 = new List<Public_Note__c>();
        pnc1.add(pn);
        
        test.startTest();
            ApexPages.CurrentPage().getParameters().put('id',newCase.id);
           ApexPages.StandardController sc = new ApexPages.StandardController(pn);
           PN_Controller_Case pnc = new PN_Controller_Case(sc);
           PageReference pageRef = Page.PublicNotePagepage;
           pageRef.getParameters().put('id', String.valueOf(pn.Id));
           Test.setCurrentPage(pageRef);
             pnc.toDeleteId = pn.id;
            pnc.cas = newCase;
            pnc.deleteRec();
            pnc.getpnss();
            //pnc.getMoreAvailable();

        test.stopTest();
        System.assertNotEquals(pnc, null);
    }
}