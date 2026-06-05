public with sharing class Lead_Trigger_Utility {
    public static void callDnB(Map<Id, Lead> newMap){
        ID MArecId = Schema.SObjectType.Lead.getRecordTypeInfosByName().get('Marketing Automation Lead').getRecordTypeId();
        ID PSErecId = Schema.SObjectType.Lead.getRecordTypeInfosByName().get('PSE Lead').getRecordTypeId();
        list<lead> leadList = new list<lead>();
        for(Lead l :newMap.values()){
            if (l.RecordTypeId == MArecId || l.RecordTypeId == PSErecId){
                leadList.add(l);
            }
        }
        if (leadList.size() >0){
            Database.executeBatch( new DnB_MultiProcess_API(leadList), 25);
        }
        
    }
    public static void assignPSEDealer(list<Lead> newLead){
        list<Lead> updatedLeadMap = new list<Lead> ();
        ID PSErecId = Schema.SObjectType.Lead.getRecordTypeInfosByName().get('PSE Lead').getRecordTypeId();
        PSE_Setting__mdt setting = [select DnB_Inclusion_Country_Code__c from PSE_Setting__mdt where developername = 'Allowed_Country' WITH USER_MODE];
        list <string> countries = setting.DnB_Inclusion_Country_Code__c.split(';');
        for(Lead l :newLead){
            if(l.RecordTypeId == PSErecId && 
                l.CRMI_Dealer_Code__c != null){
                        updatedLeadMap.add(l);
                    }
        }
        if (updatedLeadMap.size ()> 0){
            list<string> crmiDealerCodes = new list<string>();
            map<string, PSE_Dealer_Table__mdt> dealerTableMap = new map<string, PSE_Dealer_Table__mdt>();
            
            for (lead l : updatedLeadMap){
                crmiDealerCodes.add(l.CRMI_Dealer_Code__c);                
            }
            list<PSE_Dealer_Table__mdt> dealerTable = [select id, Country__c, dealer_id__c, CRMI_Dealer_Code__c, Line_Unit__c, Area__c from PSE_Dealer_Table__mdt 
                                                                where CRMI_Dealer_Code__c IN: crmiDealerCodes WITH USER_MODE];                                                        
            for (PSE_Dealer_Table__mdt dt: dealerTable){
                dealerTableMap.put(dt.CRMI_Dealer_Code__c, dt);
            }
            for(lead l : updatedLeadMap){
                if (dealerTableMap.get(l.CRMI_Dealer_Code__c)!= null){
                    l.Cat_Dealer__c = dealerTableMap.get(l.CRMI_Dealer_Code__c).dealer_id__c;
                    l.District__c = dealerTableMap.get(l.CRMI_Dealer_Code__c).Area__c;
                    l.Region__c = dealerTableMap.get(l.CRMI_Dealer_Code__c).Line_Unit__c;
                    if(l.Country == null){
                        l.country = dealerTableMap.get(l.CRMI_Dealer_Code__c).Country__c;
                    }
                    if(l.accountCountry__c == null){
                        l.accountCountry__c = dealerTableMap.get(l.CRMI_Dealer_Code__c).Country__c;
                    }
                    if (!countries.contains(l.country)){
                        l.CAT_Fi_PSE_Processed__c = 'Processed by CAT Fi';
                        l.DnB_Error__c = 'Country not eligible for D&B Call';
                    }
                }else{
                    l.CAT_Fi_PSE_Processed__c = 'Processed by CAT Fi';
                    l.DnB_Error__c = 'No valid country code from CRMi';
                }    
            }

        }
        
    }

    public static void assignPSELead(Map<Id, Lead> newMap,Map<Id, Lead> oldMap){
        Map<Id, Lead> updatedLeadMap = new Map<Id, Lead> ();
        ID PSErecId = Schema.SObjectType.Lead.getRecordTypeInfosByName().get('PSE Lead').getRecordTypeId();
        for(Id recordId : newMap.keyset()){
            if(newMap.get(recordId).RecordTypeId == PSErecId 
               /*Commented by Asha K as part of ALM - 3616 -- To update existing leads with CRMI integration owners
                    && oldMap.get(recordId).Dealer_Acceptance_Status__c != 'Accepted' */
                    && newMap.get(recordId).Dealer_Acceptance_Status__c == 'Accepted' 
                    && newMap.get(recordId).Dealer_Opportunity_Status__c != 'Pending Conversion'){
                        updatedLeadMap.put(recordId, newMap.get(recordId));
                    }
        }
        if (updatedLeadMap.size ()> 0){            
            list<id> dealerIds = new list<id>();
            list<string> dealerCodeList = new list<string>();
            list<string> pseTypes = new list<string>();
            map<string, PSE_Assignment_Table__mdt> assignmentTableMap = new map<string, PSE_Assignment_Table__mdt>();
            map<id, AccountTeamMember> dealerTeamMap = new map<id, AccountTeamMember>();
            for (Id key : updatedLeadMap.keySet()){
                dealerIds.add(updatedLeadMap.get(key).Cat_Dealer__c);
                dealerCodeList.add(updatedLeadMap.get(key).CRMI_Dealer_Code__c);
                pseTypes.add(updatedLeadMap.get(key).PSE_Lead_Type__c);
            }
            list<PSE_Assignment_Table__mdt> assignmentTable = [select id, Value_Threshold__c, Queue_Name__c, PSE_Lead_Type__c from PSE_Assignment_Table__mdt 
                                                                where PSE_Lead_Type__c IN: pseTypes WITH USER_MODE];        
            list<AccountTeamMember> dealerTeamList = 
                [select userId, accountid from AccountTeamMember where TeamMemberRole = 'Area Sales Operations Manager' 
                                                            and accountid IN:  dealerIds WITH USER_MODE order by createddate desc limit 1];
            for (AccountTeamMember a: dealerTeamList){
                dealerTeamMap.put(a.accountid, a);
            }
            for (PSE_Assignment_Table__mdt at: assignmentTable){
                assignmentTableMap.put(at.PSE_Lead_Type__c, at);
            }
            list<PSE_Queue_Table__mdt> queueTable = [select country_code__c, Queue_Name__c, CRMI_Dealer_Code__c  from PSE_Queue_Table__mdt where CRMI_Dealer_Code__c in: dealerCodeList WITH USER_MODE];
            list <string> queueNames = new list<string>();
            for (PSE_Assignment_Table__mdt a: assignmentTable){
                queueNames.add(a.Queue_Name__c);
            }
            for (PSE_Queue_Table__mdt q: queueTable){
                queueNames.add(q.Queue_Name__c);
            }
            list<group> queueList = [select id, name from group where type = 'Queue' and Name IN: queueNames  with SYSTEM_MODE];
            map<string, string> queueNameMap = new map<string, string>();
            for (group g: queueList){
                queueNameMap.put(g.name, g.id);
            }
            map<string, string> queueTableMap = new map<string, string>();
            for (PSE_Queue_Table__mdt q: queueTable){
                string qid = queueNameMap.get(q.Queue_Name__c);
                queueTableMap.put(q.CRMI_Dealer_Code__c, qid);
            }
            system.debug('updated lead map = ' + updatedLeadMap);
            for(Id recordId : updatedLeadMap.keyset()){
                
                if(!(updatedLeadMap.get(recordId).Dealer_Opportunity_Status__c.equalsIgnoreCase('Closed Won') || updatedLeadMap.get(recordId).Dealer_Opportunity_Status__c.equalsIgnoreCase('Closed No Deal'))){
                    if (assignmentTableMap.get(updatedLeadMap.get(recordId).PSE_Lead_Type__c)!= null 
                        && updatedLeadMap.get(recordId).Total_Opportunity_Amount__c >= assignmentTableMap.get(updatedLeadMap.get(recordId).PSE_Lead_Type__c).Value_Threshold__c){
                            string qName = assignmentTableMap.get(updatedLeadMap.get(recordId).PSE_Lead_Type__c).Queue_Name__c;
                            string qId = queueNameMap.get(qName);
                            updatedLeadMap.get(recordId).ownerId = qId;  
                            
                        }else if (dealerTeamMap.get(updatedLeadMap.get(recordId).Cat_Dealer__c)!= null){
                            updatedLeadMap.get(recordId).ownerId = dealerTeamMap.get(updatedLeadMap.get(recordId).Cat_Dealer__c).userId;                    
                        }else if (queueTableMap.get(updatedLeadMap.get(recordId).CRMI_Dealer_Code__c)!=null){
                            updatedLeadMap.get(recordId).ownerId = queueTableMap.get(updatedLeadMap.get(recordId).CRMI_Dealer_Code__c);
                        }
                    /*Added by Asha K as part of ALM3616 - */
                }else if(updatedLeadMap.get(recordId).LeadSource == 'PSE Lead' && 
                         (updatedLeadMap.get(recordId).Dealer_Opportunity_Status__c.equalsIgnoreCase('Closed Won') || updatedLeadMap.get(recordId).Dealer_Opportunity_Status__c.equalsIgnoreCase('Closed No Deal'))){
                             updatedLeadMap.get(recordId).ownerId = updatedLeadMap.get(recordId).createdById;
                         }
            }
        }
    }
}