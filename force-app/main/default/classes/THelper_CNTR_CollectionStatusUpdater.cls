/*
    Class added during Contract trigger modernization.
    Replaces Old CollectionStatusUpdater class.
    Logic is unchanged, but is fit into the new framework
    -Thomas McCoy 
*/

// Whenever a contract is updated, make sure its Collection_Case_Status__c
// field value is also reflected in the Contract_CollectionStatus__c field
// of its related CaseContract(s).
public with sharing class THelper_CNTR_CollectionStatusUpdater implements TriggerAction.AfterUpdate {
    private static Logger logger = new Logger(
        THelper_CNTR_CollectionStatusUpdater.class
    );
    
    public void afterUpdate(List<Contract_c__c> newList, List<Contract_c__c> oldList) 
    {
        System.debug('Contract Trigger Modernization -- THelper_CNTR_CollectionStatusUpdater');

        // List for non recursion records to still run for trigger. 
        List<Contract_c__c> nonRecList = new List<Contract_c__c>();

        // Recursion prevention (a little inefficient, but consistent between classes)
        for (Contract_c__c c : newList) {
            if (TriggerBase.idToNumberOfTimesSeenAfterUpdate.get(c.id) != 1) {
                System.debug('THelper_CNTR_CollectionStatusUpdater Recursion Record ' + c.id);
            } else {
                nonRecList.add(c);
            }
        }
        if (nonRecList.isEmpty()) return;

        List<Contract_c__c> newContracts = THelper_CNTR_Utilities.ignoreNewCvaContracts(nonRecList);
        Map<ID, Contract_c__c> oldMap = new Map<ID, Contract_c__c>(oldList);
        Map<ID, Contract_c__c> oldContractsById = THelper_CNTR_Utilities.ignoreOldCvaContracts(oldMap);

        updateStatuses(newContracts, oldContractsById);
    }

    @TestVisible
    private static void updateStatuses(List<Contract_c__c> newList, Map<ID, Contract_c__c> oldMap) {
        List<Contract_c__c> changingTermDate = new List<Contract_c__c>();
        List<Contract_c__c> changingStatuses = new List<Contract_c__c>();
        // Sort through provided contracts and check for updates
        for (Contract_c__c c : newList) {
            if (c.Termination_Date__c != oldMap.get(c.id).Termination_Date__c) changingTermDate.add(c);
            if (c.Reportable_Collection_Status__c != oldMap.get(c.id).Reportable_Collection_Status__c) changingStatuses.add(c);
        }
        if (!changingTermDate.isEmpty()) updateTerminationDate(changingTermDate); //AnveshD ALM_2559
        if (changingStatuses.isEmpty()) return;

        Map<ID, Contract_c__c> changingStatusesById = new Map<ID, Contract_c__c>(changingStatuses);
   
        //ID collectionCaseRecordTypeId = UtilityCRMService.getRecordTypeBySobjAndDevNameBtn('Case', 'Collections');     
        Map<ID, CaseContract__c> ccMap = new Map<ID, CaseContract__c>([
            SELECT ID, Current_Contract__c, Contract__c, Case__r.Status, Case__r.IsClosed
            FROM CaseContract__c
            WHERE Contract__c IN : changingStatusesById.keySet()
                AND Case_Type__c = 'Collections'
                AND Case__r.RecordType.DeveloperName = 'Collections'
                AND Case__r.IsClosed = FALSE
            WITH User_mode
        ]);
        
        List<CaseContract__c> caseContractsToUpdate = new List<CaseContract__c>();
         
        for (ID ccId : ccMap.keySet()) {
            CaseContract__c cc = ccMap.get(ccId);
            Contract_c__c contract = changingStatusesById.get(cc.Contract__c);
            Boolean contractCurrentStatus = contract.Reportable_Collection_Status__c == 'Current';
            Boolean caseContractCurrentStatus = cc.Current_Contract__c == true;
            
            if (caseContractCurrentStatus != contractCurrentStatus) {
                cc.Current_Contract__c = contractCurrentStatus;
                caseContractsToUpdate.add(cc);
            }
        }
        
        if (!caseContractsToUpdate.isEmpty() && Schema.SObjectType.CaseContract__c.isUpdateable()) {
            SObjectAccessDecision securityDecision2 = Security.stripInaccessible(AccessType.UPDATABLE, caseContractsToUpdate);
            update securityDecision2.getRecords();
        }
    }

    //AnveshD ALM_2559 start
    @TestVisible
    private static void updateTerminationDate(List<Contract_c__c> newContracts)
    {
        Map<Id, Contract_c__c> contractMap = new Map<Id, Contract_c__c>(newContracts);
        String caseEndofTermRecordTypeId = UtilityCRMService.getRecordTypeBySobjAndDevNameBtn('Case', 'End_of_Term');
        List<CaseContract__c> caseContract = [
            SELECT ID, Current_Contract__c, Contract__c, Case__r.Status, Case__r.IsClosed 
            FROM CaseContract__c
            WHERE Contract__c IN : contractMap.keySet() 
                AND Case__r.RecordTypeID =: caseEndofTermRecordTypeId
                AND Case__r.IsClosed = FALSE 
            WITH User_mode
        ];

        for (CaseContract__c casCon : caseContract) {
            if (contractMap.Containskey(casCon.Contract__c) && contractMap.get(casCon.Contract__c).Termination_Date__c != null ) {
                casCon.Termination_Date__c = contractMap.get(casCon.Contract__c).Termination_Date__c;
            }
        }
        if (caseContract.size() > 0) {
            if (Schema.SObjectType.CaseContract__c.isUpdateable()){
                SObjectAccessDecision securityDecision2 = Security.stripInaccessible(AccessType.UPDATABLE, caseContract);
                update securityDecision2.getRecords();
            }
        }
    } 
    //AnveshD ALM_2559  End
}