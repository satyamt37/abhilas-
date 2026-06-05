public with sharing class QuoteTriggerHandler {
	public void updateKCPTarget(list<Quote> quotes){
		User user = [select Id, FPD_Office__c, FPD_Division__c from User where Id =: UserInfo.getUserId()];
		system.debug('User List = '+ user);
		list<KCP_Target__c> kcpTarget = [Select Cycle_Time__c, Office__c, Percentage_Target__c 
											from KCP_Target__c where KCP_Activity_Plan__r.Case_Type__c = 'Quote' and Office__c =: user.FPD_Office__c];
		if(!kcpTarget.isEmpty() && kcpTarget.size()>0){
			
			for (Quote q:quotes){
				q.FPD_Division__c = user.FPD_Division__c;
				q.FPD_Office__c = user.FPD_Office__c;
				q.KCP_Target__c = kcpTarget[0].Cycle_Time__c;
			}
		}
	}
	
	public void updateKCPTargetWithQuoteOffice(list<Quote> quotes){
		list<string> officeList = new list<string>();
		for (Quote q: quotes){
			officeList.add(q.FPD_Office__c);
		}
		list<KCP_Target__c> kcpTarget = [Select Cycle_Time__c, Office__c, Percentage_Target__c 
											from KCP_Target__c where KCP_Activity_Plan__r.Case_Type__c = 'Quote' and Office__c IN:officeList];
		if(!kcpTarget.isEmpty() && kcpTarget.size()>0){
			for (Quote q:quotes){
				for (KCP_Target__c k: kcpTarget){
					system.debug('KCP Target = '+ k.Cycle_Time__c);
					system.debug('Quote Target = ' + q.KCP_Target__c);
					if (k.Office__c == q.FPD_Office__c){
						q.KCP_Target__c = k.Cycle_Time__c;
					}
				}
			}
		}
	}
}