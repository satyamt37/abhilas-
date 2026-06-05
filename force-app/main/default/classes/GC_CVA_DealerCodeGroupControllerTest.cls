@IsTest 
public with sharing class GC_CVA_DealerCodeGroupControllerTest {
    @IsTest
	static void getDealerCodeMapTest(){
		Map<String, Set<String>> dealerCodeMap = GC_CVA_DealerCodeGroupController.getDealerCodeMap();
		for(GC_CVA_DealerCodeGroup__mdt rec : [
			SELECT Id, Dealer_Codes__c
			FROM GC_CVA_DealerCodeGroup__mdt
		]){
			if(rec.Dealer_Codes__c!=null){
				List<String> codes = new List<String>();
				for(String str : rec.Dealer_Codes__c.split(',')){
					str = str.trim();
					if(String.isNotBlank(str)){
						codes.add(str);
					}
				}
				for(String code : codes){
					System.assert(dealerCodeMap.containsKey(code));
					Set<String> c = dealerCodeMap.get(code);
					for(String cd : codes){
						System.assert(c.contains(cd));
					}
				}
			}
		}
	}
	@IsTest 
	static void getDealerCodeToGroupNameMap(){
		Map<String, Set<String>> dealerCodeToGroupNameMap = GC_CVA_DealerCodeGroupController.getDealerCodeToGroupNameMap();
		for(GC_CVA_DealerCodeGroup__mdt rec : [
			SELECT Id, Dealer_Codes__c, Group_Name__c
			FROM GC_CVA_DealerCodeGroup__mdt
		]){
			if(!String.isBlank(rec.Dealer_Codes__c) && String.isNotBlank(rec.Group_Name__c)){
				for(String dealerCode : rec.Dealer_Codes__c.split(',')){
					dealerCode = dealerCode.trim();
					if(String.isNotBlank(dealerCode)){
						System.assert(dealerCodeToGroupNameMap.containsKey(dealerCode));
						Set<String> c = dealerCodeToGroupNameMap.get(dealerCode);
						System.assert(c.contains(rec.Group_Name__c));
					}
				}
			}
		}
	}
	@IsTest
	static void getDealerGroupNameToDealerCodeMapTest(){
		Map<String, Set<String>> dealerGroupMap = GC_CVA_DealerCodeGroupController.getDealerGroupNameToDealerCodeMap();
		for(GC_CVA_DealerCodeGroup__mdt rec : [
			SELECT Id, Dealer_Codes__c, Group_Name__c
			FROM GC_CVA_DealerCodeGroup__mdt
		]){
			if(!String.isBlank(rec.Dealer_Codes__c) && String.isNotBlank(rec.Group_Name__c)){
				Set<String> codes = new Set<String>();
				for(String dealerCode : rec.Dealer_Codes__c.split(',')){
					dealerCode = dealerCode.trim();
					if(String.isNotBlank(dealerCode)){
						System.assert(dealerGroupMap.containsKey(rec.Group_Name__c));
						Set<String> c = dealerGroupMap.get(rec.Group_Name__c);
						System.assert(c.contains(dealerCode));
					}
				}
			}
		}
	}
	@IsTest
	static void getDealerGroupsByCountryCodeTest(){
		Set<String> dealerNames = GC_CVA_DealerCodeGroupController.getDealerGroupsByCountryCode('US');
		for(GC_CVA_DealerCodeGroup__mdt rec: [
			SELECT Id, Dealer_Codes__c, Group_Name__c
			FROM GC_CVA_DealerCodeGroup__mdt
			WHERE Countries__c LIKE '%US%'
		]){
			System.assert(dealerNames.contains(rec.Group_Name__c));
		}
	}
}