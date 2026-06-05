/**
 * @author  dbacher, salesforce.com
 * @date    9/4/18
 * @group   
 *
 * @description
 * Summary:      Copied from PublicNoteControler due to ApexPage references
 * Test Class:   LEX_PublicNoteControllerTest
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 9/4/18      dbacher              US542
 */

public with sharing class LEX_PublicNoteController {

	@AuraEnabled public static LookupIdWrapper getLookupValues(String objectType, String parentRecordId){
		LookupIdWrapper response = new LookupIdWrapper();
		try {
			if (objectType.equalsIgnoreCase('CaseContract__c')) {
				CaseContract__c cc = [SELECT Id, Account__c, Case__c, Contract__c FROM CaseContract__c WHERE Id = :parentRecordId AND Account__c != null];
				response.caseContractId = parentRecordId;
				response.accountId = cc.Account__c;
				response.caseId = cc.Case__c;
				response.contractId = cc.Contract__c;
			}
			else if (objectType.equalsIgnoreCase('Contract_c__c')) {
				Contract_c__c c = [SELECT Id, Account__c FROM Contract_c__c WHERE Id = :parentRecordId AND Account__c != null];
				response.contractId = parentRecordId;
				response.accountId = c.Account__c;
			}
			else if (objectType.equalsIgnoreCase('Asset__c')) {
				Asset__c a = [SELECT Id, Account__c FROM Asset__c WHERE Id = :parentRecordId AND Account__c != null];
				response.assetId = parentRecordId;
				response.accountId = a.Account__c;
			}
			else if (objectType.equalsIgnoreCase('Case')) {
				Case c = [SELECT Id, AccountId FROM Case WHERE Id = :parentRecordId AND AccountId != null];
				response.caseId = parentRecordId;
				response.accountId = c.AccountId;
			}
			else if (objectType.equalsIgnoreCase('Opportunity')) {
				Opportunity o = [SELECT Id, AccountId FROM Opportunity WHERE Id = :parentRecordId AND AccountId != null];
				response.opportunityId = parentRecordId;
				response.accountId = o.AccountId;
			}
			else if (objectType.equalsIgnoreCase('VOC__c')) {
				VOC__c v = [SELECT Id, Account__c FROM VOC__c WHERE Id = :parentRecordId AND Account__c != null];
				response.vocId = parentRecordId;
				response.accountId = v.Account__c;
				response.noteType = 'Customer Survey';
			}
			else{
				throw new AuraHandledException('Customer / Account is required to create a Public Note');
			}
		}
		catch(Exception e){
			throw new AuraHandledException('Customer / Account is required to create a Public Note');
		}

		return response;
	}

	public class LookupIdWrapper implements GC_Aattributeable {
		@AuraEnabled public Id accountId {get; set;}
		@AuraEnabled public Id caseContractId {get; set;}
		@AuraEnabled public Id contractId {get; set;}
		@AuraEnabled public Id assetId {get; set;}
		@AuraEnabled public Id caseId {get; set;}
		@AuraEnabled public Id opportunityId {get; set;}
		@AuraEnabled public Id vocId {get; set;}
		@AuraEnabled public String noteType {get; set;}

		public LookupIdWrapper(){}
	}
}