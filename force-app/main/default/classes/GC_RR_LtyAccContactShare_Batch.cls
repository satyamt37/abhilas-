/*
 * Author: Dan Mallerdino (Perficient)
 * June, 2023
 * Description : Batch Job to share Cat Card Contacts with respective Loyalty Accounts
 * 
 */
public with sharing class GC_RR_LtyAccContactShare_Batch implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts {

    public Database.QueryLocator start(Database.BatchableContext bc){
        /* Manage 'Rewards Transaction' object fields for query */
        List<String> fieldsToQuery = new List<String>{
           'Id',
           'Account.Id',
           'Account.RR_Loyalty_Account_ID__c'
        };
        String rewardsContacsQuery;
        String rewardsContacsQueryFilter = 'Account.RecordType.DeveloperName = \'Commercial_Account_Type\' AND Account.RR_Loyalty_Account_ID__c <> null AND Contact_Type__c = \'Other\'AND Role__c = \'Rewards\' AND email <> null AND Inactive__c = false AND GC_MCF_Created_Contact__c = false AND id not in';
        String rewardsContacsQuerySubFilter = ' (Select contactid from AccountContactRelation where Account.RecordType.DeveloperName = \'Loyalty_Account_Type\')';
        if (Test.isRunningTest()){
            rewardsContacsQuery = 'SELECT '+ String.join(fieldsToQuery, ', ') +' FROM Contact WHERE ' + rewardsContacsQueryFilter + rewardsContacsQuerySubFilter +  '  WITH SECURITY_ENFORCED ORDER BY CreatedDate ASC LIMIT 50';
        } else{   
            rewardsContacsQuery = 'SELECT '+ String.join(fieldsToQuery, ', ') +' FROM Contact WHERE ' + rewardsContacsQueryFilter + rewardsContacsQuerySubFilter +  '  WITH SECURITY_ENFORCED ORDER BY CreatedDate ASC';
        }
        System.debug('**Query to run**');
        System.debug(rewardsContacsQuery);
        System.debug('*****');
        return Database.getQueryLocator(rewardsContacsQuery);
    }

    public void execute(Database.BatchableContext bc, List<Contact> rewardsContacsList){
        //Parameter rewardsContacsList is a List of contacts related to a commercial account associated with a loyalty account where the loyalty account has not been shared to the contact
        System.debug('**Contacts returned**');
        System.debug(rewardsContacsList);
        System.debug('*****');
        List<AccountContactRelation> rewardsConAccList = new List<AccountContactRelation>();

        for(Contact rewCon : rewardsContacsList){
            AccountContactRelation rewardsConAcc = new AccountContactRelation(
                AccountId = rewCon.Account.RR_Loyalty_Account_ID__c,
                ContactId = rewCon.Id,
                IsActive = true
            );
            rewardsConAccList.add(rewardsConAcc);
        }
        System.debug('Inserting ' + rewardsConAccList.size() + ' AccountContactRelation records');

        if(!rewardsConAccList.isEmpty() && Schema.SObjectType.AccountContactRelation.isCreateable()){
            try{
                SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, rewardsConAccList);
                insert securityDecision.getRecords();
                System.debug('Before Security Strip');
                System.debug(rewardsConAccList);
                System.debug('After Security Strip');
                System.debug(securityDecision.getRecords());
            } catch(Exception e){
                System.debug('Catch Exception');
            }
        }
    }

    public void finish(Database.BatchableContext bc){

    }
}