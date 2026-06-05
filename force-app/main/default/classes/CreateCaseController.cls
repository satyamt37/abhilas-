public class CreateCaseController {
    
    public string collCaseRecordType;
    public string accId;
    public string caseId;
    public List<CaseContract__c> caseContractToInsert = new List<CaseContract__c>();
    public boolean showError{get;set;}
    Case caseObj = new Case();
    
    
    public CreateCaseController(){
        showError = false;
    }
    
    public pagereference getData(){

        List<RecordType> recordTypeList = new List<RecordType>();
        recordTypeList = [SELECT Id FROM RecordType WHERE SObjectType ='Case' AND Name ='Collections'];
        if(recordTypeList != null && recordTypeList.size() > 0){
            collCaseRecordType = recordTypeList[0].id;
            system.debug('********collCaseRecordType: '+collCaseRecordType);
        }
        
        if(apexPages.currentPage().getParameters() != null && ApexPages.currentPage().getParameters().get('accid') != null)
            accId = ApexPages.currentPage().getParameters().get('accid');
        system.debug('************accId: '+accId);    
        
        try{
	        checkForOpenCase();
	        
	        if(caseId != null && caseId != '')
	            return new pagereference('/'+caseId); 
	        return null;           
        }
        Catch(Exception e){
            system.debug('********Exception: '+e.getMessage());
            return null;   
        }           
        
    }
    
    public void checkForOpenCase(){
        List<case> caseList = new List<case>();
        caseList = [select id,CaseNumber from case where type = 'Collections' and Status = 'Open' and RecordTypeId =: collCaseRecordType and AccountId = :accId];
        
        //already linkd to open collection case
        system.debug('***********caseList: '+caseList.size());
        if(caseList != null && caseList.size() > 0){
            showError(caseList[0].CaseNumber);
        }
                       
        system.debug('*********showError: '+showError);
        if(!showError)
            insertCase(); 
    }
    
    
    public void insertCase(){
        try{
	        caseObj = new Case();
	        caseObj.RecordTypeId = collCaseRecordType;
	        caseObj.AccountId = accId;
	        caseObj.type = 'Collections';
	        caseObj.Status = 'Open';
	        insert caseObj;
	        caseId = caseObj.Id;
	        system.debug('*********caseId: '+caseId);
	        linkContracts();
        }
        catch(Exception e){
            system.debug('********Exception: '+e.getMessage());
        }
    }
    
    
    public void showError(string CaseNumber){
        showError = true;
        //String error = system.label.Contract_Already_Added + ' ' + caseContract.case__r.CaseNumber;
        String error = 'One or more Contracts already has an open Collections Case. Only One Collections Case may be open on a Contract at a time. Case Number: '+ CaseNumber;
        ApexPages.addMessage(new ApexPages.message(ApexPages.severity.ERROR, error));
    }
    
    
    public void linkContracts(){
        List<Contract_c__c> conList = new List<Contract_c__c>();
        List<Contract_c__c> updateConList = new List<Contract_c__c>();
        
        conList = [select id,Reportable_Collection_Status__c,Active_Assets__c,Next_Due_Date__c,Balance_Remaining__c,Past_Due_Total__c,Collection_Case_Open__c 
                   from Contract_c__c where Account__c = :accId and Reportable_Collection_Status__c = 'Past Due' and Active_Assets__c > 0];
        system.debug('*********conList.size: '+conList.size());    
        
        RecordType collectionCCRt = [SELECT Id FROM RecordType WHERE DeveloperName = 'Collection_Contracts'].get(0);       
        
        for(Contract_c__c con:conList){
            //link Contract to case
            CaseContract__c caseContractObj = new CaseContract__c();
            caseContractObj.Contract__c = con.Id; 
            caseContractObj.Case__c = caseId;                   
            caseContractObj.Active_Assets__c = con.Active_Assets__c;
            caseContractObj.Next_Due_Date__c = con.Next_Due_Date__c;
            caseContractObj.Balance_Remaining__c = con.Balance_Remaining__c;
            caseContractObj.Total_Past_Due_Amount__c = con.Past_Due_Total__c;
            caseContractObj.Unique_Number__c = String.valueOf(caseContractObj.Contract__c)+String.valueOf(caseContractObj.Case__c);
            //caseContractObj.Contract_CollectionStatus__c = con.Reportable_Collection_Status__c;
            caseContractObj.RecordTypeId = collectionCCRt.id;
            caseContractToInsert.add(caseContractObj);
            
            system.debug('*******con.Collection_Case_Open__c: '+con.Collection_Case_Open__c);
            if(!con.Collection_Case_Open__c){
                con.Collection_Case_Open__c = true;
                updateConList.add(con);
            }
        }
        
        try{
	        system.debug('*********caseContractToInsert size: '+caseContractToInsert.size());
	        if(caseContractToInsert != null && caseContractToInsert.size() > 0){ 
		        insert caseContractToInsert;
		    } 
		    
		    system.debug('*********updateConList size: '+updateConList.size());
	        if(updateConList != null && updateConList.size() > 0){ 
	            update updateConList;
	        }   
        }
        catch(Exception e){
            system.debug('********Exception: '+e.getMessage());
        }        
    }
    
}