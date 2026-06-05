/**@@
#APEX CLASS NAME     :    GC_OCADeletion_Sch

#DESCRIPTION         :    This Schedular Class is used to delete OCA which is inactive from specified number of days (180) inactive.
@@**/

global class GC_OCADeletion_Sch implements schedulable{

    global void execute(SchedulableContext sc){
        date dt = system.today().addDays(-integer.valueOf(system.label.GC_OCA_Inactive_days));
        
        if(Test.isRunningTest()){
            dt = system.today().adddays(1); 
        }

        Map<Id, Online_Credit_Application__c> mapOCA = new Map<Id, Online_Credit_Application__c>(
            [SELECT Id, Name, Opportunity__c, Account__c, Status__C FROM Online_Credit_Application__c 
                WHERE (Lastmodifieddate <=: dt 
                    and (Status__c =: GC_OnlineCreditAppController.OCA_STATUS_PRIMARY_APPLICATION 
                        or Status__c =: GC_OnlineCreditAppController.OCA_STATUS_WAITING_COAPPLICANTS))
                    or Status__C =: GC_OnlineCreditAppController.OCA_STATUS_DELETE
            ]
        );
        
        // Delete Opportunity and Update Account 
        set<Id> sOppId = new set<Id>();
        set<Id> acctIdset = new set<Id>();
        set<Id> acctIdsetDelStatus = new set<Id>();
        Map<Id, String> mapAccountWithOCANumber = new Map<Id, String>();
        for(Online_Credit_Application__c oca: mapOCA.values()){
        
            sOppId.add(oca.Opportunity__c);
            acctIdset.add(oca.Account__c);
            if(oca.Status__C == GC_OnlineCreditAppController.OCA_STATUS_DELETE){
                acctIdsetDelStatus.add(oca.Account__c);
            }
            mapAccountWithOCANumber.Put(oca.Account__c, oca.Name);
        }
        if(!sOppId.isEmpty()){
            List<Opportunity> lstOpp = [SELECT Id FROM Opportunity WHERE Id IN: sOppId];
            if(!lstOpp.isEmpty()){
                delete lstOpp;
            }
        }

        if(!acctIdset.isEmpty()){
            
            list <Account> accts = [select id, Active_OCA_Status__C from Account where Id in: acctIdset];
            list <Account> acctsToUpdate = new list <Account>();
            for (Account a: accts){
                
                a.Active_OCA_Status__C = '';
                acctsToUpdate.add(a);               
            }
            update acctsToUpdate;
        }
        
        if(!acctIdsetDelStatus.isEmpty()){

            set<String> sQueueNames = new set<String>();
            sQueueNames.add('Australia_CCC');
            sQueueNames.add('nebccreditqueue');
            sQueueNames.add('francecreditqueue');
            List<Group> lstCaseOwnerQueue = [SELECT Id, DeveloperName FROM Group WHERE Type = 'Queue' AND DeveloperName IN: sQueueNames];
            Map<String, Id> mapCountryNameWithQueue = new Map<String, Id>();
            for(Group gp: lstCaseOwnerQueue){
                if(gp.DeveloperName == 'Australia_CCC'){
                    mapCountryNameWithQueue.Put('AU', gp.Id);
                }
                if(gp.DeveloperName == 'nebccreditqueue'){
                    mapCountryNameWithQueue.Put('GB', gp.Id);
                }
                if(gp.DeveloperName == 'francecreditqueue'){
                    mapCountryNameWithQueue.Put('FR', gp.Id);
                }
                
            }
            list <Account> accts = [select id, Active_OCA_Status__C, Account_Country__c from Account where Id in: acctIdsetDelStatus];
            list <Case> csToCreate = new list <Case>();
            for (Account a: accts){
                Case csObj = new Case();
                if(mapCountryNameWithQueue != null && mapCountryNameWithQueue.containsKey(a.Account_Country__c)){
                    csObj.OwnerId = mapCountryNameWithQueue.get(a.Account_Country__c);
                }
                csObj.AccountId = a.id;
                csObj.Country__c = a.Account_Country__c;
                csObj.RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Origination').getRecordTypeId();
                csobj.Type = 'OCA Deletion';
                csObj.Subject = 'Online Credit Application Deleted';
                if(mapAccountWithOCANumber != null && mapAccountWithOCANumber.containsKey(a.id)){
                    csObj.OCA_Error_Comments__c = mapAccountWithOCANumber.get(a.id) + ' has been deleted.';
                }
                csObj.Description = 'The customer has deleted their OCA and the OCA\'s Opportunity record in Salesforce.  Please review this account\'s information in CapitalStream and see if anything needs to be updated or cancelled there as well.';

                csToCreate.add(csObj);
            }
            
            if(!csToCreate.isEmpty()){
                insert csToCreate;
            }
        }
                
        // Delete OCA Related party and contact record for co-applicant OCA Related party record
        List<Online_Credit_Application_Owner__c> lstOCAOwner = [SELECT Id, Contact__c, Is_Primary__c FROM Online_Credit_Application_Owner__c WHERE Online_Credit_Application__c IN: mapOCA.keyset()];
        set<Id> sConId = new set<Id>();
        for(Online_Credit_Application_Owner__c ocao: lstOCAOwner){
            if(ocao.Is_Primary__c == false && ocao.Contact__c != null){
                sConId.add(ocao.Contact__c);
            }
        }
        if(!sConId.isEmpty()){
            List<Contact> lstCon = [SELECT Id FROM Contact WHERE Id IN: sConId];
            delete lstCon;
        }
        
        if(!lstOCAOwner.isEmpty()){
            delete lstOCAOwner; 
        }
        
        // Delete OCA
        if(!mapOCA.isEmpty()){
            delete mapOCA.values(); 
        }
        
    }
}