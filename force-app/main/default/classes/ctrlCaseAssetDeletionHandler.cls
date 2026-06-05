/**************************************************
*Created By : Infosys Limited
*Created Date : May 08,2014
*Description : This class is called by Delete Contracts button on the Case record Contracts related List
*              which deletes the Case Contracts and related Case Assets on the case record.
**************************************************/

global without sharing class ctrlCaseAssetDeletionHandler{

  webservice static string deleteCaseAssets(List<String> CaseContracts){ 
  SET<String> CasesToQuery = new SET<String>(); 
  SET<String> caseContractsToDelete=new SET<String>();
  SET<String> ContractsToDelete=new SET<String>();
  List<CaseContract__c> caseContrctsToDelete = new List<CaseContract__c>();
  for(CaseContract__c cc :[SELECT id,Case__c,Contract__c,Case_Closed__c from CaseContract__c where Id  IN :CaseContracts]){   
   if(cc.Case_Closed__c == TRUE){
   	return 'Cannot Delete CaseContracts from a Closed Case';
   }
   CasesToQuery.add(cc.case__c);
   ContractsToDelete.add(cc.Contract__c);
   caseContractsToDelete.add(cc.id);
  }  
   List<CaseAssets__c> listCaseAssetToDelete = [SELECT Asset__c from CaseAssets__c where Case__c In :CasesToQuery 
                   And Asset__c IN :[SELECT id,Contract_Number__c from Asset__c where Contract_Number__c IN: ContractsToDelete]];
    delete listCaseAssetToDelete ;
    List<CaseContract__c> listcaseContrcts = [SELECT Id from CaseContract__c where Id IN :caseContractsToDelete];     
    delete listcaseContrcts;
    return 'Contracts Successfully Removed From Case';
  }
  webservice static string setContractsToPaymentMade(List<String> CaseContracts){
  SET<String> CasesToQuery = new SET<String>(); 
  SET<String> ContractsToQuery = new SET<String>();
    
  for(CaseContract__c cc :[SELECT id,Case__c,Contract__c,Case_Closed__c from CaseContract__c where Id  IN :CaseContracts]){   
   if(cc.Case_Closed__c == TRUE){
   	return 'Cannot Record Payments from a Closed Case';
  }
  CasesToQuery.add(cc.case__c);
  ContractsToQuery.add(cc.Contract__c);
  }  
  List<Contract_c__c> ContractsToUpdate = [SELECT Id, Reportable_Collection_Status__c from Contract_c__c where Id IN :ContractsToQuery];     
  for(Contract_c__c c:ContractsToUpdate){
  	c.Reportable_Collection_Status__c = FPD_CommonConstants.PAYMENT_SCHEDULE_STS;
  }
   
   update ContractsToUpdate;
   return 'Contracts Successfully Removed From Case';
  }
}