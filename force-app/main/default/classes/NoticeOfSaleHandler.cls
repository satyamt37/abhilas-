/*****************************************************************************************************
 *  Description: Handler class for NoticeOfSaleTrigger 
 *  Revision History:
 *  Date            Modified by         Modification Details
 *  18/04/2014      Infosys Limited     Created.
 *******************************************************************************************************/
public class NoticeOfSaleHandler{

    public void createCases(List<Notice_of_Sale__c> nosList){       
        set<id> accIds = new set<id>();
        for(Notice_of_Sale__c rec: nosList){
            accIds.add(rec.Asset__c);
        }
        //JTM: 1-3-19 ALM 2334 Replace Full Term or Repo field with picklist
        map<id, Asset__c> mapAssets = new map<id, Asset__c>([SELECT id,Name,Full_Term_Repo__c,Account__c ,SOURCE__c,(SELECT id,name from Notice_of_Sales__r where Id IN : Trigger.new) from Asset__c Where id IN :accIds]);
        List<Id> caseToUpdateList=new List<Id>();
        Map<String,Case> mapCaseAsset=new Map<String,Case>();
        map<String, Id> queues = UtilityCRMService.getQueues();
        try{
            for(Notice_of_Sale__c nos : nosList){                            
                 asset__c asset = mapAssets.get(nos.Asset__c);
                //JTM: 1-3-19 ALM 2334 Replace Full Term or Repo field with picklist
                 if( (nos.Sale_Type__c == 'Public' || nos.Sale_Type__c == 'Private') && asset.Full_Term_Repo__c <> null && (asset.SOURCE__c.startsWith('US'))){
                     Case c= new Case(Type='Notice of Sale', Sub_Type__c=nos.Sale_Type__c,Ownerid=queues.get('RMKT_NOS'),AccountId=asset.Account__c);            
                     mapCaseAsset.put(asset.id,c);
                 }            
                   else if(asset.SOURCE__c.startsWith('CA') && nos.Sale_Type__c == 'Canada'){
                     Case c =new Case(Type='Notice of Sale', Sub_Type__c=nos.Sale_Type__c,Ownerid=queues.get('RMKTCanadaNOS'),AccountId=asset.Account__c);
                     mapCaseAsset.put(asset.id,c);
                 
                //JTM: 1-3-19 ALM 2334 Replace Full Term or Repo field with picklist
                     //else if((nos.Sale_Type__c == 'Public' || nos.Sale_Type__c == 'Private') && asset.Full_Term_Repo__c <> null  && asset.SOURCE__c != 'US' || asset.SOURCE__c != 'FCC' || asset.SOURCE__c != 'CA'){
                      //Case c =new Case(Type='Notice of Sale', Sub_Type__c=nos.Sale_Type__c,Ownerid=queues.get('Global_NOS'),AccountId=asset.Account__c);
                      //mapCaseAsset.put(asset.id,c);
                 }
                //JTM: 1-3-19 ALM 2334 Replace Full Term or Repo field with picklist
                 else if(nos.Notice_of_Sale_Cancel__c == true & asset.Full_Term_Repo__c <> NULL){            
                     caseToUpdateList.add(nos.asset__c);                          
                 }
           }       
           insert mapCaseAsset.values();  
            
            List<CaseAssets__c> caseAssettobeinserted=new List<CaseAssets__c>();
            for(String assetId : mapCaseAsset.keyset()){    
              CaseAssets__c caseAsst=new CaseAssets__c(Asset__c = assetId ,Case__c=mapCaseAsset.get(assetId).id);
              caseAssettobeinserted.add(caseAsst);
            }
            insert caseAssettobeinserted;
            
            List<String> caseIdsList=new List<String>();
            for(CaseAssets__c ca : [SELECT id,Name,Asset__c,Case__c from CaseAssets__c where Asset__c IN :caseToUpdateList]){
             caseIdsList.add(ca.case__c);
            }
            
            List<Case> caseList = [SELECT id,Status from Case where Id IN : caseIdsList AND Type='Notice of Sales' AND Status!='Closed'];
              for(Case c : caseList){
                c.Status='Cancelled';
              }
             update caseList;
       } 
       catch(Exception e){} 
       }
}