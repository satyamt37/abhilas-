/**
 * class for working with GC_CVA_DealerCodeGroup__mdt custom metadata records
 * 
 * @author Perficient
 * @date 07/06/2022
*/

public with sharing class GC_CVA_DealerCodeGroupController {
	/**
	 * method used to take GC_CVA_DealerCodeGroup__mdt records and return a map of dealer codes and their related dealer codes
	 * from dealer code groups
	 * 
	 * @return dealerGroupMap - map of dealer codes to related dealer codes from GC_CVA_DealerCodeGroup__mdt records
	*/
	public static Map<String, Set<String>> getDealerCodeMap(){
		Map<Id, Set<String>> dealerGroupMap = new Map<Id, Set<String>>();
		Map<String, Set<String>> dealerCodeMap = new Map<String, Set<String>>();
		for(GC_CVA_DealerCodeGroup__mdt rec : [
			SELECT Id, Dealer_Codes__c
			FROM GC_CVA_DealerCodeGroup__mdt
		]){
			Set<String> dealerCodes = new Set<String>();
			if(!String.isBlank(rec.Dealer_Codes__c)){
				for(String dealerCode : rec.Dealer_Codes__c.split(',')){
					dealerCode = dealerCode.trim();
					if(String.isNotBlank(dealerCode)){
						dealerCodes.add(dealerCode);
					}
				}
			}
			dealerGroupMap.put(rec.Id, dealerCodes);
		}
		for(Set<String> codes : dealerGroupMap.values()){
			for(String code : codes){
				Set<String> codeSet = dealerCodeMap.get(code);
				if(codeSet==null){
					codeSet = new Set<String>();
				}
				codeSet.addAll(codes);
				dealerCodeMap.put(code, codeSet);
			}
		}
		return dealerCodeMap;
	}
	public static Map<String, Set<String>> getDealerCodeToGroupNameMap(){
		Map<String, Set<String>> dealerCodeToGroupNameMap = new Map<String, Set<String>>();
		for(GC_CVA_DealerCodeGroup__mdt rec : [
			SELECT Id, Dealer_Codes__c, Group_Name__c, Countries__c
			FROM GC_CVA_DealerCodeGroup__mdt
		]){
			if(!String.isBlank(rec.Dealer_Codes__c) && String.isNotBlank(rec.Group_Name__c)){
				for(String dealerCode : rec.Dealer_Codes__c.split(',')){
					dealerCode = dealerCode.trim();
					if(String.isNotBlank(dealerCode)){
						Set<String> groups = dealerCodeToGroupNameMap.get(dealerCode);
						if(groups==null){
							groups = new Set<String>();
						}
						groups.add(rec.Group_Name__c);
						dealerCodeToGroupNameMap.put(dealerCode, groups);
					}
				}
			}
		}
		return dealerCodeToGroupNameMap;
	}
	public static Map<String, Set<String>> getDealerGroupNameToDealerCodeMap(){
		Map<String, Set<String>> dealerGroupMap = new Map<String, Set<String>>();
		for(GC_CVA_DealerCodeGroup__mdt rec : [
			SELECT Id, Dealer_Codes__c, Group_Name__c, Countries__c
			FROM GC_CVA_DealerCodeGroup__mdt
		]){
			if(!String.isBlank(rec.Dealer_Codes__c) && String.isNotBlank(rec.Group_Name__c)){
				Set<String> codes = new Set<String>();
				for(String dealerCode : rec.Dealer_Codes__c.split(',')){
					dealerCode = dealerCode.trim();
					if(String.isNotBlank(dealerCode)){
						codes.add(dealerCode);
					}
				}
				if(!codes.isEmpty()){
					dealerGroupMap.put(rec.Group_Name__c, codes);
				}
			}
		}
		return dealerGroupMap;
	}

	public static Set<String> getDealerGroupsByCountryCode(String countryCode){
		Set<String> dealerGroups = new Set<String>();
		for(GC_CVA_DealerCodeGroup__mdt rec : [
			SELECT Id, Dealer_Codes__c, Group_Name__c, Countries__c
			FROM GC_CVA_DealerCodeGroup__mdt
		]){
			if(String.isNotBlank(rec.Dealer_Codes__c) && String.isNotBlank(rec.Group_Name__c)){
				if(String.isNotBlank(rec.Countries__c)){
					for(String country : rec.Countries__c.split(',')){
						country = country.trim();
						if(String.isNotBlank(country) && country==countryCode){
							dealerGroups.add(rec.Group_Name__c);
							break;
						}
					}
				}
			}
		}
		return dealerGroups;
	}
}