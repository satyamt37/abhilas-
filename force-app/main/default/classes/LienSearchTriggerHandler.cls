public with sharing class LienSearchTriggerHandler {


	public void populateAccount(List<Lien_Search__c> liens){
		if(!liens.isEmpty() || liens.size()>0){
		
		//List<Id> cIds = new List<Id>();
		//List<Id> crIds = new List<Id>();
        list<Id> caseIds = new List<Id>();    
		//List<Contract_c__c> contracts = new List<Contract_c__c>();
		//List<Credit_App__c> creditApps = new List<Credit_App__c>();
		list<Case> cases = new list<case>();       
		Map<Id,Case> IdMap = new Map<Id,Case>();
		//Map<Id,String> prospectMap = new Map<Id,String>();
		
		for(Lien_Search__c lien:liens){
            if(lien.Case__c== null){
				lien.addError('Lien Search must be related to a Case');
			}
            else if (lien.Case__c != null){
                caseIds.add(lien.Case__c);
            }
			/*if(lien.Credit_App__c==null && lien.Contract__c==null && lien.Case__c== null){
				lien.addError('Lien Search must be related to either a Credit App, a Case or a Contract');
			}
			else if(lien.Contract__c != null){
				cIds.add(lien.Contract__c);
			}
            else if (lien.Case__c != null){
                caseIds.add(lien.Case__c);
            }
			else if(lien.Contract__c == null && lien.Credit_App__c != null){
				crIds.add(lien.Credit_App__c);
			}*/
		}
		/*if(!cIds.isEmpty() || cIds.size()>0){
			contracts = [SELECT Id, Account__c from Contract_c__c where Id IN :cIds];
			for(Contract_c__c c:contracts){
				IdMap.put(c.Id,c.Account__c);
			}

			for(Lien_Search__c lien:liens){
				lien.Account__c = IdMap.get(lien.Contract__c);	
			}*/
		
        if (!caseIds.isEmpty() || caseIds.size()>0){
            cases = [select id, AccountId, Prospect__c from Case where id IN: caseIds];
            for (Case c: cases){
                if (c.AccountId != null){
                    IdMap.put(c.Id, c);
                }
            }
            for(Lien_Search__c lien:liens){
            	if(IdMap.get(lien.Case__c)!=null){
					lien.Account__c = IdMap.get(lien.Case__c).AccountId;
                    lien.Prospect__c = IdMap.get(lien.Case__c).Prospect__c;
				}
            }
        }
		/*if(!crIds.isEmpty() || crIds.size()>0){
			creditApps = [SELECT Id, Customer_Name__c, Prospect__c FROM Credit_App__c WHERE Id In :crIds];
			for(Credit_App__c cr:creditApps){
				if(cr.Customer_Name__c != null){
					IdMap.put(cr.Id,cr.Customer_Name__c);
				}
				if(cr.Prospect__c != null){
					prospectMap.put(cr.Id,cr.Prospect__c);
				}
			}
			for(Lien_Search__c lien:liens){
				if(IdMap.get(lien.Credit_App__c)!=null){
				lien.Account__c = IdMap.get(lien.Credit_App__c);
				}
				if(prospectMap.get(lien.Credit_App__c)!=null){
					lien.Prospect__c = prospectMap.get(lien.Credit_App__c);
				}
			}
		}*/
		}
	}
}