/*********************************************
*Created By : Infosys Limited
*Created Date : June 30,2014
*Description : To update the Account Lookup field on Subordination record
*              with Credit App Customer Name,if null then populate with Account field of Contract     
/**********************************************/

trigger SubordinationTrigger on Subordination__c (after insert,before update) {
   if(UtilityCRMService.isTriggerEnabled('SubordinationTrigger')){
      return;
   }
   List<Subordination__c> subList = new List<Subordination__c>();
   SET<String> setCreditApp = new SET<String>();
   SET<String> setContract = new SET<String>();
   for(Subordination__c sub : trigger.new){
      setCreditApp.add(sub.Credit_App__c);
      setContract.add(sub.Contract__c);  
   }

   Map<Id,Credit_App__c> mapCrdtApp = new Map<Id,Credit_App__c>([SELECT Id,Name,Customer_Name__c from Credit_App__c where Id =:setCreditApp]);
   Map<Id,Contract_c__c> mapCntrct = new Map<Id,Contract_c__c>([SELECT Id,Name,Account__c from Contract_c__c where Id =:setContract]);
   
      
    // ON INSERT OF SUBORDINATION RECORDS
    if(trigger.isInsert == true ){   
      for(Subordination__c sub : trigger.new){
        Subordination__c subTemp = new Subordination__c();
        subTemp.id = sub.id; 
        if(sub.Credit_App__c <> null){
          if(mapCrdtApp.get(sub.Credit_App__c).Customer_Name__c <>null){
             subTemp.Account__c = mapCrdtApp.get(sub.Credit_App__c).Customer_Name__c ;
          }
       }
       else if(sub.Contract__c <> null){
            if(mapCntrct.get(sub.Contract__c).Account__c<>null){ 
              subTemp.Account__c = mapCntrct.get(sub.Contract__c).Account__c;
            }  
       }         
       subList.add(subTemp);       
      }    
    if(subList.size()<> 0){
      update subList;
    }
   }
   
   //ON UPDATE OF SUBORDINATION RECORDS
   if(trigger.isUpdate == true && subList.isEmpty()){    
      for(Subordination__c sub : trigger.new){           
        if(sub.Credit_App__c <> null){
          if(mapCrdtApp.get(sub.Credit_App__c).Customer_Name__c <>null){
             sub.Account__c = mapCrdtApp.get(sub.Credit_App__c).Customer_Name__c ;
          }
       }  
        else if(sub.Contract__c <> null){
            if(mapCntrct.get(sub.Contract__c).Account__c<>null){ 
              sub.Account__c = mapCntrct.get(sub.Contract__c).Account__c;
            }  
          } 
                             
      }
   }
}