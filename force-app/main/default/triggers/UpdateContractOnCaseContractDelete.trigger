trigger UpdateContractOnCaseContractDelete on CaseContract__c (before insert, before update, before delete) {
    if(UtilityCRMService.isTriggerEnabled('UpdateContractOnCaseContractDelete')){
      return;
    }
    Boolean closed = FALSE;
     if(Trigger.isInsert){    
    //SET<String> CasesOpen = new SET<String>();
        for(CaseContract__c cc:Trigger.new){
            if(cc.Enforce_Validation_Rules__c == true && cc.Case_Closed__c == TRUE){
                //closed=TRUE;    
                cc.addError('Cannot Add, Edit, or Delete Case Contracts on a Closed Case');
            }
            /*else{
                CasesOpen.add(cc.Case__c);
            }*/
        }
        
        /*if(!CasesOpen.isEmpty()){
         //To Populate Reason For non Payment on Collection Cases  
           new CaseContractHandler().updateCaseReason(CasesOpen); 
        }*/
    }
    
    
    if(Trigger.isUpdate){    
       SET<String> CasesOpen = new SET<String>();
        for(CaseContract__c cc:Trigger.new){
            CaseContract__c oldCaseContract = Trigger.oldmap.get(cc.Id);
         if(cc.Enforce_Validation_Rules__c == true && cc.Case_Closed__c == TRUE){
           closed=TRUE;               
           if(oldCaseContract.Current_Contract__c == cc.Current_Contract__c && cc.Case_Type__c != 'Collections'){
             cc.addError('Cannot Add, Edit, or Delete Case Contracts on a Closed Case');
           }
         }
         else if(oldCaseContract.Reason_for_Non_Payment__c != cc.Reason_for_Non_Payment__c){
           CasesOpen.add(cc.Case__c);
         }           
       }
        if(!CasesOpen.isEmpty()){
        //To Populate Reason For non Payment on Collection Cases
          new CaseContractHandler().updateCaseReason(CasesOpen); 
        }      
    }
    if(Trigger.isDelete){
        System.debug('I am in Delete ...1');
        for(CaseContract__c cc:System.Trigger.old){
            if(cc.Enforce_Validation_Rules__c == true && cc.Case_Closed__c == TRUE){
                closed=TRUE;
                cc.addError('Cannot Add, Edit, or Delete Case Contracts on a Closed Case');
            }
        }
    }

    List<Id> ContractsToUpdate = new List<Id>{};
    //   List<Id> CasesToQuery = new List<Id>{};
    List<Contract_c__c> UpdateList = new List<Contract_c__c>();
    //SP ALM3085
    Set<Contract_c__c> UpdateSet = new Set<Contract_c__c>();
    RecordType rt = [SELECT Id FROM RecordType Where DeveloperName = 'Collections'].get(0);

    if(closed == FALSE){

        if(Trigger.isInsert){
            List<Id> CasesToQuery = new List<Id>();
            for (CaseContract__c CaseContract : System.Trigger.new) {
                // First, check for records meeting criteria 
                ContractsToUpdate.add(CaseContract.Contract__c);
                CasesToQuery.add(CaseContract.Case__c);
            }

            Case[] cases = [SELECT Id, Type, Status, RecordTypeId, IsClosed FROM Case WHERE Id IN :CasesToQuery];
            Contract_c__c[] contracts = [SELECT Id, Mod_Flag__c, default_Flag__c,Repo_Case_Open__c, Default_Case_Open__c, Legal__c,Legal_Case_Open__c,Repossession__c FROM Contract_c__c WHERE Id IN :ContractsToUpdate];

            for(Case c: cases){
                for(Contract_c__c d: contracts){
                    if (c.Type == 'Repossession' && c.IsClosed == FALSE){
                        //d.Repo_Case_Open__c=TRUE;
                        d.Repossession__c = TRUE;
                    }

                    if (c.Type == 'Legal Action' && c.IsClosed == FALSE){
                        d.Legal_Case_Open__c=TRUE;
                       // d.Legal__c=TRUE;
                    }
                    if(c.Type == 'Default' && c.IsClosed == FALSE){
                        //d.Default_Case_Open__c = TRUE;
                        d.default_Flag__c = TRUE;  
                    }
                    if(c.Type == 'Contract Modification' && c.IsClosed == FALSE){
                        d.Mod_Flag__c = TRUE;   
                    }
                    //SP ALM3085
                    UpdateSet.add(d);
                }
            }
            //SP ALM3085
            UpdateList.addAll(UpdateSet);
            update UpdateList;
        }

        if(Trigger.isDelete){
          //To uncheck the Collection Case Open checkbox
          CaseContractHandler.deleteCollectionCaseOpen(Trigger.old);
          
            System.debug('I am in Delete ...2');
            List<Id> CasesToQuery = new List<Id>();
            for (CaseContract__c CaseContract : System.Trigger.old) {
                // First, check for records meeting criteria 
                ContractsToUpdate.add(CaseContract.Contract__c);
                CasesToQuery.add(CaseContract.Case__c);
            }
            System.debug('ContractsToUpdate:'+ContractsToUpdate);
            System.debug('CasesToQuery:'+CasesToQuery);
            Case[] cases = [SELECT Id, Type, Status, RecordTypeId, IsClosed FROM Case WHERE Id IN :CasesToQuery];
            Contract_c__c[] contracts = [SELECT Id,Mod_Flag__c,Repo_Case_Open__c,Legal_Case_Open__c,Default_Case_Open__c,Repo_Flag__c, Default_Flag__c,Legal__c,Repossession__c FROM Contract_c__c WHERE Id IN :ContractsToUpdate];
           
            // Added By Ankit Gupta(ankit_gupta51@infosys.com) 
            // To delete the related Case Asset records when a Case Contract is deleted for the Case
            List<CaseAssets__c> listCaseAssetToDelete = [SELECT Asset__c from CaseAssets__c where Case__c In :CasesToQuery And Asset__c IN : 
                [SELECT id, Contract_Number__c from Asset__c where Contract_Number__c IN: ContractsToUpdate]];
            delete listCaseAssetToDelete ;

            for(Case c: cases){
                for(Contract_c__c d: contracts){
                    if (c.Type == 'Repossession' && c.IsClosed == FALSE){
                       // d.Repo_Flag__c=False;
                       // d.Repo_Case_Open__c=FALSE;
                        d.Repossession__c = FALSE;
                    }
                    if (c.Type == 'Legal Action' && c.IsClosed == FALSE){
                      // d.Legal__c=False;
                        d.Legal_Case_Open__c=FALSE;
                    }
                    if (c.Type == 'Default' && c.IsClosed == FALSE){
                        d.Default_Flag__c=False;
                        d.Default_Case_Open__c = FALSE; 
                    }
                    if(c.Type == 'Contract Modification' && c.IsClosed == FALSE){
                        d.Mod_Flag__c = FALSE;   
                    }
                    //SP ALM3085
                    UpdateSet.add(d);
                }
            }
            //SP ALM3085
            UpdateList.addAll(UpdateSet);
            update UpdateList;
        }
    }
}