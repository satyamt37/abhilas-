public class KCP_TriggerHandler {

    public void updateLFMdate(list<KCP_Activities__c> kcpList) {
        
        list<Id>caseIDList = new list <Id>();
        list<Id>contractIDList = new list <Id>();
        for (KCP_Activities__c kcp :kcpList){
            caseIDList.add(kcp.Case__c);
        }
        map<Id, Case> caseMap = new map<Id, Case>([select Id, Last_Payment_Relief_Modification__c, accountId,
                                (select name, Contract__c, Last_Financial_Modification_Date__c from CaseContracts__r) 
                                from Case where Id in: caseIDList]);
        
        map<Id, Date> accountMap = new map <Id, Date>();
        map<Id, Date> contractMap = new map <Id, Date>();
        list<contract_c__c> updateContractList = new list<Contract_c__c>();
        list<account> updateAccountList = new list<account>();
        for (KCP_Activities__c kcp: kcpList){
            Date actualCompletion = date.newinstance(kcp.Actual_Completion__c.year(), 
                                        kcp.Actual_Completion__c.month(),kcp.Actual_Completion__c.day());
            list<CaseContract__c> caseContractList = caseMap.get(kcp.case__c).CaseContracts__r;
            system.debug('case contract size = '+ caseContractList.size());
            for (CaseContract__c cc: caseContractList){
                cc.Last_Financial_Modification_Date__c = actualCompletion;
                contractMap.put(cc.Contract__c, actualCompletion);
            }
            accountMap.put(caseMap.get(kcp.case__c).accountId, actualCompletion);
        }
        system.debug('keyset size = ' + contractMap.keySet().size());
        list<Contract_c__c> contractList = [select id, name, Last_Financial_Modification_Date__c from contract_c__c where id IN: contractMap.keyset()];
        system.debug('contractList size = ' + contractList.size());
        for (contract_c__c contract: contractList){
            contract.Last_Financial_Modification_Date__c = contractMap.get(contract.Id);
            updateContractList.add(contract);
        }
        list<Account> accountList = [select id, Last_Financial_Modification_Date__c from Account where id IN: accountMap.keyset()];
        for (Account a: accountList){
            a.Last_Financial_Modification_Date__c = accountMap.get(a.Id);
            updateAccountList.add(a);
        }
        update updateContractList;
        update updateAccountList;
        
    }
    //ALM 2462 : Insert Enforcement_Gate_Review records based on KcpActual_Completiondate
    Public void CreateEnforcementRec(list<KCP_Activities__c> kcpList){
         list<KCP_Activities__c >kcpActlst= new list <KCP_Activities__c >();
         List<Id>caseidlst = new List<Id>();
         List<Enforcement_Gate_Review__c > enlst = new List<Enforcement_Gate_Review__c>();
         for (KCP_Activities__c kcp :kcpList){
               caseidlst.add(kcp.Case__c);
               
                if(kcp.KCP_Activity_Name__c == 'Enforcement Transmittal to OC --- Enforcement Application' &&
                     kcp.Actual_Completion__c != Null){
                  kcpActlst.add(kcp);
             }  
        }
        List<Case> cslst = new List<Case>([select id, (select id, name, Actual_Completion__c, KCP_Activity_Name__c from KCP_Activities__r) from Case
                                             where Id In:caseidlst AND Recordtype.name='Legal Department']);
         if(cslst .size()>0){
         if(kcpActlst.size()>0) {
          
          for(Integer i = 0; i < 3; i++){
             for(KCP_Activities__c kcpAct: kcpActlst){
                    Enforcement_Gate_Review__c en = new Enforcement_Gate_Review__c();
                    en.Name= kcpAct.Name;
                    if(i==0){
                    en.Stage_Date__c = kcpAct.Actual_Completion__c.addMonths(6);
                    }
                    else if(i==1){
                     en.Stage_Date__c = kcpAct.Actual_Completion__c.addMonths(18);
                    }
                    else if(i==2){
                    en.Stage_Date__c = kcpAct.Actual_Completion__c.addMonths(24);
                    }
                    enlst.add(en);
              }
           }
         }
        }
         if(enlst.size()>0){  
           insert  enlst; 
         }
                                                    
    }  
}