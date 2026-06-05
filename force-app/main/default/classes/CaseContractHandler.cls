/************************************************************
* Class Name       : CaseContractHandler
* Description      : Handler Class for CaseContract Trigger
* Created Date     : Aug 22,2014
* Created By       : Ankit Gupta<ankit_gupta51@infosys.com>
* Modification Log :
* Date             Name               Comments 
* Aug 22,2014      Ankit Gupta        Created class.
************************************************************/ 

public with sharing class CaseContractHandler{
    
    /************************************************************
* Name             : updateCaseReason
* Description      : This method updates the Last Reason For Non payment
*                    field at the Case Level on CaseContracts record 
*                    insertion and updation.
* Input Parameters : SET<String>
* Return           : void
************************************************************/    
    public void updateCaseReason(SET<String> casesOpen){       
        try{
            String rtypeId = UtilityCRMService.getRecordTypeBySobjAndDevName('Case','Collections')<> null ? UtilityCRMService.getRecordTypeBySobjAndDevName('Case','Collections').id : null;
            //ALM 1500 - Changes to filter by case type as well
            Map<Id,Case> mapCases = new Map<Id,Case>([SELECT id,Type,RecordTypeId,Last_Reason_for_NonPayment__c from Case 
                                                      where Id =: casesOpen AND RecordTypeId =: rtypeId AND Type = 'Collections']);
            List<Case> listCsUpdate = new List<Case>();
            
            for(Sobject sobj : mapCases.values()){
                Case cs = (Case)sobj;
                for(Sobject sob : Trigger.new){  
                    CaseContract__c cc = (CaseContract__c) sob;        
                    if(cc.Case__c == cs.id && cc.Reason_for_Non_Payment__c <> null && cc.Case_Closed__c == false){
                        cs.Last_Reason_for_NonPayment__c = cc.Reason_for_Non_Payment__c; 
                        listCsUpdate.add(cs);             
                    }
                }  
            }
            update listCsUpdate;
            
        }   
        catch(Exception e){
            System.debug(e.getMessage());
        } 
    }
    
   public static void deleteCollectionCaseOpen(List<CaseContract__c> casesClosed){
    List<Contract_c__c> UpdateList = new List<Contract_c__c>();
    List<Id> ContractsToUpdate = new List<Id>();

    for (CaseContract__c CaseContract : casesClosed) {
        if(CaseContract.Case_Type__c == 'Collections'){
            ContractsToUpdate.add(CaseContract.Contract__c);
        }
    }

    List<Contract_c__c> listContracts = [SELECT id, Collection_Case_Open__c FROM Contract_c__c WHERE id IN :ContractsToUpdate];
    
    for(Contract_c__c d: listContracts){
        d.Collection_Case_Open__c = False; 
        UpdateList.add(d);
    }
    update UpdateList;
   }
}