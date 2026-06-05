@IsTest
public class THelper_Case_LookupAdder_UT {
        
    @IsTest
    public static void addCreditAppLookupsTest() {

        User currentUser = [SELECT ID, FPD_Office__c, FPD_Division__c, Name FROM User WHERE ID = :UserInfo.getUserId() LIMIT 1];
        
        Test.startTest();    
        //Record type id for NABC_Origination
        String endOfTermRecordTypeID = Schema.getGlobalDescribe().get('Case').getDescribe().getRecordTypeInfosByDeveloperName().get('NABC_Origination').getRecordTypeId();       
        //Record type id for Dealer_Account_Type
        String dealerRecordTypeID = Schema.getGlobalDescribe().get('Account').getDescribe().getRecordTypeInfosByDeveloperName().get('Dealer_Account_Type').getRecordTypeId();
        List<Account> accountsToCreate = new List<Account>();
        //Account to relate with an pre-existing case and credit app customer name
        Account account1 = new Account(name='Account1');
        accountsToCreate.add(account1);

        //Account to relate with credit app dealer name
        Account account2 = new Account(name='Account2', recordTypeID = dealerRecordTypeID);
        accountsToCreate.add(account2);
        
        insert accountsToCreate;

        //Credit App
        Credit_App__c creditApp = new Credit_App__c(Customer_Name__c=account1.Id, Dealer_Name__c=account2.Id, Prospect__c='Prospect');
        insert creditApp;

        List<Case> casesSetup = new List<Case>();
        //pre-existing case to test
        Case case1 = new Case(subject='Case1', AccountId=account1.id, status='Open', recordTypeID=endOfTermRecordTypeID, Type='Country Proposals', Credit_App__c=creditApp.id);
        casesSetup.add(case1);
        
        insert casesSetup;  
        
        case1 = [SELECT Id, AccountId, Dealer_Name__c, Prospect__c FROM Case WHERE subject='Case1'];
        Assert.isTrue(case1.AccountId == creditApp.Customer_Name__c);
        Assert.isTrue(case1.Dealer_Name__c == creditApp.Dealer_Name__c);
        Assert.isTrue(case1.Prospect__c == creditApp.Prospect__c);
        
        Test.stopTest();    
    }

    @IsTest
    public static void addDealLookupsTest() {

        User currentUser = [SELECT ID, FPD_Office__c, FPD_Division__c, Name FROM User WHERE ID = :UserInfo.getUserId() LIMIT 1];
        
        Test.startTest();    
        //Record type id for NABC_Origination
        String endOfTermRecordTypeID = Schema.getGlobalDescribe().get('Case').getDescribe().getRecordTypeInfosByDeveloperName().get('NABC_Origination').getRecordTypeId();       
        //Record type id for Dealer_Account_Type
        String dealerRecordTypeID = Schema.getGlobalDescribe().get('Account').getDescribe().getRecordTypeInfosByDeveloperName().get('Dealer_Account_Type').getRecordTypeId();
        List<Account> accountsToCreate = new List<Account>();
        //Account to relate with an pre-existing case and credit app customer name
        Account account1 = new Account(name='Account1');
        accountsToCreate.add(account1);

        //Account to relate with credit app dealer name
        Account account2 = new Account(name='Account2', recordTypeID = dealerRecordTypeID);
        accountsToCreate.add(account2);
        
        insert accountsToCreate;

        //Credit App
        Credit_App__c creditApp = new Credit_App__c(Customer_Name__c=account1.Id, Dealer_Name__c=account2.Id, Prospect__c='Prospect');
        insert creditApp;

        //Deal
        Deal__c deal = new Deal__c(Customer_Name__c=account1.Id, App__c=creditApp.Id, Dealer_Name__c=account2.Id, Prospect__c='ProspectDeal');
        insert deal;

        List<Case> casesSetup = new List<Case>();
        //pre-existing case to test
        Case case1 = new Case(subject='Case1', AccountId=account1.id, status='Open', recordTypeID=endOfTermRecordTypeID, Type='Country Proposals', Deal__c=deal.id);
        casesSetup.add(case1);
        
        insert casesSetup;  
        
        case1 = [SELECT Id, AccountId, Dealer_Name__c, Prospect__c, Credit_App__c FROM Case WHERE subject='Case1'];
        Assert.isTrue(case1.AccountId == deal.Customer_Name__c);
        Assert.isTrue(case1.Dealer_Name__c == deal.Dealer_Name__c);
        Assert.isTrue(case1.Prospect__c == deal.Prospect__c);
        Assert.isTrue(case1.Credit_App__c == deal.App__c);
        
        Test.stopTest();    
    }

}