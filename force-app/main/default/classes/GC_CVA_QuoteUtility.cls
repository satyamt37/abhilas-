public with sharing class GC_CVA_QuoteUtility {
	//saving items here in system mode so we don't have to make fields editable that we want to keep locked down
	private static final GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE);
	private static final Boolean isApiActive = GC_CVA_Utilities.isFeatureActive('Offers_and_Buydowns_API');
	
	private static Boolean isCvaUser = (Test.isRunningTest()) ? true : GC_CVA_Utilities.isCvaUser();
	private static Map<String, GC_CVA_Utilities.CustomSetting> customSettings = new Map<String, GC_CVA_Utilities.CustomSetting>{
			'aftermarketProspect' => new GC_CVA_Utilities.CustomSetting('Record Type', 'Aftermarket Prospect', 'GC_CVA_CreateQuoteController'),
			'unisonCustomer' => new GC_CVA_Utilities.CustomSetting('Record Type', 'Unison Customer', 'GC_CVA_CreateQuoteController'),
			'sourceDBs' => new GC_CVA_Utilities.CustomSetting('Source Database', 'Unison_Customer_Account_Type', 'GC_CVA_CreateQuoteController'),
			'source_CFAS' => new GC_CVA_Utilities.CustomSetting('Source Database', 'Aftermarket Prospect', 'GC_CVA_QuoteUtility'),
			'source_CFSC' => new GC_CVA_Utilities.CustomSetting('Source Database', 'Customer Account', 'GC_CVA_QuoteUtility'),
			'aftermarketOpportunity' => new GC_CVA_Utilities.CustomSetting('Record Type', 'Opportunity', null),
			'aftermarketProspectSource' => new GC_CVA_Utilities.CustomSetting('Source Database', 'Aftermarket Prospect', 'GC_CVA_QuoteUtility'),
			'discountRecordType' => new GC_CVA_Utilities.CustomSetting('Record Type', 'CVA Quote Catalog Discounts', null),
			'aftermarketQuoteRecordTypeName' => new GC_CVA_Utilities.CustomSetting('Record Type', 'Quote', null)
	};
	private static Map<String, List<String>> quoteSettings = GC_CVA_Utilities.getSettings(customSettings);
	private static String aftermarketProspect = getQuoteSetting('aftermarketProspect');
	private static List<String> sourceDBs = quoteSettings.get('sourceDBs');
	private static String unisonCustomer = getQuoteSetting('unisonCustomer');
	private static String source_CFAS = getQuoteSetting('source_CFAS');
	private static String source_CFSC = getQuoteSetting('source_CFSC');
	private static String aftermarketOpportunity = getQuoteSetting('aftermarketOpportunity');
	private static String aftermarketProspectSource = getQuoteSetting('aftermarketProspectSource');
	private static String discountRecordType = getQuoteSetting('discountRecordType');
	private static String aftermarketQuoteRecordTypeName = getQuoteSetting('aftermarketQuoteRecordTypeName');

	@AuraEnabled
	public static GC_CVA_QuoteModels.CVAOpportunity getCvaQuote(Id oppId){
			system.debug('opp id = ' + OppId);
			GC_CVA_QuoteModels.CVAOpportunity cvaQuote = new GC_CVA_QuoteModels.CVAOpportunity();
			try {
					Opportunity opp = [
							SELECT Id, Name, Customer_Tax_Rate__c, Account.CurrencyIsoCode, Dealer__c, CVA_Install_At_To_Address_1__c, Renewal__c, Renewal_Opt_Out__c, Renewal_Batch_Status__c,
											CVA_Install_At_To_Address_2__c, CVA_Install_At_City__c, CVA_Install_At_State_Province__c, Quote_Expiration_Date__c, Customer_Requested_Info__c,
											CVA_Install_At_Zip_Postal_Code__c, CVA_Install_At_Country__c, CVA_Bill_To_Address1__c, CVA_Bill_To_Address2__c,
											CVA_Bill_To_City__c, CVA_Bill_To_State_Province__c, CVA_Bill_To_Zip_Postal_Code__c, CVA_Bill_to_Country__c, 
											AccountId, Account.Name, CVA_Contact__c, Account.Account_Ship_To_Address1__c, Account.Account_Ship_To_Address2__c, Account.Registry_ID__c,
											Account.Account_Ship_To_City__c, Account.Account_Ship_To_State_Province__c, Account.Account_Ship_To_Zip_Postal_Code__c, Account.SOURCE__c, 
											Account.Account_Ship_To_Country__c, Account.BillingStreet, Account.BillingCity, Account.BillingState, Account.BillingPostalCode, 
											Account.RecordType.DeveloperName, CVA_Contact_First_Name__c, CVA_Contact_Last_Name__c, CVA_Contact_Email__c, CVA_Contact_Mobile__c, CVA_Contact_1_Signor__c, CVA_Contact_1_Type__c, 
											CVA_Contact_2_First_Name__c, CVA_Contact_2_Last_Name__c, CVA_Contact_2_Email__c, CVA_Contact_2_Phone__c, CVA_Contact2__c, CVA_Contact_2_Signor__c, CVA_Contact_2_Type__c, 
											CVA_Contact_3_First_Name__c, CVA_Contact_3_Last_Name__c, CVA_Contact_3_Email__c, CVA_Contact_3_Phone__c, CVA_Contact3__c, CVA_Contact_3_Signor__c, CVA_Contact_3_Type__c, 
											Dealer__r.Name, Dealer__r.Dealer_Code_del__c, Dealer__r.Supplier_Number__c, Information_Sharing_Verification__c, Identity_Verification__c, 
											Offer_Case_Opened__c, CVA_Reference_Number_Auto__c, Docusign_Customer_Signed_Date__c, CVA_Ship_To_Address_1__c, Dealer_Managing_Invoicing__c, 
											CVA_Ship_To_Address_2__c, CVA_Ship_To_City__c, CVA_Ship_To_State_Province__c, CVA_Ship_To_Postal_Code__c, CVA_Ship_To_Country__c, CVA_Document_Upload__c , Customer_Docs__c,
											Dealer_Salesperson__c, DocuSign_Envelope_sent_Date__c,CVA_Participant_Override__c
							FROM Opportunity 
							WHERE RecordType.DeveloperName = :aftermarketOpportunity
							AND Id = :String.escapeSingleQuotes(oppId)
							WITH USER_MODE
					];
					cvaQuote.id = opp.Id;
					cvaQuote.quoteDetail = new GC_CVA_QuoteModels.CVAQuoteDetail(opp);
					cvaQuote.quoteDetail.envelopeSentDate = String.valueOf(opp.Docusign_Envelope_Sent_Date__c);
					Map<Id, Id> quoteToOfferMap = new Map<Id, Id>();
					Map<Id, List<CVA_Quote_Discounts__c>> discountMap = new Map<Id, List<CVA_Quote_Discounts__c>>();
					List<Quote> productQuotes = [
							SELECT Id, Name, CVA_Quote_Product__c, CVA_Serial_Number__c, Equipment_Status__c,Aftermarket_Sale_Identifier__c, Filter_Discount_Code__c,Labor_Rate_Code__c,
									(   SELECT Id, CVA_Quote_Catalog__c, CVA_Description__c, CVA_Price_Id__c, CVA_Hours__c, Digital_Service__c, PM_Description__c, Term__c, CVA_Value__c, CVA_Discounts_Applied__c, 
													CVA_Customer_Cost__c, CVA_Customer_Sales_Tax__c, CVA_Offer_Accepted__c, CVA_County_Tax__c, CVA_City_Tax__c, CVA_State_Tax__c, CVA_District_Tax__c,CVA_Quote_Catalog__r.PM_Description__c, 
													CVA_Quote_Catalog__r.Term__c, CVA_Quote_Catalog__r.Digital_Service__c, CVA_Quote_Catalog__r.Hours__c, CVA_Quote_Catalog__r.Name, Product_Group__c, CVA_Filter_Discount_Amount__c
											FROM CVA_Quote_Offers__r)
							FROM Quote WHERE OpportunityId = :String.escapeSingleQuotes(opp.Id)
							WITH USER_MODE
					];
					
					for(Quote product : productQuotes){
							cvaQuote.products.add(new GC_CVA_QuoteModels.CVAProduct(product));
							if(!product.CVA_Quote_Offers__r.isEmpty()){
									quoteToOfferMap.put(product.Id, product.CVA_Quote_Offers__r[0].Id);
									discountMap.put(product.CVA_Quote_Offers__r[0].Id, new List<CVA_Quote_Discounts__c>());
							}
					}
					updateCvaEquipmentTotalPrice(productQuotes); // update the CVA_Equipment_Total_Price__c value for each quote
					if(!quoteToOfferMap.isEmpty()){
							for(CVA_Quote_Discounts__c discount : [
									SELECT Id, CVA_Quote_Offer__c, CurrencyIsoCode, CVA_Discount_Amount__c, CVA_Program_Code__c, Business_Unit__c, CVA_Quote_Catalog__c
									FROM CVA_Quote_Discounts__c WHERE CVA_Quote_Offer__c IN :quoteToOfferMap.values()               
									WITH USER_MODE
							]){
									List<CVA_Quote_Discounts__c> discounts = discountMap.get(discount.CVA_Quote_Offer__c);
									discounts.add(discount);
									discountMap.put(discount.CVA_Quote_Offer__c, discounts);
							}
							for(GC_CVA_QuoteModels.CVAProduct product : cvaQuote.products){
									Id offerId = quoteToOfferMap.get(product.id);
									if(offerId!=null){
											List<CVA_Quote_Discounts__c> discounts = discountMap.get(offerId);
											if(discounts!=null && !discounts.isEmpty()){
													product.discounts = new GC_CVA_QuoteModels.CVADiscounts(discounts);
											}
									}
							}
					}
			} catch(Exception e){
					System.debug('Exception occurred: ' + e.getMessage());  // Logs the exception message
					System.debug('Exception stack trace: ' + e.getStackTraceString());  // Logs the stack trace
	 
					throwAuraException(System.Label.GC_CVA_Invalid_Quote);
			}
			return cvaQuote;
	}

	@AuraEnabled 
	public static GC_CVA_QuoteModels.CVAOpportunity cloneCvaQuote(Id oppId){
			List<SObject> accessCheck = new List<SObject>();
			Map<String, Object> cvaQuote = new Map<String, Object>();
			try {
				accessCheck = AccessControllUtil.AccessCheck(oppId);
			} catch(Exception e) {
				System.debug('Exception occurred: ' + e.getMessage());  // Logs the exception message
				throwAuraException(System.Label.GC_CVA_Invalid_Quote);
			}
			if(accessCheck.size() > 0) {
					cvaQuote = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(getCvaQuote(oppId), false));
			} else { //user is unable to access the opportunity
				throwAuraException(System.Label.GC_CVA_Invalid_Quote);
			}
			Map<String, GC_CVA_Quote_Clone_Property__mdt> propertiesToKeep = new Map<String, GC_CVA_Quote_Clone_Property__mdt>();
			Map<String, GC_CVA_Quote_Clone_Property__mdt> classReferencesToKeep = new Map<String, GC_CVA_Quote_Clone_Property__mdt>();
			for(GC_CVA_Quote_Clone_Property__mdt property : GC_CVA_Quote_Clone_Property__mdt.getAll().values()){
				if(property.Type__c=='Object' || property.Type__c=='Object List'){
					classReferencesToKeep.put(property.Property__c, property);
				} else {
					propertiesToKeep.put(property.Property__c, property);
				}
			}
			String baseName = '';
			return (GC_CVA_QuoteModels.CVAOpportunity) JSON.deserialize(JSON.serialize(stripCloneValues(cvaQuote, baseName, propertiesToKeep, classReferencesToKeep)), GC_CVA_QuoteModels.CVAOpportunity.class);
	}

	private static Map<String, Object> stripCloneValues(Map<String, Object> obj, String baseName, 
					Map<String, GC_CVA_Quote_Clone_Property__mdt> propertiesToKeep, Map<String, GC_CVA_Quote_Clone_Property__mdt> classReferencesToKeep){
			for(String prop : obj.keySet()){
					String property = baseName + prop;
					if(GC_CVA_QuoteModels.innerClasses.containsKey(prop) && classReferencesToKeep.containsKey(property)){
							GC_CVA_Quote_Clone_Property__mdt reference = classReferencesToKeep.get(property);
							if(reference.Retain_all_properties__c){
									continue; // retain all of the data for this datapoint
							}
							if(obj.get(prop) instanceof List<Object>){
									List<Object> objList = new List<Object>();
									for(Object obj2 : (List<Object>) obj.get(prop)){
											objList.add(stripCloneValues((Map<String, Object>)obj2, baseName + prop + '.', propertiesToKeep, classReferencesToKeep));
									}
									obj.put(prop, objList);
							} else {
									obj.put(prop, stripCloneValues((Map<String, Object>)obj.get(prop), baseName + prop + '.', propertiesToKeep, classReferencesToKeep));
							}
					} else if(!propertiesToKeep.containsKey(property)){
							if(obj.get(prop) instanceof List<Object>){
									obj.put(prop, new List<Object>());
							} else if(GC_CVA_QuoteModels.innerClasses.containsKey(prop)){
									Type refType = Type.forName(GC_CVA_QuoteModels.innerClasses.get(prop));
									obj.put(prop, refType.newInstance());
							} else {
									obj.put(prop, null);
							}
					}
			}
			return obj;
	}

	@AuraEnabled
	public static GC_CVA_QuoteModels.CVAOpportunity saveCvaQuote(Map<String, Object> cvaQuoteMap){
			GC_CVA_QuoteModels.CVAOpportunity cvaQuote = (GC_CVA_QuoteModels.CVAOpportunity) JSON.deserialize(JSON.serialize(cvaQuoteMap), GC_CVA_QuoteModels.CVAOpportunity.class);
			return saveCvaQuote(cvaQuote);
	}

	public static GC_CVA_QuoteModels.CVAOpportunity saveCvaQuote(GC_CVA_QuoteModels.CVAOpportunity cvaQuote){
			GC_CVA_QuoteModels.CVAOpportunity updatedQuote;
			try {
					if(cvaQuote.quoteDetail!=null){ // quote details were passed in
							cvaQuote.id = saveQuoteDetails(cvaQuote);
					}
					if(cvaQuote.products!=null){ //products(quotes) were passed in
							saveQuoteProducts(cvaQuote);
					}
					updatedQuote = getCvaQuote(cvaQuote.id);
					if(cvaQuote.quoteDetail!=null){
							updatedQuote.quoteDetail.disclosure = cvaQuote.quoteDetail.disclosure;
							updatedQuote.quoteDetail.verification = cvaQuote.quoteDetail.verification;
							updatedQuote.quoteDetail.CVARenewal = cvaQuote.quoteDetail.CVARenewal;
							updatedQuote.quoteDetail.dealerManagingInvoice = cvaQuote.quoteDetail.dealerManagingInvoice;
					}
			} catch (Exception e) {
					System.debug('Error Line '+e.getLineNumber());
					throwAuraException(e.getMessage());
			}
			System.debug('updatedQuote ==>');
			System.debug(JSON.serializePretty(updatedQuote));
			return updatedQuote;
	}

	@AuraEnabled
	public static GC_CVA_QuoteModels.CVAOpportunity acceptCvaOffer(Id offerId){
			GC_CVA_QuoteModels.CVAOpportunity cvaQuote;
			try {
					CVA_Quote_Offer__c offer;
					if(offerId != null){
							try{
									offer = [
											SELECT Id, Quote__c, Quote__r.OpportunityId 
											FROM CVA_Quote_Offer__c WHERE Id = :String.escapeSingleQuotes(offerId) WITH USER_MODE
									];
							} catch(Exception e){
									throw new AuraHandledException(System.Label.GC_CVA_Invalid_Quote);
							}
					} else {
							throw new AuraHandledException(System.Label.GC_CVA_Invalid_Quote);
					}
					List<CVA_Quote_Offer__c> offers = new List<CVA_Quote_Offer__c>();
					for(CVA_Quote_Offer__c offr : [
							SELECT Id, CVA_Offer_Accepted__c FROM CVA_Quote_Offer__c WHERE Quote__c = :offer.Quote__c WITH USER_MODE
					]){
							if(offr.id == offerId){
									offr.CVA_Offer_Accepted__c = true;
							} else {
									offr.CVA_Offer_Accepted__c = false;
							}
							offers.add(offr);
					}
					Database.update(offers, false, System.AccessLevel.USER_MODE);
					cvaQuote = getCvaQuote(offer.Quote__r.OpportunityId);
			} catch(Exception e){
					System.debug(e.getLineNumber());
					System.debug(e.getMessage());
					throw new AuraHandledException(System.Label.GC_CVA_Invalid_Quote);
			}
			return cvaQuote;
	}

	public static Decimal handleNull(Decimal value){
			if(value==null){
					return 0;
			}
			return value;
	}

	// handle additional docusign recipients
	@AuraEnabled 
	public static List<GC_CVA_QuoteModels.Recipient> getDocusignRecipients(Id oppId){
			List<GC_CVA_QuoteModels.Recipient> recipients = new List<GC_CVA_QuoteModels.Recipient>();
			try{
					Opportunity opp = [
							SELECT Id, Copied_Recipient_1_Name__c, Copied_Recipient_1_Email__c, Copied_Recipient_2_Name__c, Copied_Recipient_2_Email__c, 
							Copied_Recipient_3_Name__c, Copied_Recipient_3_Email__c, Copied_Recipient_4_Name__c, Copied_Recipient_4_Email__c
							FROM Opportunity WHERE RecordType.DeveloperName = :aftermarketOpportunity AND Id = :String.escapeSingleQuotes(oppId)
							WITH USER_MODE 
					];
					for(Integer i=0; i<4; i++){
							String nameBase = 'Copied_Recipient_' + String.valueOf(i+1);
							String Name = (String) opp.get(nameBase + '_Name__c');
							String Email = (String) opp.get(nameBase + '_Email__c');
							if(String.isNotBlank(Name) && String.isNotBlank(Email)){
									recipients.add(new GC_CVA_QuoteModels.Recipient(Name, Email));
							}
					}
			} catch(Exception e){
					System.debug(e.getMessage());
					throwAuraException(System.Label.GC_CVA_Invalid_Quote);
			}
			return recipients;
	}

	@AuraEnabled
	public static List<GC_CVA_QuoteModels.Recipient> saveDocusignRecipients(Id oppId, List<Map<String, Object>> recipientList){
			List<GC_CVA_QuoteModels.Recipient> recipients = new List<GC_CVA_QuoteModels.Recipient>();
			for(Object recipient : recipientList){
					recipients.add((GC_CVA_QuoteModels.Recipient) JSON.deserialize(JSON.serialize(recipient), GC_CVA_QuoteModels.Recipient.class));
			}
			return saveDocusignRecipients(oppId, recipients);
	}

	public static List<GC_CVA_QuoteModels.Recipient> saveDocusignRecipients(Id oppId, List<GC_CVA_QuoteModels.Recipient> recipients){
			// run dml operations in USER_MODE
			GC_CVA_Utilities.SecureSave ssv2 = new GC_CVA_Utilities.SecureSave(System.AccessLevel.USER_MODE);
			Opportunity opp = new Opportunity();
			try{
					opp = [
							SELECT Id, Copied_Recipient_1_Name__c, Copied_Recipient_1_Email__c, Copied_Recipient_2_Name__c, Copied_Recipient_2_Email__c, 
							Copied_Recipient_3_Name__c, Copied_Recipient_3_Email__c, Copied_Recipient_4_Name__c, Copied_Recipient_4_Email__c
							FROM Opportunity WHERE RecordType.DeveloperName = :aftermarketOpportunity AND Id = :String.escapeSingleQuotes(oppId)
							WITH USER_MODE 
					];
					List<GC_CVA_QuoteModels.Recipient> finalList = new List<GC_CVA_QuoteModels.Recipient>();
					if(recipients!=null && !recipients.isEmpty()){
							for(GC_CVA_QuoteModels.Recipient recipient : recipients){
									if(String.isNotBlank(recipient.name) && String.isNotBlank(recipient.email)){
											finalList.add(recipient);
									}
							}
					}
					for(Integer i=0; i<4; i++){
							String nameBase = 'Copied_Recipient_' + String.valueOf(i+1);
							String Name;
							String Email;
							if(finalList.size()>i){
									Name = finalList[i].name;
									Email = finalList[i].email;
							}
							opp.put( nameBase + '_Name__c', Name);
							opp.put(nameBase + '_Email__c', Email);
					}
					ssv2.doUpdate(opp);
			} catch(Exception e){
						 System.debug('Exception occurred: ' + e.getMessage());  // Logs the exception message
					//System.debug('Exception stack trace: ' + e.getStackTraceString());  // Logs the stack trace
	 
					throwAuraException(System.Label.GC_CVA_Invalid_Quote);
			}
			return getDocusignRecipients(opp.Id);
	}

	/* private methods for saving and retrieving the various parts of the CVA Quote */

	private static Id saveQuoteDetails(GC_CVA_QuoteModels.CVAOpportunity cvaQuote){
			system.debug('cvaQuote======>'+cvaQuote);
	
			GC_CVA_QuoteUtility.AccountUtility au = new GC_CVA_QuoteUtility.AccountUtility();
			User curUser = [SELECT Id, AccountId, ContactId FROM User WHERE Id = :UserInfo.getUserId() WITH USER_MODE];
			String userCountry = GC_Utility.getCountry();
			Opportunity opp = new Opportunity();
			Id oppRecTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get(aftermarketOpportunity).getRecordTypeId();
			Boolean isDealer = GC_CVA_Utilities.getUserInfo().isDealer;
			GC_CVA_QuoteModels.CVAQuoteDetail quoteDetail = cvaQuote.quoteDetail;
			if(cvaQuote.id==null){ // create a new opportunity
					opp.Name = quoteDetail.quoteName;
					opp.Renewal__c =  quoteDetail.CVARenewal != null ? quoteDetail.CVARenewal : false; //Opportuinty Renewal
					opp.OwnerId = UserInfo.getUserId();
					opp.StageName = 'Proposal/Quote';
					opp.Amount = null;
					opp.CloseDate = System.today() + 120 ;
					opp.ForecastCategoryName = 'Pipeline';
					opp.Customer_Tax_Rate__c = quoteDetail.accountInfo.taxRate;
					opp.CurrencyIsoCode = UserInfo.getDefaultCurrency();
					opp.RecordTypeId = oppRecTypeId;
					opp.Information_Sharing_Verification__c = quoteDetail.verification != null ? quoteDetail.verification : false;
					opp.Identity_Verification__c = quoteDetail.disclosure != null ? quoteDetail.disclosure : false;
					opp.Dealer_Managing_Invoicing__c =  quoteDetail.dealerManagingInvoice != null ? quoteDetail.dealerManagingInvoice : false;
					opp.CVA_Participant_Override__c = quoteDetail.participantOverride != null ? quoteDetail.participantOverride : false; //US 45443
					if(isDealer){
							opp.Dealer__c = curUser.AccountId;
							opp.LeadSource = 'MCF CVA - Dealer';
							opp.Dealer_Salesperson__c = quoteDetail.dealerSalesperson;
							/*if(quoteDetail.isAftermarketOpp != null)
									opp.Aftermarket_Sale_Identifier__c = quoteDetail.isAftermarketOpp ? 'Aftermarket' : 'None';
							else
									opp.Aftermarket_Sale_Identifier__c= 'None';*/

					} else{
							opp.Dealer__c = quoteDetail.dealerId;
							opp.Dealer_Salesperson__c = quoteDetail.dealerSalesperson;
							opp.LeadSource = 'MCF CVA - Internal';
						 /* if(quoteDetail.afterMarketingIdentifier != null)
							 opp.Aftermarket_Sale_Identifier__c = quoteDetail.afterMarketingIdentifier;*/
					}
					
			} else { // update an existing opportunity
					try {
							opp = [
									SELECT Id, Name, Renewal__c, Dealer_Managing_Invoicing__c 
									FROM Opportunity 
									WHERE Id = :cvaQuote.id AND RecordTypeId = :oppRecTypeId
									WITH USER_MODE
							];
							opp.Name = cvaQuote.quoteDetail.quoteName;
							opp.Customer_Tax_Rate__c = quoteDetail.accountInfo.taxRate;
							opp.Dealer_Managing_Invoicing__c = quoteDetail.dealerManagingInvoice != null ? quoteDetail.dealerManagingInvoice : false;
							if(isDealer){
									opp.Dealer__c = curUser.AccountId;
									opp.LeadSource = 'MCF CVA - Dealer';
									 /*if(quoteDetail.isAftermarketOpp != null)
											opp.Aftermarket_Sale_Identifier__c = quoteDetail.isAftermarketOpp ? 'Aftermarket' : 'None';
									else
											opp.Aftermarket_Sale_Identifier__c= 'None';*/
							} else{
									opp.Dealer__c = quoteDetail.dealerId;
									opp.Dealer_Salesperson__c = quoteDetail.dealerSalesperson;
									opp.LeadSource = 'MCF CVA - Internal';
								 /* if(quoteDetail.afterMarketingIdentifier != null)
											opp.Aftermarket_Sale_Identifier__c = quoteDetail.afterMarketingIdentifier;*/
							}
					} catch(Exception e){
							System.debug('Exception occurred: ' + e.getMessage());  // Logs the exception message
							System.debug('Exception stack trace: ' + e.getStackTraceString());  // Logs the stack trace
	 
							throwAuraException(System.Label.GC_CVA_Invalid_Quote);
					}
			}
			if(cvaQuote.quoteDetail.equipmentAddress!=null){
					opp.CVA_Install_At_To_Address_1__c = cvaQuote.quoteDetail.equipmentAddress.street1;
					opp.CVA_Install_At_To_Address_2__c = cvaQuote.quoteDetail.equipmentAddress.street2;
					opp.CVA_Install_At_City__c = cvaQuote.quoteDetail.equipmentAddress.city;
					opp.CVA_Install_At_State_Province__c = cvaQuote.quoteDetail.equipmentAddress.state;
					opp.CVA_Install_At_Zip_Postal_Code__c = cvaQuote.quoteDetail.equipmentAddress.postalCode;
					opp.CVA_Install_At_Country__c = userCountry;
			}
			if(cvaQuote.quoteDetail.billToAddress!=null){
					opp.CVA_Bill_To_Address1__c = cvaQuote.quoteDetail.billToAddress.street1;
					opp.CVA_Bill_To_Address2__c = cvaQuote.quoteDetail.billToAddress.street2;
					opp.CVA_Bill_To_City__c = cvaQuote.quoteDetail.billToAddress.city;
					opp.CVA_Bill_To_State_Province__c = cvaQuote.quoteDetail.billToAddress.state;
					opp.CVA_Bill_To_Zip_Postal_Code__c = cvaQuote.quoteDetail.billToAddress.postalCode;
					opp.CVA_Bill_to_Country__c = userCountry;
			}
			if(cvaQuote.quoteDetail.shipToAddress!=null){
					opp.CVA_Ship_To_Address_1__c = cvaQuote.quoteDetail.shipToAddress.street1;
					opp.CVA_Ship_To_Address_2__c = cvaQuote.quoteDetail.shipToAddress.street2;
					opp.CVA_Ship_To_City__c = cvaQuote.quoteDetail.shipToAddress.city;
					opp.CVA_Ship_To_State_Province__c = cvaQuote.quoteDetail.shipToAddress.state;
					opp.CVA_Ship_To_Postal_Code__c = cvaQuote.quoteDetail.shipToAddress.postalCode;
					opp.CVA_Ship_To_Country__c = userCountry;
			}
			quoteDetail = saveQuoteAccount(quoteDetail);
			opp.AccountId = quoteDetail.accountInfo.accountId;
			if(quoteDetail.contactDetails!=null){
					if(quoteDetail.contactDetails[0].firstName != null && quoteDetail.contactDetails[0].lastName != null && quoteDetail.contactDetails[0].email != null && quoteDetail.contactDetails[0].mobile != null && quoteDetail.contactDetails[0].contactType != null) {
							try {
									quoteDetail.contactDetails[0].contactId = saveNewContact(quoteDetail.contactDetails[0], quoteDetail.accountInfo.accountId);
							} catch(Exception e) {
									quoteDetail.contactDetails[0].contactId = null;
							}
					}
					opp.CVA_Contact__c = quoteDetail.contactDetails[0].contactId;
					opp.CVA_Contact_First_Name__c = quoteDetail.contactDetails[0].firstName;
					opp.CVA_Contact_Last_Name__c = quoteDetail.contactDetails[0].lastName;
					opp.CVA_Contact_Email__c = quoteDetail.contactDetails[0].email;
					opp.CVA_Contact_Mobile__c = quoteDetail.contactDetails[0].mobile;
					opp.CVA_Contact_1_Signor__c = quoteDetail.contactDetails[0].signor;
					opp.CVA_Contact_1_Type__c = quoteDetail.contactDetails[0].contactType;
					//clear any existing data in contact 2 or 3 if there's currently only 1 contact
					if(quoteDetail.contactDetails.size() == 1) {
							opp.CVA_Contact2__c = null;
							opp.CVA_Contact_2_First_Name__c = null;
							opp.CVA_Contact_2_Last_Name__c = null;
							opp.CVA_Contact_2_Email__c = null;
							opp.CVA_Contact_2_Phone__c = null;
							opp.CVA_Contact_2_Signor__c = false;
							opp.CVA_Contact_2_Type__c = null;
							opp.CVA_Contact3__c = null;
							opp.CVA_Contact_3_First_Name__c = null;
							opp.CVA_Contact_3_Last_Name__c = null;
							opp.CVA_Contact_3_Email__c = null;
							opp.CVA_Contact_3_Phone__c = null;
							opp.CVA_Contact_3_Signor__c = false;
							opp.CVA_Contact_3_Type__c = null;
					}

					if(quoteDetail.contactDetails.size() > 1) {
							if(quoteDetail.contactDetails[1].firstName != null && quoteDetail.contactDetails[1].lastName != null && quoteDetail.contactDetails[1].email != null && quoteDetail.contactDetails[1].mobile != null && quoteDetail.contactDetails[1].contactType != null) {
									try {
											quoteDetail.contactDetails[1].contactId = saveNewContact(quoteDetail.contactDetails[1], quoteDetail.accountInfo.accountId);
									} catch(Exception e) {
											quoteDetail.contactDetails[1].contactId = null;
									}
							}
							
							opp.CVA_Contact2__c = quoteDetail.contactDetails[1].contactId;
							opp.CVA_Contact_2_First_Name__c = quoteDetail.contactDetails[1].firstName;
							opp.CVA_Contact_2_Last_Name__c = quoteDetail.contactDetails[1].lastName;
							opp.CVA_Contact_2_Email__c = quoteDetail.contactDetails[1].email;
							opp.CVA_Contact_2_Phone__c = quoteDetail.contactDetails[1].mobile;
							opp.CVA_Contact_2_Signor__c = quoteDetail.contactDetails[1].signor;
							opp.CVA_Contact_2_Type__c = quoteDetail.contactDetails[1].contactType;
							//clear any existing data in contact 3 if there's currently only 2 contacts
							if(quoteDetail.contactDetails.size() == 1) {
									opp.CVA_Contact3__c = null;
									opp.CVA_Contact_3_First_Name__c = null;
									opp.CVA_Contact_3_Last_Name__c = null;
									opp.CVA_Contact_3_Email__c = null;
									opp.CVA_Contact_3_Phone__c = null;
									opp.CVA_Contact_3_Signor__c = false;
									opp.CVA_Contact_3_Type__c = null;
							}
					}   

					if(quoteDetail.contactDetails.size() > 2) {
							if(quoteDetail.contactDetails[2].firstName != null && quoteDetail.contactDetails[2].lastName != null && quoteDetail.contactDetails[2].email != null && quoteDetail.contactDetails[2].mobile != null && quoteDetail.contactDetails[2].contactType != null) {
									try {
											quoteDetail.contactDetails[2].contactId = saveNewContact(quoteDetail.contactDetails[2], quoteDetail.accountInfo.accountId);
									} catch(Exception e) {
											quoteDetail.contactDetails[2].contactId = null;
									}
							}
							opp.CVA_Contact3__c = quoteDetail.contactDetails[2].contactId;
							opp.CVA_Contact_3_First_Name__c = quoteDetail.contactDetails[2].firstName;
							opp.CVA_Contact_3_Last_Name__c = quoteDetail.contactDetails[2].lastName;
							opp.CVA_Contact_3_Email__c = quoteDetail.contactDetails[2].email;
							opp.CVA_Contact_3_Phone__c = quoteDetail.contactDetails[2].mobile;
							opp.CVA_Contact_3_Signor__c = quoteDetail.contactDetails[2].signor;
							opp.CVA_Contact_3_Type__c = quoteDetail.contactDetails[2].contactType;
					}
			}
			opp.Information_Sharing_Verification__c = quoteDetail.verification != null ? quoteDetail.verification : false;
			opp.Identity_Verification__c = quoteDetail.disclosure != null ? quoteDetail.disclosure : false;
			opp.Renewal__c =  quoteDetail.CVARenewal != null ? quoteDetail.CVARenewal : false; 
			// doing upserts in system mode so we don't have to grant edit access on fields we want to keep locked
			List<Database.UpsertResult> result;
			if(au.isAftermarketProspectAccount(opp.AccountId)){
					result = au.upsertAftermarketProspectOpportunity(opp);
			} else {
					result = ssv.doUpsert(opp);
			}
			System.debug('Aftermarket_Sale_Identifier__c=> '+opp);
			return result[0].getId();
	}

	//running the save with AccountUtility because dealer accounts do not have access to Aftermarket Prospect accounts
	private static Id saveNewContact(GC_CVA_QuoteModels.CVAQuoteContact newContact, Id acctId) {
			AccountUtility au = new AccountUtility();
			if(isCvaUser) {
					return au.saveNewContact(newContact, acctId);
			}
			return null;
	}

	private static String getQuoteSetting(String value){
			List<String> setList = quoteSettings.get(value);
			return (!setList.isEmpty()) ? setList[0] : '';
	}

	private static GC_CVA_QuoteModels.CVAQuoteDetail saveQuoteAccount(GC_CVA_QuoteModels.CVAQuoteDetail quoteDetail){
			Account acc = new Account();
			GC_CVA_QuoteUtility.AccountUtility au = new GC_CVA_QuoteUtility.AccountUtility();
			String userCountry = GC_Utility.getCountry();
			Id afterMarketRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get(aftermarketProspect).getRecordTypeId();
			
			if(isCvaUser) {
					if(quoteDetail.accountInfo.accountId==null){
							acc.Name = quoteDetail.accountInfo.acctName;
							acc.CurrencyIsoCode = UserInfo.getDefaultCurrency();
							if(quoteDetail.shipToAddress!=null){
									String street = '';
									String street1 = quoteDetail.shipToAddress.street1;
									String street2 = quoteDetail.shipToAddress.street2;
									if(String.isNotBlank(street1)){
											street = street1;
											if(String.isNotBlank(street2)){
													street += '\n';
											}
									}
									if(String.isNotBlank(street2)){
											street += street2;
									}
									acc.BillingStreet = street;
									acc.BillingCity = quoteDetail.shipToAddress.city;
									acc.BillingState =  quoteDetail.shipToAddress.state;
									acc.BillingPostalCode = quoteDetail.shipToAddress.postalCode;
									acc.BillingCountry = userCountry;
							}
							acc.Account_Country__c = userCountry;
							acc.Country__c = userCountry;
							acc.RecordTypeId = afterMarketRecordTypeId;
							acc.source__c = aftermarketProspectSource; //US26472
							// doing inserts in system mode so we don't have to grant edit access on fields we want to keep locked
							List<Database.SaveResult> sr = ssv.doInsert(acc);
							acc.Id = sr[0].getId();
					} else {
							try{
									acc = au.getAccount(quoteDetail.accountInfo.accountId);
									if(acc==null){
											throwAuraException(System.Label.GC_CVA_Invalid_Customer);
									}
									//clone CFSC account to CFAS for US 25883
									if(acc.SOURCE__c == source_CFSC)
									{
											acc = au.getCfasAccount(acc);
											quoteDetail.accountInfo.accountId = acc.Id;
									}
									if(acc.RecordType.DeveloperName == aftermarketProspect){
											quoteDetail.accountInfo.accountType='prospect';
									} else {
											quoteDetail.accountInfo.accountType='unison';
									}
									if(quoteDetail.accountInfo.accountType=='prospect' && quoteDetail.shipToAddress!=null){
											String street = '';
											String street1 = quoteDetail.shipToAddress.street1;
											String street2 = quoteDetail.shipToAddress.street2;
											if(String.isNotBlank(street1)){
													street = street1;
													if(String.isNotBlank(street2)){
															street += '\n';
													}
											}
											if(String.isNotBlank(street2)){
													street += street2;
											}
											Boolean updated = false;
											if(street!=acc.BillingStreet && (String.isNotBlank(street) || String.isNotBlank(acc.BillingStreet))){
													acc.BillingStreet = street;
													updated = true;
											}
											if(acc.BillingCity != quoteDetail.shipToAddress.city && (String.isNotBlank(quoteDetail.shipToAddress.city) || String.isNotBlank(acc.BillingCity))){
													acc.BillingCity = quoteDetail.shipToAddress.city;
													updated = true;
											}
											if(acc.BillingState != quoteDetail.shipToAddress.state && (String.isNotBlank(quoteDetail.shipToAddress.state) || String.isNotBlank(acc.BillingState))){
													acc.BillingState =  quoteDetail.shipToAddress.state;
													updated = true;
											}
											if(acc.BillingPostalCode != quoteDetail.shipToAddress.postalCode && (String.isNotBlank(quoteDetail.shipToAddress.postalCode) || String.isNotBlank(acc.BillingPostalCode))){
													acc.BillingPostalCode = quoteDetail.shipToAddress.postalCode;
													updated = true;
											}
											if(String.isNotBlank(aftermarketProspectSource) && aftermarketProspectSource != acc.SOURCE__c) { //US26472
													acc.source__c =aftermarketProspectSource;
													updated = true;
											}
											if(updated){
													au.updateAccount(acc);
											}
									}
							} catch(Exception e){
									throwAuraException(System.Label.GC_CVA_Invalid_Customer);
							}
					}
					quoteDetail.accountInfo.accountId = acc.Id;
			}
			return quoteDetail;
	}

	private static void saveQuoteProducts(GC_CVA_QuoteModels.CVAOpportunity cvaQuote){
			Opportunity opp;
			CatalogQuery catQuery = new CatalogQuery();
			try{
					opp = [
							SELECT Id, AccountId, Customer_Tax_Rate__c, CurrencyIsoCode
							FROM Opportunity WHERE Id = :cvaQuote.id
							WITH USER_MODE
					];
			} catch(Exception e){
					System.debug('Exception occurred: ' + e.getMessage());  // Logs the exception message
					System.debug('Exception stack trace: ' + e.getStackTraceString());  // Logs the stack trace
	 
					throwAuraException(System.Label.GC_CVA_Invalid_Quote);
			}
			system.debug('cvaQuote====>'+cvaQuote);
			List<GC_CVA_QuoteModels.CVAProduct> products = cvaQuote.products;
			Map<Id, GC_CVA_QuoteModels.CVAProduct> productMap = new Map<Id, GC_CVA_QuoteModels.CVAProduct>();

			// records to save
			List<Quote> quotes = new List<Quote>();
			List<CVA_Quote_Offer__c> offers = new List<CVA_Quote_Offer__c>();
			List<CVA_Quote_Discounts__c> discounts = new List<CVA_Quote_Discounts__c>();

			Id aftermarketQuoteRecordTypeId = Schema.SObjectType.Quote.getRecordTypeInfosByDeveloperName().get(aftermarketQuoteRecordTypeName).getRecordTypeId();
			
			Set<Id> passedInOfferIds = new Set<Id>();

			Map<Id, CVA_Quote_Offer__c> validOffers = new Map<Id, CVA_Quote_Offer__c>();
			Map<Id, CVA_Quote_Offer__c> invalidOffers = new Map<Id, CVA_Quote_Offer__c>();

			Map<String, CVA_Quote_Catalog__c> catalogItems = new Map<String, CVA_Quote_Catalog__c>();
			Set<Id> catalogIds = new Set<Id>();
			// Set<String> programCodes = new Set<String>();
			list<id> offerIds = new list<id>();
			for(GC_CVA_QuoteModels.CVAProduct product : products){
					for(GC_CVA_QuoteModels.CVAOffer offer : product.cvaOffers){
							offerIds.add(offer.Id);
					}
			}

			for(GC_CVA_QuoteModels.CVAProduct product : products){
					String status = /*(product.status=='New') ? 'New' : 'Used'*/ product.status;
					String quoteName = product.modelNumber + ' - ' + product.status + ' - ' + product.serialNumber;
					String aftermarketpkLstValue ='None';
					if(product.afterMarket !=null  && product.afterMarket)
							aftermarketpkLstValue ='Aftermarket';
					if(product.afterMarketInternal !=null && product.afterMarketInternal)
							 aftermarketpkLstValue = 'Internal Aftermarket';
					
					
					Quote cvaProduct = new Quote(
							Name = quoteName,
							CVA_Quote_Product__c = product.modelNumber,
							CVA_Serial_Number__c = product.serialNumber,
							RecordTypeId = aftermarketQuoteRecordTypeId,
							OpportunityId = opp.Id,
							Equipment_Status__c = status,
							Labor_Rate_Code__c= product.laborrate, //Adding laborrate & disc code for US 53647
							Filter_Discount_Code__c = product.discountcode,
							Aftermarket_Sale_Identifier__c = aftermarketpkLstValue 
					);
					if(String.isNotBlank(product.id)){
							System.debug(product.id);
							cvaProduct.Id = product.id;
					}
					quotes.add(cvaProduct);
					Id acceptedId;
					Boolean hasAccepted = false;
					if(product.cvaOffers!=null && !product.cvaOffers.isEmpty()){
							for(GC_CVA_QuoteModels.CVAOffer offer : product.cvaOffers){
									if(offer.id!=null && offer.selected==true){
											if(offer.accepted==true){
													if(hasAccepted){
															acceptedId = offer.id;
															hasAccepted = true;
															break;
													}
											}
									} else if(offer.accepted==true){
											acceptedId = offer.id;
											hasAccepted = true;
											break;
									}
							}
							for(GC_CVA_QuoteModels.CVAOffer offer : product.cvaOffers){
									if(offer.selected==true){
											if(offer.id!=null/*  && (acceptedId==null||acceptedId==offer.Id) && hasAccepted==false */){
													passedInOfferIds.add(offer.id);
													if(offer.refId!=null){
															catalogIds.add(offer.refId);
													}
											} else if(offer.id==null/*  && acceptedId==null */ && offer.refId!=null){
													//if(offer.accepted==true||hasAccepted==false){
															catalogIds.add(offer.refId);
													//}
											}
									}
							}
							/*if(product.discounts!=null && product.discounts.programs!=null && !product.discounts.programs.isEmpty()){
									for(GC_CVA_QuoteModels.CVAProgram program : product.discounts.programs){
											if(program.selected==true && program.refId!=null){
													catalogIds.add(program.refId);
											}
											if(program.selected==true && program.programCode!=null){
													programCodes.add(program.programCode);
											}
									}
							}*/
					}
			}
			// doing upserts in system mode so we don't have to grant edit access on fields we want to keep locked
			List<Database.UpsertResult> results = ssv.doUpsert(quotes);
			Integer inx = 0;
			for(Database.UpsertResult result : results){
					products[inx].id = result.getId();
					productMap.put(result.getId(), products[inx]);
					inx+=1;
			}


			for(CVA_Quote_Offer__c offer : [
					SELECT Id, CVA_Customer_Cost__c, CVA_Customer_Sales_Tax__c, CVA_Description__c, CVA_Discounts_Applied__c, CVA_Discounts_Entered__c, 
									CVA_Offer_Accepted__c, Name, CVA_Value__c, Quote__c, CVA_Quote_Catalog__c, CVA_County_Tax__c, CVA_City_Tax__c, CVA_State_Tax__c, 
									CVA_District_Tax__c, CVA_Price_Id__c, CVA_Hours__c, Digital_Service__c, Term__c, PM_Description__c, Product_Group__c
					FROM CVA_Quote_Offer__c WHERE Quote__c IN :productMap.keySet()
					WITH USER_MODE
			]){
					if(passedInOfferIds.contains(offer.Id)){
							validOffers.put(offer.Id, offer);
					} else {
							invalidOffers.put(offer.Id, offer); // remove offers that are no longer valid
					}
			}

			if(!invalidOffers.isEmpty()){
					Database.delete(invalidOffers.values());
			}

			List<CVA_Quote_Discounts__c> discountsToDelete = [
					SELECT Id, CVA_Discount_Amount__c, CVA_Downloaded__c, CVA_Program_Code__c, Business_Unit__c, Name, CVA_Quote_Offer__c
					FROM CVA_Quote_Discounts__c WHERE CVA_Quote_Offer__c IN :validOffers.keySet()
					WITH USER_MODE
			];

			if(!discountsToDelete.isEmpty()){
					Database.delete(discountsToDelete, false, System.AccessLevel.USER_MODE);
			}
			catalogItems = catQuery.getCatalogMap(catalogIds/*, programCodes*/);

			for(GC_CVA_QuoteModels.CVAProduct product : products){
					GC_CVA_QuoteModels.CVAProgram selectedProgram;
					CVA_Quote_Catalog__c selectedCatalogItem;
					if(product.discounts!=null && product.discounts.programs!=null && !product.discounts.programs.isEmpty()){
							product.discounts.selectedProgram = null;
							for(GC_CVA_QuoteModels.CVAProgram program : product.discounts.programs){
									if(product.discounts.selectedProgram==null && program.selected){
											if(String.isNotBlank(program.programCode)){
													product.discounts.selectedProgram = program;
											}
									}
									if(product.discounts.selectedProgram!=null){
											break;
									}
							}
					}
					if(product.cvaOffers!=null && !product.cvaOffers.isEmpty()){
							List<GC_CVA_QuoteModels.CVAOffer> selectedOffers = new List<GC_CVA_QuoteModels.CVAOffer>();
							CVA_Quote_Offer__c selectedOffer;
							GC_CVA_QuoteModels.CVAOffer acceptedOffer;
							for(GC_CVA_QuoteModels.CVAOffer offer : product.cvaOffers){
									if(/* acceptedOffer==null &&  */(offer.selected==true || offer.accepted==true)){
											selectedOffer = null;
											if(offer.id!=null && validOffers.containsKey(offer.id)){
													selectedOffer = validOffers.get(offer.id);
													if(selectedOffer==null || selectedOffer.Quote__c!=product.id){
															continue;
													}
											}
											if(isApiActive && offer.priceId!=null){
													if(offer.accepted==true){
															acceptedOffer = offer;
													} else {
															selectedOffers.add(offer);
													}
											} else if(offer.refId!=null){
													Boolean isValid = false;
													if(catalogItems.containsKey(offer.refId)){
															selectedCatalogItem = catalogItems.get(offer.refId);
															if(selectedCatalogItem.RecordType.DeveloperName!=discountRecordType){
																	isValid = true;
																	if(selectedCatalogItem.Model__c!=product.modelNumber){
																			isValid = false; // offer not available for this model
																	}
																	if(selectedCatalogItem.Machine_Status__c=='New'){
																			if(product.status!='New'){
																					isValid = false; // offer not available for this machine status
																			}
																	} else if(product.status=='New'){
																			isValid = false; // offer not available for this machine status
																	}
																	if(isValid){
																			offer.totalPrice = selectedCatalogItem.Total_Price__c;
																			offer.id = null;
																			if(offer.accepted==true){
																					acceptedOffer = offer;
																			} else {
																					selectedOffers.add(offer);
																			}
																	}
															}
													} else if(selectedOffer!=null){
															offer.refId = null;
															if(offer.accepted==true){
																	acceptedOffer = offer;
															} else {
																	selectedOffers.add(offer);
															}
													}
											} else if(selectedOffer!=null){
													if(offer.accepted==true){
															acceptedOffer = offer;
													} else {
															selectedOffers.add(offer);
													}
											}
									}
									/* if(acceptedOffer!=null){
											break;
									} */
							}
							product.cvaOffers.clear();
							if(acceptedOffer!=null){
									product.cvaOffers.add(acceptedOffer);
							}// else if(!selectedOffers.isEmpty()){
									product.cvaOffers.addAll(selectedOffers);
							//}
					}
					Decimal totalDiscount = 0;
					if(product.discounts!=null){
							if(product.discounts.cfasCustomerDeposit!=null){
									totalDiscount += product.discounts.cfasCustomerDeposit;
							}
							if(product.discounts.fpdDiscount!=null){
									totalDiscount += product.discounts.fpdDiscount;
							}
							if(product.discounts.cfasDiscount!=null){
									totalDiscount += product.discounts.cfasDiscount;
							}
							if(product.discounts.dealerDiscount!=null){
									totalDiscount += product.discounts.dealerDiscount;
							}
							if(product.discounts.selectedProgram!=null && product.discounts.selectedProgram.amount!=null){
									totalDiscount += product.discounts.selectedProgram.amount;
							}
					}
					for(GC_CVA_QuoteModels.CVAOffer offer : product.cvaOffers){
							offer = calculateOffer(offer, totalDiscount);
							CVA_Quote_Offer__c quoteOffer;
							if(offer.id!=null && validOffers.containsKey(offer.id)){
									quoteOffer = validOffers.get(offer.id);
							}
							offers.add(buildQuoteOffer(offer, quoteOffer, opp.CurrencyIsoCode, totalDiscount, product.id));
					}
			}
			invalidOffers.clear();
			Set<Id> validIds = new Set<Id>();
			if(!offers.isEmpty()){
					offers = (List<CVA_Quote_Offer__c>) catQuery.upsertRecords(offers);
					for(CVA_Quote_Offer__c offer : [ SELECT Id, CVA_Discounts_Entered__c, Quote__c FROM CVA_Quote_Offer__c WHERE Id IN :offers WITH USER_MODE ]){
							if(offer.CVA_Discounts_Entered__c!=null && offer.CVA_Discounts_Entered__c>0){
									GC_CVA_QuoteModels.CVAProduct product = productMap.get(offer.Quote__c);
									if(product!=null && product.discounts!=null){
											discounts.addAll(buildQuoteDiscounts(offer.Id, opp.CurrencyIsoCode, product.discounts));
									}
							}
							validIds.add(offer.Id);
					}
					if(!discounts.isEmpty()){
							catQuery.upsertRecords(discounts);
					}
			}
			for(CVA_Quote_Offer__c offer : validOffers.values()){
					if(!validIds.contains(offer.Id)){
							invalidOffers.put(offer.Id, offer);
					}
			}
			if(!invalidOffers.isEmpty()){
					Database.delete(invalidOffers.values());
			}
	}

	public static void updateCvaEquipmentTotalPrice(List<Quote> productQuotes){
			List<Quote> quotesToUpdate = new List<Quote>();
			for(Quote product : productQuotes){
					Decimal quotePrice = 0;
					Decimal cvaSum = 0;
					Decimal cvaValue = 0;
					Decimal cvaTax = 0;
					for(CVA_Quote_Offer__c offer : product.CVA_Quote_Offers__r){
							if(offer.CVA_Offer_Accepted__c){
									quotePrice = offer.CVA_Customer_Cost__c;
									cvaValue = offer.CVA_Value__c;
									cvaTax = offer.CVA_Customer_Sales_Tax__c;
									cvaSum = cvaValue + cvaTax;
									break;
							}
					}
					quotesToUpdate.add(new Quote(Id=product.Id, CVA_Equipment_Total_Price__c = quotePrice, CVA_Value_Sum__c = cvaValue, CVA_Tax_Sum__c = cvaTax, CVA_Value_Plus_Tax__c = cvaSum));
			}
			// doing updates in system mode so we don't have to grant edit access on fields we want to keep locked
			ssv.doUpdate(quotesToUpdate);
	}

	private static GC_CVA_QuoteModels.CVAOffer calculateOffer(GC_CVA_QuoteModels.CVAOffer offer, Decimal totalDiscount){
			if(offer.filterDiscount!=null && offer.filterDiscount > 0){
				totalDiscount += offer.filterDiscount;
			}
			offer.discount = (offer.totalPrice - totalDiscount >= 0) ? totalDiscount : offer.totalPrice;
			offer.customerPrice = offer.totalPrice - offer.discount;
			offer.customerSalesTax = 0;
			return offer;
	}

	//removed access check code in this method because the Opportunity is already being access checked inside the method that calls this one. Also, this method is called inside a for loop, so the access checks were causing SOQL limit exceptions
	private static CVA_Quote_Offer__c buildQuoteOffer(GC_CVA_QuoteModels.CVAOffer offer, CVA_Quote_Offer__c quoteOffer, String currencyType, Decimal totalDiscount, Id quoteId){
			GC_CVA_QuoteUtility.CatalogQuery qCat = new GC_CVA_QuoteUtility.CatalogQuery();
			if(quoteOffer==null){
					quoteOffer = new CVA_Quote_Offer__c();
					quoteOffer.Quote__c = quoteId;
			}
			String quoteOfferName = offer.description;
			if(quoteOfferName.length() > 80){
					quoteOfferName = quoteOfferName.substring(0, 80);
			}

			CVA_Quote_Catalog__c quoteCat;
			if(!isApiActive && offer.refId!=null){
					try{
							quoteCat = qCat.getCatalogItemByRefId(offer.refId);
					} catch(Exception e){
							quoteCat = null; // no matching catalog item found
					}
			}

			quoteOffer.CVA_Value__c = offer.totalPrice;
			quoteOffer.CVA_Customer_Cost__c = offer.customerPrice;
			quoteOffer.CVA_Customer_Sales_Tax__c = offer.customerSalesTax;
			quoteOffer.CVA_Description__c = offer.description;
			quoteOffer.CurrencyIsoCode = currencyType;
			quoteOffer.CVA_Discounts_Applied__c = offer.discount;
			quoteOffer.CVA_Discounts_Entered__c = totalDiscount;
			quoteOffer.CVA_Offer_Accepted__c = offer.accepted;
			quoteOffer.Name = quoteOfferName;
			quoteOffer.CVA_Quote_Catalog__c = offer.refId;
			quoteOffer.Product_Group__c = offer.productGroup;
			quoteOffer.CVA_Filter_Discount_Amount__c = offer.filterDiscount;
			if(isApiActive){
					quoteOffer.CVA_Price_Id__c = offer.priceId;
					quoteOffer.Digital_Service__c = offer.digitalService;
					quoteOffer.CVA_Hours__c = offer.hours;
					quoteOffer.PM_Description__c = offer.pmDescription;
					quoteOffer.Term__c = offer.term;
					quoteOffer.Product_Group__c = offer.productGroup;
			} else if(quoteCat!=null){
					quoteOffer.CVA_Price_Id__c = quoteCat.Name;
					quoteOffer.Digital_Service__c = quoteCat.Digital_Service__c;
					quoteOffer.CVA_Hours__c = quoteCat.Hours__c;
					quoteOffer.PM_Description__c =          quoteOffer.PM_Description__c = quoteCat.PM_Description__c; //fixing the wrong mapping

					quoteOffer.Term__c = quoteCat.Term__c;
					quoteOffer.Product_Group__c = quoteCat.Product_Group__c;
			}
			return quoteOffer;
	}

	private static List<CVA_Quote_Discounts__c> buildQuoteDiscounts(Id quoteOfferId, String currencyType, GC_CVA_QuoteModels.CVADiscounts discounts){
			List<CVA_Quote_Discounts__c> quoteDiscounts = new List<CVA_Quote_Discounts__c>();
			if(discounts.cfasCustomerDeposit!=null && discounts.cfasCustomerDeposit>0){
					quoteDiscounts.add(
							new CVA_Quote_Discounts__c(
									CurrencyIsoCode = currencyType,
									CVA_Discount_Amount__c = discounts.cfasCustomerDeposit,
									CVA_Downloaded__c = false,
									Business_Unit__c = null,
									CVA_Program_Code__c = System.Label.GC_CVA_Customer_Deposit,
									CVA_Quote_Offer__c = quoteOfferId,
									Name = 'cfasCustomerDeposit'
							)
					);
			}
			if(discounts.fpdDiscount!=null && discounts.fpdDiscount>0){
					quoteDiscounts.add(
							new CVA_Quote_Discounts__c(
									CurrencyIsoCode = currencyType,
									CVA_Discount_Amount__c = discounts.fpdDiscount,
									CVA_Downloaded__c = false,
									Business_Unit__c = 'FPD',
									CVA_Program_Code__c = System.Label.GC_CVA_FPD_Discount,
									CVA_Quote_Offer__c = quoteOfferId,
									Name = 'fpdDiscount'
							)
					);
			}
			if(discounts.cfasDiscount!=null && discounts.cfasDiscount>0){
					quoteDiscounts.add(
							new CVA_Quote_Discounts__c(
									CurrencyIsoCode = currencyType,
									CVA_Discount_Amount__c = discounts.cfasDiscount,
									CVA_Downloaded__c = false,
									Business_Unit__c = 'CFAS',
									CVA_Program_Code__c = System.Label.GC_CVA_CFAS_Discount,
									CVA_Quote_Offer__c = quoteOfferId,
									Name = 'cfasDiscount'
							)
					);
			}
			if(discounts.dealerDiscount!=null && discounts.dealerDiscount>0){
					quoteDiscounts.add(
							new CVA_Quote_Discounts__c(
									CurrencyIsoCode = currencyType,
									CVA_Discount_Amount__c = discounts.dealerDiscount,
									CVA_Downloaded__c = false,
									Business_Unit__c = 'DEALER',
									CVA_Program_Code__c = System.Label.GC_CVA_Dealer_Discount,
									CVA_Quote_Offer__c = quoteOfferId,
									Name = 'dealerDiscount'
							)
					);
			}
			if(discounts.selectedProgram!=null && discounts.selectedProgram.amount!=null && discounts.selectedProgram.amount>0){
					quoteDiscounts.add(
							new CVA_Quote_Discounts__c(
									CurrencyIsoCode = currencyType,
									CVA_Discount_Amount__c = discounts.selectedProgram.amount,
									CVA_Downloaded__c = true,
									Business_Unit__c = discounts.selectedProgram.businessUnit,
									CVA_Program_Code__c = discounts.selectedProgram.programCode,
									CVA_Quote_Offer__c = quoteOfferId,
									Name = discounts.selectedProgram.programCode,
									CVA_Quote_Catalog__c = discounts.selectedProgram.refId
							)
					);
			}
			return quoteDiscounts;
	}
	
	/* *
	 * A without sharing helper class used because of dealer accounts not being able to access Aftermarket Prospect accounts
	 * */
	private without sharing class AccountUtility{
			// public Boolean isCvaUser = (Test.isRunningTest()) ? true : GC_CVA_Utilities.isCvaUser();
			// public String aftermarketProspect = GC_CVA_Utilities.getSetting('Record Type', 'Aftermarket Prospect', 'GC_CVA_CreateQuoteController');
			// public String unisonCustomer = GC_CVA_Utilities.getSetting('Record Type', 'Unison Customer', 'GC_CVA_CreateQuoteController');
			// public List<String> sourceDBs = GC_CVA_Utilities.getSettingList('Source Database', 'Unison_Customer_Account_Type', 'GC_CVA_CreateQuoteController');
			// public String source_CFAS = GC_CVA_Utilities.getSetting('Source Database', 'Aftermarket Prospect', 'GC_CVA_QuoteUtility');
			// public String source_CFSC = GC_CVA_Utilities.getSetting('Source Database', 'Customer Account', 'GC_CVA_QuoteUtility');

			public Account getAccount(Id acctId){
					Account acct;
					if(isCvaUser){
							Map<String, Object> bindMap = new Map<String, Object>{
									'unisonCustomer' => unisonCustomer,
									'acctId' => acctId,
									'sourceDBs' => sourceDBs,
									'aftermarketProspect' => aftermarketProspect
							};
							String sourceDBquery = '';
							String orString = '';
							List<String> sources = sourceDBs;
							if(sources!=null && sources.size()>0){
									Integer i = 0;
									sourceDBquery += ' AND (';
									//sourceDBquery += 'SOURCE__c IN :sources';
									for(String source : sourceDBs){
											// have to split each source db out rather than use IN so we can use Database.queryWithBinds
											bindMap.put('source' + String.valueOf(i), source);
											sourceDBquery += orString + 'SOURCE__c = :source' + String.valueOf(i);
											i+=1;
											orString = ' OR ';
									}
									sourceDBquery += ')';
							}
							GC_CVA_Utilities.TemporaryShare ts = GC_CVA_Utilities.getTemporaryShare('Account', aftermarketProspect);
							for(String key : ts.bindMap.keySet()){
									bindMap.put(key, ts.bindMap.get(key));
							}
							Set<String> countries = ts.countries;
							ts.subquery = '';
							String tsOrString = '';
							if(!countries.isEmpty()){
									Integer i = 0;
									ts.subquery += ' AND (';
									for(String country: countries) {
											bindMap.put('countries' + String.valueOf(i), country);
											ts.subquery += tsOrString + 'Account_Country__c = :countries' + String.valueOf(i);
											i++;
											tsOrString = ' OR ';
									}
									ts.subquery += ')';
							}
							acctId = String.escapeSingleQuotes(acctId);
							String query = 
									'SELECT Id, Name,BillingStreet, BillingCity, BillingState, BillingPostalCode, RecordType.DeveloperName, SOURCE__c,Account_Ship_To_Address1__c,'+
											'Account_Ship_To_City__c,Account_Ship_To_Country__c,Account_Ship_To_County__c,Account_Ship_To_Region__c,Account_Ship_To_State_Province__c,'+
											'Account_Ship_To_Zip_Postal_Code__c, CCAN__c, Registry_ID__c ' +
									'FROM Account WHERE Id = :acctId AND ( ' + 
											'( RecordType.DeveloperName = :unisonCustomer ' + sourceDBquery + ' ) OR ' + 
											'( RecordType.DeveloperName = :aftermarketProspect ' + ts.subquery + ') ' +
									')'
							;
							System.debug('countries==>' + countries);
							System.debug('query==>' + query);
							try{
									/* running query in system mode so we don't have to grant access to aftermarket prospect records we might not want the user to see anywhere else */
									for(Account acc : (List<Account>) Database.queryWithBinds(query, bindMap, System.AccessLevel.SYSTEM_MODE)){
											acct = acc;
											break;
									}
							} catch(Exception e){
									System.debug(e.getMessage());
							}
					}
					return acct;
			}

			public Account getCfasAccount(Account acc){
					Account cfasAccount;
					GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE);
					List<String> recTypes = new List<String>{
							unisonCustomer, aftermarketProspect
					};
					if(acc.SOURCE__c==source_CFAS){
							cfasAccount = acc;
					} else {
							Account newAcc;
							if(acc.CCAN__c!=null){
									try{
											newAcc = [SELECT Id FROM Account WHERE SOURCE__c = :source_CFAS AND CCAN__c = :acc.CCAN__c AND RecordType.DeveloperName IN :recTypes WITH SYSTEM_MODE LIMIT 1];
									} catch(Exception e){
											// no matching CFAS account found
									}
							}
							if(isCvaUser && newAcc==null){
									newAcc = acc.clone(false, false, false, false);
									if(acc.SOURCE__c==source_CFSC){
											newAcc.Account_Country__c = 'US';
									}
									else{
											newAcc.Account_Country__c = acc.Account_Ship_To_Country__c;
									}
									newAcc.SOURCE__c = source_CFAS;
									newAcc.recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().
											get(aftermarketProspect).getRecordTypeId();
									List<Database.SaveResult> sr = ssv.doInsert(newAcc);
											newAcc.Id = sr[0].getId();
							}
							if(isCvaUser && newAcc!=null && newAcc.Id!=null){
									cfasAccount = getAccount(newAcc.Id);
							}
					}
					return cfasAccount;
			}
			public Account updateAccount(Account acct){
					if(isCvaUser && this.isAftermarketProspectAccount(acct.Id)){
							try {
									// doing update in system mode so we don't have to grant edit access on fields and records we want to keep locked
									ssv.doUpdate(acct);
							} catch(Exception e){
									System.debug(e.getMessage());
							}
					}
					return acct;
			}

			public Id saveNewContact(GC_CVA_QuoteModels.CVAQuoteContact newContact, Id acctId) {
					List<Contact> existingContacts = [
							SELECT Id, FirstName, LastName, Phone, MobilePhone, Email, AccountId
							FROM Contact 
							WHERE AccountId = :String.escapeSingleQuotes(acctId) WITH SYSTEM_MODE];
					String existingCont = null;
					for(Contact c : existingContacts){
							if(newContact.firstName==c.FirstName && newContact.lastName==c.LastName && newContact.email==c.Email){
									if(newContact.mobile==c.MobilePhone){
											existingCont = c.Id;
									} else if(String.isNotBlank(newContact.mobile)){
											String newMobile = newContact.mobile.replaceAll('[^0-9]', '');
											if(String.isNotBlank(newMobile)){
													if(String.isNotBlank(c.MobilePhone)){
															String cMobile = c.MobilePhone.replaceAll('[^0-9]', '');
															if(String.isNotBlank(cMobile) && (newMobile.endsWith(cMobile) || cMobile.endsWith(newMobile))){
																	existingCont = c.Id;
															}
													}
													if(String.isNotBlank(c.Phone) && existingCont==null){
															String cPhone = c.Phone.replaceAll('[^0-9]', '');
															if(String.isNotBlank(cPhone) && (newMobile.endsWith(cPhone) || cPhone.endsWith(newMobile))){
																	existingCont = c.Id;
															}
													}
											}
									}
							}
							if(existingCont == null && c.Id == newContact.contactId) {
									Contact contToUpdate = new Contact();
									existingCont = c.Id;
									contToUpdate.Id = c.Id;
									contToUpdate.FirstName = newContact.firstName;
									contToUpdate.LastName = newContact.lastName;
									contToUpdate.Email = newContact.email;
									contToUpdate.MobilePhone = newContact.mobile;
									contToUpdate.Contact_Type__c = newContact.contactType != null ? newContact.contactType : 'CVA Contact';
									//Added to update Role if Contact type starts with CVA - US66810
									if(contToUpdate.Contact_Type__c!=null && contToUpdate.Contact_Type__c.startsWith('CVA')){
											contToUpdate.Role__c = 'CAT_CVA';
									}else{
											contToUpdate.Role__c = 'Other';
									}
									//Code Ends Here
									updateContact(contToUpdate);
							}
					}

					if(isCvaUser && existingCont == null) {
							Contact cont = new Contact();
							cont.AccountId = acctId;
							cont.FirstName = newContact.firstName;
							cont.LastName = newContact.lastName;
							cont.Email = newContact.email;
							cont.MobilePhone = newContact.mobile;
							cont.Contact_Type__c = newContact.contactType != null ? newContact.contactType : 'CVA Contact';
							//Added to update Role if Contact type starts with CVA - US66810
									if(cont.Contact_Type__c!=null && cont.Contact_Type__c.startsWith('CVA')){
											cont.Role__c = 'CAT_CVA';
									}else{
											cont.Role__c = 'Other';
									}
							//Code Ends Here
							List<Database.UpsertResult> result = ssv.doUpsert(cont);
							return result[0].getId();
					}
					return existingCont;
			}
			
			public Contact getContact(Id contId, Id acctId){
					Contact cont;
					if(isCvaUser){
							try{
									cont = [
											SELECT Id, FirstName, LastName, Email, MobilePhone 
											FROM Contact WHERE Id = :String.escapeSingleQuotes(contId) 
											AND AccountId = :String.escapeSingleQuotes(acctId)
											WITH SYSTEM_MODE
									];
							} catch(Exception e){
									System.debug(e.getMessage());
							}
					}
					return cont;
			}
			
			public Contact updateContact(Contact cont){
					if(isCvaUser){
							try {
									// doing update in system mode so we don't have to grant edit access on fields and records we want to keep locked
									ssv.doUpdate(cont);
							} catch(Exception e){
									throw e;
							}
					}
					return cont;
			}
			public List<Database.UpsertResult> upsertAftermarketProspectOpportunity(Opportunity opp){
					List<Database.UpsertResult> results = new List<Database.UpsertResult>();
					if(isCvaUser && this.isAftermarketProspectAccount(opp.AccountId)){
							results = ssv.doUpsert(opp);
					}
					return results;
			}
			private Boolean isAftermarketProspectAccount(Id acctId){
					try{
							acctId = String.escapeSingleQuotes(acctId);
							GC_CVA_Utilities.TemporaryShare ts = GC_CVA_Utilities.getTemporaryShare('Account', aftermarketProspect);
							Set<String> countries = ts.countries;
							
							/* running query in system mode so we don't have to grant access to aftermarket prospect records we might not want the user to see anywhere else */
							List<Account> verify = new List<Account>();
							if(!countries.isEmpty()){
									verify = [SELECT Id FROM Account WHERE Id = :acctId AND RecordType.DeveloperName = :aftermarketProspect AND Account_Country__c IN :countries WITH SYSTEM_MODE];
							} else {
									verify = [SELECT Id FROM Account WHERE Id = :acctId AND RecordType.DeveloperName = :aftermarketProspect WITH SYSTEM_MODE];
							}
							return verify != null && !verify.isEmpty();
					} catch(Exception e){
							return false;
					}
			}
	}

	private without sharing class CatalogQuery{
			public Map<String, CVA_Quote_Catalog__c> getCatalogMap(Set<Id> catalogIds/*, Set<String> programCodes*/){
					Map<String, CVA_Quote_Catalog__c> catalogItems = new Map<String, CVA_Quote_Catalog__c>();
					if(isCvaUser){
							// String discountRecordType = GC_CVA_Utilities.getSetting('Record Type', 'CVA Quote Catalog Discounts', null);
							for(CVA_Quote_Catalog__c item : [
									SELECT Id, RecordTypeId, CurrencyIsoCode, Currency_Code__c, Description__c, Discount_Amount__c, Downloaded__c, Machine_Status__c,
													Model__c, Program_Code__c, Total_Price__c, RecordType.DeveloperName, Product_Group__c
									FROM CVA_Quote_Catalog__c WHERE Id IN :catalogIds WITH SYSTEM_MODE/* OR (RecordType.DeveloperName = :discountRecordType AND Program_Code__c IN :programCodes)*/
							]){
									catalogItems.put(item.Id, item);
									/*if(item.RecordType.DeveloperName==discountRecordType && programCodes.contains(item.Program_Code__c)){
											catalogItems.put(item.Program_Code__c, item);
									}*/
							}
					}
					return catalogItems;
			}
			public CVA_Quote_Catalog__c getCatalogItemByRefId(Id refId){
					CVA_Quote_Catalog__c catalogItem;
					if(isCvaUser){
							try{
									catalogItem = [SELECT Id, Name, PM_Description__c, Hours__c, Term__c, Digital_Service__c, Product_Group__c FROM CVA_Quote_Catalog__c WHERE Id = :String.escapeSingleQuotes(refId) with system_mode];
							} catch(Exception e){
									catalogItem = null; // no matching item found
							}
					}
					return catalogItem;
			}
			public List<SObject> upsertRecords(List<SObject> records){
					if(isCvaUser){
							// doing upserts in system mode so we don't have to grant edit access on fields and records we want to keep locked
							ssv.doUpsert(records);
					}
					return records;
			}
	}

	private static void throwAuraException(String message){
			AuraHandledException e = new AuraHandledException(message);
			System.debug('mesage '+message);
			e.setMessage(message); // for testing
			throw e;
	}
}