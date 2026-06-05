global class CS_CS2SF_Create {
	global class CSOpps {
		webservice string sourceSystem;
		webservice String transactionNo;
		webservice string transactionCreationDate;
		webservice string transactionCountryCode;
		webservice string transactionStatus;
        webservice string isLOC;
		webservice String isTakeDown;
		webservice String locTransactionId;
		webservice String locOpportunityId;
        //Added for Dealer funding project 
		webservice string financialProduct;
        webservice string dealerBranchCode;
        webservice string dealerSalesRep;
        webservice string dealerFinanceRep;
		webservice string eSignFlag;                      
		webservice string termInMonths;
		webservice string totalRequestedAmount;
		webservice string currencyCode;
		webservice string dealerCode;
		webservice string dealerName;
		webservice string registryId;
		webservice string entityType;
		webservice string customerCategory;
		webservice string firstName;
		webservice string lastName;
		webservice string companyName;
		webservice string phoneticName;
		webservice string industryType;
		webservice string billingAddressName;
		webservice string billingAddressLine1;
		webservice string billingAddressLine2;
		webservice string billingAddressLine3;
		webservice string billingAddressLine4;
		webservice string billingAddressCity;
		webservice string billingAddressCountry;
		webservice string phone;
		webservice string mobile;
		webservice string fax;
		webservice string email;
		webservice string catAssetId;
		webservice string cicCode;
		webservice string subCicCode;
		webservice string prospectStatus;
		//webservice string financialProductType;
		webservice string oppCurrencyCode;
		webservice string isExternalDeal;
		webservice string customerType;
		webservice string dealerRegistryId;
		webservice string operatingUnit;
		webservice string customerNo;
		webservice string totalPotentialExposure;
		webservice string exposureCurrencyCode;
		webservice string profitCenter;
		webservice string dealerSupplierNumber;
		webservice string sfdcTempOpportunityID;
		webservice string businessType;
		webservice string territoryManager1CWS;
		webservice string billingAddressRegionCode;
		webservice string billingAddressPostalCode;
		webservice string isDirectLending;
		
		webservice CSOppProducts vCSOppProducts;
		webservice CSContacts vCSContacts;
		webservice relatedParties vRelatedParties;
	}
	
	global class CSContact{
		webservice String firstName;
		webservice String lastName;
		webservice String email;
		webservice String mailingStreet;
		webservice String mailingCity;
		webservice String mailingState;
		webservice String mailingCountry;
		webservice String mailingZip;
		webservice string userId;
		webservice string isPrimary;
		webservice string contactType;
		webservice string contactPhone;
		webservice string contactMobile;
	}
	
	global class CSContacts{
		webservice list<CSContact> vCSContact;
	}
	
	global class relatedParties{
		webservice list<relatedParty> vRelatedParty;
	}
	    
	global class relatedParty{
		webservice string relatedPartyCSNum;
		webservice string relatedPartyOEBSID;
		webservice string relationshipTypeCode;
		webservice string ownershipPerc;
		webservice string isThisSignerrelatedParty;
	}
	
	global class CSOppProducts{
		webservice list<CSOppProduct> vCSOppProduct;
	}
	
	global class CSOppProduct{
		webservice String serialNumber;
		webservice String vinNumber;
		webservice String modelId;
		webservice String catAssetId;
		webservice String AssetTypeCode;
		webservice String modelName;
		webservice String modelManufacturer;
		webservice String modelYear;
		webservice String productFamily;
		webservice Integer quantity; //TrxItemQuantity;
		webservice Double unitPrice; //ItemCost;
		webservice String usedStatusCode;
		webservice String AssetIdentifier;
		webservice String GCSSCode;
		webservice String ProgramCode;
		webservice String ProgramType;
		webservice Double UsedPct;
		webservice Double UsedAmt;
		webservice Double totalCashDown;
		webservice Double totalNetTrade;
		webservice Double totalRental;
		webservice string sfdcTempOpportunityID;
        webservice string invoiceNumber;
        webservice string assetId;
	}
	
	global class Response_Status {
		webservice String Opp_ID;
		webservice String Response_Code;
		webservice String Response_Message;
		webservice String Response_Severity;
	}
    
    public static final string STAGE_NAME = 'Capital Stream';
    public static final string FORECAST_CATEGORY = 'omitted';
    public static final string ORIGIN = 'Capital Stream';
    public static final string NEXT_STEP = 'Next';
    
    webservice static Response_Status createOpportunity (CSOpps newOpp) {
		system.debug('new opp = ' + newOpp);
		Response_Status status = new Response_Status();
		Opportunity opp = new Opportunity();
		OpportunityLineItem oppProduct = new OpportunityLineItem();
		RecordType prospectType = [select Id from RecordType where DeveloperName = 'Prospect_Account_Type'];
		string theQuery = 'select Id from RecordType where DeveloperName = \'';
		if (newOpp.isLOC == 'Yes'){
			theQuery = theQuery + 'LOC_Opportunity_Record_Type\'';
		}else{
			theQuery = theQuery + 'Standard_Opportunity_Record_Type\'';
		}
		RecordType OppType = Database.query(theQuery);
		//RecordType OppType = [select Id from RecordType where DeveloperName = 'Standard_Opportunity_Record_Type'];
		list<Account> dealer = new list<Account>();
		list<string> productIdList = new list<String>();
		//list<string> fmpIdList = new list<String>();
		Account acct = new Account();
		//String errorMessage;
		system.debug('company name = ' + newOpp.companyName);
		system.debug('phonetic name = ' + newOpp.phoneticName);
		system.debug('customer name = ' + newOpp.firstName + ' ' +newOpp.LastName);
		string companyName = newOpp.companyName;
		string customerName = newOpp.firstName + ' ' + newOpp.LastName;
		if (newOpp.phoneticName != '' && newOpp.phoneticName != null){
			companyName = newOpp.phoneticName;
			customerName = newOpp.phoneticName;
		}
        try{
        	list<Opportunity> existingOpp =  new list<Opportunity>();
        	if (newopp.sfdcTempOpportunityID != null && newopp.sfdcTempOpportunityID != ''){
        		existingOpp = [select id, name, CS_Transaction_ID__c, accountId from Opportunity where id =: newopp.sfdcTempOpportunityID.trim() limit 1];
        	}
        	if (existingOpp.size()>0){
    			existingOpp[0].CS_Transaction_ID__c = newopp.transactionNo;
    			update existingOpp;
    			Account existingAcct = [select Id, CS_CustomerNo__c from Account where Id =: existingOpp[0].AccountId];
    			if (existingAcct != null){
    				acct.Id = existingAcct.Id;
    				acct.CS_CustomerNo__c = newopp.customerNo;
    				update acct;
    			}
    		}
	            try{
	                system.debug('registry Id = ' + newopp.registryId);
	                system.debug('operating unit = ' + newopp.operatingUnit);
	                system.debug('existing opp id = ' + newopp.sfdcTempOpportunityID);
	                string acctExtId = newopp.registryId + '-' + newopp.operatingUnit;
	                //integer newAcct = [select count() from Account where Registry_ID__c =: newopp.registryId];
	                //system.debug('Account Count = ' + newAcct);
					// if (newAcct == 0){					
					if (newOpp.customerType == 'New Customer'){
	               
	                    system.debug('creating new prospect');
	                    system.debug('entity type = ' + newOpp.entityType);	                    
	                    
	                    acct.RecordTypeId = prospectType.Id;
	                    if (newOpp.entityType == '1'){
	                       acct.name = customerName;	
	                      system.debug('acct.name = ' + acct.name);
	
	                    }else{	                    	
                        	acct.name = companyName;
							system.debug('acct.name = ' + acct.name);	
	                    }
	                    acct.Registry_ID__c = newopp.registryId;
		                system.debug('acct.Registry_ID__c = ' + acct.Registry_ID__c);
		                acct.CS_CustomerNo__c = newopp.customerNo;
		                system.debug('newopp.customerNo = ' + newopp.customerNo);
						system.debug('newopp business type = ' + newopp.businessType);
		        		acct.Account_Country__c = newopp.transactionCountryCode;
		                acct.Customer_Classification__c = newopp.businessType;
		                acct.Customer_Contact_Name__c = customerName;
		                acct.Industry = newopp.industryType;
		                acct.BillingCountry = newopp.billingAddressCountry;
		                acct.BillingStreet = newopp.billingAddressLine1 + ' ' + newopp.billingAddressLine2 + ' ' + newopp.billingAddressLine3 + ' ' + newopp.billingAddressLine4;
		                acct.BillingCity = newopp.billingAddressCity;
		                acct.BillingState = newopp.billingAddressRegionCode;//.substringafter('-');
						acct.BillingPostalCode = newopp.billingAddressPostalCode;
		                acct.CIC_Code__c = newopp.cicCode;
		                acct.Sub_CIC_Code__c = newopp.subCicCode;
		                if (newopp.Phone != null || newopp.Phone != '')           	
		                	acct.Phone = newopp.phone;
		                acct.Prospect_Status__c = newopp.prospectStatus;
		                if (newopp.fax != null || newopp.fax != '')
		                	acct.Fax= newopp.fax;
		                //acct.name = newopp.companyName;
		                //acct. = newopp.transactionCountryCode;
		                
		                //upsert acct Registry_ID__c;
		                system.debug('Account to insert = ' + acct);
		                upsert acct CS_CustomerNo__c;
		                system.debug( 'acct.id' + acct.id);
	                }else {
	                	string sourceDB = newopp.operatingUnit.replace('-','_') + '_OU';
	                	system.debug('source DB = ' + sourceDB);
	                	list<Account> acctList = [select Id, name, CS_CustomerNo__c from Account where Registry_ID__c =: newopp.registryId and SOURCE__c =: sourceDB LIMIT 1];
	                	if (acctList.size() > 0){
	                		acct = acctList[0];
	                	}	                	
	                	system.debug('existing account = ' + acct);
	                	acct.CS_CustomerNo__c = newopp.customerNo;
	                	update acct;
	                }
	                
	                
	            }
	            catch (exception e){
	                system.debug('catch on Account upsert: ' + e.getCause() + ' ' + e.getMessage());
	            }
            
            try{
                  
                 Account insertedAccount = [select Id from Account where CS_CustomerNo__c =: newopp.customerNo LIMIT 1];                              
                //Account insertedAccount = [select Id from Account where Registry_ID__c =: newopp.registryId LIMIT 1];
                system.debug('insertedAccount  = ' + insertedAccount);
				
                system.debug('CS Transaction ID = ' + newOpp.transactionNo);                
                
                //Opportunity name should be populated based on Customer name and model.
				String oppNameModel;
                for (CSOppProduct cp: newOpp.vCSOppProducts.vCSOppProduct){
                	oppNameModel = cp.modelId;
                    system.debug('CS VCSOppProduct = ' + cp.modelName);
                    break;  //if there are multiple, just get the first. 
                }
                //Account name needs to be shortened to 20 characters max                
                if (newOpp.sfdcTempOpportunityID == '' || newOpp.sfdcTempOpportunityID == null){
	                string oppName = '';
	                string tempName = '';
	                if (newOpp.entityType == '0'){
						tempName = companyName;         	
	                }else{
	                	tempName = customerName;
	                }
	                if (tempName.length() > 20){
	                	string[] nameArray = tempName.split(' ');
	                	integer i = 0;
	                	do{
	                		oppName = oppName + nameArray[i] + ' ';
	                		i++;
	                	} while(oppName.length() < 20);
	                	oppName = oppName.substringBeforeLast(' ');
	                }else{
	                	oppName = tempName;
	                }
	                system.debug('abbreviated Opp name = ' + oppName);
                	
	                if (oppName != ''){
	                	opp.Name = oppName;
	                	if (newOpp.isLOC == 'Yes'){
	                    	opp.Name = opp.Name + '-' + ' LOC';
		                } else {
		                	//String oppNameModel = productList[0].Name;
		                	opp.Name = opp.Name + '-' + oppNameModel + '-' + newOpp.financialProduct;
		                }
	                }else{
	                	opp.Name = newOpp.transactionNo;
	                }
                }else if (existingOpp.size()>0){
                	opp.Name = existingOpp[0].Name;
                }
                
                //Added for Dealer funding project
                system.debug('####monitor#####'+newOpp.financialProduct+'##'+newOpp.esignFlag+'#'+newOpp.currencyCode);
                 system.debug('####monitor#####'+newOpp.dealerBranchCode+'##'+newOpp.dealerSalesRep+'#'+newOpp.dealerFinanceRep);
               
                
                opp.Finance_Type__c = newOpp.financialProduct;
                opp.DealerSalesRep__c =  newOpp.dealerSalesRep;
                opp.DealerFinanceRep__c = newOpp.dealerFinanceRep;
                opp.Dealer_Branch_Code__c = newOpp.dealerBranchCode;
                if(newOpp.isDirectLending  == '1')
                  opp.Direct_Lending__c= True ;
                else
                    opp.Direct_Lending__c= False;
                
                if(newOpp.esignFlag  == '1')
                	opp.eSignature__c= 'YES';
                else
                    opp.eSignature__c= 'NO';
                
                
                system.debug('opp name = ' + opp.Name);
                system.debug('TM CWS ID = ' + newOpp.territoryManager1CWS);
                if (newOpp.territoryManager1CWS != null && newOpp.territoryManager1CWS != ''){
                	list<User> tm = [select id from User where CWS_ID__c =: newOpp.territoryManager1CWS];
                	if (tm.size() > 0){
                		opp.OwnerId = tm[0].Id;
                	}
                }
 
                opp.LOC_Indicator__c = newOpp.isLOC == 'Yes'? true:false;
                opp.CS_Transaction_ID__c = newOpp.transactionNo;
                opp.RecordTypeId = OppType.Id;
                opp.AccountId = insertedAccount.Id;                
                     if (newOpp.sfdcTempOpportunityID == '' || newOpp.sfdcTempOpportunityID == null){
                	opp.StageName = STAGE_NAME;
                    opp.LeadSource = ORIGIN;
	                opp.ForecastCategoryName = FORECAST_CATEGORY;
	                //opp.NextStep = 'Next';

	               	//Added by Avinash starts for ALM 2729

	                Date todayDate = System.today();
	                opp.CloseDate = todayDate.addDays(30); // Close Date updated to add 30 days
                    //Added by Avinash starts
                }                
                opp.currencyIsoCode = newOpp.currencyCode;
                opp.Transaction_Status__c = newOpp.transactionStatus;
                //opp.Customer_Type__c = newOpp.customerNo;
                
				system.debug('requested amount = ' + newOpp.totalRequestedAmount);
				system.debug('terms in month = ' + newOpp.termInMonths);
				system.debug('total Potential Exposure = ' + newOpp.totalPotentialExposure);
				decimal exchangeRate = 1.0;
                if (newOpp.totalRequestedAmount != null && newOpp.totalRequestedAmount != ''){
					opp.Amount = Decimal.valueof(newOpp.totalRequestedAmount);
					opp.Requested_Amount__c  = Decimal.valueof(newOpp.totalRequestedAmount);
                }
                if (newOpp.termInMonths != null && newOpp.termInMonths != ''){
                    opp.Term_in_Months__c = integer.valueof(newOpp.termInMonths);
                }
                if (newOpp.totalPotentialExposure != null && newOpp.totalPotentialExposure != ''){
                	system.debug('incoming currency = ' + newOpp.exposureCurrencyCode);
                	if (newOpp.exposureCurrencyCode != null && newOpp.exposureCurrencyCode != '' && opp.currencyISOCode != newOpp.exposureCurrencyCode){
						list<CurrencyType> incomingcurrency = [select ConversionRate from CurrencyType where IsoCode =: newOpp.exposureCurrencyCode];
						list<CurrencyType> outgoingcurrency = [select ConversionRate from CurrencyType where IsoCode =: opp.currencyISOCode];
						if (incomingCurrency.size() > 0  && outgoingcurrency.size() > 0){
							exchangerate = (1/(incomingcurrency[0].ConversionRate))*outgoingcurrency[0].ConversionRate;
						}						
					}
                	system.debug ('Exchange Rate = ' + exchangerate);
					opp.Total_Potential_Exposure__c = Decimal.valueof(newOpp.totalPotentialExposure) * exchangerate;
                }
                

                if (String.isNotBlank(newOpp.transactionCreationDate)){
                   opp.First_Customer_Interaction_Date__c =  Datetime.valueOf(newOpp.transactionCreationDate);
                    system.debug('transactionCreationDate'+ newOpp.transactionCreationDate);
                    system.debug('transactionCreationDateSF'+ date.valueof(newOpp.transactionCreationDate));

                }               
                opp.Origination_System__c = 'Capitalstream';
                opp.Customer_Type__c = newOpp.customerType; 
                //opp.CS_Financial_Product_Type__c = newOpp.financialProductType;
                //if(newOpp.isLOC == '0'){
                if(newOpp.isLOC == 'Yes' || newOpp.isTakedown == 'Yes'){
                    opp.LOC_Indicator__c = true;
                }else {
                    opp.LOC_Indicator__c = false;
                }
                for (CSOppProduct cp: newOpp.vCSOppProducts.vCSOppProduct){
                    //ALM 3667 - Added null check for catassetid
                    if (cp.catAssetId != null && cp.catAssetId != ''){
                    	productIdList.add(cp.catAssetId);
                    }
                }
                try{
                	system.debug('dealer code short = ' + newOpp.dealerCode);
                	system.debug('Dealer Supplier Number = ' + newOpp.dealerSupplierNumber);
                	system.debug('Operating Unit = ' + newOpp.operatingUnit);
                	string sourceDB = '';
                	if (newOpp.operatingUnit != null){
                		sourceDB = newOpp.operatingUnit.replace('-','_');
                		sourceDB = sourceDB + '_OU';
                	}
                	system.debug ('Source DB = ' + sourceDB);
                	
                	if (newOpp.dealerSupplierNumber != '' && newOpp.dealerSupplierNumber != null && sourceDB != ''){
                		dealer = [select id from Account where SOURCE__c =: sourceDB and Supplier_Number__c =: newOpp.dealerSupplierNumber
														and RecordType.DeveloperName = 'Unison_Dealer_Account_Type' limit 1];
						if (dealer.size() == 0){
							string acct_ext_id = 'UN' + sourceDB + '_DL' + newOpp.dealerCode;
							dealer = [select id from Account where ACCOUNT_EXT_ID__c =: acct_ext_id limit 1];
						}
                	}
					
                    if (dealer.size() > 0){
						opp.Dealer__c = dealer[0].Id;
						system.debug('opp.Dealer__c' + opp.Dealer__c);   
						system.debug('dealer.Id' + dealer[0].Id);   
						system.debug('dealer' + dealer[0]);   
						system.debug('newOpp.dealerRegistryId' + newOpp.dealerRegistryId); 
                    }
                    system.debug('Queried Dealer is ' + dealer[0]);
                }catch (exception e){
                    system.debug('catch on dealer query: ' + e.getCause() + ' ' + e.getMessage());                  
                }
                system.debug('upsert opp = ' + opp);
                // added by AVINASH for starts 2974
				opp.ProfitCenter__c = newOpp.profitCenter != NULL ? newOpp.profitCenter : '';
 				// added by AVINASH for ends 2974
                upsert opp CS_Transaction_ID__c;    
            }
            catch(exception e){
                system.debug('catch on Opp insert: ' + e.getCause() + ' ' + e.getMessage());
                //status.CSTrxPKId = newopp.CSTrxPKId;
                status.Response_Code = 'SfdcOppIns';
                
                status.Response_Message = 'Error Cause: ' + e.getCause() + 'Error message: ' + e.getMessage()  + 'Stack Trace: ' + e.getStackTraceString();
                status.Response_Severity = 'Error';
                return status;
            }
            try{
            	if (newopp.sfdcTempOpportunityID != null && newopp.sfdcTempOpportunityID != ''){
            		list <OpportunityLineItem> deleteOppProdList = [select id from OpportunityLineItem where opportunityId =: newopp.sfdcTempOpportunityID];
            		if (deleteOppProdList.size()>0){
            			delete deleteOppProdList;
            		}
            	}

                list<OpportunityLineItem> newOppProdList = new list<OpportunityLineItem>();
                Opportunity insertedOpp = [select Id, Name from Opportunity where CS_Transaction_ID__c =: newOpp.transactionNo limit 1];
                status.Opp_ID = insertedOpp.Id;

                
               	//ALM 3667 - Added a null for productIdList to prevent querying of all pricebook records
                list<PricebookEntry> productList = new List<PricebookEntry>();
                if (productidlist.size()>0){
                	productList = [select id, Name, Product2Id, product2.VMT_Asset_Id__c from PricebookEntry where Product2.VMT_Asset_Id__c IN: productIdList and CurrencyISOCode =: newOpp.oppCurrencyCode];
                }
                Map<String,PricebookEntry> productMap = new Map<String,PricebookEntry>();
                for (PricebookEntry p: productList){
                    productMap.put(p.product2.VMT_Asset_Id__c, p);
                }
                system.debug('price book entry = ' + productList);
                
                //Opportunity name should be populated based on Customer name and model.
                
                /*if (newOpp.sfdcTempOpportunityID == '' || newOpp.sfdcTempOpportunityID == null){
	                if (newOpp.isLOC == 'Yes'){
	                    opp.Name = opp.Name + '-' + ' LOC';
	                } else {
	                	String oppNameModel = productList[0].Name;
	                	opp.Name = opp.Name + '-' + oppNameModel + '-' + newOpp.financialProduct;
	                }
                	update opp;
                }
                system.debug('opp name after product insert = ' + opp.name);*/
                /*list<TA_MerchandiseProgram__c> fmpList = [select id, GCS_Program_Code__c from TA_MerchandiseProgram__c where GCS_Program_Code__c IN: fmpIdList];
                Map<String,TA_MerchandiseProgram__c> fmpMap = new Map<String,TA_MerchandiseProgram__c>();
                for (TA_MerchandiseProgram__c f: fmpList){
                    fmpMap.put(f.GCS_Program_Code__c, f);
                }*/
                
              //Userstory11009 SP
              Boolean toDelete = false;
                if(productList != null){
                    for (CSOppProduct cp: newOpp.vCSOppProducts.vCSOppProduct){
                        if (cp.catAssetId != null && cp.catAssetId != ''){
                            toDelete = true;
                            break;
                        }
                    }
                }
                system.debug('deleteOppProdList ---> to start ' );
                if ((newopp.sfdcTempOpportunityID != null && newopp.sfdcTempOpportunityID != '') || toDelete ){
                    list <OpportunityLineItem> deleteOppProdList = [select id from OpportunityLineItem where opportunityId =: newopp.sfdcTempOpportunityID];
            		if (deleteOppProdList.size()>0){
                        system.debug('deleteOppProdList ---> ' + deleteOppProdList);
            			delete deleteOppProdList;
            		}
            	}
              //Userstory11009 SP changes end.
                
                if(productList != null){
                	for (CSOppProduct cp: newOpp.vCSOppProducts.vCSOppProduct){
                		if (cp.catAssetId != null && cp.catAssetId != ''){
                			OpportunityLineItem newOppProd = new OpportunityLineItem();
		                    newOppProd.OpportunityId = insertedOpp.Id;
		                    system.debug ('cat asset id = ' + cp.catAssetId);
                            system.debug ('asset id = ' + cp.assetId);
		                    newOppProd.PricebookEntryId = productMap.get(cp.catAssetId).Id; //not sure pricebook entry is used and commenting out for error generation in CS
		                    system.debug('price book entry = ' + newOppProd.PricebookEntryId);
		                    //newOppProd.Merchandise_Program1__c = fmpMap.get(cp.GCSSCode).Id;
		                    //newOppProd.CS_GCSSCode__c = cp.GCSSCode;
		                    //newOppProd.CS_Variance_Amount__c = cp.UsedAmt;
		                    //newOppProd.CS_Variance_Percent__c = cp.UsedPct;
		                    newOppProd.UnitPrice = cp.unitPrice;
		                    newOppProd.Quantity = cp.quantity;
                            newOppProd.Description = cp.serialNumber;
                            newOppProd.VIN_Number__c =cp.vinNumber;
                            newOppProd.Year__c = cp.modelYear;	
                            newOppProd.Manufacturer__c = cp.modelManufacturer;
                            newOppProd.Model__c = cp.modelName;
                            if (cp.quantity != null){
                                if(cp.totalCashDown!=null){
                                    newOppProd.Cash_Down_Per_Product__c = cp.totalCashDown/cp.quantity;
                                }
		                   		if(cp.totalNetTrade!=null){
		                    		newOppProd.Net_Trade_Per_Product__c = cp.totalNetTrade/cp.quantity;
                                }
                                if(cp.totalRental!=null){
                                	newOppProd.Rental_Per_Product__c = cp.totalRental/cp.quantity;
                                }
                                if(cp.assetId!=null)
                                {
                                    newOppProd.AssetId__c = cp.assetId;
                                }
		                    
                            }
                            
		                    //newOppProd.TotalPrice = cp.unitPrice * cp.quantity;
		                    newOppProdList.add(newOppProd);	
                		}
	                    
					}
					insert newOppProdList;
                }

                
            }catch(exception e){
                system.debug('catch on OppLineItem insert: ' + e.getCause() + ' ' + e.getMessage());
                status.Response_Code = 'SfdcOppProdIns';
                status.Response_Message = 'Error Cause: ' + e.getCause() + 'Error message: ' + e.getMessage()  + 'Stack Trace: ' + e.getStackTraceString();
                status.Response_Severity = 'Error';
                return status;
            }
        }
        
        catch(DmlException e){
            status.Response_Code = 'SFDC10001';
            status.Response_Message = 'Error Cause: ' + e.getCause() + 'Error message: ' + e.getMessage()  + 'Stack Trace: ' + e.getStackTraceString();
            status.Response_Severity = 'Error';
            return status;
        }
        
        status.Opp_ID = opp.Id;
        status.Response_Code = 'SFDC10000';
        status.Response_Message = 'Opportunity Successfully Added to Salesforce';
        status.Response_Severity = 'Info';
        return status;
    }
    
}