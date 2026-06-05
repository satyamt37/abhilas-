/****************************************************************************************************
 *	Description: Create Syndication Partner AM Schedule.
 *	Created By: Infosys Ltd
 *	Created Date: 03/31/2014 
 *	Revision History:
 *	Date        Modified by     Modification Details
 *	03/31/2014  Infosys Ltd    Created.
 ****************************************************************************************************/
global with sharing class SPAM_CreateSchedule {

	/*	Create Syndication Partner AM Schedule.
	 *	Consider Fisrt Payment Date, Final Payment Date, Billing Cycle from Contract.
	 *	Schedule should always be on or after the day of Perfect Pay Day of the month.
	 */
	webservice static String createAMSchedule(id currId){
		try{
			Integer spamCount = [Select id From SPAM_Schedule__c Where contract__c =:currId].size();

			//If there are SPAM schedules already present for the contract, then display error message.
			if(spamCount > 0)
				return system.label.SPAM_Already_Available;

			Contract_c__c conRec = [Select First_Payment_Date__c, Final_Payment_Date__c, Payment_Amount__c, Billing_Cycle__c, Perfect_Pay_Date__c, Last_Payment_date__c
			                        From Contract_c__c Where Id =:currId];

			Integer bc = 12/conRec.Billing_Cycle__c.replaceAll('N', '').length();
			Integer addMonth = (conRec.First_Payment_Date__c.day() > Integer.valueOf(conRec.Perfect_Pay_Date__c))? 1:0;
			Integer addDays = Integer.valueOf(conRec.Perfect_Pay_Date__c) - conRec.First_Payment_Date__c.day();
			Date currSchedDate = conRec.First_Payment_Date__c.addMonths(addMonth);

			Integer count=0;
			list<SPAM_Schedule__c> spamList = new list<SPAM_Schedule__c>();

			//Iterate through untill Final Payment Date has been reached, incrementing each iteration by one billing cycle.
			while(currSchedDate <= conRec.Final_Payment_Date__c){
				if(currSchedDate >= date.Today()){
					SPAM_Schedule__c sp = new SPAM_Schedule__c(Contract__c = currId, Perfect_Pay_Payment__c = conRec.Payment_Amount__c, Perfect_Pay_Date__c = currSchedDate.addDays(addDays));
					spamList.add(sp);
				}
				count++;
				currSchedDate = conRec.First_Payment_Date__c.addMonths((bc*count) + addMonth);
			}

			insert spamList;

			return system.label.SPAM_Schedules_Created_Successfully;
		}catch(Exception e){
			return system.label.SPAM_Technical_Error;
		}
	}
}