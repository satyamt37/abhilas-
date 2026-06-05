public with sharing class CreditDecisionHandler{
    private static boolean run=true;
    public static boolean runOnce(){
        if(run){
            run=false;
            return true;
        }else{
            return run;
        }
    }
    public static void updateApprovalLevel(List<Credit_Decision__c> creditDecisionList,String event){
    Set<Id> creditAppIds = new Set<Id>();
    for(Credit_Decision__c creditdecision : creditDecisionList){
      creditAppIds.add(creditdecision.Credit_App__c);
        
    }
    
    List <Credit_App__c> credit = new List<Credit_App__c> ();
    List<Case> caseList = new List<Case>();
    List<Credit_Decision__c> creditDecisionListToUpdate = new List<Credit_Decision__c>();
    
    
    Map<Id, List<Case>> creditAppCasesMap = new Map<Id, List<Case>>();
    Map<Id,Credit_App__c> creditAppMap = new Map<Id,Credit_App__c> ([ select id,(select id,Approval_Level__c from Credit_Decision__r) from Credit_App__c where id in :creditAppIds ]); 
    system.debug('*******creditAppIds: '+creditAppIds);
    caseList = [select id,Credit_App__c,(select id,KCP_Activity_Name__c,Actual_Start__c,Actual_Completion__c from KCP_Activities__r) from Case where Credit_App__c in :creditAppIds and Type in ('Credit Application','Credit Rehash') WITH USER_MODE];
    system.debug('*******Size of case list: '+caseList.size());
        for(Case caseObj: caseList){
        
        if(creditAppCasesMap.get(caseObj.Credit_App__c) == null){
            system.debug('Inside case list = null');
            List<case> childcaseList = new List<case>();
            childcaseList.add(caseObj);
            creditAppCasesMap.put(caseObj.Credit_App__c,childcaseList);
        }
        else{
            system.debug('Inside case list != null');
            creditAppCasesMap.get(caseObj.Credit_App__c).add(caseObj);
        }
    }
    
    
    Map<id, Integer> countOfDecision = new   Map<id, Integer>();  
    credit = [select id,(select id from Credit_Decision__r) from Credit_App__c where id in :creditAppIds WITH USER_MODE];
     for(Credit_App__c creditApp: credit){
        Integer count = 0;
        //Add +1 to the count as it is before trigger
        if(event.equals('insert')){
            count = creditApp.Credit_Decision__r.size() + 1;  
        }else {
            count = creditApp.Credit_Decision__r.size();
        }
        
        system.debug('Number of credit Decisions '+count);
        countOfDecision.put(creditApp.id,count);  
     }
    
    for(Credit_Decision__c creditdecision : creditDecisionList){
        
        system.debug('countOfDecision.get(creditdecision.Credit_App__c)-->'+countOfDecision.get(creditdecision.Credit_App__c));
        if ( (countOfDecision.get(creditdecision.Credit_App__c)==1)&&(creditAppCasesMap.get(creditdecision.Credit_App__c) == null) && creditdecision.FE_Auto_Decision__c ){
            System.debug('IF [Count of Decisions] = 1 AND [Count of Credit Cases] = 0 AND [FE Auto Decision Flag] for the Credit Decision IS CHECKED THEN Approval Level = "Auto Approval" ');
            creditdecision.Approval_Level__c='Auto Approval';
        }
        else if (creditdecision.FE_Auto_Decision__c && countOfDecision.get(creditdecision.Credit_App__c)==1 && creditAppCasesMap.get(creditdecision.Credit_App__c) != null && creditAppCasesMap.get(creditdecision.Credit_App__c).size()==0){
           system.debug('Auto Approval with size = 0');
           creditdecision.Approval_Level__c='Auto Approval';
        }
        
        else if (countOfDecision.get(creditdecision.Credit_App__c)>1 && creditAppCasesMap.get(creditdecision.Credit_App__c) == null) {
           system.debug('ELSE IF [Count of Decisions] > 1 AND [Count of Credit Cases] = 0 THEN Approval Level = "Auto Approval Rehash"'); 
            creditdecision.Approval_Level__c='Auto Approval Rehash';
        }
        
        else if(creditAppCasesMap.get(creditdecision.Credit_App__c) != null && creditAppCasesMap.get(creditdecision.Credit_App__c).size()==1){
            for(KCP_Activities__C kcpActivity : (creditAppCasesMap.get(creditdecision.Credit_App__c))[0].KCP_Activities__r){
                if(kcpActivity.KCP_Activity_Name__c == 'Risk Management Review') {
                    if(kcpActivity.Actual_Start__c == null){
                        system.debug('ELSE IF [Count of Credit Cases] = 1 AND [Risk Management Review KCP Activity Completion is null] THEN Approval Level = "Local Approval"'); 
                        creditdecision.Approval_Level__c='Local Approval';
                    }
                    else if(kcpActivity.Actual_Start__c != null){
                        system.debug('ELSE IF [Count of Credit Cases] = 1 AND [Risk Management Review KCP Activity Completed Date is not null] THEN Approval Level = "Risk Management Approval"');
                        creditdecision.Approval_Level__c='Risk Management Approval';
                    }
                }
            }
        }
        
        else if(creditAppCasesMap.get(creditdecision.Credit_App__c) != null && creditAppCasesMap.get(creditdecision.Credit_App__c).size()>1){
            Boolean flag=false;
            for(Case creditCase:creditAppCasesMap.get(creditdecision.Credit_App__c)){
                for(KCP_Activities__C kcpActivity :creditCase.KCP_Activities__r){
                    if(kcpActivity.KCP_Activity_Name__c == 'Risk Management Review'){
                        if(kcpActivity.Actual_Start__c == null){
                            system.debug('ELSE IF [Count of Credit Cases] > 1 AND [Risk Management Review KCP Activity Completion] for Case is null THEN Approval Level = "Local Approval Rehash"'); 
                            creditdecision.Approval_Level__c='Local Approval Rehash';
                        }
                        else if(kcpActivity.Actual_Start__c != null){
                            system.debug('ELSE IF [Count of Credit Cases] > 1 AND [Risk Management Review KCP Activity Completed Date is not null] THEN Approval Level = "Risk Management Approval Rehash"'); 
                            creditdecision.Approval_Level__c='Risk Management Approval Rehash';
                            flag=true;
                            break;
                        }
                    }
                }
                if(flag)
                    break;
            }
        }
        else if(creditdecision.Approval_Level__c != null && creditdecision.Finance_Type__c == 'Commercial Account'){
        	system.debug('approval level set by TSYS already');
        	break;
        }
        else {
            creditdecision.Approval_Level__c = null;
        }
        //Get the id of the Current Credit Decision's Credit App.
        Id creditAppIdOfCurrentDecision = creditdecision.Credit_App__c;
        
        for(Credit_Decision__c cd: creditAppMap.get(creditAppIdOfCurrentDecision).Credit_Decision__r){
            cd.Approval_Level__c = creditdecision.Approval_Level__c;
            creditDecisionListToUpdate.add(cd);
        }
    }
    if(event.equals('insert') && Schema.sObjectType.Credit_Decision__c.isUpdateable()){
        update creditDecisionListToUpdate;
    }    
   }
}