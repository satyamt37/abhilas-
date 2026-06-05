/**
 * @description       : 
 * @author            : johanny.ramirez@perficient.com
 * @group             : 
 * @last modified on  : 10-11-2022
 * @last modified by  : johanny.ramirez@perficient.com
**/
public with sharing class THelper_Case_UpdateAccountFields {
    public void UpdateAccountFieldsUpdate(List<Case> caseList, map<id, case> oldCases) {

         // To test the new case trigger handler, set this to true
    Enable_Triggers__c enable = Enable_Triggers__c.getInstance('CaseTrigger_New');
    boolean isEnabled = (enable != null && enable.Disable__c != true);
    if (isEnabled) {
        return;
    }
    
    set<Asset__c> AssetsToUpdate = new set<Asset__c>{};
    set<Contract_c__c> ContractsToUpdate = new set<Contract_c__c>{};
    set<Account> acctsToUpdate = new set<Account>{};
    List<Id> acctLegalUpdate = new List<Id>{};
    List<Id> acctRepoUpdate = new List<Id>{};
    List<Id> CCLegalUpdate = new List<Id>{};
    List<Id> CALegalUpdate = new List<Id>{};
    List<Id> CCRepoUpdate = new List<Id>{};
    List<Id> CARepoUpdate = new List<Id>{};
    List<Account> acctsToUpdateList = new List<Account>{};
    List<Contract_c__c> CCtoUpdateList = new List<Contract_c__c>{};
    List<Asset__c> CAtoUpdateList = new list<Asset__c>{};

    for(Case o: caseList ){
    //Added if condition to populate the Customer Request Close Date as NOW() when the case is closed
    //Replaced with corrected Workflow
    //if(o.IsClosed){
        //o.Customer_Request_Close_Date__c = SYSTEM.now();
    //}
        if (o.Type!= Null && o.AccountId != Null ) {
            Case oldCase = oldCases.get(o.Id);
            if (o.Status != oldCase.Status) {
                if (o.Type == 'Repossession' && (o.Status == 'Closed' || o.Status == 'Closed - First Call' || o.Status == 'Cancelled')){
                    acctRepoUpdate.add(o.AccountId);
                    CCRepoUpdate.add(o.Id );
                    CARepoUpdate.add(o.Id );
                }
                if (o.Type == 'Legal' && (o.Status == 'Closed' || o.Status == 'Closed - First Call' || o.Status == 'Cancelled')){
                    acctLegalUpdate.add(o.AccountId);
                    CCLegalUpdate.add(o.Id);
                    CALegalUpdate.add(o.Id);
                }
            }
        }
    }

    list<String> repoCCid = new list<string>();
    list<String> legalCCid = new list<string>();
    list<String> repoCAid = new list<string>();
    list<String> legalCAid = new list<string>();
    Account[] repoAccts = [SELECT Id, Repossession__c, Legal__c FROM Account WHERE Id IN :acctRepoUpdate];
    Account[] legalAccts = [SELECT Id, Repossession__c, Legal__c FROM Account WHERE Id IN :acctLegalUpdate];
    CaseContract__c[] repoCC = [SELECT Contract__c FROM CaseContract__c WHERE Case__c IN :CCRepoUpdate];
    CaseContract__c[] legalCC = [SELECT Contract__c FROM CaseContract__c WHERE Case__c IN :CCLegalUpdate];
    CaseAssets__c[] repoCA = [SELECT Id,Asset__c FROM CaseAssets__c WHERE Case__c IN :CARepoUpdate];
    CaseAssets__c[] legalCA = [SELECT Id,Asset__c FROM CaseAssets__c WHERE Case__c IN :CALegalUpdate];
    for (CaseContract__c cc: repoCC){
        repoCCid.add(cc.Contract__c);
    }
    for (CaseContract__c cc: legalCC){
        legalCCid.add(cc.Contract__c);
    }
    for (CaseAssets__c ca: repoCA){
        repoCAid.add(ca.Asset__c);
    }
    for (CaseAssets__c ca: legalCA){
        legalCAid.add(ca.Asset__c);
    }
    Contract_c__c[] RepoContracts = [SELECT Id, Repossession__c,Legal__c FROM Contract_c__c WHERE Id IN :repoCCid];
    Contract_c__c[] LegalContracts = [SELECT Id, Repossession__c,Legal__c FROM Contract_c__c WHERE Id IN :legalCCid];
    Asset__c[] RepoAssets = [SELECT Id, Repossession__c,Legal_Flag__c FROM Asset__c WHERE Id IN :repoCAid];
    Asset__c[] LegalAssets = [SELECT Id, Repossession__c,Legal_Flag__c FROM Asset__c WHERE Id IN :legalCAid];
    
    for (Account a:repoAccts){
        a.Repossession__c = false;
        acctsToUpdate.add(a);
    }
    for (Account a: legalAccts){
        a.Legal__c = false;
        acctsToUpdate.add(a);
    }
    for (Contract_c__c c: RepoContracts){
        c.Repossession__c = false;
        ContractsToUpdate.add(c);
    }
    for (Contract_c__c c: legalContracts){
        c.Legal__c = false;
        ContractsToUpdate.add(c);
    }
    for (Asset__c a: RepoAssets){
        a.Repossession__c = false;
        AssetsToUpdate.add(a);
    }
    for (Asset__c a: legalAssets){
        a.Legal_Flag__c = false;
        AssetsToUpdate.add(a);
    }
    
    system.debug(acctsToUpdate);
    CAtoUpdateList.addAll(AssetsToUpdate);
    CCtoUpdateList.addAll(ContractsToUpdate);
    acctsToUpdateList.addAll(acctsToUpdate);
    update CAtoUpdateList;
    update CCtoUpdateList;
    update acctsToUpdateList;

    }


    public void UpdateAccountFieldsInsert(List<Case> caseList){

    // To test the new case trigger handler, set this to true
    Enable_Triggers__c enable = Enable_Triggers__c.getInstance('CaseTrigger_New');
    boolean isEnabled = (enable != null && enable.Disable__c != true);
    if (isEnabled) {
        return;
    }

    list<Id> AccountsToUpdate = new List<Id>{};
    list<Id> CaseListToUpdate = new List<Id>();
    list<Account> UpdateList = new list<Account>();
    // Find account to update

    for(Case o: caseList){
        if (o.Type!= Null && o.AccountId != Null) {
            AccountsToUpdate.add(o.AccountId);
            CaseListToUpdate.add(o.Id);
        }
    }   
    // Update the account
    Account[] accts = [SELECT Id, Legal__c, Repossession__c, Last_Created_Case_Type__c FROM Account WHERE Id IN :AccountsToUpdate];
    Case [] cases = [Select Status, Type, AccountId from Case where Id IN: CaseListToUpdate];
    
    
    for(Account a: accts){
        for (Case o: cases){
            if (a.Id == o.AccountId){
                
                a.Last_Created_Case_Type__c = o.Type;
                System.debug('Account Case Type = ' + a.Last_Created_Case_Type__c);         
                if (o.Type == 'Repossession' && (o.Status != 'Closed' || o.Status != 'Closed - First Call')){
                    a.Repossession__c = true;
                }
                if (o.Type == 'Repossession' && (o.Status == 'Closed' || o.Status == 'Closed - First Call')){
                    a.Repossession__c = false;
                }
                if (o.Type == 'Legal' && (o.Status != 'Closed' || o.Status != 'Closed - First Call')){
                    a.Legal__c = true;
                }
                if (o.Type == 'Legal' && (o.Status == 'Closed' || o.Status == 'Closed - First Call')){
                    a.Legal__c = false;
                }
                UpdateList.add(a);
            }
        }
    }
    
    update UpdateList;
    }
}