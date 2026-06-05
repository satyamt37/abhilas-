public with sharing class GC_CVA_EBS_CreateParty_Callout implements database.AllowsCallouts {
    
    public static List<ResponseWrapper> createPartyRequests(List<Id> stagingIds){
        String INVALID_STAGING_MESSAGE = System.Label.GC_CVA_EBS_CreatePartyRequest_Error;
        String aftermarketProspect = GC_CVA_Utilities.getSetting('Record Type', 'Aftermarket Prospect', 'GC_CVA_CreateQuoteController');
        GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(); // perform DML operations in user mode
        if(stagingIds.isEmpty()){
            throwAuraException(INVALID_STAGING_MESSAGE);
        }
        List<CVA_EBS_Staging__c> stagingRecords = [
            SELECT Id, Name, CS_Customer_Number__c, CS_ID__c, Account_Name__c, Account_Name__r.RecordType.DeveloperName, Account_Name__r.Registry_ID__c, 
            		Account_Name__r.Name, Account_Name__r.SOURCE__c, Legal_Name__c, Bill_To_Location_ID__c, Bill_To_Address_Line_1__c, Bill_To_Address_Line_2__c, Bill_To_City__c, 
            		Bill_To_County__c, Bill_To_State__c, Bill_To_Zip_Postal_Code__c, Install_At_Location_ID__c, Install_At_Address_Line_1__c, 
            		Install_At_Address_Line_2__c, Install_At_City__c, Install_At_County__c, Install_At_State__c, Install_At_Zip_Postal_Code__c, Quote_Source__c, 
            		Ship_To_Location_ID__c, Ship_To_Address_Line_1__c, Ship_To_Address_Line_2__c, Ship_To_City__c, Ship_To_County__c, Ship_To_State__c, 
            		Ship_To_Zip_Postal_Code__c, CVA_EBS_Bill_To_Address__c, CVA_EBS_Ship_To_Address__c, CVA_EBS_Install_At_Address__c, Registry_ID__c, 
					Opportunity_Name__c, Opportunity_Name__r.AccountId, Opportunity_Name__r.Account.Registry_ID__c
            FROM CVA_EBS_Staging__c
            WHERE Id IN :stagingIds
			WITH USER_MODE
        ];
        if(stagingRecords.isEmpty()){
            throwAuraException(INVALID_STAGING_MESSAGE);
        }
		Map<String, CVA_EBS_Address__c> stagingAddressMap = new Map<String, CVA_EBS_Address__c>();
		for(CVA_EBS_Staging__c rec : stagingRecords){
			if(rec.CVA_EBS_Bill_To_Address__c!=null){
				stagingAddressMap.put(rec.CVA_EBS_Bill_To_Address__c, null);
			}
			if(rec.CVA_EBS_Ship_To_Address__c!=null){
				stagingAddressMap.put(rec.CVA_EBS_Ship_To_Address__c, null);
			}
			if(rec.CVA_EBS_Install_At_Address__c!=null){
				stagingAddressMap.put(rec.CVA_EBS_Install_At_Address__c, null);
			}
		}
		if(!stagingAddressMap.isEmpty()){
			for(CVA_EBS_Address__c addr : [
				SELECT Id, Location_ID__c, Site_Use__c FROM CVA_EBS_Address__c 
				WHERE Id IN :stagingAddressMap.keySet() WITH USER_MODE
			]){
				stagingAddressMap.put(addr.Id, addr);
			}
		}

		List<ResponseWrapper> response = new List<ResponseWrapper>();
        GC_CVA_EBS_CreateParty_Models.PartyRequest partyRequest = generatePartyRequest(stagingRecords, stagingAddressMap);
        List<GC_CVA_EBS_CreateParty_Models.PartyResponse> partyResponse = sendRequest(partyRequest);
        Map<Id, CVA_EBS_Staging__c> stagingMap = new Map<Id, CVA_EBS_Staging__c>(stagingRecords);
        List<CVA_EBS_Staging__c> stagingRecordsToUpdate = new List<CVA_EBS_Staging__c>();
        List<Account> stagingAccountsToUpdate = new List<Account>();
        if(partyResponse!=null && !partyResponse.isEmpty()){
            for(GC_CVA_EBS_CreateParty_Models.PartyResponse resp : partyResponse){
				CVA_EBS_Staging__c rec = stagingMap.get(resp.STAGING_ID);
				ResponseWrapper rw = new ResponseWrapper();
				rw.id = resp.STAGING_ID;
				rw.isSuccess = false;
				rw.message = resp.MESSAGE;
				if(resp.SEVERITY.toUpperCase()=='INFO'){
					rw.isSuccess = true;
					stagingRecordsToUpdate.add(
						new CVA_EBS_Staging__c(
							Id=rec.Id,
							Account_Name__c=rec.Account_Name__c,
							Registry_Id__c=resp.PARTY_NUMBER,
							Bill_To_Location_Id__c=resp.BILL_TO_SITE_USE_ID,
							Ship_To_Location_Id__c=resp.SHIP_TO_SITE_USE_ID,
							Install_At_Location_Id__c=resp.INSTALL_AT_SITE_USE_ID,
							Party_Response_Status__c=resp.CODE,
							Party_Response_Message__c=resp.MESSAGE,
                            CS_Customer_Number__c = resp.CUSTOMER_NUMBER
						)
					);
					if(rec.Account_Name__c!=null && rec.Account_Name__r.RecordType.DeveloperName==aftermarketProspect){
						stagingAccountsToUpdate.add(
							new Account(
								Id=rec.Account_Name__c,
								CCAN__c=resp.CUSTOMER_NUMBER,
								Registry_ID__c = resp.PARTY_NUMBER,
								ACCOUNT_EXT_ID__c = 'UN' + rec.Account_Name__r.SOURCE__c + resp.CUSTOMER_NUMBER
							)
						);
					}
				}
				response.add(rw);
            }
        }
        if(!stagingRecordsToUpdate.isEmpty()){
			Map<String, String> registryIds = new Map<String, String>();
			for(CVA_EBS_Staging__c rec : stagingRecordsToUpdate){
				if(rec.Account_Name__c!=null){
					registryIds.put(rec.Account_Name__c, rec.Registry_Id__c);
				}
			}
			for(CVA_EBS_Staging__c rec : [
				SELECT Id, Account_Name__c, Registry_Id__c
				FROM CVA_EBS_Staging__c 
				WHERE Account_Name__c IN :registryIds.keySet() AND Id NOT IN :stagingRecordsToUpdate
			]){
				String registryId = registryIds.get(rec.Account_Name__c);
				if(registryId!=null){
					rec.Registry_Id__c = registryId;
					stagingRecordsToUpdate.add(rec);
				}
			}
            ssv.doUpdate(stagingRecordsToUpdate);
        }
        system.debug('#############################'+stagingAccountsToUpdate);
        if(!stagingAccountsToUpdate.isEmpty()){
            ssv.doUpdate(stagingAccountsToUpdate);
        }
		return response;
    }

	@AuraEnabled 
    public static ResponseWrapper createPartyRequest(Id stagingId){
        List<Id> stagingIds = new List<Id>{stagingId};
		ResponseWrapper response = new ResponseWrapper();
		response.id = stagingId;
		response.isSuccess = false;
		response.message = System.Label.GC_CVA_Processing_Error;
		List<ResponseWrapper> responseList = createPartyRequests(stagingIds);
		if(responseList!=null && responseList.size()>0){
			response = responseList[0];
		}
		return response;
    }
    
    private static GC_CVA_EBS_CreateParty_Models.PartyRequest generatePartyRequest(List<CVA_EBS_Staging__c> stagingRecords, Map<String, CVA_EBS_Address__c> stagingAddressMap){
        String BILL_TO = GC_CVA_Utilities.getSetting('Field', 'Site Use - Bill', null);
        String SHIP_TO = GC_CVA_Utilities.getSetting('Field', 'Site Use - Ship', null);
        String INSTALL_AT = GC_CVA_Utilities.getSetting('Field', 'Site Use - Install', null);
        GC_CVA_EBS_CreateParty_Models.PartyRequest request = new GC_CVA_EBS_CreateParty_Models.PartyRequest();
        List<GC_CVA_EBS_CreateParty_Models.Party> baseParties = new List<GC_CVA_EBS_CreateParty_Models.Party>();
        String source = GC_CVA_Utilities.getSetting('Source Database', 'Aftermarket Prospect', 'GC_CVA_QuoteUtility');
        String recName = source + '_CUSTOMER';
        GC_CVA_EBS_PartyRequest__mdt partyRequestMetadata;
        try{
            System.debug('recName' + recName);
            partyRequestMetadata = GC_CVA_EBS_PartyRequest__mdt.getInstance(recName);
            System.debug('partyRequestMetadata' + partyRequestMetadata);
            request = (GC_CVA_EBS_CreateParty_Models.PartyRequest) populateRequestData(request, partyRequestMetadata, GC_CVA_EBS_CreateParty_Models.PartyRequest.class);
            System.debug('request' + request);
            Long trxId = System.currentTimeMillis();
            System.debug('XML_ID=' + String.valueOf(trxId));
            request.XML_ID = '' + String.valueOf(trxId);
            request.Party = new List<GC_CVA_EBS_CreateParty_Models.Party>();
            List<GC_CVA_EBS_PartyRequest_Party__mdt> parties = GC_CVA_EBS_PartyRequest_Party__mdt.getAll().values();
            List<GC_CVA_EBS_PartyRequest_Address__mdt> addresses = GC_CVA_EBS_PartyRequest_Address__mdt.getAll().values();
            for(GC_CVA_EBS_PartyRequest_Party__mdt partyMetadata : parties){
                if(partyMetadata.GC_CVA_EBS_PartyRequest__c==partyRequestMetadata.Id){
                    GC_CVA_EBS_CreateParty_Models.Party partyObj = new GC_CVA_EBS_CreateParty_Models.Party();
                   	partyObj.Address = new List<GC_CVA_EBS_CreateParty_Models.Address>();
                    partyObj.Bank = new List<GC_CVA_EBS_CreateParty_Models.Bank>();
					partyObj.Bank.add(generateEmptyBank());
                    partyObj.AdditionalInfo = new GC_CVA_EBS_CreateParty_Models.AdditionalInfo();
                    partyObj.CustomerAdditionalInfo = new GC_CVA_EBS_CreateParty_Models.CustomerAdditionalInfo();
                    partyObj.PhoneInfo = new GC_CVA_EBS_CreateParty_Models.PhoneInfo();
                    partyObj.RelatedParty = new List<GC_CVA_EBS_CreateParty_Models.RelatedParty>();
					partyObj.RelatedParty.add(generateEmptyRelatedParty());
                    partyObj = (GC_CVA_EBS_CreateParty_Models.Party) populateRequestData(partyObj, partyMetadata, GC_CVA_EBS_CreateParty_Models.Party.class);
                    for(GC_CVA_EBS_PartyRequest_Address__mdt addrMetadata : addresses){
                        if(addrMetadata.GC_CVA_EBS_PartyRequest_Party__c==partyMetadata.Id){
                            GC_CVA_EBS_CreateParty_Models.Address addr = new GC_CVA_EBS_CreateParty_Models.Address();
                            addr.ContactInfo = new List<GC_CVA_EBS_CreateParty_Models.ContactInfo>();
                            addr = (GC_CVA_EBS_CreateParty_Models.Address) populateRequestData(addr, addrMetadata, GC_CVA_EBS_CreateParty_Models.Address.class);
                            partyObj.Address.add(addr);
                        }
                    }
                    baseParties.add((partyObj));
                }
            }
            if(!baseParties.isEmpty()){
                for(CVA_EBS_Staging__c rec : stagingRecords){
                    for(GC_CVA_EBS_CreateParty_Models.Party baseParty : baseParties){
						// grab the Registry Id from the staging record
						String OLFM_ID = rec.Registry_ID__c; 
						// if null, grab Registry Id from the account record
						if(OLFM_ID==null && rec.Account_Name__c!=null){ 
							OLFM_ID = rec.Account_Name__r.Registry_ID__c;
						}
						// if still null then, grab Registry Id from the opportunity's account record
						if(OLFM_ID==null && rec.Opportunity_Name__c!=null && rec.Opportunity_Name__r.AccountId!=null){ 
							OLFM_ID = rec.Opportunity_Name__r.Account.Registry_ID__c;
						}
                        //end
                        String csId = rec.CS_ID__c;
						GC_CVA_EBS_CreateParty_Models.Party recParty = (GC_CVA_EBS_CreateParty_Models.Party) JSON.deserialize(JSON.serialize(baseParty), GC_CVA_EBS_CreateParty_Models.Party.class);
						recParty.STAGING_ID = rec.Id;
                        recParty.CS_ID = csId;
                        recParty.OLFM_ID = OLFM_ID;
                        recParty.LEGAL_NAME = (rec.Legal_Name__c!=null) ? rec.Legal_Name__c : ( (rec.Account_Name__c!=null) ? rec.Account_Name__r.Name : null );
                        if(recParty.Address!=null && !recParty.Address.isEmpty()){
                            for(GC_CVA_EBS_CreateParty_Models.Address addr : recParty.Address){
                                if(addr.SITE_USE==BILL_TO){
                                    if(rec.CVA_EBS_Bill_To_Address__c != null) {
										CVA_EBS_Address__c ebsAddress = stagingAddressMap.get(rec.CVA_EBS_Bill_To_Address__c);
										if(ebsAddress!=null && ebsAddress.Site_Use__c==BILL_TO){
											addr.OLFM_SITE_USE_ID = ebsAddress.Location_ID__c;
										} else {
											addr.OLFM_SITE_USE_ID = null;
										}
                                    } else {
                                        addr.OLFM_SITE_USE_ID = null;
                                    }
                                    addr.ADDRESS_LINE_1 = rec.Bill_To_Address_Line_1__c;
                                    addr.ADDRESS_LINE_2 = rec.Bill_To_Address_Line_2__c;
                                    addr.CITY = rec.Bill_To_City__c;
                                    addr.COUNTY = rec.Bill_To_County__c;
                                    addr.STATE = rec.Bill_To_State__c;
                                    addr.POSTAL_CODE = rec.Bill_To_Zip_Postal_Code__c;
                                } else if(addr.SITE_USE==INSTALL_AT){
									if(rec.CVA_EBS_Install_At_Address__c != null) {
										CVA_EBS_Address__c ebsAddress = stagingAddressMap.get(rec.CVA_EBS_Install_At_Address__c);
										if(ebsAddress!=null && ebsAddress.Site_Use__c==INSTALL_AT){
											addr.OLFM_SITE_USE_ID = ebsAddress.Location_ID__c;
										} else {
											addr.OLFM_SITE_USE_ID = null;
										}
                                    } else {
                                        addr.OLFM_SITE_USE_ID = null;
                                    }
                                    addr.ADDRESS_LINE_1 = rec.Install_At_Address_Line_1__c;
                                    addr.ADDRESS_LINE_2 = rec.Install_At_Address_Line_2__c;
                                    addr.CITY = rec.Install_At_City__c;
                                    addr.COUNTY = rec.Install_At_County__c;
                                    addr.STATE = rec.Install_At_State__c;
                                    addr.POSTAL_CODE = rec.Install_At_Zip_Postal_Code__c;
                                } else if(addr.SITE_USE==SHIP_TO){
                                    if(rec.CVA_EBS_Ship_To_Address__c != null) {
										CVA_EBS_Address__c ebsAddress = stagingAddressMap.get(rec.CVA_EBS_Ship_To_Address__c);
										if(ebsAddress!=null && ebsAddress.Site_Use__c==SHIP_TO){
											addr.OLFM_SITE_USE_ID = ebsAddress.Location_ID__c;
										} else {
											addr.OLFM_SITE_USE_ID = null;
										}
                                    } else {
                                        addr.OLFM_SITE_USE_ID = null;
                                    }
                                    addr.ADDRESS_LINE_1 = rec.Ship_To_Address_Line_1__c;
                                    addr.ADDRESS_LINE_2 = rec.Ship_To_Address_Line_2__c;
                                    addr.CITY = rec.Ship_To_City__c;
                                    addr.COUNTY = rec.Ship_To_County__c;
                                    addr.STATE = rec.Ship_To_State__c;
                                    addr.POSTAL_CODE = rec.Ship_To_Zip_Postal_Code__c;
                                }
								addr.ContactInfo.add(generateEmptyContact());
                            }
                        }
                        request.Party.add(recParty);
                    }
                }
                
            }
        } catch(Exception e){
            System.debug(e.getMessage());
            System.debug(e.getLineNumber());
            throwAuraException(e.getMessage());
        }
		System.debug('request=>');
		System.debug(JSON.serializePretty(request));
        return request;
    }
    
    private static List<GC_CVA_EBS_CreateParty_Models.PartyResponse> sendRequest(GC_CVA_EBS_CreateParty_Models.PartyRequest requestBody){
        String PROCESSING_ERROR = System.Label.GC_CVA_Processing_Error;
        List<GC_CVA_EBS_CreateParty_Models.PartyResponse> partyResponse = new List<GC_CVA_EBS_CreateParty_Models.PartyResponse>();
        Http http = new Http();
        HttpRequest request = new HttpRequest();
		String timeoutString = GC_CVA_Utilities.getSetting('Setting', 'Timeout', 'GC_CVA_EBS_CreateParty_Callout');
		Integer timeoutValue = (timeoutString!=null) ? Integer.valueOf(timeoutString) : 30000; // default to 30 seconds
        String endpoint = GC_CVA_Utilities.getSetting('Setting', 'GC_CVA_EBS_CreateParty_CalloutURL', null);
        request.setMethod('POST');
        request.setBody(JSON.serialize(requestBody));
        request.setEndpoint(endpoint);
		request.setTimeout(timeoutValue);
        System.debug('Request body: ' + JSON.serializePretty(requestBody));
        System.debug('Request: ' + request);
        try{
            HttpResponse response = http.send(request);
            System.debug('got response? ' + JSON.serializePretty(JSON.deserializeUntyped(response.getBody())));
            String jsonStr = response.getbody();  
            Integer socStatusCode = response.getStatusCode();
            System.debug(jsonStr);
            if(socStatusCode != 200){
                String message = PROCESSING_ERROR + ' :: ' + response.getStatus();
                throwAuraException(message);
            }
            if (String.isnotblank(response.getbody())){
                try{
                	GC_CVA_EBS_CreateParty_Models.PartyResponseWrapper wrappedResponse = (GC_CVA_EBS_CreateParty_Models.PartyResponseWrapper)JSON.deserialize(jsonStr,GC_CVA_EBS_CreateParty_Models.PartyResponseWrapper.class);
                	partyResponse = wrappedResponse.PartyResponse;
                } catch(Exception e){
                    if(e.getMessage().containsIgnoreCase('Illegal value for primitive')){
                        Map<String, Object> unmappedResponse = (Map<String, Object>) JSON.deserializeUntyped(jsonStr);
                        if(unmappedResponse.containsKey('PartyResponse')){
                            for(Object item : (List<Object>) unmappedResponse.get('PartyResponse')){
                                Map<String, Object> itemMap = (Map<String, Object>) item;
                                for(String key : itemMap.keySet()){
                                    if(itemMap.get(key) instanceof String){
                                        itemMap.put(key, itemMap.get(key));
                                    } else {
                                        itemMap.put(key, null);
                                    }
                                }
                                item = itemMap;
                            }
                            jsonStr = JSON.serialize(unmappedResponse);
                GC_CVA_EBS_CreateParty_Models.PartyResponseWrapper wrappedResponse = (GC_CVA_EBS_CreateParty_Models.PartyResponseWrapper)JSON.deserialize(jsonStr,GC_CVA_EBS_CreateParty_Models.PartyResponseWrapper.class);
                partyResponse = wrappedResponse.PartyResponse;
                        } else {
                            throwAuraException(e.getMessage());
                        }
                    } else {
                        throwAuraException(e.getMessage());
                    }
                }
            }
        } catch(Exception e){
            System.debug(e.getMessage());
            System.debug(e.getLineNumber());
            throwAuraException(e.getMessage());
        }
        return partyResponse;
    }
    
    private static Object populateRequestData(Object request, SObject data, System.Type apexType){
        Map<String, Schema.SObjectField> fieldMap = data.getSObjectType().getDescribe().fields.getMap();
        Map<String, Object> objMap = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(request));
        Map<String, String> subClasses = new Map<String, String>{
            'CustomerInfo' => 'CustomerAdditionalInfo'
        };
        for(Schema.SObjectField field : fieldMap.values()){
            String fieldName = field.getDescribe().getName();
            String fieldLabel = fieldName.replace('__c', '');
            String subFieldName = fieldName.split('_')[0];
            String subFieldLabel = fieldLabel.replace(subFieldName+'_', '');
            if(field.getDescribe().isCustom()){
                if(objMap.containsKey(fieldLabel)){
                	objMap.put(fieldLabel, data.get(fieldName));
                } else if(objMap.containsKey(subFieldName) || subClasses.containsKey(subFieldName)){
                    if(subClasses.containsKey(subFieldName)){
                        subFieldName = subClasses.get(subFieldName);
                    }
                    System.debug('subFieldName='+subFieldName);
                    Map<String, Object> subFieldMap = (Map<String, Object>) objMap.get(subFieldName);
                    subFieldMap.put(subFieldLabel, data.get(fieldName));
                    objMap.put(subFieldName, subFieldMap);
                }
            }
        }
        request = JSON.deserialize(JSON.serialize(objMap), apexType);
        return request;
    }

	private static GC_CVA_EBS_CreateParty_Models.ContactInfo generateEmptyContact(){
		GC_CVA_EBS_CreateParty_Models.ContactInfo record = new GC_CVA_EBS_CreateParty_Models.ContactInfo();
		Map<String, Object> recordMap = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(record));
		for(String key : recordMap.keySet()){
			if(key!='ContactPhoneInfo'){
				recordMap.put(key, '');
			}
		}
		record = (GC_CVA_EBS_CreateParty_Models.ContactInfo) JSON.deserialize(JSON.serialize(recordMap), GC_CVA_EBS_CreateParty_Models.ContactInfo.class);
		GC_CVA_EBS_CreateParty_Models.ContactPhoneInfo info = new GC_CVA_EBS_CreateParty_Models.ContactPhoneInfo();
		Map<String, Object> infoMap = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(info));
		for(String key : infoMap.keySet()){
			infoMap.put(key, '');
		}
		record.ContactPhoneInfo = new List<GC_CVA_EBS_CreateParty_Models.ContactPhoneInfo>();
		record.ContactPhoneInfo.add((GC_CVA_EBS_CreateParty_Models.ContactPhoneInfo) JSON.deserialize(JSON.serialize(infoMap), GC_CVA_EBS_CreateParty_Models.ContactPhoneInfo.class));
		return record;
	}
	
	private static GC_CVA_EBS_CreateParty_Models.Bank generateEmptyBank(){
		GC_CVA_EBS_CreateParty_Models.Bank record = new GC_CVA_EBS_CreateParty_Models.Bank();
		Map<String, Object> recordMap = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(record));
		for(String key : recordMap.keySet()){
			if(key!='AccountOwners'){
				recordMap.put(key, '');
			}
		}
		record = (GC_CVA_EBS_CreateParty_Models.Bank) JSON.deserialize(JSON.serialize(recordMap), GC_CVA_EBS_CreateParty_Models.Bank.class);
		GC_CVA_EBS_CreateParty_Models.AccountOwner info = new GC_CVA_EBS_CreateParty_Models.AccountOwner();
		Map<String, Object> infoMap = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(info));
		for(String key : infoMap.keySet()){
			infoMap.put(key, '');
		}
		record.AccountOwners = new List<GC_CVA_EBS_CreateParty_Models.AccountOwner>();
		record.AccountOwners.add((GC_CVA_EBS_CreateParty_Models.AccountOwner) JSON.deserialize(JSON.serialize(infoMap), GC_CVA_EBS_CreateParty_Models.AccountOwner.class));
		return record;
	}
	
	private static GC_CVA_EBS_CreateParty_Models.RelatedParty generateEmptyRelatedParty(){
		GC_CVA_EBS_CreateParty_Models.RelatedParty record = new GC_CVA_EBS_CreateParty_Models.RelatedParty();
		Map<String, Object> recordMap = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(record));
		for(String key : recordMap.keySet()){
			recordMap.put(key, '');
		}
		record = (GC_CVA_EBS_CreateParty_Models.RelatedParty) JSON.deserialize(JSON.serialize(recordMap), GC_CVA_EBS_CreateParty_Models.RelatedParty.class);
		return record;
	}

	private static void throwAuraException(String message){
		AuraHandledException e = new AuraHandledException(message);
        e.setMessage(message); // for testing
        throw e;
	}

	public inherited sharing class ResponseWrapper{
		@AuraEnabled public String id{get;set;}
		@AuraEnabled public Boolean isSuccess{get;set;}
		@AuraEnabled public String message{get;set;}
	}
}