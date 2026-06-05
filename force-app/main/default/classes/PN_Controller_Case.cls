public  with sharing class PN_Controller_Case
{
    public Case cas{get;set;}
    public List <Public_Note__c> pnsTotal;
    public Id caseid{get;set;}
    public Id toDeleteId{get;set;}
    public Integer countshow{get;set;}
    Public ID id1{get;set;}
    Public boolean rendered {get;set;}
    
    public PN_Controller_Case(ApexPages.StandardController controller){
        caseid= Id.valueof(ApexPages.CurrentPage().getParameters().get('id'));
        id1 = UserInfo.getProfileId();
        System.debug('Pinto Profile id'+id1);
        List<Profile> PROFILE = [SELECT Id, Name FROM Profile WHERE Id=:id1 LIMIT 1];
        String MyProflieName = PROFILE[0].Name;
        System.debug('Pintos Profile Name is  '+MyProflieName);
        if (MyProflieName =='System Administrator'||MyProflieName =='Delegated Admin (BT)')
        {
            rendered = True;
        }
        
        //ALM 1855: JTM - Removed the extra, unused query to reduce view state size.
        //pnsTotal = new list <Public_Note__c>();
        //countshow = 5;
        System.debug('Caseid :'+caseid);
        //System.debug('Case Number :'+cas.CaseNumber);
        
        //pnsTotal = [Select id, Name ,FPD_Asset__c,comments__c,Case__c,Contract__c,Created_Date__c,Created_By_Name__c,Subject__c,Opportunity__c,Note_Type__c,Customer_Survey__c
                    //from Public_Note__c where Case__C= :caseid];
    }
    
    public void deleteRec(){
        system.debug('Id of PN:::' + toDeleteId);
        Public_Note__c recToDelete = [Select id from Public_Note__c Where id =:toDeleteId];
        //if(Public_Note__c.sObjectType.getDescribe().isDeletable())
        if(Schema.SObjectType.Public_Note__c.isDeletable())
        {
            delete recToDelete;
        }
        else
        {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.FATAL,System.Label.Insufficient_access_for_deleting + ' recToDelete'));// ALM 1900 7/2017
        }
        //pageReference currPage = new pageReference(URL.getSalesforceBaseUrl().toExternalForm() + '/' + accid);
        pageReference currPage = apexpages.currentPage();
        system.debug('current page:::' + currPage);
        
    }
    
    public list<Public_Note__c> getpnss(){
        list<Public_Note__c> pns = [Select id,Name,Account__c,Account__r.Name,comments__c,FPD_Asset__c,Case__c,Contract__c,Created_Date__c,Created_By_Name__c,Subject__c,Opportunity__c,Note_Type__c,Customer_Survey__c
                                    from Public_Note__c where Case__C= :caseid order by Created_Date__c desc];
        return pns;
    }
    
    //ALM 1855: JTM - Removed the extra, unused query to reduce view state size.
    //public boolean getMoreAvailable(){
        //system.debug('total size :::' + pnsTotal.size());
        //if(pnsTotal.size() > countshow){
        //    return true;
        //}
        //return false;        
    //}
    
}