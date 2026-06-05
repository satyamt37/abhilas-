global without sharing class DetachCaseConHandler {
    
    
    
    webservice static string detachContracts(List<String> CaseContracts){
    String retVal='success';
    List<CaseContract__c> caseContrctsToDelete = new List<CaseContract__c>();
    List<String> caseContrctsNotToDelete = new List<String>();
    
    String accountId; 
    for(CaseContract__c cc :[SELECT id,Contract__r.Account__c,Contract__r.Name,Contract_Scheduled_Payment_Date__c from CaseContract__c where Id  IN :CaseContracts])
    {   
        if(cc.Contract_Scheduled_Payment_Date__c > System.today()){
            caseContrctsNotToDelete.add(cc.Contract__r.Name);
        }
        else{
        caseContrctsToDelete.add(cc);
        accountId = cc.Contract__r.Account__c;
        }
    }
    delete caseContrctsToDelete;
    
    
            
    if(caseContrctsNotToDelete.size() > 0){
        String msg = 'Following contracts have a scheduled payment date, you have to clear Scheduled payment date to delete';
        retVal = msg + String.valueOf(caseContrctsNotToDelete);
    }

    return retVal;
}

webservice static string clearSchedulePayment(List<String> CaseContracts,String casId,String accId){
    String retVal='success';
    List<Id> contrs = new List<Id>();
    List<String> contractnamesList;
    for(CaseContract__c cc :[SELECT Contract__c from CaseContract__c where Id  IN :CaseContracts]){   
            contrs.add(cc.Contract__c);
    }
    
    List<Contract_c__c> contractsToUpdate = new List<Contract_c__c>();
    contractnamesList = new List<String>();
    for(Contract_c__c c :[SELECT id,Name,Scheduled_Payment_Date__c from Contract_c__c where Id  IN :contrs]){   
            c.Scheduled_Payment_Date__c = null;
             contractnamesList.add(c.Name);
            contractsToUpdate.add(c);
    }
    
    update contractsToUpdate;
    PublicNoteControler pbcontroller = new PublicNoteControler(); 
    pbcontroller.addPublicNotes(casId,accId,contractnamesList);
    return retVal;
}

}