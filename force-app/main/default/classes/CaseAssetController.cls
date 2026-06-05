/****************************************************************************************************
 *  Description: Provide functionality for Case Asset creation.
 *  Created By: 
 *  Created Date: 02/17/2013 
 *  Revision History:
 *  Date        Modified by     Modification Details
 *  02/17/2013  Bala Krishna    Created.
 ****************************************************************************************************/
public with sharing class CaseAssetController {

    //Generic variables declaration
    public CaseAssets__c newCaseAsset {get; set;}
    public Case currentCase {get; set;}
    public String error{get;set;}
    public static String sortExpression {get; set;}
    public static String sortDirection {get; set;}
    public String sortExp {get; set;}
    public String sortDir {get; set;} 
    
    public list<assetwrapper> aList = new list<assetwrapper>();
    
    list<Asset__c> assetList = new list<Asset__c>();
    list<Asset__c> selectedAssetList = new list<Asset__c>();
    list<CaseAssets__c> caseAssetList = new list<CaseAssets__c>(); 
    ID caseId;
    list <Id> contractIds = new list<Id>();
    static final integer list_size=10; //sets the page size or number of rows   
    integer total_size; //used to show user the total size of the list

    //Variables for active Assets specific.
    public list<assetwrapper> aListActive = new list<assetwrapper>();
    integer currPageActive=1;
    public boolean selectAllActive{get;set;}
    integer totalActive=1;  
    
    //Variables for Inactive Assets specific.
    public list<assetwrapper> aListInactive = new list<assetwrapper>();
    integer currPageInactive=1;
    public boolean selectAllInactive{get;set;}
    integer totalInactive=1;  

    public CaseAssetController(ApexPages.StandardController controller){system.debug('Current controller :::' + controller);}

    public void init(){
        caseId = ApexPages.currentPage().getParameters().get('caseId');
        system.debug ('case Id = ' + caseId);
        if (caseId != null){
            try{
                currentCase = [select Id, Type, isClosed, AccountId from Case where Id =: caseId];
                newCaseAsset = new CaseAssets__c (Case__c = caseId);
                List <CaseContract__c> CaseContractList = [select Contract__c from CaseContract__c where Case__c =:caseId];
                if(CaseContractList.isEmpty()){
                    error=system.label.Case_Asset_No_Contract_Associated;
                    ApexPages.addMessage(new ApexPages.message(ApexPages.Severity.ERROR, error));
                    return;
                }              

                    for (CaseContract__c a: CaseContractList){
                        contractIds.add(a.Contract__c);
                    }
                    assetList = [select SerialNumber__c,Repo_Case_Open__c, Legal_Case_Open__c, Contract_Number__c, Contract_Number__r.Name,Disposition_Date__c 
                                 from Asset__c where Contract_Number__c IN :contractIds order by Contract_Number__r.Name];

                    caseAssetList = [SELECT Asset__c from CaseAssets__c where Case__c =:caseId];

                    if(currentCase.isClosed == TRUE){
                        error = system.label.CaseContract_Insert_Error;
                        ApexPages.addMessage(new ApexPages.message(ApexPages.Severity.ERROR, error));
                        return;
                    }
                    if(!caseAssetList.isEmpty() && !assetList.isEmpty() && caseAssetList.size() == assetList.size()){
                        error = system.label.Case_Asset_All_Asset_Added;
                        ApexPages.addMessage(new ApexPages.message(ApexPages.Severity.ERROR, error));
                        return;
                    }
                    queryAsset();              
            }
            catch (QueryException e){
                ApexPages.addMessage(new ApexPages.message(ApexPages.Severity.ERROR, e.getMessage()));
                return;
            }
        }
        else {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.FATAL, system.label.Case_Error));
            return;
        }

    }
    private void queryAsset(){
        List<Id> caIds=new List<Id>();
        for(CaseAssets__c ca: caseAssetList){
            caIds.add(ca.Asset__c);
        }
        for(Asset__c a: [select Id,  Name, Legal_Case_Open__c, Repo_Case_Open__c, Contract_Number__c, Contract_Number__r.Name, Equipment_Type__c, SerialNumber__c, Model__c, Disposition_Date__c, Inventory_Date__c from Asset__c 
                            where Contract_Number__c IN :contractIds AND Id NOT IN :caIds order by Contract_Number__r.Name, Name]){
            assetwrapper aw = new assetwrapper(a);
            aList.add(aw); 
            if(a.Disposition_Date__c == null && a.Inventory_Date__c == null)
                aListActive.add(aw);
            else aListInactive.add(aw);
        }
        /*if(currentCase.isClosed == TRUE){
              error = system.label.CaseContract_Insert_Error;
              ApexPages.addMessage(new ApexPages.message(ApexPages.Severity.ERROR, error));
              return;
        }*/
        if(aList.isEmpty()){
            error = system.label.No_Contract;
            ApexPages.addMessage(new ApexPages.message(ApexPages.Severity.ERROR, error));
            return;                 
        }
        total_size = aList.size();
        totalActive = aListActive.size();
        totalInactive = aListInactive.size();
    }


    public list<assetwrapper> getActiveList(){
        return generateList(currPageActive, aListActive);
    }

    public list<assetwrapper> getInactiveList(){
        return generateList(currPageInactive, aListInactive);
    }
    
    list<assetwrapper> generateList(integer cp, list<assetwrapper> al){
            list<assetwrapper> listDisplay = new list<assetwrapper>();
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

    public PageReference SaveCaseAsset()
    {
        PageReference pageref  = null;
        getSelected();
        list <CaseAssets__c> insertList = new List<CaseAssets__c>();

        if (selectedAssetList.size() == 0){
            ApexPages.addMessage(new ApexPages.message(ApexPages.severity.ERROR, system.label.Select_Asset));
        }
        else{
            try{

                //Boolean repoCase = FALSE;
                //Boolean legalCase = FALSE;
                //Boolean legalFlag = FALSE;
                //Boolean repoFlag = FALSE;
            
                for (Asset__c a: selectedAssetList)
                {
                    CaseAssets__c temp = new CaseAssets__c ();
                    /*if(a.Legal_Case_Open__c == True){
                        legalFlag = TRUE;
                    }
                    if(a.Repo_Case_Open__c == True){
                        repoFlag = TRUE;
                    }
                    if(currentCase.Type == 'Legal Action'){
                        legalCase = TRUE;
                    }
                    if(currentCase.Type == 'Repossession'){
                        repoCase = TRUE;
                    }
                    if((repoFlag == TRUE && repoCase == TRUE) || (legalFlag == TRUE && legalCase == TRUE)){
                    ApexPages.addMessage(new ApexPages.message(ApexPages.severity.ERROR, system.label.Contract_Already_Added));
                    }*/
                    //else{
                    temp.Asset__c = a.Id;
                    temp.Case__c = newCaseAsset.Case__c;
                    temp.Asset_Type__c = a.Equipment_Type__c;
                    temp.Serial_Number__c = a.SerialNumber__c;
                    temp.Model__c = a.Model__c;
                    temp.Unique_Number__c = String.valueOf(temp.Case__c) + String.valueOf(temp.Asset__c);
                    insertList.add(temp);
                    //}
                }
                insert insertList;
                pageref = new PageReference('/'+ newCaseAsset.Case__c);
                pageref.setRedirect(true);
            }
            catch(Exception e)
            {
                ApexPages.addMessage(new ApexPages.message(ApexPages.Severity.ERROR, e.getMessage()));
            }
        }
        return pageref;
    }

    public PageReference Cancel ()
    {
        PageReference pageref  = null;
        pageref = new PageReference('/'+ newCaseAsset.Case__c);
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
        selectedAssetList.clear();
        for(assetwrapper awrapper: aList){
            if(awrapper.selected == true)
                selectedAssetList.add(awrapper.asset);
        }
    }


    public class assetwrapper implements comparable{
        public Asset__c asset{get; set;}
        public Boolean selected {get; set;}
        public assetwrapper(Asset__c a){
            asset = a;
            selected = false;
        }
         public Integer compareTo(Object phw){    
            assetwrapper ph = (assetwrapper)phw;
            try{
                if(sortExpression == 'ContractName'){
                   String oldVal = (ph.asset.Contract_Number__c == NULL)? '0':ph.asset.Contract_Number__c;
                   String newVal = (asset.Contract_Number__c == NULL)? '0':asset.Contract_Number__c;
                   return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                   return 0;
                }
                else if(sortExpression == 'AssetName'){
                   String oldVal = (ph.asset.Name == NULL)? '0':ph.asset.Name;
                   String newVal = (asset.Name == NULL)? '0':asset.Name ;
                   return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                    return 0;
                }
                else if(sortExpression == 'AssetType'){
                   String oldVal = (ph.asset.Equipment_Type__c== NULL)? '0':ph.asset.Equipment_Type__c;
                   String newVal = (asset.Equipment_Type__c == NULL)? '0':asset.Equipment_Type__c ;
                   return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                   return 0;
                }
                else if(sortExpression == 'SerialNumber'){
                   String oldVal = (ph.asset.SerialNumber__c == NULL)? '0':ph.asset.SerialNumber__c;
                   String newVal = (asset.SerialNumber__c == NULL)? '0':asset.SerialNumber__c ;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                    return 0;
                }
                else if(sortExpression == 'AssetModel'){
                   String oldVal = (ph.asset.Model__c == NULL)? '0':ph.asset.Model__c;
                   String newVal = (asset.Model__c == NULL)? '0':asset.Model__c ;
                   return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                   return 0;
                }              
             
            }catch(Exception e){
                return 0;
            }
            return 0;
        }
        
        
    }
}