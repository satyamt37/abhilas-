/****************************************************************************************************
 *  Description: Call Data Warehouse to get Pay History information for the specified Account.
 *  Created By: Infosys Ltd
 *  Created Date: 03/27/2014
 *  Revision History:
 *  Date        Modified by     Modification Details
 *  03/27/2014  Infosys Ltd.    Created.
 ****************************************************************************************************/
public class RemarketingHoldHandler{
    public String rtypeId = UtilityCRMService.getRecordTypeBySobjAndDevName('Remarketing_Hold__c','Redemption').Id;
    public map<String, Id> qMap = UtilityCRMService.getQueues();

    //case creation for Remarketing Hold Insert
    public void createCasesInsert(list<Remarketing_Hold__c> rmkList){ 
        map<Id, Case> mapCase = new map<Id, Case>();
        map<Id, Asset__c> mapAssets = getAssetMap(rmkList);

        try{
            for(Remarketing_Hold__c rmk: rmkList){
                if(rmk.RecordTypeid  == rtypeId && rmk.Start_Date__c <> null){
                 if(mapAssets.containsKey(rmk.Asset__c) && mapAssets.get(rmk.Asset__c).Source__c.startsWith('US') || mapAssets.get(rmk.Asset__c).Source__c.startsWith('FCC')){
                   Case c = new Case(Type='Title Requested', OwnerId = qMap.get('RMKTTitlereq'));
                   mapCase.put(rmk.Asset__c, c);            
                 }
                }
                //JTM: 1-3-19 ALM 2334 Replace Full Term or Repo field with picklist
                else if(rmk.RecordTypeid  == rtypeId && rmk.Un_Inventory_Date__c <> null && mapAssets.containsKey(rmk.Asset__c) && mapAssets.get(rmk.Asset__c).Full_Term_Repo__c == 'Repo' && mapAssets.get(rmk.Asset__c).Source__c.startsWith('CA')){
                  Case c = new Case(Type='Redemption', Sub_Type__c='Special Accounts Redemption', OwnerId=qMap.get('RMKTCanadaRedemptionhold'));  
                  mapCase.put(rmk.Asset__c,c);      
                }
            }
            createCases(mapCase);
        }
        catch(Exception e){}
    }

    //case creation/update for Remarketing Hold Update  
    public void createCasesUpdate(list<Remarketing_Hold__c> rmkList){
        map<Id, Case> mapCase = new map<Id, Case>();
        map<Id, Asset__c> mapAssets = getAssetMap(rmkList);
        list<Id> caseToUpdateList = new list<Id>();

        try{
            for(Remarketing_Hold__c rmk: rmkList){
                //Case creation logic for Un Inventory
                if(rmk.RecordTypeid  == rtypeId && rmk.Un_Inventory_Date__c <> null){
                    //JTM: 1-3-19 ALM 2334 Replace Full Term or Repo field with picklist
                    if(mapAssets.containsKey(rmk.Asset__c) &&  mapAssets.get(rmk.Asset__c).Full_Term_Repo__c == 'Repo' && (mapAssets.get(rmk.Asset__c).Source__c.startsWith('US') || mapAssets.get(rmk.Asset__c).Source__c.startsWith('FCC'))){
                        Case c =new Case(Type='Redemption', Sub_Type__c='Special Accounts Redemption', OwnerId=qMap.get('RMKT_Redemption'));
                        mapCase.put(rmk.Asset__c, c);
                    }
                    //JTM: 1-3-19 ALM 2334 Replace Full Term or Repo field with picklist
                    else if(mapAssets.containsKey(rmk.Asset__c) && mapAssets.get(rmk.Asset__c).Full_Term_Repo__c == 'Repo' && mapAssets.get(rmk.Asset__c).Source__c.startsWith('CA')){
                        Case c = new Case(Type='Redemption', Sub_Type__c='Special Accounts Redemption', OwnerId=qMap.get('RMKTCanadaRedemptionhold'));  
                        mapCase.put(rmk.Asset__c,c);      
                    }           
                }         
                //Case update logic for cancelled Redemption
                else if(rmk.RecordTypeid  == rtypeId && rmk.Redeem_Cancelled__c == true) {
                    //JTM: 1-3-19 ALM 2334 Replace Full Term or Repo field with picklist
                    if(mapAssets.containsKey(rmk.Asset__c) &&  mapAssets.get(rmk.Asset__c).Full_Term_Repo__c == 'Repo' && (mapAssets.get(rmk.Asset__c).Source__c.startsWith('US') || 
                      mapAssets.get(rmk.Asset__c).Source__c.startsWith('FCC') || mapAssets.get(rmk.Asset__c).Source__c.startsWith('CA'))){
                      caseToUpdateList.add(rmk.Asset__c);           
                    }
                }
                else if(rmk.RecordTypeid  == rtypeId && rmk.Start_Date__c <> null){
                 if(mapAssets.containsKey(rmk.Asset__c) && mapAssets.get(rmk.Asset__c).Source__c.startsWith('US') || mapAssets.get(rmk.Asset__c).Source__c.startsWith('FCC')){
                   Case c = new Case(Type='Title Requested', OwnerId = qMap.get('RMKTTitlereq'));
                   mapCase.put(rmk.Asset__c, c);            
                 }
                }
            }

            //Get the cases to up cancelled for Redemptions cancelled.
            List<Case> caseList=new List<Case>();
            for(Case c : [Select Status From Case Where Id IN (SELECT Case__c from CaseAssets__c where Asset__c IN : caseToUpdateList) AND (Status!='Closed' OR Status='Cancelled') AND Type='Redemption']){
                c.Status='Cancelled';
                caseList.add(c);
            } 

            //Create new Cases and/or Update Cancellation Cases.
            createCases(mapCase);
            update caseList;
        }catch(Exception e){}
    }

    //Supporting method to generate map<Id, Asset__c>
    private map<Id, Asset__c> getAssetMap(list<Remarketing_Hold__c> rmkList){
        set<id> setAssetIds = new set<Id>();
        for(Remarketing_Hold__c rm: rmkList){
            setAssetIds.add(rm.Asset__c);
        }
        //JTM: 1-3-19 ALM 2334 Replace Full Term or Repo field with picklist
        map<Id, Asset__c> mapAssets = new map<Id, Asset__c>([SELECT id, Name, Full_Term_Repo__c, Source__c from Asset__c Where Id IN :setAssetIds]);
        return mapAssets;   
    } 

    //Supporting method to insert Cases and associate the newly created Cases with Assets. 
    private void createCases(map<Id, Case> mapCase){
        insert mapCase.values();    
        list<CaseAssets__c> caseAssets = new list<CaseAssets__c>();
        for(String assetId : mapCase.keyset()){    
            CaseAssets__c ca = new CaseAssets__c(Asset__c = assetId ,Case__c=mapCase.get(assetId).id);
            caseAssets.add(ca);
        }
        insert caseAssets;    
    }    
}