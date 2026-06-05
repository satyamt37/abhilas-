public class AddActiveContracts {

    public String error{get;set;}  
    public ID caseId{get;set;}
    List<Contract_c__c> contractList = new List<Contract_c__c>();
    List<CaseContract__c> caseContractsToInsert = new List<CaseContract__c>();
    Case currentCase = new Case();
    
    public AddActiveContracts(ApexPages.StandardController controller) {
    }
    
    public pagereference init(){        
        caseId = ApexPages.currentPage().getParameters().get('caseId');
        if (caseId != null){
            try{
                currentCase = [select Id, isClosed, Type, RecordTypeId, AccountId, CaseNumber from Case where Id =: caseId];
                
                if(currentCase.isClosed == TRUE){
                    error = system.label.CaseContract_Insert_Error;
                    ApexPages.addMessage(new ApexPages.message(ApexPages.Severity.ERROR, error));
                    return null;
                }
                
                if(currentCase.type == 'Repossession' || currentCase.type == 'Default' || currentCase.type == 'Reservation of Rights'){
                    return getActiveContracts(); 
                }
                else{
                    String errorMessage = 'This feature is available for case type Repossession and Default only.';
                    ApexPages.addMessage(new ApexPages.message(ApexPages.Severity.ERROR, errorMessage));
                    return null;
                }
                                
            }
            catch (QueryException e){
                error=system.label.Case_Contract_Technical_Error;
                ApexPages.addMessage(new ApexPages.message(ApexPages.Severity.ERROR, error));
                System.debug('*********Exception: '+e.getCause() + ' Line No: '+e.getLineNumber() + ' Trace: '+e.getStackTraceString() + ' Name: '+e.getTypeName());
                return null;
            }
        }
        else{ 
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.FATAL, system.label.Case_Error));
            return null;
        }
    }
    
    public pagereference getActiveContracts(){
        try{
	        if (caseId != null && currentCase.AccountId != null){ 
	            
	            List<Id> contractIds= new List<Id>(); 
	            for(CaseContract__c cc : [SELECT Contract__c from CaseContract__c where Case__c =:caseId]){
	                contractIds.add(cc.Contract__c);
	            }
	            
	            contractList = [Select Id, Repo_Case_Open__c, Default_Case_Open__c, Legal_Case_Open__c, Name, Account__r.Name,Contract_Status__c, RecordTypeId, Contract_Type__c,Default_Flag__c, Next_Due_Date__c, Balance_Remaining__c, 
	                            Active_Assets__c, Repo_Flag__c, Total_Past_Due__c,Past_Due_Total__c, Mod_Flag__c, Collection_Case_Open__c,Reportable_Collection_Status__c from Contract_c__c where Id NOT IN :contractIds AND Account__c =:currentCase.AccountId AND Active_Assets__c != null AND Active_Assets__c > 0];
	                            
	            system.debug('*******contractList: '+contractList);
	            if(contractList != null && contractList.size() > 0){
	                return saveCasContracts();
	            }    
	            else{
	                ApexPages.addMessage(new ApexPages.message(ApexPages.Severity.ERROR, 'No Contract Available'));
	            }           
	        }
	        return null;  
        }
        catch(Exception e){
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.FATAL, system.label.Case_Error));
            return null;
        }    
    }
    
    public pagereference saveCasContracts(){
        try{
	        RecordType caseCCRt = [SELECT Id FROM RecordType WHERE DeveloperName = 'Case_Contracts'].get(0);
	        
	        for(Contract_c__c contractObj: contractList){
	            CaseContract__c caseContract = new CaseContract__c();
	            caseContract.Contract__c = contractObj.Id;                    
		        caseContract.Case__c = caseId;
		        caseContract.Active_Assets__c = contractObj.Active_Assets__c;
		        caseContract.Next_Due_Date__c = contractObj.Next_Due_Date__c;
		        caseContract.Balance_Remaining__c = contractObj.Balance_Remaining__c;
		        caseContract.Total_Past_Due_Amount__c = contractObj.Past_Due_Total__c;
		        caseContract.Unique_Number__c = String.valueOf(caseContract.Contract__c)+String.valueOf(caseContract.Case__c);
		        caseContract.RecordTypeId = caseCCRt.id;
		        caseContractsToInsert.add(caseContract);
	        }
	        
	        if(caseContractsToInsert != null && caseContractsToInsert.size() > 0){
	            insert caseContractsToInsert;
	        }
	        system.debug('redirecting to new page : '+caseId);
	        return new PageReference('/'+ caseId);
        }
        catch (QueryException e){
            ApexPages.addMessage(new ApexPages.message(ApexPages.Severity.ERROR, system.label.Case_Contract_Technical_Error));
            System.debug('*********Exception: '+e.getCause() + ' Line No: '+e.getLineNumber() + ' Trace: '+e.getStackTraceString() + ' Name: '+e.getTypeName());
            return null;
        }   
   
    }
}