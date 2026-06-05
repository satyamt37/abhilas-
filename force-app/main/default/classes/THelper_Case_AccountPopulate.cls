public with sharing class THelper_Case_AccountPopulate implements TriggerAction.BeforeUpdate , TriggerAction.BeforeInsert{
  //before insert, before update
    /*****************************************************************************************************
 *  Description: THelper_Case_AccountPopulate
 *  Created By: Alejandro Saenz 09/19/2022 
 *  Revision Log:
 *******************************************************************************************************/
   
public void beforeUpdate(List<SObject> newList, List<SObject> oldList)
{
      accountpopulate((List<Case>) newList);
}

public void beforeInsert(List<SObject> newList)
{
      accountpopulate((List<Case>) newList);
}
 
 
    public void AccountPopulate(List<Case> caseList) {

        for(Case cas : caseList){
                if(cas.Contract_AccountId__c != '' && cas.AccountId == null){
                cas.AccountId =  cas.Contract_AccountId__c;
                System.debug('cas. formula :::: '+cas.Contract_AccountId__c);
                //System.debug('cas.Contract__r.Account :::: '+cas.Contract__r.Account);
            }
        }    
    }

}