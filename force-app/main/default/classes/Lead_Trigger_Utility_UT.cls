@isTest
public with sharing class Lead_Trigger_Utility_UT {
    static testmethod void testAssignPSEDealer() {
        ID PSErecId = Schema.SObjectType.Lead.getRecordTypeInfosByName().get('PSE Lead').getRecordTypeId();
        Lead newlead = new lead();
        newLead.CRMI_Dealer_Code__c = 'B030';
        newlead.lastname = 'test';
        newlead.company = 'test company';
        newlead.division__c = 'PSE';
        newlead.recordtypeId = PSErecId;
        newlead.LeadSource = 'PSE Lead';
        newlead.Status = 'Open';
        test.starttest();
        insert newlead;
        test.stoptest();
        lead insertedLead = [select id, District__c from lead where id =: newlead.Id];
        system.assertnotequals(insertedLead.District__c, null);
    }

    static testmethod void testAssignPSELead() {
        ID PSErecId = Schema.SObjectType.Lead.getRecordTypeInfosByName().get('PSE Lead').getRecordTypeId();
        Lead newlead = new lead();
        newLead.CRMI_Dealer_Code__c = 'B030';
        newlead.lastname = 'test';
        newlead.company = 'test company';
        newlead.division__c = 'PSE';
        newlead.recordtypeId = PSErecId;
        newlead.Dealer_Opportunity_Status__c = 'test';
        newlead.PSE_Lead_Type__c = 'RI-TMRO ';
        newlead.Total_Opportunity_Amount__c = 10000000;
        Group CPFqueue = new Group();
        CPFqueue.name = 'PSE Leads - Cat Mining Finance';
        CPFqueue.type = 'Queue';
        insert CPFqueue;

        QueueSobject testQueue = new QueueSObject(QueueId = CPFqueue.Id, SobjectType = 'Lead');        
        System.runAs(new User(Id = UserInfo.getUserId())) { 
            insert testQueue;
        }

        test.starttest();
        insert newlead;
        lead insertedLead = [select id, Dealer_Acceptance_Status__c  from lead where id =: newlead.Id];
        insertedLead.Dealer_Acceptance_Status__c = 'Accepted';
        update insertedLead;

        test.stoptest();
        lead updatedLead = [select id, ownerId, owner.Name  from lead where id =: newlead.Id];
        system.debug('new lead = ' + updatedLead);
        group insertedGroup = [select name, type, id from group where id =: updatedLead.ownerId];
        system.debug('assigned queue = ' + insertedGroup);
        system.assertequals(insertedGroup.Name, 'PSE Leads - Cat Mining Finance');
    }
}