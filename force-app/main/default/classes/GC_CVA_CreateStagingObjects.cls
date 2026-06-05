public with sharing class GC_CVA_CreateStagingObjects {
    @InvocableMethod(label='GC_CVA_CreateStagingObjects' description='method used to create staging objects after CVA documents are signed')
    public static List<CVA_EBS_Staging__c> createNewStagings(List<Id> oppIds) {
        
        GC_CVA_QuoteModels.CVAOpportunity cvaQuote = GC_CVA_QuoteUtility.getCvaQuote(String.escapeSingleQuotes(oppIds[0]));
		Account quoteAccount = new Account();
		if(cvaQuote.quoteDetail.accountInfo.accountId!=null){
			try{
				quoteAccount = [
					SELECT Id, Name, CCAN__c, CS_CustomerNo__c, RecordType.DeveloperName, Registry_ID__c 
					FROM Account WHERE Id = :cvaQuote.quoteDetail.accountInfo.accountId with USER_MODE
				];
			} catch(Exception e){
				//invalid account
			}
		}
		String autoQuote = GC_CVA_Utilities.getSetting('Field', 'AutoQuote', null);
		String OptOut = GC_CVA_Utilities.getSetting('Field', 'OptOut', null);
        String startingIntervalNew = GC_CVA_Utilities.getSetting('Field', 'StartingIntervalNew', null);
        String startingIntervalUsed = GC_CVA_Utilities.getSetting('Field', 'StartingIntervalUsed', null);
		String unisonCustomerRecordType = GC_CVA_Utilities.getSetting('Record Type', 'Unison Customer', 'GC_CVA_CreateQuoteController');
        List<CVA_EBS_Staging__c> stagingObjs = new List<CVA_EBS_Staging__c>();
        // Set<ID> stageIds = new Set<ID>();
        Integer prods = cvaQuote.products.size();
		Map<String, Object> stagingReasonDefaults = getStagingReasonDefaults();
		Map<String, Object> prodGroupToEquipConfigDefaults = getProdGroupToEquipConfigDefaults();
 		//???Map<String, GC_CVA_CS_Buydown_Map__mdt> buydownMap = GC_CVA_CS_Buydown_Map__mdt.getAll();
        Map<String, GC_CVA_CS_Buydown_Map__mdt> buydownMap = new Map<String, GC_CVA_CS_Buydown_Map__mdt>();// GC_CVA_CS_Buydown_Map__mdt.getAll();
        
        List<GC_CVA_CS_Buydown_Map__mdt> buydownQry = [SELECT Business_Unit__c, Code__c, Amount__c ,MasterLabel FROM GC_CVA_CS_Buydown_Map__mdt with USER_MODE];
        for (GC_CVA_CS_Buydown_Map__mdt mapping : buydownQry) {
            try {
                buydownMap.put(mapping.MasterLabel, mapping);
            } catch (Exception e) {
                System.debug('Error in mapping field:' + e.getMessage());
            }
        }
        if(prods > 0){
            for(Integer i = 0; i < prods; i++) {
                GC_CVA_QuoteModels.CVAOffer acceptedOffer = new GC_CVA_QuoteModels.CVAOffer();
                Decimal filteredDiscountAmount = 0;
                for(GC_CVA_QuoteModels.CVAOffer offer : cvaQuote.products[i].cvaOffers) {
                    if(offer.accepted) {
                        acceptedOffer = offer;
                        filteredDiscountAmount = offer.filterDiscount;
                    }
                }
                CVA_EBS_Staging__c newStaging = new CVA_EBS_Staging__c(); 
                String status = (cvaQuote.products[i].status=='New') ? 'New' : 'Used';
                /* US - 33220  populating Sales_Channel__c based on After market */
                
                if(cvaQuote.quoteDetail.renewalBatchStatus != null) {
                    newStaging.Sales_Channel__c = 'Renewal';
                }
                else if(cvaQuote.products[i].afterMarket!= null && cvaQuote.products[i].afterMarket) { //handle null condition
                    newStaging.Sales_Channel__c = 'Aftermarket';
                }
                else if(cvaQuote.products[i].afterMarketInternal!= null && cvaQuote.products[i].afterMarketInternal) { //handle null condition
                    newStaging.Sales_Channel__c = 'Internal Aftermarket';
                }
                else{
                    newStaging.Sales_Channel__c = 'Program Business';
                }
                newStaging.Account_Name__c = cvaQuote.quoteDetail.accountInfo.accountId;
                newStaging.Legal_Name__c = cvaQuote.quoteDetail.accountInfo.acctName;
                newStaging.Bill_To_Address_Line_1__c = cvaQuote.quoteDetail.billToAddress.street1;
                newStaging.Bill_To_Address_Line_2__c = cvaQuote.quoteDetail.billToAddress.street2;
                newStaging.Bill_To_City__c = cvaQuote.quoteDetail.billToAddress.city;
                newStaging.Bill_To_State__c = cvaQuote.quoteDetail.billToAddress.state;
                newStaging.Bill_To_Zip_Postal_Code__c = cvaQuote.quoteDetail.billToAddress.postalCode;
                newStaging.CFAS_Discount__c = cvaQuote.products[i].discounts.cfasDiscount;
                newStaging.Internal_Adjustment__c = cvaQuote.products[i].discounts.cfasDiscount;
                newStaging.Customer_Cost__c = cvaQuote.quoteDetail.dealerManagingInvoice == True ? 0 : GC_CVA_QuoteUtility.handleNull(cvaQuote.products[i].discounts.cfasCustomerDeposit) + GC_CVA_QuoteUtility.handleNull(acceptedOffer.netCost);
                newStaging.Customer_Deposit__c = GC_CVA_QuoteUtility.handleNull(cvaQuote.products[i].discounts.cfasCustomerDeposit);
                newStaging.CVA_City_Tax__c = acceptedOffer.cityTax;
                newStaging.CVA_County_Tax__c = acceptedOffer.countyTax;
                newStaging.CVA_Hours__c = acceptedOffer.hours;
                newStaging.CVA_Price__c = acceptedOffer.totalPrice;
                newStaging.CVA_Price_ID__c = acceptedOffer.priceId;
                newStaging.CVA_District_Tax__c = acceptedOffer.districtTax;
                newStaging.CVA_State_Tax__c = acceptedOffer.stateTax;
                newStaging.Dealer_Code__c = cvaQuote.quoteDetail.dealerName.substringAfterLast(' ');
                newStaging.Dealer_Discount__c = cvaQuote.quoteDetail.dealerManagingInvoice == True ? acceptedOffer.customerPrice : cvaQuote.products[i].discounts.dealerDiscount;
                newStaging.Dealer_Name__c = cvaQuote.quoteDetail.dealerId;
                newStaging.Dealer_Supplier_Number__c = cvaQuote.quoteDetail.dealerSupplier;
                newStaging.Digital_Service__c = acceptedOffer.digitalService;
                newStaging.Effective_Date__c = cvaQuote.quoteDetail.signedDate;
                newStaging.FPD_Discount__c = cvaQuote.products[i].discounts.fpdDiscount;
                newStaging.Install_At_Address_Line_1__c = cvaQuote.quoteDetail.equipmentAddress.street1;
                newStaging.Install_At_Address_Line_2__c = cvaQuote.quoteDetail.equipmentAddress.street2;
                newStaging.Install_At_City__c = cvaQuote.quoteDetail.equipmentAddress.city;
                newStaging.Install_At_State__c = cvaQuote.quoteDetail.equipmentAddress.state;
                newStaging.Install_At_Zip_Postal_Code__c = cvaQuote.quoteDetail.equipmentAddress.postalCode;
                newStaging.Machine_Status__c = status;
                newStaging.Product_Group__c = acceptedOffer.productGroup;
                newStaging.Contract_Type__c = cvaQuote.quoteDetail.CVARenewalOptOut == True ? OptOut : autoQuote;
                newStaging.Priority__c = 'Medium';
                newStaging.Filter_Discount_Code__c = cvaQuote.products[i].discountcode;
                Decimal programDiscounts = 0;             
				Decimal fpdDiscounts = (newStaging.FPD_Discount__c!=null) ? newStaging.FPD_Discount__c : 0;
				List<String> cfscCodes = new List<String>();
				List<String> nacdCodes = new List<String>();
                Boolean hasMerchandising = false;
                for(GC_CVA_QuoteModels.CVAProgram program : cvaQuote.products[i].discounts.programs) {
					GC_CVA_CS_Buydown_Map__mdt buydown;
					if(program.amount!=null && program.businessUnit!=null){
						buydown = buydownMap.get(program.businessUnit.toUpperCase());
					}
					if(buydown!=null){
						if(buydown.Amount__c=='FPD_Discount__c'){
							fpdDiscounts += program.amount;
							if(buydown.Code__c=='CFSC_Program_Code__c' && program.programCode!=null){
								cfscCodes.add(program.programCode);
							}
						} else if(buydown.Amount__c=='Merchandising__c'){
							programDiscounts = programDiscounts + program.amount + filteredDiscountAmount;
                            hasMerchandising = true;
							if(buydown.Code__c=='NACD_Program_Code__c' && program.programCode!=null){
								nacdCodes.add(program.programCode);
							}
						}
					} else if(program.programCode!=null){
						programDiscounts += program.amount;
						nacdCodes.add(program.programCode);
					}
					break; // only include the first program for now
                }
                if(filteredDiscountAmount > 0 && ! hasMerchandising){
                    programDiscounts += filteredDiscountAmount;
                }
                newStaging.Merchandising__c = (programDiscounts!=0) ? programDiscounts : null;
                newStaging.FPD_Discount__c = (fpdDiscounts!=0) ? fpdDiscounts : null;
				newStaging.NACD_Program_Code__c = (!nacdCodes.isEmpty()) ? String.join(nacdCodes,'|') : null;
				newStaging.CFSC_Program_Code__c = (!cfscCodes.isEmpty()) ? String.join(cfscCodes,'|') : null;
                newStaging.Model__c = cvaQuote.products[i].modelNumber;
                newStaging.Opportunity_ID__c = cvaQuote.id;
                newStaging.Opportunity_Name__c = cvaQuote.id;
                newStaging.PM_Description__c = acceptedOffer.pmDescription;
                newStaging.Price_ID_Description__c = acceptedOffer.description;
                newStaging.Quote_Name__c = cvaQuote.products[i].id;
                newStaging.Registry_ID__c = cvaQuote.quoteDetail.registryId;
                newStaging.Serial_Number__c = cvaQuote.products[i].serialNumber;
                newStaging.Ship_To_Address_Line_1__c = cvaQuote.quoteDetail.shipToAddress.street1;
                newStaging.Ship_To_Address_Line_2__c = cvaQuote.quoteDetail.shipToAddress.street2;
                newStaging.Ship_To_Address_Line_1__c = cvaQuote.quoteDetail.shipToAddress.street1;
                newStaging.Ship_To_City__c = cvaQuote.quoteDetail.shipToAddress.city;
                newStaging.Ship_To_State__c = cvaQuote.quoteDetail.shipToAddress.state;
                newStaging.Ship_To_Zip_Postal_Code__c = cvaQuote.quoteDetail.shipToAddress.postalCode;
                newStaging.Quote_Source__c = 'MCF';
                newStaging.CVA_Source__c = 'Direct Sale';
                newStaging.Start_Date__c = cvaQuote.quoteDetail.signedDate;
                newStaging.Term__c = (acceptedOffer.term != null) ? Decimal.valueOf(acceptedOffer.term.substringBefore(' ')) : 0;
				newStaging.Internal_Adjustment_Reason__c = (hasValue(newStaging.Internal_Adjustment__c)) ? (String) stagingReasonDefaults.get('internalAdjustmentReason') : null;
				newStaging.Revenue_Adjustment_Reason__c = (hasValue(newStaging.Revenue_Adjustment__c)) ? (String) stagingReasonDefaults.get('revenueAdjustmentReason') : null;
				newStaging.Sales_Tax_Adjustment_Reason__c = (hasValue(newStaging.Sales_Tax_Adjustment__c)) ? (String) stagingReasonDefaults.get('salesTaxAdjustmentReason') : null;
				newStaging.Customer_Price_Adjustment_Reason__c = (hasValue(newStaging.Customer_Price_Adjustment__c)) ? (String) stagingReasonDefaults.get('customerPriceAdjustmentReason') : null;
               
				if(quoteAccount!=null && quoteAccount.Id!=null && quoteAccount.RecordType.DeveloperName==unisonCustomerRecordType){
					if(quoteAccount.CS_CustomerNo__c!=null){
						newStaging.CS_ID__c = quoteAccount.CS_CustomerNo__c;
					}
					if(quoteAccount.CCAN__c!=null){
						newStaging.CS_Customer_Number__c = quoteAccount.CCAN__c;
					}
				}
				for(String prodGroup : prodGroupToEquipConfigDefaults.keySet()){
					if(newStaging.Product_Group__c == prodGroup){
						newStaging.Equipment_Configuration__c =  (String) prodGroupToEquipConfigDefaults.get(prodGroup);
						break;
					}
				}
                if(GC_CVA_Utilities.isFeatureActive('ProductBuilderActive')){
                    newStaging.Starting_Interval_Position__c = (status == 'New')  ? startingIntervalNew : startingIntervalUsed;
                    // Added this code for US 96265
                    String pIdDesc = acceptedOffer.description;
                    if(pIdDesc !=null && pIdDesc.toLowerCase().trim().contains('labor')){
                        newStaging.Labor_Rate_Code__c = cvaQuote.quoteDetail.dealerName.substringAfterLast(' ');
                    }else{
                        newStaging.Labor_Rate_Code__c = System.Label.GC_CVA_Default_LaborRate;
                    }
                }
                
                stagingObjs.add(newStaging);
            }
        }
        
        if(stagingObjs.size() > 0) {
            List<CVA_EBS_Staging__c> oldStagingObjs = new List<CVA_EBS_Staging__c>();
            oldStagingObjs = [SELECT Id, Opportunity_ID__c FROM CVA_EBS_Staging__c WHERE Opportunity_ID__c = :String.escapeSingleQuotes(oppIds[0]) with USER_MODE];
            Date reqInfoDate = [SELECT Customer_Requested_Info__c FROM Opportunity WHERE Id = :String.escapeSingleQuotes(oppIds[0]) with USER_MODE].Customer_Requested_Info__c;
            if(oldStagingObjs.size() > 0) {
                try{
                    //delete oldStagingObjs;
                    Database.delete(oldStagingObjs, false, System.AccessLevel.USER_MODE);
                } catch(DmlException e) {
                    System.debug('Unable to delete old Staging records');
                    System.debug(e);
                }
                
            }
            
            if(!stagingObjs.isEmpty() && reqInfoDate == null) {
                //insert stagingObjs;
                Database.insert(stagingObjs, false, System.AccessLevel.USER_MODE);
                System.debug('stagingObjs '+stagingObjs);
            }
        }
        if(Test.isRunningTest()){
            return stagingObjs;
        }
        return null; // flow will fail if we return multiple staging records
    }

	@AuraEnabled
	public static Map<String, Object> getStagingReasonDefaults(){
		Map<String, Object> stagingReasonDefaults = new Map<String, Object>();
		String reasonDefaults = GC_CVA_Utilities.getSetting('Setting', 'StagingReasonDefaults', null);
		if(String.isNotBlank(reasonDefaults) && reasonDefaults.startsWith('{') && reasonDefaults.endsWith('}')){
			try{
				stagingReasonDefaults = (Map<String, Object>) JSON.deserializeUntyped(reasonDefaults);
			} catch(Exception e){
				System.debug(e.getMessage());
			}
		}
		return stagingReasonDefaults;
	}

	public static Map<String, Object> getProdGroupToEquipConfigDefaults(){
		Map<String, Object> prodGroupToEquipConfigDefaults = new Map<String, Object>();
		String equipDefaults = GC_CVA_Utilities.getSetting('Setting', 'ProdGroupToEquipConfigDefaults', null);
		if(String.isNotBlank(equipDefaults) && equipDefaults.startsWith('{') && equipDefaults.endsWith('}')){
			try{
				prodGroupToEquipConfigDefaults = (Map<String, Object>) JSON.deserializeUntyped(equipDefaults);
			} catch(Exception e){
				System.debug(e.getMessage());
			}
		}
		return prodGroupToEquipConfigDefaults;
	}
	
	private static Boolean hasValue(Decimal decimalValue){
		return decimalValue!=null && decimalValue!=0;
	}
	
}