/*
    @Author Thomas McCoy

    Class loops through each asset checking a flag and on match
    creates a case, caseAsset, and caseContract for that asset

    Class was re-made from a code previously in another class/trigger 
    for the FPDAsset trigger modernization. 
*/

public with sharing class THelper_FPDAsset_CaseCreator implements TriggerAction.AfterUpdate {
    List<Case> caseList=new List<Case>(); 
    List<Asset__c> relevantAssets=new List<Asset__c>();
    Id rTypeId;
    map<string, group> qMap = new map<string, group>();
    map<string, CRM_RMKT_Cases__c> csMap = new map<string, CRM_RMKT_Cases__c>();

    //Method to create Case and related CaseAsset & CaseContract records
    public void afterUpdate(List<Asset__c> newList, List<Asset__c> oldList){

        System.debug('Asset Trigger Modernization -- THelper_FPDAsset_CaseCreator');

        // List for non recursion records to still run for trigger. 
        List<Asset__c> aList = new List<Asset__c>();
        Map<Id, Asset__c> oldMap = new Map<Id, Asset__c>(oldList);

        // Recursion prevention (a little inefficient, but consistent between classes)
        for (Asset__c a : newList) {
            if(TriggerBase.idToNumberOfTimesSeenAfterUpdate.get(a.id) != 1) {
                System.debug('THelper_FPDAsset_CaseCreator Recursion Record ' + a.id);
            } else if (a.Date_Requested__c != oldMap.get(a.id).Date_Requested__c ||
            a.Non_Compliant_Invoice__c != oldMap.get(a.id).Non_Compliant_Invoice__c ||
            a.Non_Compliant_Adjusted_Invoice__c != oldMap.get(a.id).Non_Compliant_Adjusted_Invoice__c ||
            a.Create_SR__c != oldMap.get(a.id).Create_SR__c ||
            a.Create_Deficiency_SR__c != oldMap.get(a.id).Create_Deficiency_SR__c) {
                aList.add(a);
            }
        }

        if(aList.isEmpty()) return;

        Map<Id, Asset__c> newMap = new Map<Id, Asset__c>(aList);
        
        //Create Map of Custom Settings with Name as Key and recrod as value.
        for(CRM_RMKT_Cases__c cs: CRM_RMKT_Cases__c.getAll().values())  
            csMap.put(cs.Name, cs);

        //Create map of Case queues.
        for(group g: [SELECT Name, Id, DeveloperName FROM Group Where type ='Queue' WITH User_mode])   
            qMap.put(g.DeveloperName, g);

        //Get record Id for Portfolio Management.
        rTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Portfolio_Management').getRecordTypeId();

        map<id, Asset__c> aMap = new map<id, Asset__c>([
            SELECT id, Contract_Number__r.Regional_Office__c, Contract_Number__r.Branch__c, 
                Contract_Number__r.Branch_Code__c,Contract_Number__r.Profit_Center_Code__c, 
                Contract_Number__r.Name, Contract_Number__c,Contract_Number__r.SHARING_CMF__c 
            FROM Asset__c WHERE Id IN : newMap.keySet() WITH User_mode
        ]);

        List<FPD_Assets__mdt> FpdAssetsMdtList = [
            SELECT source__c, case_queue__c, Branch_mdt__c, profit_center__c, Is_CMF_Contract__c 
            FROM FPD_Assets__mdt WITH User_mode
        ];

        // Loop contains 5 checks for different changes that can occuer.
        for(Asset__c asset: aList) {
            // Change 1: Date requested is changed.
            if (asset.Date_Requested__c != null && 
                asset.Date_Requested__c != trigger.oldMap.get(asset.Id).get('Date_Requested__c')) {
                if (asset.SOURCE__c.startsWith('US') || asset.SOURCE__c.startsWith('FCC')) {
                    addCase(asset, CaseCreatorQueue__mdt.getInstance('RMKT_TITLE_USFCC').label);
                } else { 
                    addCase(asset, CaseCreatorQueue__mdt.getInstance('RMKT_TITLE_Global').label);
                }
            }
            // Change 2: Non Compliant Invoice is changed and true
            if (asset.Non_Compliant_Invoice__c == true && 
                asset.Non_Compliant_Invoice__c != oldMap.get(asset.id).Non_Compliant_Invoice__c) {
                if (asset.SOURCE__c.startsWith('US') || asset.SOURCE__c.startsWith('FCC')) {
                    addCase(asset, CaseCreatorQueue__mdt.getInstance('RMKT_NCI_USFCC').label);
                } else if (asset.SOURCE__c.startsWith('CA')) {
                    addCase(asset, CaseCreatorQueue__mdt.getInstance('RMKT_NCI_CA').label);     
                } else {
                    addCase(asset, CaseCreatorQueue__mdt.getInstance('RMKT_NCA_Global').label); 
                }
            }
            // Change 3: Non Compliant Adjusted Invoice is changed and true
            if (asset.Non_Compliant_Adjusted_Invoice__c == true && 
                asset.Non_Compliant_Adjusted_Invoice__c != oldMap.get(asset.id).Non_Compliant_Adjusted_Invoice__c) {
                if (asset.SOURCE__c.startsWith('US') || asset.SOURCE__c.startsWith('FCC')) {
                    addCase(asset, CaseCreatorQueue__mdt.getInstance('RMKT_NCAI_USFCC').label);
                } else if (asset.SOURCE__c.startsWith('CA')) {
                    addCase(asset, CaseCreatorQueue__mdt.getInstance('RMKT_NCAI_CA').label);   
                } else {
                    addCase(asset, CaseCreatorQueue__mdt.getInstance('RMKT_NCAI_Global').label);
                }
            }
            // Change 4: Create SR is changed and true
            if (asset.Create_SR__c == true && 
                asset.Create_SR__c != oldMap.get(asset.id).Create_SR__c) {
                if (asset.Full_Term_Repo__c == 'Full Term') {
                    if (asset.SOURCE__c.startsWith('US') || asset.SOURCE__c.startsWith('FCC')) {
                        addCase(asset, CaseCreatorQueue__mdt.getInstance('RMKT_FULL').label);
                    } else if (asset.SOURCE__c.startsWith('CA')) {
                        addCase(asset, CaseCreatorQueue__mdt.getInstance('RMKT_CA_FULL').label);
                    } else {
                        addCase(asset, CaseCreatorQueue__mdt.getInstance('RMKT_SR_Global').label);
                    }
                } else if (asset.Full_Term_Repo__c == 'Repo') {
                    if(asset.SOURCE__c.startsWith('US') || asset.SOURCE__c.startsWith('FCC')) {
                        addCase(asset, CaseCreatorQueue__mdt.getInstance('RMKT_REPO').label);
                    } else if (asset.SOURCE__c.startsWith('CA')) {
                        addCase(asset, CaseCreatorQueue__mdt.getInstance('RMKT_CA_REPO').label);
                    } else {
                        addCase(asset, CaseCreatorQueue__mdt.getInstance('RMKT_SR_Global').label);
                    }
                } else if (asset.Full_Term_Repo__c == null) {
                    if (asset.SOURCE__c.startsWith('US') || asset.SOURCE__c.startsWith('FCC')) {
                        addCase(asset, CaseCreatorQueue__mdt.getInstance('RMKT_FULL').label);
                    }
                }
            }
            // Change 5: Create Deficiency SR is changed and true 
            if (asset.Create_Deficiency_SR__c == true && 
                asset.Create_Deficiency_SR__c != oldMap.get(asset.id).Create_Deficiency_SR__c) {
                if (asset.SOURCE__c == 'US_CFSC_OU') {
                    String ro = aMap.get(asset.Id).Contract_Number__r.Regional_Office__c;

                    if (ro == null) {
                        addCase(asset, CaseCreatorQueue__mdt.getInstance('RMKT_Converted_Inv_Deficiency').label); 
                    } else if (ro.contains('140') || ro.contains('130') || ro.contains('190')) {
                        addCase(asset, CaseCreatorQueue__mdt.getInstance('SA_DEFCENTRAL').label);                                      
                    } else if (ro.contains('100') || ro.contains('120')) {
                        addCase(asset, CaseCreatorQueue__mdt.getInstance('SA_DEFEASTERN').label); 
          		    } else if (ro.contains('150') || ro.contains('160') || ro.contains('180')) {
                        addCase(asset, CaseCreatorQueue__mdt.getInstance('SA_DEFWEST').label); 
          		    } else if (ro.contains('920') || ro.contains('900') || ro.contains('930')) {
                        addCase(asset, CaseCreatorQueue__mdt.getInstance('GPF_DEF').label); 
          		    } else if (ro.contains('320') || ro.contains('330') || ro.contains('333') ||  
                               ro.contains('336') || ro.contains('050')) {
                        addCase(asset, CaseCreatorQueue__mdt.getInstance('CMF_Deficiency_Collection').label); 
          		    }
                } else if (asset.SOURCE__c == 'US') {
                    addCase(asset, CaseCreatorQueue__mdt.getInstance('RMKT_DSR_Global').label);
                } else {
                    String bc = aMap.get(asset.Id).Contract_Number__r.Branch__c;
                    String pc = aMap.get(asset.Id).Contract_Number__r.profit_center_code__c;
                    Boolean isCMF = aMap.get(asset.Id).Contract_Number__r.SHARING_CMF__c;
                    Map<String, FPD_Assets__mdt> branchCodeMap = new Map<String, FPD_Assets__mdt>();
                    Map<String, FPD_Assets__mdt> profitCenterMap = new Map<String, FPD_Assets__mdt>();
                    Map<String, String> SourceToBranchToisCMFMap = new Map<String, String>();
                    Map<String, String> ProfitCenterToisCMFMapToQueueMap = new Map<string, String>();

                    if (string.isNotEmpty(bc) && bc.contains(' ') ) {
                        bc = bc.SubString(0, bc.indexOf(' '));  
                    }

                    if (string.isNotEmpty(pc) && !string.isBlank(pc) && pc.contains(' ') ) {
                        pc = pc.SubString(0, pc.indexOf(' '));  
                    }
                    
                    for (FPD_Assets__mdt fpdmdt :FpdAssetsMdtList) {
                        if (fpdmdt.Branch_mdt__c != null) {
                            set<String>uniqueBranchCodesSet = new set<String>();
                            uniqueBranchCodesSet.addAll(fpdmdt.Branch_mdt__c.split(','));

                            for (String uniqueCode: uniqueBranchCodesSet) {
                                branchCodeMap.put(uniqueCode, fpdmdt);    
                            }  
                        }

                        for (String bcodefromMap : branchCodeMap.keySet()) {
                            if (!SourceToBranchToisCMFMap.containsKey(fpdmdt.source__c  + '~' + bcodefromMap + '~' + fpdmdt.is_cmf_contract__c )) {
                                SourceToBranchToisCMFMap.put(fpdmdt.source__c  + '~' + bcodefromMap + '~' + fpdmdt.is_cmf_contract__c,fpdmdt.case_Queue__c);    
                            }
                        }
                        //profit center map generation
                        if(fpdmdt.profit_center__C != null) {
                            Set<String> uniquePCSet = new Set<String>();
                            uniquePCSet.addAll(fpdmdt.profit_center__C.split(','));

                            for (String pcode:uniquePCSet ) {
                                profitCenterMap.put(pcode, fpdmdt);
                            }

                            for (String pcentersfromMap :profitCenterMap.keySet() ) {
                                if (!ProfitCenterToisCMFMapToQueueMap.containsKey(pc + '~' + isCMF)) {
                                    ProfitCenterToisCMFMapToQueueMap.put(pc + '~' + isCMF, fpdmdt.case_Queue__c);
                                }                            
                            }
                        }
                    }

                    if (SourceToBranchToisCMFMap.containsKey(asset.SOURCE__c + '~'+bc + '~'+ isCMF)) {
                        addCase(asset, branchCodeMap.get(bc).case_queue__c); //to insert case  
                    } else if (isCMF) {
                        if (pc != null) {
                            if (ProfitCenterToisCMFMapToQueueMap.containsKey(pc + '~' + isCMF)) {
                                addCase(asset, ProfitCenterToisCMFMapToQueueMap.get(pc + '~' + isCMF));
                            }
                        } else {
                            if (string.isNotBlank(bc) && branchCodeMap.ContainsKey(bc)) {
                                addCase(asset, branchCodeMap.get(bc).case_queue__c); 
                            }
                        }  
                    } else {
                        if (string.isBlank(asset.Source__c)) {
                            addCase(asset, CaseCreatorQueue__mdt.getInstance('RMKT_DSR_Global').label); 
                        } else if (asset.SOURCE__c.startsWith('CA')) {// Added by Avinash For ALM2707-(Added .startWith)
                            addCase(asset, CaseCreatorQueue__mdt.getInstance('RMKT_DSR_CA').label);    
                        } else if (asset.SOURCE__c == 'FCC') {
                            addCase(asset, CaseCreatorQueue__mdt.getInstance('RMKT_DSR_FCC').label);   
                        } else if ((asset.SOURCE__c != 'US_CFSC_OU' && asset.SOURCE__c != 'FCC' && asset.SOURCE__c != 'CA')) {
                            addCase(asset, CaseCreatorQueue__mdt.getInstance('RMKT_DSR_Global').label);   
                        }    
                    }
                }
            }
        }

        if(!caseList.isEmpty()) {
            insert as user caseList;
            createCaseContractsandAssets(caseList, relevantAssets);
        }
    }
    //Method to create related CaseAsset and Contract for the Case and Asset
    public void createCaseContractsandAssets(List<Case> caseList, List<Asset__c> newList) {    
        List<CaseContract__c> caseConList=new List<CaseContract__c>();
        List<CaseAssets__c> caseAssetList=new List<CaseAssets__c>();
        
        for(Integer i=0; i<caseList.size(); i++) {
            try {
                CaseContract__c cc=new CaseContract__c(Contract__c = newList[i].Contract_Number__c, Case__c = caseList[i].Id);
                caseConList.add(cc);
                CaseAssets__c ca=new CaseAssets__c(Case__c = caseList[i].Id, Asset__c = newList[i].id);
                caseAssetList.add(ca);      
            } catch(Exception e) {
                newList[i].addError('Technical Error::: '+e.getMessage());
            }
        }
        upsert as user caseConList;
        upsert as user caseAssetList;
    }
    
    //Add Case to Case List object by identifying relevant Queue and Type.
    private void addCase(Asset__c a, string csName) {
        Id qId = qMap.get(csMap.get(csName).Queue__c).Id;
        string cType = csMap.get(csName).Case_Type__c;
        string subType = csMap.get(csName).Sub_Type__c;
        
        Case cs = new Case();
        if(a.Non_Compliant_Invoice__c == true) {
            cs.RecordTypeId = rTypeId;
            cs.Type = cType;
            cs.Sub_Type__c = subType;
            cs.origin = 'Internal';
            cs.status = 'Open';
            cs.AccountId = a.Account__c;
            cs.OwnerId = qId;
        } else {
            cs.RecordTypeId = rTypeId;
            cs.Type = cType;
            cs.Sub_Type__c = subType;
            cs.origin = 'Internal';
            cs.status = 'New';
            cs.AccountId = a.Account__c;
            cs.OwnerId = qId;
        }

        caseList.add(cs);
        relevantAssets.add(a);
    } 
}