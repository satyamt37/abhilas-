@IsTest
public with sharing class GC_CVA_CreateStagingObjectsTest {
    private static String unisonDealerRecordType = FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE;
	private static String unisonCustomerRecordType = FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE;
	private static String discountRecordType = GC_CVA_Utilities.getSetting('Record Type', 'CVA Quote Catalog Discounts', null); 
	private static String cvaOffersRecordType = GC_CVA_Utilities.getSetting('Record Type', 'CVA Quote Catalog Offers', null);
	private static String testModel = '120-14';
	private static String testStatus = 'New';
	private static List<String> statuses = new List<String>{'New', 'Not New'};
	private static Decimal cfasDiscount = 200;
	private static Decimal dealerDiscount = 150;
	private static Decimal fpdDiscount = 250;
	private static Decimal taxRate = 0.65;

    
    @TestSetup
    static void makeData(){
		makeTestCvaQuoteData();
	}

    @IsTest
    static void testCreateNewStagings() {
        User testAdminUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
		GC_CVA_QuoteModels.CVAOpportunity cvaQuote;
		GC_CVA_QuoteModels.CVAOpportunity savedCvaQuote;
       
        // Insert custom setting records for Admin and NABC profiles
        GP_Properties__c adminSetting = new GP_Properties__c(Name = 'Admin Profile ID', Value__c = UserInfo.getProfileId()); // Replace with the correct Admin ProfileId
        insert adminSetting;

        GP_Properties__c nabcSetting = new GP_Properties__c(Name = 'NABC Profile ID', Value__c = UserInfo.getProfileId()); // Replace with the correct NABC ProfileId
        insert nabcSetting;
        
		Test.startTest();
		System.runAs(testAdminUser){
			cvaQuote = buildTestCvaQuote(true);
			Assert.isNotNull(cvaQuote.quoteDetail.accountInfo.accountId);
		}
		savedCvaQuote = GC_CVA_QuoteUtility.saveCvaQuote(cvaQuote);
        List<Id> oppId = new List<Id>();
        oppId.add(savedCvaQuote.id);
        List<CVA_EBS_Staging__c> stagingResults = GC_CVA_CreateStagingObjects.createNewStagings(oppId);
        Test.stopTest();
        System.assertEquals(savedCvaQuote.id, stagingResults[0].Opportunity_ID__c);
        System.assertEquals(savedCvaQuote.quoteDetail.accountInfo.accountId, stagingResults[0].Account_Name__c);
        Assert.isFalse(savedCvaQuote.quoteDetail.CVARenewalOptOut);
        Assert.areEqual(GC_CVA_Utilities.getSetting('Field', 'AutoQuote', null), stagingResults[0].Contract_Type__c, 'Staging should have the correct contract type');
    }

    @IsTest
    static void testCreateNewStagings2() {
        User testAdminUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
		GC_CVA_QuoteModels.CVAOpportunity cvaQuote;
		GC_CVA_QuoteModels.CVAOpportunity savedCvaQuote;
       
        GP_Properties__c adminSetting = new GP_Properties__c(Name = 'Admin Profile ID', Value__c = UserInfo.getProfileId()); 
        insert adminSetting;

        GP_Properties__c nabcSetting = new GP_Properties__c(Name = 'NABC Profile ID', Value__c = UserInfo.getProfileId()); 
        insert nabcSetting;
        
		Test.startTest();
		System.runAs(testAdminUser){
			cvaQuote = buildTestCvaQuote2(true);
			Assert.isNotNull(cvaQuote.quoteDetail.accountInfo.accountId);
		}
		savedCvaQuote = GC_CVA_QuoteUtility.saveCvaQuote(cvaQuote);
        List<Id> oppId = new List<Id>();
        oppId.add(savedCvaQuote.id);
        List<CVA_EBS_Staging__c> stagingResults = GC_CVA_CreateStagingObjects.createNewStagings(oppId);
        Test.stopTest();
        System.assertEquals(savedCvaQuote.id, stagingResults[0].Opportunity_ID__c);
        System.assertEquals(savedCvaQuote.quoteDetail.accountInfo.accountId, stagingResults[0].Account_Name__c);
        Assert.isFalse(savedCvaQuote.quoteDetail.CVARenewalOptOut);
        Assert.areEqual(GC_CVA_Utilities.getSetting('Field', 'AutoQuote', null), stagingResults[0].Contract_Type__c, 'Staging should have the correct contract type');
    }
    
    @IsTest
    static void testCreateNewStagings3() {
        User testAdminUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
		GC_CVA_QuoteModels.CVAOpportunity cvaQuote;
		GC_CVA_QuoteModels.CVAOpportunity savedCvaQuote;

        GP_Properties__c adminSetting = new GP_Properties__c(Name = 'Admin Profile ID', Value__c = UserInfo.getProfileId()); 
        insert adminSetting;

        GP_Properties__c nabcSetting = new GP_Properties__c(Name = 'NABC Profile ID', Value__c = UserInfo.getProfileId()); 
        insert nabcSetting;
        
		Test.startTest();
		System.runAs(testAdminUser){
			cvaQuote = buildTestCvaQuote3(true);
			Assert.isNotNull(cvaQuote.quoteDetail.accountInfo.accountId);
		}
		savedCvaQuote = GC_CVA_QuoteUtility.saveCvaQuote(cvaQuote);
        List<Id> oppId = new List<Id>();
        oppId.add(savedCvaQuote.id);
        List<CVA_EBS_Staging__c> stagingResults = GC_CVA_CreateStagingObjects.createNewStagings(oppId);
        Test.stopTest();
        System.assertEquals(savedCvaQuote.id, stagingResults[0].Opportunity_ID__c);
        System.assertEquals(savedCvaQuote.quoteDetail.accountInfo.accountId, stagingResults[0].Account_Name__c);
        Assert.isFalse(savedCvaQuote.quoteDetail.CVARenewalOptOut);
        Assert.areEqual(GC_CVA_Utilities.getSetting('Field', 'AutoQuote', null), stagingResults[0].Contract_Type__c, 'Staging should have the correct contract type');
    }


    
    @TestVisible 
	private static void makeTestCvaQuoteData(){
		List<User> dealers = GC_CVA_TestUtilities.generateUnisonDealers(1);
		List<Account> customers = GC_CVA_TestUtilities.generateUnisonCustomers(dealers, 1);
		Account testCustomer = customers[0];
		testCustomer.Account_Ship_To_Address1__c = '1234 Main Ave E';
		testCustomer.Account_Ship_To_Address2__c = 'Suite 222';
		testCustomer.Account_Ship_To_City__c = 'West Fargo';
		testCustomer.Account_Ship_To_State_Province__c = 'ND';
		testCustomer.Account_Ship_To_Zip_Postal_Code__c = '58078';
		Database.update(testCustomer);
		Contact custContact = new Contact(
			FirstName = 'Joe',
			LastName = 'Schmo',
			Email = 'Joe.Schmo.test1@fpd.cat.com',
			MobilePhone = '701-555-4673',
			Contact_Type__c = 'Customer',
			Role__c = 'Customer',
			AccountId = testCustomer.Id
		);
		Database.insert(custContact);
		Database.insert(new AccountShare(AccountId=testCustomer.Id, OpportunityAccessLevel = 'Edit', AccountAccessLevel = 'Edit', CaseAccessLevel = 'Edit', UserOrGroupId = dealers[0].Id));
		GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(dealers[0].Id);
		List<CVA_Quote_Catalog__c> catalogItems = new List<CVA_Quote_Catalog__c>();
		Id discountRecordTypeId = Schema.SObjectType.CVA_Quote_Catalog__c.getRecordTypeInfosByDeveloperName()
        .get(discountRecordType).getRecordTypeId();
		Id cvaOffersRecordTypeId = Schema.SObjectType.CVA_Quote_Catalog__c.getRecordTypeInfosByDeveloperName()
        .get(cvaOffersRecordType).getRecordTypeId();
		Integer itemCount = 3;

		for(String status : statuses){
			for(Integer i=0; i<itemCount; i++){
				catalogItems.add(
					new CVA_Quote_Catalog__c(
						Name = 'Test ' + status + ' Offer - ' + i.format(),
						Model__c = testModel,
						Description__c = (i+2).format() + ' Years/' + (i+2).format() + '000 Hours/Parts Kits',
						Total_Price__c = (i+2) * 4000,
						Term__c = (i+2).format() + ' Years',
						Hours__c = (i+2).format() + '000 Hours',
						Digital_Service__c = 'Cat Essentials',
						Machine_Status__c = status,
						Product_Group__c = 'GCI',
						Product_Category__c = 'New w/labor',
						Effective_Date__c = Date.today(),
						RecordTypeId = cvaOffersRecordTypeId
					)
				);
			}
			for(Integer i=0; i<itemCount; i++){
				catalogItems.add(
					new CVA_Quote_Catalog__c(
						Name = 'Test ' + status + ' Discount - ' + i.format(),
						Program_Code__c = status.substring(0,3).toUpperCase() + 'STR2' + i.format() + 'GCICVA',
						Machine_Status__c = status,
						Model__c = testModel,
						Discount_Amount__c = 1000 + (500 * i),
						RecordTypeId = discountRecordTypeId
					)
				);
			}
		}
		Database.insert(catalogItems);
	}

    @TestVisible
    private static GC_CVA_QuoteModels.CVAOpportunity buildTestCvaQuote(Boolean useExistingCustomer){
        GC_CVA_QuoteModels.CVAOpportunity cvaQuote = new GC_CVA_QuoteModels.CVAOpportunity();
        
        List<Id> offerIds = new List<Id>();
        Account dealer = [
            SELECT Id, Name, Dealer_Code_del__c
            FROM Account
            WHERE RecordType.DeveloperName = :unisonDealerRecordType
            LIMIT 1
        ];
        Account customer = [
            SELECT Id, Name, Account_Ship_To_Address1__c, Account_Ship_To_Address2__c, Account_Ship_To_City__c, 
            Account_Ship_To_State_Province__c, Account_Ship_To_Zip_Postal_Code__c
            FROM Account
            WHERE RecordType.DeveloperName = :unisonCustomerRecordType
            LIMIT 1
        ];
        Contact custContact = [
            SELECT Id, FirstName, LastName, Email, MobilePhone
            FROM Contact
            WHERE AccountId = :customer.Id
            LIMIT 1
        ];
        List<CVA_Quote_Catalog__c> catalogItems = [
            SELECT Id, RecordTypeId, CurrencyIsoCode, Currency_Code__c, Description__c, Discount_Amount__c, 
            Machine_Status__c, Model__c, Program_Code__c, Total_Price__c, Product_Group__c, RecordType.DeveloperName
            FROM CVA_Quote_Catalog__c
        ];
        //Get Custom Metadata
        Map<String, GC_CVA_CS_Buydown_Map__mdt> buydownMap = new Map<String, GC_CVA_CS_Buydown_Map__mdt>();
        for(GC_CVA_CS_Buydown_Map__mdt metadata:[SELECT DeveloperName, Amount__c, Business_Unit__c,Code__c
                                                 FROM GC_CVA_CS_Buydown_Map__mdt]){
                                                     buydownMap.put(metadata.DeveloperName, metadata);
                                                 }
        
        GC_CVA_QuoteModels.CVAQuoteAddress address = new GC_CVA_QuoteModels.CVAQuoteAddress(
            customer.Account_Ship_To_Address1__c, customer.Account_Ship_To_Address2__c,
            customer.Account_Ship_To_City__c, customer.Account_Ship_To_State_Province__c,
            customer.Account_Ship_To_Zip_Postal_Code__c
        );
        
        // build out our quoteDetail
        cvaQuote.quoteDetail.quoteName = 'Staging Test Quote';
        cvaQuote.quoteDetail.customerType = (useExistingCustomer) ? 'Existing' : 'New';
        cvaQuote.quoteDetail.dealerId = dealer.Id;
        Id acctId = (useExistingCustomer) ? customer.Id : null;
        cvaQuote.quoteDetail.accountInfo = new GC_CVA_QuoteModels.CVAQuoteAccount(
            acctId, 'unison', customer.Name, taxRate, 'USD'
        );
        GC_CVA_QuoteModels.CVAQuoteContact c = new GC_CVA_QuoteModels.CVAQuoteContact(
            null, custContact.FirstName, custContact.LastName, custContact.Email, custContact.MobilePhone, 'CVA Contact', true
        );
        cvaQuote.quoteDetail.contactDetails.add(c);
        cvaQuote.quoteDetail.shipToAddress = address.copy();
        cvaQuote.quoteDetail.equipmentAddress = address.copy();
        cvaQuote.quoteDetail.billToAddress = address.copy();
        cvaQuote.quoteDetail.verification = true;
        cvaQuote.quoteDetail.disclosure = true;
        cvaQuote.quoteDetail.expirationDate = Date.today().addDays(180);
        cvaQuote.quoteDetail.renewalBatchStatus='Batch Complete';
        
        // build out our products
        for(String status : statuses){
            GC_CVA_QuoteModels.CVAProduct product = new GC_CVA_QuoteModels.CVAProduct();
            product.modelNumber = testModel;
            product.status = status;
            product.serialNumber = status.substring(0,3).toUpperCase() + '97843';
            product.discounts.cfasDiscount = cfasDiscount;
            product.discounts.dealerDiscount = dealerDiscount;
            product.discounts.fpdDiscount = fpdDiscount;
            product.afterMarket= true;
            product.afterMarketInternal= true;
            Boolean hasDiscount = false;
            Integer offerCtr = 0;
            for(CVA_Quote_Catalog__c item : catalogItems){
                if(item.Machine_Status__c==status){
                    if(item.RecordType.DeveloperName==discountRecordType){
                        GC_CVA_QuoteModels.CVAProgram discountProgram = new GC_CVA_QuoteModels.CVAProgram();
                        discountProgram.refId = item.Id;
                        discountProgram.programCode = item.Program_Code__C;
                        discountProgram.amount = item.Discount_Amount__c;
                        discountProgram.selected = !hasDiscount;
                        discountProgram.saved = false;
                        if (discountProgram != null) {
                            discountProgram.businessUnit = 'FPD';
                        }
                        hasDiscount = true;
                        product.discounts.programs.add(discountProgram);
                    } else if(item.RecordType.DeveloperName==cvaOffersRecordType){
                        GC_CVA_QuoteModels.CVAOffer offer = new GC_CVA_QuoteModels.CVAOffer();
                        offer.refId = item.Id;
                        offer.description = item.Description__c;
                        offer.totalPrice = item.Total_Price__c;
                        offer.selected = Math.mod(offerCtr, 2)==0;
                        offer.productGroup = item.Product_Group__c;
                        offer.accepted = true;
                        offerCtr+=1;
                        product.cvaOffers.add(offer);
                    }
                }
            }
            Decimal discount = GC_CVA_QuoteUtility.handleNull(product.discounts.cfasDiscount) + 
                GC_CVA_QuoteUtility.handleNull(product.discounts.dealerDiscount) + 
                GC_CVA_QuoteUtility.handleNull(product.discounts.fpdDiscount);
            for(GC_CVA_QuoteModels.CVAProgram program : product.discounts.programs){
                if(program.selected==true){
                    discount += GC_CVA_QuoteUtility.handleNull(program.amount);
                    break;
                }
            }
            for(GC_CVA_QuoteModels.CVAOffer offer : product.cvaOffers){
                offer.discount = discount;
            }
            cvaQuote.products.add(product);
        }
        return cvaQuote;
    }
    
    @TestVisible
	private static GC_CVA_QuoteModels.CVAOpportunity buildTestCvaQuote2(Boolean useExistingCustomer){
		GC_CVA_QuoteModels.CVAOpportunity cvaQuote = new GC_CVA_QuoteModels.CVAOpportunity();

		List<Id> offerIds = new List<Id>();
		Account dealer = [
			SELECT Id, Name, Dealer_Code_del__c
			FROM Account
			WHERE RecordType.DeveloperName = :unisonDealerRecordType
			LIMIT 1
		];
		Account customer = [
			SELECT Id, Name, Account_Ship_To_Address1__c, Account_Ship_To_Address2__c, Account_Ship_To_City__c, 
					Account_Ship_To_State_Province__c, Account_Ship_To_Zip_Postal_Code__c
			FROM Account
			WHERE RecordType.DeveloperName = :unisonCustomerRecordType
			LIMIT 1
		];
		Contact custContact = [
			SELECT Id, FirstName, LastName, Email, MobilePhone
			FROM Contact
			WHERE AccountId = :customer.Id
			LIMIT 1
		];
		List<CVA_Quote_Catalog__c> catalogItems = [
			SELECT Id, RecordTypeId, CurrencyIsoCode, Currency_Code__c, Description__c, Discount_Amount__c, 
					Machine_Status__c, Model__c, Program_Code__c, Total_Price__c, Product_Group__c, RecordType.DeveloperName
			FROM CVA_Quote_Catalog__c
		];
		GC_CVA_QuoteModels.CVAQuoteAddress address = new GC_CVA_QuoteModels.CVAQuoteAddress(
			customer.Account_Ship_To_Address1__c, customer.Account_Ship_To_Address2__c,
			customer.Account_Ship_To_City__c, customer.Account_Ship_To_State_Province__c,
			customer.Account_Ship_To_Zip_Postal_Code__c
		);

		// build out our quoteDetail
		cvaQuote.quoteDetail.quoteName = 'Staging Test Quote';
		cvaQuote.quoteDetail.customerType = (useExistingCustomer) ? 'Existing' : 'New';
		cvaQuote.quoteDetail.dealerId = dealer.Id;
		Id acctId = (useExistingCustomer) ? customer.Id : null;
		cvaQuote.quoteDetail.accountInfo = new GC_CVA_QuoteModels.CVAQuoteAccount(
			acctId, 'unison', customer.Name, taxRate, 'USD'
		);
		GC_CVA_QuoteModels.CVAQuoteContact c = new GC_CVA_QuoteModels.CVAQuoteContact(
			null, custContact.FirstName, custContact.LastName, custContact.Email, custContact.MobilePhone, 'CVA Contact', true
		);
		cvaQuote.quoteDetail.contactDetails.add(c);
		cvaQuote.quoteDetail.shipToAddress = address.copy();
		cvaQuote.quoteDetail.equipmentAddress = address.copy();
		cvaQuote.quoteDetail.billToAddress = address.copy();
		cvaQuote.quoteDetail.verification = true;
		cvaQuote.quoteDetail.disclosure = true;
		cvaQuote.quoteDetail.expirationDate = Date.today().addDays(180);
        cvaQuote.quoteDetail.renewalBatchStatus='Batch Complete';

		// build out our products
		for(String status : statuses){
			GC_CVA_QuoteModels.CVAProduct product = new GC_CVA_QuoteModels.CVAProduct();
			product.modelNumber = testModel;
			product.status = status;
			product.serialNumber = status.substring(0,3).toUpperCase() + '97843';
			product.discounts.cfasDiscount = cfasDiscount;
			product.discounts.dealerDiscount = dealerDiscount;
			product.discounts.fpdDiscount = fpdDiscount;
            product.afterMarket= true;
            //product.afterMarketInternal= true;
			Boolean hasDiscount = false;
			Integer offerCtr = 0;
			for(CVA_Quote_Catalog__c item : catalogItems){
				if(item.Machine_Status__c==status){
					if(item.RecordType.DeveloperName==discountRecordType){
						GC_CVA_QuoteModels.CVAProgram discountProgram = new GC_CVA_QuoteModels.CVAProgram();
						discountProgram.refId = item.Id;
						discountProgram.programCode = item.Program_Code__C;
						discountProgram.amount = item.Discount_Amount__c;
						discountProgram.selected = !hasDiscount;
						discountProgram.saved = false;
						hasDiscount = true;
						product.discounts.programs.add(discountProgram);
					} else if(item.RecordType.DeveloperName==cvaOffersRecordType){
						GC_CVA_QuoteModels.CVAOffer offer = new GC_CVA_QuoteModels.CVAOffer();
						offer.refId = item.Id;
						offer.description = item.Description__c;
						offer.totalPrice = item.Total_Price__c;
						offer.selected = Math.mod(offerCtr, 2)==0;
						offer.productGroup = item.Product_Group__c;
						offer.accepted = true;
						offerCtr+=1;
						product.cvaOffers.add(offer);
					}
				}
			}
			Decimal discount = GC_CVA_QuoteUtility.handleNull(product.discounts.cfasDiscount) + 
								GC_CVA_QuoteUtility.handleNull(product.discounts.dealerDiscount) + 
								GC_CVA_QuoteUtility.handleNull(product.discounts.fpdDiscount);
			for(GC_CVA_QuoteModels.CVAProgram program : product.discounts.programs){
				if(program.selected==true){
					discount += GC_CVA_QuoteUtility.handleNull(program.amount);
					break;
				}
			}
			for(GC_CVA_QuoteModels.CVAOffer offer : product.cvaOffers){
				offer.discount = discount;
			}
			cvaQuote.products.add(product);
		}
		return cvaQuote;
	}
    
    @TestVisible
	private static GC_CVA_QuoteModels.CVAOpportunity buildTestCvaQuote3(Boolean useExistingCustomer){
		GC_CVA_QuoteModels.CVAOpportunity cvaQuote = new GC_CVA_QuoteModels.CVAOpportunity();

		List<Id> offerIds = new List<Id>();
		Account dealer = [
			SELECT Id, Name, Dealer_Code_del__c
			FROM Account
			WHERE RecordType.DeveloperName = :unisonDealerRecordType
			LIMIT 1
		];
		Account customer = [
			SELECT Id, Name, Account_Ship_To_Address1__c, Account_Ship_To_Address2__c, Account_Ship_To_City__c, 
					Account_Ship_To_State_Province__c, Account_Ship_To_Zip_Postal_Code__c
			FROM Account
			WHERE RecordType.DeveloperName = :unisonCustomerRecordType
			LIMIT 1
		];
		Contact custContact = [
			SELECT Id, FirstName, LastName, Email, MobilePhone
			FROM Contact
			WHERE AccountId = :customer.Id
			LIMIT 1
		];
		List<CVA_Quote_Catalog__c> catalogItems = [
			SELECT Id, RecordTypeId, CurrencyIsoCode, Currency_Code__c, Description__c, Discount_Amount__c, 
					Machine_Status__c, Model__c, Program_Code__c, Total_Price__c, Product_Group__c, RecordType.DeveloperName
			FROM CVA_Quote_Catalog__c
		];
		GC_CVA_QuoteModels.CVAQuoteAddress address = new GC_CVA_QuoteModels.CVAQuoteAddress(
			customer.Account_Ship_To_Address1__c, customer.Account_Ship_To_Address2__c,
			customer.Account_Ship_To_City__c, customer.Account_Ship_To_State_Province__c,
			customer.Account_Ship_To_Zip_Postal_Code__c
		);

		// build out our quoteDetail
		cvaQuote.quoteDetail.quoteName = 'Staging Test Quote';
		cvaQuote.quoteDetail.customerType = (useExistingCustomer) ? 'Existing' : 'New';
		cvaQuote.quoteDetail.dealerId = dealer.Id;
		Id acctId = (useExistingCustomer) ? customer.Id : null;
		cvaQuote.quoteDetail.accountInfo = new GC_CVA_QuoteModels.CVAQuoteAccount(
			acctId, 'unison', customer.Name, taxRate, 'USD'
		);
		GC_CVA_QuoteModels.CVAQuoteContact c = new GC_CVA_QuoteModels.CVAQuoteContact(
			null, custContact.FirstName, custContact.LastName, custContact.Email, custContact.MobilePhone, 'CVA Contact', true
		);
		cvaQuote.quoteDetail.contactDetails.add(c);
		cvaQuote.quoteDetail.shipToAddress = address.copy();
		cvaQuote.quoteDetail.equipmentAddress = address.copy();
		cvaQuote.quoteDetail.billToAddress = address.copy();
		cvaQuote.quoteDetail.verification = true;
		cvaQuote.quoteDetail.disclosure = true;
		cvaQuote.quoteDetail.expirationDate = Date.today().addDays(180);

		// build out our products
		for(String status : statuses){
			GC_CVA_QuoteModels.CVAProduct product = new GC_CVA_QuoteModels.CVAProduct();
			product.modelNumber = testModel;
			product.status = status;
			product.serialNumber = status.substring(0,3).toUpperCase() + '97843';
			product.discounts.cfasDiscount = cfasDiscount;
			product.discounts.dealerDiscount = dealerDiscount;
			product.discounts.fpdDiscount = fpdDiscount;
			Boolean hasDiscount = false;
			Integer offerCtr = 0;
			for(CVA_Quote_Catalog__c item : catalogItems){
				if(item.Machine_Status__c==status){
					if(item.RecordType.DeveloperName==discountRecordType){
						GC_CVA_QuoteModels.CVAProgram discountProgram = new GC_CVA_QuoteModels.CVAProgram();
						discountProgram.refId = item.Id;
						discountProgram.programCode = item.Program_Code__C;
						discountProgram.amount = item.Discount_Amount__c;
						discountProgram.selected = !hasDiscount;
						discountProgram.saved = false;
                        if (discountProgram != null) {
                            discountProgram.businessUnit = 'MBD';
                        }
						hasDiscount = true;
						product.discounts.programs.add(discountProgram);
					} else if(item.RecordType.DeveloperName==cvaOffersRecordType){
						GC_CVA_QuoteModels.CVAOffer offer = new GC_CVA_QuoteModels.CVAOffer();
						offer.refId = item.Id;
						offer.description = item.Description__c;
						offer.totalPrice = item.Total_Price__c;
						offer.selected = Math.mod(offerCtr, 2)==0;
						offer.productGroup = item.Product_Group__c;
						offer.accepted = true;
                        offer.filterDiscount=75;
						offerCtr+=1;
						product.cvaOffers.add(offer);
					}
				}
			}
            
			Decimal discount = GC_CVA_QuoteUtility.handleNull(product.discounts.cfasDiscount) + 
								GC_CVA_QuoteUtility.handleNull(product.discounts.dealerDiscount) + 
								GC_CVA_QuoteUtility.handleNull(product.discounts.fpdDiscount);
            
            Decimal programDiscounts = 0;
			for(GC_CVA_QuoteModels.CVAProgram program : product.discounts.programs){
				if(program.selected==true){
					 Decimal progAmt = (program.amount != null) ? program.amount : 0;
                    programDiscounts += progAmt;
					break;
				}
			}
            discount += programDiscounts;
            
			for(GC_CVA_QuoteModels.CVAOffer offer : product.cvaOffers){
				offer.discount = discount;
			}
			cvaQuote.products.add(product);
		}
		return cvaQuote;
	}
    
	private static User getTestDealerUser(String dealerId){
		return [
			SELECT Id FROM User 
			WHERE AccountId = :dealerId AND Username LIKE 'testDealer%@fpd.cat.com'
			LIMIT 1
		];
	}   

}