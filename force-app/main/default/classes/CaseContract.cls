public with sharing class CaseContract {
    
    //Generic variables declaration
    public static String sortExpression {get; set;}
    public static String sortDirection {get; set;}
    public String sortExp {get; set;}
    public String sortDir {get; set;} 
    //public List<InnerWrapper> innerWrprSort{get;set;}
    
    public String error{get;set;}  
    public ID caseId{get;set;}
    public CaseContract__c newCaseContract {get; set;}
    public Case currentCase {get; set;}
    public ID collectionsCCRecordType {get; set;}
    public ID ccRecordType {get;set;}
    public ID collCaseRecordtype {get;set;}
    
    public transient list<Contract_c__c> contractList = new List<Contract_c__c>();
    public list<Contract_c__c> selectedContractList = new List<Contract_c__c>();
    //public List<contractwrapper> conList = new List<contractwrapper>();//mudugkk USALM_54685
    public String mySearch {get; set;}
    public List<Contract_c__c> contractsSearch {get; set;}
    
    static final integer list_size=10; //sets the page size or number of rows
    integer total_size=0; //used to show user the total size of the list
    
    //Variables for active Assets specific.
    public list<contractwrapper> aListActive = new list<contractwrapper>();
    integer currPageActive=1;
    public boolean selectAllActive{get;set;}
    integer totalActive=1;  
    
    //Variables for Inactive Assets specific.
    public list<contractwrapper> aListInactive = new list<contractwrapper>();
    integer currPageInactive=1;
    public boolean selectAllInactive{get;set;}
    integer totalInactive=1; 
    
    public CaseContract(ApexPages.StandardController controller) {}
    
    public void init(){
        RecordType collectionCCRt = [SELECT Id FROM RecordType WHERE DeveloperName = 'Collection_Contracts'].get(0);
        RecordType caseCCRt = [SELECT Id FROM RecordType WHERE DeveloperName = 'Case_Contracts'].get(0);
        RecordType collCaseRt = [SELECT Id FROM RecordType WHERE SObjectType ='Case' AND Name ='Collections'].get(0);
        
        collCaseRecordtype = collCaseRt.Id;
        ccRecordType = caseCCRt.Id;
        collectionsCCRecordType = collectionCCRt.Id;
        
        caseId = ApexPages.currentPage().getParameters().get('caseId').escapeHtml4();
        if (string.isNotEmpty(caseId)){
            try{
                newCaseContract = new CaseContract__c (Case__c = caseId);
                currentCase = [select Id, isClosed, Type, RecordTypeId, AccountId,Status,CaseNumber from Case where Id =: caseId WITH USER_MODE];
                system.debug('before check for mySearch value');
                if (mySearch != null){
                    contractList = [select Id, Name, Account__r.Name,Active_Assets__c, Collection_Case_Open__c,Reportable_Collection_Status__c from Contract_c__c where Account__c =: currentCase.AccountId WITH USER_MODE];  
                }
                else {
                    contractList = [select Id, Name, Account__r.Name,Active_Assets__c, Collection_Case_Open__c,Reportable_Collection_Status__c from Contract_c__c where Account__c =: currentCase.AccountId WITH USER_MODE];
                }
                queryContracts(mySearch);                
            }
            catch (QueryException e){
                error=system.label.Case_Contract_Technical_Error;
                ApexPages.addMessage(new ApexPages.message(ApexPages.Severity.ERROR, error));
                return;
            }
        }
        else{ 
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.FATAL, system.label.Case_Error));
            return;
        }
    }
    
    public void queryContracts(String ContractSearch){      
        try{  
            //conList.clear();mudugkk USALM_54685
            List<Id> caseContractIds= new List<Id>();
            Id caseId = ApexPages.currentPage().getParameters().get('caseId').escapeHtml4();
            for(CaseContract__c cc : [SELECT Contract__c from CaseContract__c where Case__c =: caseId WITH USER_MODE]){
                caseContractIds.add(cc.Contract__c);
            }
            system.debug('Account ID :::' + currentCase.AccountId);
            if(String.valueof(currentCase.get('AccountId'))!=null){    
                if (ContractSearch == null){
                    system.debug('contract search is null');
                    for(Contract_c__c c: [Select Id, Repo_Case_Open__c, Default_Case_Open__c, Legal_Case_Open__c, Name,Contract_Status__c, RecordTypeId, Contract_Type__c,Default_Flag__c, Next_Due_Date__c, Balance_Remaining__c, 
                                          Active_Assets__c, Repo_Flag__c, Total_Past_Due__c,Past_Due_Total__c, Mod_Flag__c, Collection_Case_Open__c,Reportable_Collection_Status__c from Contract_c__c where Account__c =:currentCase.AccountId AND Id NOT IN :caseContractIds WITH USER_MODE 
                                          order by Name]){
                        contractwrapper cw = new contractwrapper(c);
                        //conList.add(cw);//mudugkk USALM_54685
                        if(c.Active_Assets__c != null && c.Active_Assets__c > 0)
                            aListActive.add(cw);
                        else aListInactive.add(cw);                                                     
                                              
                                          }
                }    
                else{
                    system.debug('contract search is not null');
                    for(Contract_c__c c: [Select Id, Repo_Case_Open__c, Default_Case_Open__c, Legal_Case_Open__c, Name, Account__r.Name,Contract_Status__c, RecordTypeId, Contract_Type__c,Default_Flag__c, Next_Due_Date__c, Balance_Remaining__c, 
                                          Active_Assets__c, Repo_Flag__c, Total_Past_Due__c,Past_Due_Total__c, Mod_Flag__c, Collection_Case_Open__c,Reportable_Collection_Status__c from Contract_c__c where Account__c =:currentCase.AccountId AND name like: ContractSearch  AND Id NOT IN :caseContractIds WITH USER_MODE
                                          order by Name]){
                                              contractwrapper cw = new contractwrapper(c);
                                              // conList.add(cw);mudugkk USALM_54685
                                              if(c.Active_Assets__c != null && c.Active_Assets__c > 0)
                                                  aListActive.add(cw);
                                              else aListInactive.add(cw);                      
                                          }
                    
                }
                
                if(currentCase.isClosed == TRUE){
                    error = system.label.CaseContract_Insert_Error;
                    ApexPages.addMessage(new ApexPages.message(ApexPages.Severity.ERROR, error));
                    return;
                }
                // if(conList.isEmpty())//USALM_54685
                if(aListActive.isEmpty() && aListInactive.isEmpty())
                {
                    system.debug ('option 1');
                    error=system.label.Case_Contract_Seletcted_Contract_Added + ' ' + CurrentCase.CaseNumber;
                    ApexPages.addMessage(new ApexPages.message(ApexPages.Severity.ERROR, error));
                    return;
                }
                
                // total_size = conList.size();//USALM_54685
                totalActive = aListActive.size();
                totalInactive = aListInactive.size();
                total_size = totalActive+totalInactive;//USALM_54685
                system.debug('++MKR++ total number of contracts'+total_size);
                sortByField();
            }
            
        }
        catch(Exception e){
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.FATAL, system.label.Case_Error));
        }
        
    }
    
    public void sortByField(){
        String tmpCol = ApexPages.currentPage().getParameters().get('srtColumn');
        String tmpDir = ApexPages.currentPage().getParameters().get('srtDir');
        sortExpression = (tmpCol != NULL)? tmpCol:'TotalPastDue';
        sortDirection = (tmpDir != NULL)? tmpDir:'ASC';
        sortExp = sortExpression;
        sortDir = sortDirection;
        aListActive.sort();
        aListInactive.sort();
        //innerWrprSort.sort();
    }    
    
    public list<contractwrapper> getActiveList(){
        return generateList(currPageActive, aListActive);
    }
    
    public list<contractwrapper> getInactiveList(){
        return generateList(currPageInactive, aListInactive);
    }
    
    private list<contractwrapper> generateList(integer cp, list<contractwrapper> al){
        list<contractwrapper> listDisplay = new list<contractwrapper>();
        try{
            integer startRec = ((cp - 1) * list_size);
            integer endRec = ((cp - 1) * list_size) + list_size; 
            
            if(endRec > al.size())
                endRec = al.size();
            
            for(integer i = startRec; i < endRec; i++){
                listDisplay.add(al.get(i));
            }
            return listDisplay;
        }catch(Exception e){
            return listDisplay;
        }       
    }
    
    public PageReference SaveCaseContract(){
        PageReference pageref  = null;
        getSelected();
        list <CaseContract__c> insertList = new List<CaseContract__c>();
        list<Contract_c__c> contractsToUpdate = new list<Contract_c__c>();        
        // System.debug('================'+currentCase.RecordType.Name+'=================    1');
        if (selectedContractList.size()==0){
            ApexPages.addMessage(new ApexPages.message(ApexPages.severity.ERROR, system.label.Select_Contract));
        }
        
        else{
            try{
                Boolean collCaseOpen = FALSE;
                Boolean collCase = FALSE;
                //Boolean repoCase = FALSE;
                //Boolean defaultCase = FALSE;
                //Boolean legalCase = FALSE;
                //Boolean defFlag = FALSE;
                //Boolean legalFlag = FALSE;
                //Boolean repoFlag = FALSE;
                String caseEndofTermRecordTypeId = UtilityCRMService.getRecordTypeBySobjAndDevNameBtn('Case', 'End_of_Term'); //ANveshD ALM 2559
                for (Contract_c__c a: selectedContractList)
                {
                    CaseContract__c temp = new CaseContract__c ();
                    if(a.Collection_Case_Open__c == TRUE){
                        collCaseOpen = TRUE;
                    }
                    //AnveshD ALM:2559 Start
                    
                    list<CaseContract__c> contractList = new list<CaseContract__c> (); 
                    
                    if(currentCase.Status == 'Open' && currentCase.Type == 'Option Resolution' && currentCase.RecordTypeId == caseEndofTermRecordTypeId)
                    {
                        contractList = [SELECT Id, Case__c ,Case__r.CaseNumber,Contract__c from CaseContract__c where Contract__c = : a.id and Case__r.AccountId =:currentCase.AccountId and Case__r.Status = 'Open' and Case__r.Type = 'Option Resolution' and Case__r.RecordTypeId = : caseEndofTermRecordTypeId WITH USER_MODE];
                    }
                    
                    
                    if(contractList.size() > 0)
                    {
                        string errormsg = system.label.CaseOptionResolutionError + contractList[0].Case__r.CaseNumber; 
                        ApexPages.addMessage(new ApexPages.message(ApexPages.severity.ERROR, errormsg));
                        return null;
                    }
                    //ANveshD ALM:2559 End                       
                    
                    /*if(a.Default_Case_Open__c == True){
defFlag = TRUE;
}
if(a.Legal_Case_Open__c == True){
legalFlag = TRUE;
}
if(a.Repo_Case_Open__c == True){
repoFlag = TRUE;
}
if(currentCase.Type == 'Default'){
defaultCase = TRUE;
}
if(currentCase.Type == 'Legal Action'){
legalCase = TRUE;
}
if(currentCase.Type == 'Repossession'){
repoCase = TRUE;
}*/
                    system.debug('Case Rec ID::: ' + currentCase.RecordTypeId);
                    system.debug('Collections Rec ID::: ' + collCaseRecordtype);
                    //if(currentCase.RecordTypeId == collCaseRecordtype){
                    //ALM 1500 - Required change to verify by case type
                    if(currentCase.Type == 'Collections'){
                        temp.RecordTypeId = collectionsCCRecordType;
                        collCase = TRUE;
                        system.debug('Collection contract update b4 :::' + a.Collection_Case_Open__c);
                        a.Collection_Case_Open__c = TRUE;
                        System.debug('a:'+a);
                        contractsToUpdate.add(a);                        
                        system.debug('Collection contract update aftr:::' + a.Collection_Case_Open__c);
                    }
                    else{
                        temp.RecordTypeId  = ccRecordType; 
                    }
                    system.debug('collCaseOpen: ' + collCaseOpen + ' collcase' + collcase);
                    //|| (defFlag == TRUE && defaultCase == TRUE) || (repoFlag == TRUE && repoCase == TRUE) || (legalFlag == TRUE && legalCase == TRUE)
                    if((collCaseOpen == TRUE && collCase == TRUE)){
                        
                        system.debug ('selected contractlist = ' + selectedContractList);
                        //list<CaseContract__c> existingCases = [select Case__r.CaseNumber from CaseContract__c where Case__r.RecordType.DeveloperName = 'Collections' and Contract__c IN: selectedContractList];
                        //ALM 1500 - Required change to verify by case type
                        list<CaseContract__c> existingCases = [select Case__r.CaseNumber from CaseContract__c where Case__r.Type = 'Collections' and Contract__c IN: selectedContractList WITH USER_MODE];  
                        system.debug ('option 2');
                        system.debug ('existing Cases = ' + existingCases);
                        if (existingCases != null && existingCases.size() == 1)
                        {
                            error = system.label.Case_Contract_Seletcted_Contract_Added + ' ' + existingCases[0].Case__r.CaseNumber;
                        }
                        else{
                            error = system.label.Contract_Already_Added;
                        }
                        ApexPages.addMessage(new ApexPages.message(ApexPages.severity.ERROR, error));
                    }
                    else{
                        
                        temp.Contract__c = a.Id;                    
                        temp.Case__c = caseId;
                        temp.Active_Assets__c = a.Active_Assets__c;
                        //temp.Default_Flag__c = a.Default_Flag__c;
                        temp.Next_Due_Date__c = a.Next_Due_Date__c;
                        temp.Balance_Remaining__c = a.Balance_Remaining__c;
                        //temp.Repo_Flag__c = a.Repo_Flag__c;
                        temp.Total_Past_Due_Amount__c = a.Past_Due_Total__c;
                        //temp.Mod_Flag__c = a.Mod_Flag__c;
                        temp.Unique_Number__c = String.valueOf(temp.Contract__c)+String.valueOf(temp.Case__c);
                        //temp.Contract_CollectionStatus__c = a.Reportable_Collection_Status__c;
                        System.debug('================'+currentCase.RecordTypeId+'=================    2');
                        
                        insertList.add(temp);
                    }
                }
                
                if(!insertList.isEmpty() && insertList.size()>0){
                    system.debug('**************inserting case contract');
                    insert as user insertList;
                    system.debug('**************inserting case Contract done');
                    update as user contractsToUpdate;    
                    system.debug('**************update contracts done');                
                    pageref = new PageReference('/'+ newCaseContract.case__c);
                    pageref.setRedirect(true);
                }
            }
            catch(Exception e){
                ApexPages.addMessage(new ApexPages.message(ApexPages.Severity.ERROR, e.getMessage()));
                System.debug(e.getCause());
                System.debug(e.getLineNumber());
                System.debug(e.getStackTraceString());
                System.debug(e.getTypeName());
            }
        }
        return pageref;
    }
    
    public PageReference Cancel(){
        PageReference pageref  = null;
        pageref = new PageReference('/'+ newCaseContract.case__c);
        pageref.setRedirect(true);
        return pageref;
    }
    
    public PageReference Beginning() { 
        selectAllActive=false;
        currPageActive=1;
        return null;   
    }    
    
    public PageReference Previous() { 
        selectAllActive=false;
        currPageActive--;
        return null;   
    }    
    public PageReference Next() { 
        selectAllActive=false;
        currPageActive++;
        return null;   
    }    
    
    public PageReference End() { 
        selectAllActive=false;
        currPageActive = (totalActive/list_size) + ((math.mod(totalActive, list_size) == 0)? 0:1);
        return null;   
    }       
    
    
    public Boolean getDisablePrevious() {       
        //this will disable the previous and beginning buttons      
        return (currPageActive == 1); 
    }    
    
    public Boolean getDisableNext() { //this will disable the next and end buttons      
        return ((currPageActive * list_size) >= totalActive); 
    }   
    
    public Integer getPageNumber() {      
        return currPageActive;   
    }    
    
    public Integer getTotalPages() {           
        return totalActive/list_size + ((math.mod(totalActive, list_size) == 0)? 0:1);
    }
    
    //Inactive list section methods.
    public PageReference BeginningIn() { 
        selectAllInactive=false;
        currPageInactive=1;
        return null;   
    }    
    
    public PageReference PreviousIn() { 
        selectAllInactive=false;
        currPageInactive--;
        return null;   
    }    
    public PageReference NextIn() { 
        selectAllInactive=false;
        currPageInactive++;
        return null;   
    }    
    
    public PageReference EndIn() { 
        selectAllInactive=false;
        currPageInactive = (totalInactive/list_size) + ((math.mod(totalInactive, list_size) == 0)? 0:1);
        return null;   
    }
    
    public PageReference executeSearch(){
        aListActive.Clear();
        aListInactive.Clear();
        if(mySearch.length()>1){
            mySearch = mySearch.trim();
            mySearch = '%' + mySearch +'%';
            queryContracts(mySearch);
            
        }
        return null;
    }       
    
    public Boolean getDisablePreviousIn() {       
        //this will disable the previous and beginning buttons      
        return (currPageInactive == 1); 
    }    
    
    public Boolean getDisableNextIn() { //this will disable the next and end buttons      
        return ((currPageInactive * list_size) >= totalInactive); 
    }   
    
    public Integer getPageNumberIn() {      
        return currPageInactive;   
    }    
    
    public Integer getTotalPagesIn() {           
        return totalInactive/list_size + ((math.mod(totalInactive, list_size) == 0)? 0:1);
    }
    
    
    
    private void getSelected(){
        selectedContractList.clear();
        /***     for(contractwrapper cwrapper: conList){
if(cwrapper.selected == true)
selectedContractList.add(cwrapper.contract);
}***/
        //USALM_54685 mudugkk start
        for(contractwrapper cwrapper: aListActive){
            if(cwrapper.selected == true)
                selectedContractList.add(cwrapper.contract);
        }
        for(contractwrapper cwrapper: aListInactive){
            if(cwrapper.selected == true)
                selectedContractList.add(cwrapper.contract);
        }//USALM_54685 mudugkk end
    }
    
    public class contractwrapper implements comparable{
        public Contract_c__c contract{get; set;}
        public Boolean selected {get; set;}       
        
        public contractwrapper(Contract_c__c con){
            contract = con;
            selected = false;           
        }
        
        public Integer compareTo(Object phw){    
            contractwrapper ph = (contractwrapper)phw;
            try{
                if(sortExpression == 'ContractName'){
                    String oldVal = (ph.contract.Name== NULL)? '0':ph.contract.Name;
                    String newVal = (contract.Name == NULL)? '0':contract.Name;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        //return 0;
                }
                if(sortExpression == 'TotalPastDue'){
                    decimal oldVal = (ph.contract.Past_Due_Total__c== NULL)? 0:ph.contract.Past_Due_Total__c;
                    decimal newVal = (contract.Past_Due_Total__c == NULL)? 0:contract.Past_Due_Total__c;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        //return ((ph.contract.Total_Past_Due__c <> NULL && contract.Total_Past_Due__c <> NULL &&  ph.contract.Total_Past_Due__c < contract.Total_Past_Due__c)? 1:-1);
                        //return 0;
                }
                /*else if(sortExpression == 'RecordType'){
String oldVal = (ph.contract.RecordTypeId == NULL)? 0:ph.contract.RecordTypeId;
String newVal = (contract.RecordTypeId == NULL)? 0:contract.RecordTypeId ;
return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
//return ((ph.contract.Total_Past_Due__c <> NULL && contract.Total_Past_Due__c <> NULL &&  ph.contract.Total_Past_Due__c < contract.Total_Past_Due__c)? 1:-1);
return 0;
}*/
                else if(sortExpression == 'ContractType'){
                    String oldVal = (ph.contract.Contract_Type__c== NULL)? 'Lease Purchase':ph.contract.Contract_Type__c;
                    String newVal = (contract.Contract_Type__c == NULL)? 'Lease Purchase':contract.Contract_Type__c ;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        //return ((ph.contract.Contract_Type__c <> NULL && contract.Contract_Type__c <> NULL &&  ph.contract.Contract_Type__c < contract.Contract_Type__c)? 1:-1);
                        //return 0;
                }
                /* else if(sortExpression == 'DefaultFlag'){
Boolean oldVal = (ph.contract.Default_Flag__c == NULL)? true:ph.contract.Default_Flag__c;
Boolean newVal = (contract.Default_Flag__c == NULL)? true:contract.Default_Flag__c ;
return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
//return ((ph.contract.Default_Flag__c <> NULL && contract.Default_Flag__c <> NULL &&  ph.contract.Default_Flag__c < contract.Default_Flag__c)? 1:-1);
return 0;
}*/
                else if(sortExpression == 'NextDueDate'){
                    Date oldVal = (ph.contract.Next_Due_Date__c == NULL)? date.newInstance(1900, 1, 31):date.valueof(ph.contract.Next_Due_Date__c);
                    Date newVal = (contract.Next_Due_Date__c == NULL)? date.newInstance(1900, 1, 31):date.valueof(contract.Next_Due_Date__c) ;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        //return ((ph.contract.Next_Due_Date__c <> NULL && contract.Next_Due_Date__c <> NULL &&  ph.contract.Next_Due_Date__c < contract.Next_Due_Date__c)? 1:-1);
                        //return 0;
                }
                else if(sortExpression == 'BalanceRemaining'){
                    Decimal oldVal = (ph.contract.Balance_Remaining__c == NULL)? 0:ph.contract.Balance_Remaining__c;
                    Decimal newVal = (contract.Balance_Remaining__c == NULL)? 0:contract.Balance_Remaining__c ;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        //return ((ph.contract.Balance_Remaining__c <> NULL && contract.Balance_Remaining__c <> NULL &&  ph.contract.Balance_Remaining__c < contract.Balance_Remaining__c)? 1:-1);
                        //return 0;
                }
                else if(sortExpression == 'ActiveAssets'){
                    Decimal oldVal = (ph.contract.Active_Assets__c == NULL)? 0:ph.contract.Active_Assets__c;
                    Decimal newVal = (contract.Active_Assets__c == NULL)? 0:contract.Active_Assets__c ;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        //return ((ph.contract.Active_Assets__c <> NULL && contract.Active_Assets__c <> NULL &&  ph.contract.Active_Assets__c < contract.Active_Assets__c)? 1:-1);
                        //return 0;
                }
                /*else if(sortExpression == 'RepoFlag'){
Boolean oldVal = (ph.contract.Repo_Flag__c == NULL)? true:ph.contract.Repo_Flag__c;
Boolean newVal = (contract.Repo_Flag__c== NULL)? true:contract.Repo_Flag__c;
return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
//return ((ph.contract.Repo_Flag__c<> NULL && contract.Repo_Flag__c<> NULL &&  ph.contract.Repo_Flag__c< contract.Repo_Flag__c)? 1:-1);
return 0;
}*/
                else if(sortExpression == 'TotalPastDue'){
                    Date oldVal = (ph.contract.Past_Due_Total__c== NULL)? date.newInstance(1900, 1, 31):date.valueof(ph.contract.Past_Due_Total__c);
                    Date newVal = (contract.Past_Due_Total__c== NULL)? date.newInstance(1900, 1, 31):date.valueof(contract.Past_Due_Total__c);
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        //return ((ph.contract.Total_Past_Due__c<> NULL && contract.Total_Past_Due__c<> NULL &&  ph.contract.Total_Past_Due__c< contract.Total_Past_Due__c)? 1:-1);
                        //return 0;
                }
                /* else if(sortExpression == 'ModificationFlag'){
Boolean oldVal = (ph.contract.Mod_Flag__c == NULL)? true:ph.contract.Mod_Flag__c;
Boolean newVal = (contract.Mod_Flag__c== NULL)? true:contract.Mod_Flag__c;
return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
//return ((ph.contract.Mod_Flag__c<> NULL && contract.Mod_Flag__c<> NULL &&  ph.contract.Mod_Flag__c< contract.Mod_Flag__c)? 1:-1);
return 0;
}*/
                else if(sortExpression == 'CollectionCaseStatus'){
                    //String oldVal = (ph.contract.Collection_Case_Status__c== NULL)? 'Past Due - Collections Case Open':ph.contract.Collection_Case_Status__c;
                    String oldVal = (ph.contract.Reportable_Collection_Status__c== NULL)? FPD_CommonConstants.PAST_DUE_STS:ph.contract.Reportable_Collection_Status__c;
                    //String newVal = (contract.Collection_Case_Status__c== NULL)? 'Past Due - Collections Case Open':contract.Collection_Case_Status__c;
                    String newVal = (contract.Reportable_Collection_Status__c== NULL)? FPD_CommonConstants.PAST_DUE_STS:contract.Reportable_Collection_Status__c;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        //return ((ph.contract.Collection_Case_Status__c<> NULL && contract.Collection_Case_Status__c<> NULL &&  ph.contract.Collection_Case_Status__c< contract.Collection_Case_Status__c)? 1:-1);
                        //return 0;
                }
            }catch(Exception e){
                return 0;
            }
            return 0;
        }
        // sortDirection = (sortDirection == NULL)? 'ASC':sortDirection;
        
    }
    
    
}