public with sharing class GC_CVA_QuoteModels {
 
	// map of property names within model classes that reference other classes within the data model 
	// add new values here whenever you add a new inner class and/or reference to an existing class somewhere in the object structure
	// for lists of inner class instances, use the property that holds the list and just the inner class name (not List<InnerClassName>)
	
	public static final Map<String, String> innerClasses = new Map<String, String>{
		'quoteDetail' => 'GC_CVA_QuoteModels.CVAQuoteDetail', // reference lists by just the inner class
		'accountInfo' => 'GC_CVA_QuoteModels.CVAQuoteAccount',
		'contactDetails' => 'GC_CVA_QuoteModels.CVAQuoteContact',
		'recipients' => 'GC_CVA_QuoteModels.Recipient',
		'shipToAddress' => 'GC_CVA_QuoteModels.CVAQuoteAddress', // one entry per usage for this inner class
		'equipmentAddress' => 'GC_CVA_QuoteModels.CVAQuoteAddress', // one entry per usage for this inner class
		'billToAddress' => 'GC_CVA_QuoteModels.CVAQuoteAddress', // one entry per usage for this inner class
		'products' => 'GC_CVA_QuoteModels.CVAProduct',
		'discounts' => 'GC_CVA_QuoteModels.CVADiscounts',
		'programs' => 'GC_CVA_QuoteModels.CVAProgram',
		'cvaOffers' => 'GC_CVA_QuoteModels.CVAOffer'
	};

    public inherited sharing class CVAOpportunity{
		@AuraEnabled public Id id {get;set;} // Opportunity Id
		@AuraEnabled public CVAQuoteDetail quoteDetail {get;set;}  // Opportunity level details
		@AuraEnabled public List<CVAProduct> products {get;set;}  // Individual quotes
		@AuraEnabled public Boolean verification {get;set;}  // Opportunity's verification
		@AuraEnabled public Boolean disclosure {get;set;}  // Opportunity's disclosure
        @AuraEnabled public Boolean CVARenewal {get;set;}
        //@AuraEnabled public Boolean isAftermarketOpp {get;set;}

		public CVAOpportunity(){
			this.quoteDetail = new CVAQuoteDetail();
			this.products = new List<CVAProduct>();
		}
	}
	
	public inherited sharing class CVAQuoteDetail{ // Opportunity-level detail
		@AuraEnabled public String quoteName {get;set;} 
		@AuraEnabled public String customerType {get;set;}
		@AuraEnabled public Boolean CVARenewal {get;set;}
		@AuraEnabled public String renewalBatchStatus {get;set;}
		@AuraEnabled public Id dealerId {get;set;} 
		@AuraEnabled public String dealerName {get;set;}
		@AuraEnabled public String dealerSupplier {get;set;}
		@AuraEnabled public String dealerSalesperson {get;set;}
		@AuraEnabled public CVAQuoteAccount accountInfo {get;set;} 
		@AuraEnabled public List<CVAQuoteContact> contactDetails {get;set;} 
		@AuraEnabled public CVAQuoteAddress shipToAddress {get;set;}  // Account-level
		@AuraEnabled public CVAQuoteAddress equipmentAddress {get;set;}  // Opportunity-level - Install At Address
		@AuraEnabled public CVAQuoteAddress billToAddress {get;set;}  // Opportunity-level - Billing Address
		@AuraEnabled public Boolean verification {get;set;} 
		@AuraEnabled public Boolean disclosure {get;set;} 
		@AuraEnabled public Date expirationDate {get;set;}
		@AuraEnabled public Date signedDate {get;set;}
		@AuraEnabled public Date requestedInfoDate {get;set;}
		@AuraEnabled public String registryId {get;set;}
		@AuraEnabled public Datetime fileuploadDate {get;set;}
		@AuraEnabled public String docGenerated  {get;set;}
		@AuraEnabled public Boolean vertexCaseOpen  {get;set;}
        @AuraEnabled public Boolean CVARenewalOptOut {get;set;} 
        @AuraEnabled public Boolean isAftermarketOpp {get;set;}
        @AuraEnabled public String afterMarketingIdentifier {get;set;}
		@AuraEnabled public Boolean dealerManagingInvoice {get;set;}
        @AuraEnabled public String envelopeSentDate {get;set;}
        @AuraEnabled public Boolean participantOverride {get;set;}
       
        
		public CVAQuoteDetail(){
			this.accountInfo = new CVAQuoteAccount();
			this.contactDetails = new List<CVAQuoteContact>();
		}

		public CVAQuoteDetail(Opportunity opp){
            this();
            List<sobject> oppRec = AccessControllUtil.AccessCheck(opp.Id);
            if (oppRec.size() == 0){
                throw new AuraHandledException('Access denied');
            }
			
			String aftermarketProspect = GC_CVA_Utilities.getSetting('Record Type', 'Aftermarket Prospect', 'GC_CVA_CreateQuoteController');
			String unisonCustomer = GC_CVA_Utilities.getSetting('Record Type', 'Unison Customer', 'GC_CVA_CreateQuoteController');
			if(opp!=null && opp.Id!=null){
				this.renewalBatchStatus = opp.Renewal_Batch_Status__c;
				this.vertexCaseOpen = opp.Offer_Case_Opened__c;
				this.dealerId = opp.Dealer__c;
				this.dealerName = opp.Dealer__r.Name + ', ' + opp.Dealer__r.Dealer_Code_del__c;
				this.dealerSupplier = opp.Dealer__r.Supplier_Number__c;
				this.dealerSalesperson = opp.Dealer_Salesperson__c;
				this.quoteName = opp.Name;
				this.customerType = (opp.AccountId!=null) ? 'existing' : 'new';
				String acctName = (opp.AccountId!=null) ? opp.Account.Name : '';
				String acctType = (opp.AccountId!=null) ? ((opp.Account.RecordType.DeveloperName==FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE) ? 'unison' : 'prospect') : 'prospect';
				this.expirationDate = opp.Quote_Expiration_Date__c;
				this.fileuploadDate = opp.CVA_Document_Upload__c;
				this.requestedInfoDate = opp.Customer_Requested_Info__c;
				this.docGenerated = opp.Customer_Docs__c;
				this.signedDate = opp.Docusign_Customer_Signed_Date__c;
				this.accountInfo = new CVAQuoteAccount(opp.AccountId, acctType, acctName, opp.Customer_Tax_Rate__c,opp.Account.CurrencyIsoCode);
                //this.isAftermarketOpp = opp.Aftermarket_Sale_Identifier__c == 'Aftermarket' ? true : false;
				this.contactDetails = new List<CVAQuoteContact>();
				if(opp.CVA_Contact_1_Signor__c == true || opp.CVA_Contact_2_Signor__c == true || opp.CVA_Contact_3_Signor__c == true)
				{
					CVAQuoteContact contact1 = new CVAQuoteContact(
						opp.CVA_Contact__c, opp.CVA_Contact_First_Name__c, opp.CVA_Contact_Last_Name__c, 
						opp.CVA_Contact_Email__c, opp.CVA_Contact_Mobile__c, opp.CVA_Contact_1_Type__c, opp.CVA_Contact_1_Signor__c
					);
					contactDetails.add(contact1);
				} else {
					CVAQuoteContact contact1 = new CVAQuoteContact(
						opp.CVA_Contact__c, opp.CVA_Contact_First_Name__c, opp.CVA_Contact_Last_Name__c, 
						opp.CVA_Contact_Email__c, opp.CVA_Contact_Mobile__c, opp.CVA_Contact_1_Type__c, true
					);
					contactDetails.add(contact1);
				}
				if(opp.CVA_Contact2__c != null){
					CVAQuoteContact contact2 = new CVAQuoteContact(
						opp.CVA_Contact2__c, opp.CVA_Contact_2_First_Name__c, opp.CVA_Contact_2_Last_Name__c, 
						opp.CVA_Contact_2_Email__c, opp.CVA_Contact_2_Phone__c, opp.CVA_Contact_2_Type__c, opp.CVA_Contact_2_Signor__c
					);
					contactDetails.add(contact2);
				}
				if(opp.CVA_Contact3__c != null){
					CVAQuoteContact contact3 = new CVAQuoteContact(
						opp.CVA_Contact3__c, opp.CVA_Contact_3_First_Name__c, opp.CVA_Contact_3_Last_Name__c, 
						opp.CVA_Contact_3_Email__c, opp.CVA_Contact_3_Phone__c, opp.CVA_Contact_3_Type__c, opp.CVA_Contact_3_Signor__c
					);
					contactDetails.add(contact3);
				}

				if(opp.AccountId!=null){
					String street1;
					String street2;
					String city;
					String state;
					String postal;
					if(opp.Account.RecordType.DeveloperName==unisonCustomer){
						String acctCountry = opp.Account.Account_Ship_To_Country__c;
						List<String> validSoureDBs = GC_CVA_Utilities.getSettingList('Source Database', 'CVA EBS Address', null, acctCountry);
						if(validSoureDBs!=null && validSoureDBs.contains(opp.Account.SOURCE__c)){
							String SHIPTO = GC_CVA_Utilities.getSetting('Field', 'Site Use - Ship', null);
							List<String> contexts = new List<String>{SHIPTO};
							Map<String, CVA_EBS_Address__c> addressMap = GC_CVA_CreateQuoteController.getPrimaryEBSAddresses(opp.AccountId, contexts);
							CVA_EBS_Address__c addr = addressMap.get(SHIPTO);
							if(addr!=null){
								street1 = addr.Address_Line_1__c;
								street2 = addr.Address_Line_2__c;
								city = addr.City__c;
								state = addr.State__c;
								postal = addr.Zip_Postal_Code__c;
							}
						} else {
							street1 = opp.Account.Account_Ship_To_Address1__c;
							street2 = opp.Account.Account_Ship_To_Address2__c;
							city = opp.Account.Account_Ship_To_City__c;
							state = opp.Account.Account_Ship_To_State_Province__c;
							postal = opp.Account.Account_Ship_To_Zip_Postal_Code__c;
							this.registryId = opp.Account.Registry_ID__c;
						}
					} else if(opp.Account.RecordType.DeveloperName==aftermarketProspect){
						if(String.isNotBlank(opp.Account.BillingStreet)){
							List<String> st = opp.Account.BillingStreet.split('\\n');
							if(!st.isEmpty()){
								street1 = st[0].trim();
							}
							if(st.size()>1){
								street2 = st[1].trim();
							}
						}
						city = opp.Account.BillingCity;
						state = opp.Account.BillingState;
						postal = opp.Account.BillingPostalCode;
					}
					if(opp.CVA_Ship_To_Address_1__c != null && opp.CVA_Ship_To_City__c != null && opp.CVA_Ship_To_State_Province__c !=null && opp.CVA_Ship_To_Postal_Code__c !=null){
						this.shipToAddress = new CVAQuoteAddress(
							opp.CVA_Ship_To_Address_1__c,
							opp.CVA_Ship_To_Address_2__c, 
							opp.CVA_Ship_To_City__c, 
							opp.CVA_Ship_To_State_Province__c, 
							opp.CVA_Ship_To_Postal_Code__c
						);
					} else {
						this.shipToAddress = new CVAQuoteAddress(street1, street2, city, state, postal);
					}
					this.equipmentAddress = new CVAQuoteAddress(
						opp.CVA_Install_At_To_Address_1__c,
						opp.CVA_Install_At_To_Address_2__c, 
						opp.CVA_Install_At_City__c, 
						opp.CVA_Install_At_State_Province__c, 
						opp.CVA_Install_At_Zip_Postal_Code__c
					);
					this.billToAddress = new CVAQuoteAddress(
						opp.CVA_Bill_To_Address1__c, 
						opp.CVA_Bill_To_Address2__c,
						opp.CVA_Bill_To_City__c, 
						opp.CVA_Bill_To_State_Province__c, 
						opp.CVA_Bill_To_Zip_Postal_Code__c							
					);
				}
				//US-15972
				this.verification = opp.Information_Sharing_Verification__c;
				this.disclosure = opp.Identity_Verification__c;
				this.CVARenewal = opp.Renewal__c; //Opportuinty Renewal
                this.CVARenewalOptOut = opp.Renewal_Opt_Out__c; //Opportuinty Renewal Opt Out
				//US-15972
				this.dealerManagingInvoice = opp.Dealer_Managing_Invoicing__c;
                //US-45443
                this.participantOverride =  opp.CVA_Participant_Override__c;
			}
		}
	}
	
	public inherited sharing class CVAQuoteAccount{ // Opportunity > Account
		@AuraEnabled public Id accountId {get;set;}
		@AuraEnabled public String accountType {get;set;}
		@AuraEnabled public String acctName {get;set;} 
		@AuraEnabled public Decimal taxRate {get;set;} 
        @AuraEnabled public String currencyIsoCode {get;set;} 

		public CVAQuoteAccount(){}

		public CVAQuoteAccount(Id acctId, String acctType, String name, Decimal rate,String currencyIsoCode){
			this.accountId = acctId;
			this.accountType = acctType;
			this.acctName = name;
            this.currencyIsoCode = currencyIsoCode;
			this.taxRate = GC_CVA_QuoteUtility.handleNull(rate);
		}
	}
	
	public inherited sharing class CVAQuoteContact{
		@AuraEnabled public String contactId {get;set;} 
		@AuraEnabled public String firstName {get;set;} 
		@AuraEnabled public String lastName {get;set;} 
		@AuraEnabled public String email {get;set;} 
		@AuraEnabled public String mobile {get;set;} 
		@AuraEnabled public String contactType {get;set;} 
		@AuraEnabled public Boolean signor {get;set;} 

		public CVAQuoteContact(){}

		public CVAQuoteContact(String contactId, String firstName, String lastName, String email, String mobile){
			this.contactId = contactId;
			this.firstName = firstName;
			this.lastName = lastName;
			this.email = email;
			this.mobile = mobile;
			this.contactType = null;
			this.signor = false;
		}

		public CVAQuoteContact(String contactId, String firstName, String lastName, String email, String mobile, String contactType, Boolean signor){
			this.contactId = contactId;
			this.firstName = firstName;
			this.lastName = lastName;
			this.email = email;
			this.mobile = mobile;
			if(contactType != null) { this.contactType = contactType; }
			this.signor = signor;
		}
	}

	public inherited sharing class Recipient{
		@AuraEnabled public String name {get;set;}
		@AuraEnabled public String email {get;set;}
		public Recipient(String name, String email){
			this.name = name;
			this.email = email;
		}
	}
	
	public inherited sharing class CVAQuoteAddress{
		@AuraEnabled public String street1 {get;set;} 
		@AuraEnabled public String street2 {get;set;} 
		@AuraEnabled public String city {get;set;} 
		@AuraEnabled public String state {get;set;} 
		@AuraEnabled public String postalCode {get;set;} 

		public CVAQuoteAddress(){}

		public CVAQuoteAddress(String street1, String street2, String city, String state, String postalCode){
			this.street1 = street1;
			this.street2 = street2;
			this.city = city;
			this.state = state;
			this.postalCode = postalCode;
		}

		public CVAQuoteAddress copy(){
			return new CVAQuoteAddress(this.street1, this.street2, this.city, this.state, this.postalCode);
		}
	}
	
	public inherited sharing class CVAProduct{ // Quote records under the Opportunity
		@AuraEnabled public Id id {get;set;}  // Quote > Id
		@AuraEnabled public String key {get;set;}  // used by LWC but not needed in apex code
		@AuraEnabled public String modelNumber {get;set;} 
		@AuraEnabled public String status {get;set;} 
		@AuraEnabled public String serialNumber {get;set;} 
		@AuraEnabled public String name {get;set;} 
        //Adding laborrate & disc code for US 53647
        @AuraEnabled public String laborrate {get;set;} 
		@AuraEnabled public String discountcode {get;set;} 
		@AuraEnabled public CVADiscounts discounts {get;set;} 
		@AuraEnabled public List<CVAOffer> cvaOffers {get;set;} 
 		@AuraEnabled public Boolean afterMarket {get;set;}
        @AuraEnabled public Boolean afterMarketInternal {get;set;}
        
		public CVAProduct(){
			this.discounts = new CVADiscounts();
			this.cvaOffers = new List<CVAOffer>();
		}

		public CVAProduct(Quote product){
			this();
			this.id = product.Id;
			this.name = product.Name;
			this.modelNumber = product.CVA_Quote_Product__c;
			this.status = product.Equipment_Status__c;
			this.serialNumber = product.CVA_Serial_Number__c;
			this.laborrate= product.Labor_Rate_Code__c;
			this.discountcode= product.Filter_Discount_Code__c ;
            if(product.Aftermarket_Sale_Identifier__c == 'Aftermarket')
            	this.afterMarket = true;
            else if(product.Aftermarket_Sale_Identifier__c == 'Internal Aftermarket')
				this.afterMarketInternal = true;
			for(CVA_Quote_Offer__c offer : product.CVA_Quote_Offers__r){
				this.cvaOffers.add(new CVAOffer(offer));
			}
		}
	}

	public inherited sharing class CVADiscounts{
		@AuraEnabled public Decimal cfasCustomerDeposit {get;set;}
		@AuraEnabled public Decimal fpdDiscount {get;set;} 
		@AuraEnabled public Decimal cfasDiscount {get;set;} 
		@AuraEnabled public Decimal dealerDiscount {get;set;} 
		@AuraEnabled public List<CVAProgram> programs {get;set;} 
		public CVAProgram selectedProgram; // not needed in the LWC but used in apex code

		public CVADiscounts(){
			this.programs = new List<CVAProgram>();
		}

		public CVADiscounts(List<CVA_Quote_Discounts__c> discounts){
			this();
			Boolean hasSelected = false;
			for(CVA_Quote_Discounts__c discount : discounts){
				if(discount.CVA_Program_Code__c == System.Label.GC_CVA_Customer_Deposit){
					this.cfasCustomerDeposit = GC_CVA_QuoteUtility.handleNull(discount.CVA_Discount_Amount__c);
				} else if(discount.CVA_Program_Code__c == System.Label.GC_CVA_FPD_Discount){
					this.fpdDiscount = GC_CVA_QuoteUtility.handleNull(discount.CVA_Discount_Amount__c);
				} else if(discount.CVA_Program_Code__c == System.Label.GC_CVA_CFAS_Discount){
					this.cfasDiscount = GC_CVA_QuoteUtility.handleNull(discount.CVA_Discount_Amount__c);
				} else if(discount.CVA_Program_Code__c == System.Label.GC_CVA_Dealer_Discount){
					this.dealerDiscount = GC_CVA_QuoteUtility.handleNull(discount.CVA_Discount_Amount__c);
				} else if(!hasSelected){
					hasSelected = true;
					this.selectedProgram = new CVAProgram(discount);
					this.programs.add(this.selectedProgram);
				}
			}
		}
	}

	public inherited sharing class CVAProgram{
		@AuraEnabled public Id refId {get;set;}  // Id of the record in CVA_Quote_Catalog__c (CVA Catalog Discounts Record Type)
		@AuraEnabled public String programCode {get;set;}
		@AuraEnabled public String businessUnit {get;set;}
		@AuraEnabled public Decimal amount {get;set;} 
		@AuraEnabled public Boolean selected {get;set;} 
		@AuraEnabled public Boolean saved {get;set;}  // indicates that the record is saved to CVA_Quote_Discounts__c (for discounts that no longer exist in CVA_Quote_Catalog__c)

		public CVAProgram(){}

		public CVAProgram(CVA_Quote_Discounts__c discount){
			if(discount!=null && discount.Id!=null){
				this.refId = discount.CVA_Quote_Catalog__c;
				this.programCode = discount.CVA_Program_Code__c;
				this.businessUnit = discount.Business_Unit__c;
				this.amount = GC_CVA_QuoteUtility.handleNull(discount.CVA_Discount_Amount__c);
				this.selected = true;
				this.saved = true;
			}
		}
	}

	public inherited sharing class CVAOffer{
		@AuraEnabled public Id id {get;set;}  // CVA_Quote_Offer__c > Id 
		@AuraEnabled public Id refId {get;set;}  // Id of the record in CVA_Quote_Catalog__c (CVA Offers Record Type)
		@AuraEnabled public String key {get;set;}  // used by LWC but not needed in apex code
		@AuraEnabled public String description {get;set;} 
		@AuraEnabled public String priceId {get;set;} 
		@AuraEnabled public String pmDescription {get;set;} 
		@AuraEnabled public String term {get;set;} 
		@AuraEnabled public String digitalService {get;set;} 
		@AuraEnabled public String hours {get;set;} 
		@AuraEnabled public Decimal totalPrice {get;set;}
		@AuraEnabled public Decimal discount {get;set;} 
		@AuraEnabled public Decimal customerPrice {get;set;}
		@AuraEnabled public Decimal customerSalesTax {get;set;} 
		@AuraEnabled public Decimal countyTax {get;set;} 
		@AuraEnabled public Decimal cityTax {get;set;} 
		@AuraEnabled public Decimal stateTax {get;set;} 
		@AuraEnabled public Decimal districtTax {get;set;} 
		@AuraEnabled public Decimal netCost {get;set;}
		@AuraEnabled public Boolean selected {get;set;} 
		@AuraEnabled public Boolean accepted {get;set;} 
		@AuraEnabled public String productGroup {get;set;} 
		@AuraEnabled public Decimal filterDiscount {get;set;} 

		public CVAOffer(){}

		public CVAOffer(CVA_Quote_Offer__c offer){
			if(offer!=null && offer.Id!=null){
				this.id = offer.Id;
				this.refId = offer.CVA_Quote_Catalog__c;
				this.description = offer.CVA_Description__c;
                //since catalog record is not shared, we are using offer record 
                
                /*this.priceId = offer.CVA_Quote_Catalog__r.Name;
				this.digitalService = offer.CVA_Quote_Catalog__r.Digital_Service__c;
				this.pmDescription = offer.CVA_Quote_Catalog__r.PM_Description__c;
				this.term = offer.CVA_Quote_Catalog__r.Term__c;
				this.hours = offer.CVA_Quote_Catalog__r.Hours__c;*/
				
                this.priceId = offer.CVA_Price_Id__c;
				this.digitalService = offer.Digital_Service__c;
				this.pmDescription = offer.PM_Description__c;
                this.term = offer.Term__c;
				this.hours = offer.CVA_Hours__c;
				this.productGroup = offer.Product_Group__c;
				System.debug('this.offer '+offer);
				
				this.totalPrice = GC_CVA_QuoteUtility.handleNull(offer.CVA_Value__c);
				this.discount = GC_CVA_QuoteUtility.handleNull(offer.CVA_Discounts_Applied__c);
				this.countyTax = GC_CVA_QuoteUtility.handleNull(offer.CVA_County_Tax__c);
				this.cityTax = GC_CVA_QuoteUtility.handleNull(offer.CVA_City_Tax__c);
				this.stateTax = GC_CVA_QuoteUtility.handleNull(offer.CVA_State_Tax__c);
				this.districtTax = GC_CVA_QuoteUtility.handleNull(offer.CVA_District_Tax__c);
				// this.customerPrice = GC_CVA_QuoteUtility.handleNull(offer.CVA_Customer_Cost__c);
				this.customerPrice = this.totalPrice - this.discount;
				if(this.customerPrice < 0){
					this.customerPrice = 0;
				}
				this.customerSalesTax = GC_CVA_QuoteUtility.handleNull(offer.CVA_Customer_Sales_Tax__c);
				// this.netCost = this.customerPrice + this.customerSalesTax;
				this.netCost = GC_CVA_QuoteUtility.handleNull(offer.CVA_Customer_Cost__c);
				this.selected = true;
				this.accepted = offer.CVA_Offer_Accepted__c;
				this.filterDiscount = offer.CVA_Filter_Discount_Amount__c;
			}
		}
	}
}