/**
 * @description Schedulable class to process Transaction Histories and generate CPC Invoices and Line Items.
 * This class groups transactions to create consolidated invoices based on program, legal entity, and dealer information.
 */
public with sharing class GC_CPC_CatCreditInvoiceService implements Schedulable {

    // For error handling specific to this invoice service.
    public class CatCreditInvoiceServiceException extends Exception {} 

    // Constants
    private static final String PARTY_TYPE_OWNER = 'Program Owner (Leg 1)';
    private static final String PARTY_TYPE_OTHER = 'Other (Optional Leg 2 for split billing)';
    private static final String ENTITY_DEALER = 'Dealer';
    private static final String INV_STATUS_UNDER_REVIEW = 'Under Review';
    private static final String INV_HEADER_TEXT = 'Cat Credits Invoice';
    private static final String INV_FOOTER_TEXT = 'For questions regarding this invoice: Cat Credits Busines Hours: 8 am-4pm CST 2120 West End Ave, Nashville, TN 37203 1-877-373-9567 rewards.catcredits@cat.com';
    private static final String INV_DEALER_NOTE_TEXT = 'NOTE:  This invoice will be auto drafted  from your Dealer account within the next 5 business days.';

    // Other Properties
    private List<String> iso2CharCountryCodes;
    private Date startDate;
    private Date endDate;
    private List<Id> programIds;
	
    /**
     * @description 1. Default Constructor.
     * Processes transactions from the previous full month for all programs.
     */
    public GC_CPC_CatCreditInvoiceService() {
        Date defaultDate = System.today().addMonths(-1);
        initialize(defaultDate.month(), defaultDate.year(), null, null);
    }
	
    /**
     * @description 2. Constructor for Specific Program IDs.
     * Processes transactions from the previous full month for a specified list of programs.
     * @param programIdList The List of Account (Program) Ids to process.
     */
    public GC_CPC_CatCreditInvoiceService(List<Id> programIds) {
        Date defaultDate = System.today().addMonths(-1);
        initialize(defaultDate.month(), defaultDate.year(), programIds, null);
    }
	
    /**
     * @description 3. Primary Constructor for Specific Date and Program IDs.
     * @param month The integer month (e.g., 8 for August).
     * @param year The integer year (e.g., 2025).
     * @param programIdList The List of Account (Program) Ids to process.
     * @param countryCodes The List of country codes to process (e.g., ['US', 'CA']).
     */
    public GC_CPC_CatCreditInvoiceService(Integer month, Integer year, List<Id> programIds, List<String> countryCodes) {
        initialize(month, year, programIds, countryCodes);
    }
	
    /**
     * @description Private helper method to initialize the class variables.
     * This prevents duplicating the logic in every constructor.
     */
    private void initialize(Integer month, Integer year, List<Id> programIdList, List<String> countryCodes) {
        this.startDate = Date.newInstance(year, month, 1);
        this.endDate   = Date.newInstance(year, month, 1).addMonths(1).addDays(-1);
        this.programIds = (programIdList == null) ? new List<Id>() : programIdList;
        this.iso2CharCountryCodes = (countryCodes == null) ? new List<String>() : countryCodes;
    }

    /**
     * @description Schedulable execute method. Entry point for scheduled jobs.
     * @param ctx The SchedulableContext.
     */
    public void execute(SchedulableContext ctx) {
        processInvoices();
    }
    
    /**
     * @description Main processing method. Can be called directly for non-scheduled execution.
     */
    public void processInvoices() {
        // Fetch all necessary data in bulk before processing
        List<Transaction_History__c> transactions = getTransactionHistories();
        if (transactions.isEmpty()) {
            return; // Exit if no transactions to process
        }
        
        Map<String, GC_CPC_Sponser_legal_Entity_Mapping__mdt> legalEntityMap = getLegalEntityMappings();
        Map<String, Dealer_Location__c> dealerLocationMap = getDealerLocations(transactions);

        // Maps to hold the generated invoice and invoice line item data
        Map<String, CPC_Invoice__c> keyToInvoiceMap = new Map<String, CPC_Invoice__c>();
        Map<String, List<CPC_Invoice_Line_Item__c>> keyToInvoiceLinesMap = new Map<String, List<CPC_Invoice_Line_Item__c>>();

        // Process each transaction
        for (Transaction_History__c th : transactions) {
            processTransaction(th, keyToInvoiceMap, keyToInvoiceLinesMap, legalEntityMap, dealerLocationMap);
        }

        // Perform DML operations at the end
        if (!keyToInvoiceMap.isEmpty()) {
            insertInvoicesAndLines(keyToInvoiceMap, keyToInvoiceLinesMap);
        }
    }
    
    /**
     * @description Processes a single transaction to generate corresponding invoice and line item data.
     */
    private void processTransaction(
        Transaction_History__c th,
        Map<String, CPC_Invoice__c> keyToInvoiceMap,
        Map<String, List<CPC_Invoice_Line_Item__c>> keyToInvoiceLinesMap,
        Map<String, GC_CPC_Sponser_legal_Entity_Mapping__mdt> legalEntityMap,
        Map<String, Dealer_Location__c> dealerLocationMap
    ) {
        // Pre-calculate split proportions
        Decimal split1Amount = th.Virtual_Account__r.GC_CA_Dealer_Amount__c ?? th.Virtual_Account__r.Prepaid_Credit_Amount__c ?? 0;
        // take GC_CA_Dealer_Amount__c, else Prepaid_Credit_Amount__c, else 0
        Decimal split2Amount = th.Virtual_Account__r.Split_Party_2_Issued_Amts__c ?? (th.Virtual_Account__r.Prepaid_Credit_Amount__c ?? 0) - split1Amount;
		// take Split_Party_2_Issued_Amts__c, else (Prepaid_Credit_Amount__c or 0) - split1Amount
            
        // Validation check
        if (split1Amount > 0 && split2Amount > 0 && String.isBlank(th.Account__r.Split_Party_1_Name__c) && String.isBlank(th.Account__r.Split_Party_2_Name__c)) {
            System.debug('Skipping transaction ' + th.Id + ' due to missing split party names.');
            return;
        }

        Decimal totalSplit = split1Amount + split2Amount;
        Decimal proportionParty1 = (totalSplit != 0) ? split1Amount.divide(totalSplit, 10) : 0;
        Decimal proportionParty2 = (totalSplit != 0) ? split2Amount.divide(totalSplit, 10) : 0;
		
		if(proportionParty1 == 0 && proportionParty2 == 0) proportionParty1 = 1;
        
        // Determine billing scenario and create invoices
        String splitParty1Name = th.Account__r.Split_Party_1_Name__c;
        String splitParty2Name = th.Account__r.Split_Party_2_Name__c;
        
        if (String.isBlank(splitParty1Name) && String.isBlank(splitParty2Name)) {
            // Single Party Billing
            createInvoiceDataForParty(th, 1, PARTY_TYPE_OWNER, keyToInvoiceMap, keyToInvoiceLinesMap, legalEntityMap, dealerLocationMap);
        } else if (String.isNotBlank(splitParty1Name) && String.isNotBlank(splitParty2Name)) {
            // Split Billing
            if (ENTITY_DEALER.equalsIgnoreCase(splitParty1Name)) {
                createInvoiceDataForParty(th, proportionParty2, PARTY_TYPE_OWNER, keyToInvoiceMap, keyToInvoiceLinesMap, legalEntityMap, dealerLocationMap); // Party 2 is Program Owner
                createInvoiceDataForParty(th, proportionParty1, PARTY_TYPE_OTHER, keyToInvoiceMap, keyToInvoiceLinesMap, legalEntityMap, dealerLocationMap); // Party 1 is Dealer (Other)
            } else {
                createInvoiceDataForParty(th, proportionParty1, PARTY_TYPE_OWNER, keyToInvoiceMap, keyToInvoiceLinesMap, legalEntityMap, dealerLocationMap); // Party 1 is Program Owner
                createInvoiceDataForParty(th, proportionParty2, PARTY_TYPE_OTHER, keyToInvoiceMap, keyToInvoiceLinesMap, legalEntityMap, dealerLocationMap); // Party 2 is Other
            }
        } else {
            throw new CatCreditInvoiceServiceException ('Invalid Split Party Data for Transaction_History__c Id: ' + th.Id);
        }
    }
    
    /**
     * @description A helper method to create an invoice and invoice line item and add them to the maps.
     */
    private void createInvoiceDataForParty(
        Transaction_History__c th, Decimal proportion, String partyType,
        Map<String, CPC_Invoice__c> keyToInvoiceMap,
        Map<String, List<CPC_Invoice_Line_Item__c>> keyToInvoiceLinesMap,
        Map<String, GC_CPC_Sponser_legal_Entity_Mapping__mdt> legalEntityMap,
        Map<String, Dealer_Location__c> dealerLocationMap
    ) {
        if (proportion == 0) return; // Don't create invoices and that line items for zero amount

        String invoiceKey = generateInvoiceKey(th, partyType);

        if (!keyToInvoiceMap.containsKey(invoiceKey)) {
            CPC_Invoice__c newInvoice = createNewInvoice(th, partyType, legalEntityMap, dealerLocationMap);
            keyToInvoiceMap.put(invoiceKey, newInvoice);
        }
        if(!keyToInvoiceLinesMap.containskey(invoiceKey)){
			keyToInvoiceLinesMap.put(invoiceKey,new List<CPC_Invoice_Line_Item__c>()); 
		}
        CPC_Invoice_Line_Item__c lineItem = createNewLineItem(th, proportion);
        keyToInvoiceLinesMap.get(invoiceKey).add(lineItem);
    }
	
	/**
	 * @description Generates a unique key for grouping transactions into a single invoice.
	 * The logic have the three scenarios
	 */
	private String generateInvoiceKey(Transaction_History__c th, String partyType) {
		String groupingIdentifier = '';
		String legalEntity = th.Account__r.Sponsor_Legal_Entity__c;
		String sp1Name = th.Account__r.Split_Party_1_Name__c;
		String sp2Name = th.Account__r.Split_Party_2_Name__c;

		// The grouping logic depends on both the party type and the billing scenario (single vs. split)
		if (partyType == PARTY_TYPE_OWNER) {
			// Scenario 1: Single Party Billing
			if (String.isBlank(sp1Name) && String.isBlank(sp2Name)) {
				groupingIdentifier = ENTITY_DEALER.equalsIgnoreCase(legalEntity)
					? th.Account__r.Program_Funding_Accounting_Distribution__c
					: legalEntity;
			} 
			// Split Billing Scenarios (for the Program Owner leg)
			else if(String.isNotBlank(sp1Name) && String.isNotBlank(sp2Name)) {
				groupingIdentifier = ENTITY_DEALER.equalsIgnoreCase(sp1Name)
					? sp2Name // Scenario 2: If Party 1 is Dealer, the owner leg is grouped by Party 2's name
					: sp1Name; // Scenario 3: If Party 1 is not Dealer, the owner leg is grouped by Party 1's name
			}
		} else { // partyType == PARTY_TYPE_OTHER
			// Split Billing Scenarios (for the "Other" leg)
			groupingIdentifier = ENTITY_DEALER.equalsIgnoreCase(sp1Name)
				? th.Virtual_Account__r.Dealer_Code__c // Scenario 2: The "Other" leg is the Dealer invoice, grouped by dealer code
				: sp2Name; // Scenario 3: The "Other" leg is Party 2, grouped by Party 2's name
		}
		String partyTypeForKey = partyType == PARTY_TYPE_OWNER ? 'ProgramOwner' : 'Other';
		return partyTypeForKey + '-' + th.Account__c + '-' + groupingIdentifier;
	}

    /**
     * @description Constructs and populates a new CPC_Invoice__c record.
     */
    private CPC_Invoice__c createNewInvoice(
        Transaction_History__c th, String partyType,
        Map<String, GC_CPC_Sponser_legal_Entity_Mapping__mdt> legalEntityMap,
        Map<String, Dealer_Location__c> dealerLocationMap
    ) {
        CPC_Invoice__c inv = new CPC_Invoice__c(
            Program_Name__c = th.Account__r.Name,
            Account_Program_ID__c = th.Account__c,
            Invoice_Date__c = System.today(),
            Due_Date__c = System.today().addDays(25),
            Invoice_Status__c = INV_STATUS_UNDER_REVIEW,
            Invoice_Party_Type__c = partyType,
            Invoice_Header_Text__c = INV_HEADER_TEXT, 
            Invoice_Footer_Text__c = INV_FOOTER_TEXT,
            CurrencyIsoCode = th.CurrencyIsoCode,
            Invoice_To_Email_List__c = th.Account__r.Program_Owner_Email__c,
            Billed_To_Program_Owner__c = th.Account__r.Program_Owner__c
        );
        
        // Populate the owner of the invoice
        // List<User> users = [SELECT Id, Name FROM User WHERE Name = 'Caterpillar Financial' WITH USER_MODE];
        // if(users != null && !users.isEmpty()) inv.OwnerId = users[0].Id;
        
        // Populate source and country
        String programSource = th.Account__r.Source__c;
        String countryCode = '';
        if (String.isNotBlank(programSource) && programSource.length() >= 2) {
            countryCode = programSource.substring(programSource.length() - 2);
            inv.Source__c = 'TSYS_VPP_' + countryCode;
            inv.Country__c = countryCode;
        }

        // Populate complex address and billing fields
        populateBilledToAndRemitToInfo(inv, th, dealerLocationMap, legalEntityMap, countryCode);

        // Populate OEBS Invoice Number
        inv.OEBS_Inv_Num__c = generateOebsInvoiceNumber(inv, th);

        return inv;
    }
    
    /**
     * @description Populates the Billed To, Remit To, and related fields based on complex rules.
     */
    private void populateBilledToAndRemitToInfo(
        CPC_Invoice__c inv, Transaction_History__c th,
        Map<String, Dealer_Location__c> dealerLocationMap,
        Map<String, GC_CPC_Sponser_legal_Entity_Mapping__mdt> legalEntityMap,
        String countryCode
    ) {
        String splitParty1Name = th.Account__r.Split_Party_1_Name__c;
		String splitParty2Name = th.Account__r.Split_Party_2_Name__c;
		String invoicePartyType = inv.Invoice_Party_Type__c;
		String legalEntity = th.Account__r.Sponsor_Legal_Entity__c;
		String configKey = null;
        String configKeyForOracle = null;

		if(String.isBlank(splitParty1Name) && String.isBlank(splitParty2Name)){
			if(invoicePartyType.equals(PARTY_TYPE_OWNER) && !ENTITY_DEALER.equalsIgnoreCase(legalEntity)){
				inv.Billed_To__c = legalEntity;
				configKey = legalEntity;
			} else if(invoicePartyType.equals(PARTY_TYPE_OWNER) && ENTITY_DEALER.equalsIgnoreCase(legalEntity)){
				if(String.isNotBlank(th.Account__r.Program_Funding_Accounting_Distribution__c) && dealerLocationMap.containskey(th.Account__r.Program_Funding_Accounting_Distribution__c)){
					inv.Billed_To_Account_Number__c = dealerLocationMap.get(th.Account__r.Program_Funding_Accounting_Distribution__c).OEBS_Account_Number__c;
                    inv.Billed_To__c = dealerLocationMap.get(th.Account__r.Program_Funding_Accounting_Distribution__c).Dealer_Name__c;
					inv.Dealer_Location_ID__c = dealerLocationMap.get(th.Account__r.Program_Funding_Accounting_Distribution__c).Id;
				} 
			}
            configKeyForOracle = legalEntity;
		} else if(String.isNotBlank(splitParty1Name) && String.isNotBlank(splitParty2Name)){
			if(invoicePartyType.equals(PARTY_TYPE_OTHER) && ENTITY_DEALER.equalsIgnoreCase(splitParty1Name)){
				if(String.isNotBlank(th.Virtual_Account__r.Dealer_Code__c) && dealerLocationMap.containskey(th.Virtual_Account__r.Dealer_Code__c)){
					inv.Billed_To__c = dealerLocationMap.get(th.Virtual_Account__r.Dealer_Code__c).Dealer_Name__c;
					inv.Dealer_Location_ID__c = dealerLocationMap.get(th.Virtual_Account__r.Dealer_Code__c).Id;
				}
			} else if(invoicePartyType.equals(PARTY_TYPE_OTHER) && !ENTITY_DEALER.equalsIgnoreCase(splitParty2Name)){
				inv.Billed_To__c = splitParty2Name;
				configKey = splitParty2Name;
			} else if(invoicePartyType.equals(PARTY_TYPE_OWNER) && !ENTITY_DEALER.equalsIgnoreCase(splitParty1Name)){
				inv.Billed_To__c = splitParty1Name;
				configKey = splitParty1Name;
			} else if(invoicePartyType.equals(PARTY_TYPE_OWNER) && !ENTITY_DEALER.equalsIgnoreCase(splitParty2Name)){
				inv.Billed_To__c = splitParty2Name;
				configKey = splitParty2Name;
			}
            // Determine which split party name to use for the Oracle details.
            if (invoicePartyType.equals(PARTY_TYPE_OWNER)) {
                // For the Program Owner's invoice, the Oracle details are based on the owner's name.
                // If Split Party 1 is 'Dealer', the owner is Split Party 2. Otherwise, it's Split Party 1.
                configKeyForOracle = ENTITY_DEALER.equalsIgnoreCase(splitParty1Name) ? splitParty2Name : splitParty1Name;
            } else { // PARTY_TYPE_OTHER
                // For the 'Other' party's invoice, the Oracle details are based on their name.
                // If Split Party 1 is 'Dealer', the 'Other' party is the Dealer (Split Party 1). Otherwise, it's Split Party 2.
                configKeyForOracle = ENTITY_DEALER.equalsIgnoreCase(splitParty1Name) ? splitParty1Name : splitParty2Name;
            }
		}

		if (String.isNotBlank(configKey)) {
			String formattedKey1 = String.isNotBlank(countryCode) ? configKey.toLowerCase().trim() + countryCode.toLowerCase().trim() : configKey.toLowerCase().trim();
			if (legalEntityMap.containsKey(formattedKey1)) {
				GC_CPC_Sponser_legal_Entity_Mapping__mdt mdt = legalEntityMap.get(formattedKey1);

				inv.Remit_To__c = mdt.Remit_To__c;
				inv.Remit_To_Address_1__c = mdt.Remit_To_Address_1__c;
				inv.Remit_To_Address_2__c = mdt.Remit_To_Address_2__c;
				inv.Remit_To_City__c = mdt.Remit_To_City__c;
				inv.Remit_To_State__c = mdt.Remit_To_State__c;
				inv.Remit_To_Postal_Code__c = mdt.Remit_To_Postal_Code__c;
                inv.Billed_To_Account_Number__c = mdt.OEBS_Account_Number__c;
                inv.Billed_To_Address_1__c = mdt.Billed_To_Address1__c;
                inv.Billed_To_Address_2__c = mdt.Billed_To_Address2__c;
				inv.Billed_To_City__c = mdt.Billed_To_City__c;
				inv.Billed_To_State__c = mdt.Billed_To_State__c;
				inv.Billed_To_Postal_Code__c = mdt.Billed_To_Postal_Code__c;
			}
		}
        
        if (String.isNotBlank(configKeyForOracle)) {
			String formattedKey2 = String.isNotBlank(countryCode) ? configKeyForOracle.toLowerCase().trim() + countryCode.toLowerCase().trim() : configKeyForOracle.toLowerCase().trim();
			if (legalEntityMap.containsKey(formattedKey2)) {
				GC_CPC_Sponser_legal_Entity_Mapping__mdt mdt = legalEntityMap.get(formattedKey2);
				inv.OEBS_Invoice_Entry__c = mdt.OEBS_Invoice_Entry__c;
				inv.OEBS_Source__c = mdt.OEBS_Source__c;
				inv.OEBS_Operating_Unit__c = mdt.OEBS_Operating_Unit__c;
				inv.OEBS_Type__c = mdt.OEBS_Type__c;
				inv.Print_Invoice__c = mdt.Print_Invoice__c;
				inv.Consolidate_Invoice__c = mdt.Consolidate_Invoice__c;
			}
		}

		if(invoicePartyType.equals(PARTY_TYPE_OWNER)){
			inv.Remit_To_Supplier_Code__c = th.Account__r.Supplier_Code__c;
			if(String.isNotBlank(legalEntity) && !ENTITY_DEALER.equalsIgnoreCase(legalEntity)){
				inv.Billed_To_Dealer_Code__c = null;
				inv.Billed_To_Division_Name__c = th.Account__r.Business_Unit__c;
                inv.Accounting_Distribution_Number_Expense__c = th.Account__r.Program_Funding_Accounting_Distribution__c;
			} else if(String.isNotBlank(legalEntity) && ENTITY_DEALER.equalsIgnoreCase(legalEntity)){
				inv.Billed_To_Dealer_Code__c = th.Account__r.Program_Funding_Accounting_Distribution__c;
				inv.Invoice_Note_Text__c = INV_DEALER_NOTE_TEXT;
				String key = th.Account__r.Program_Funding_Accounting_Distribution__c;
				if(String.isNotBlank(key) && dealerLocationMap.containskey(key)){
					inv.Billed_To_Address_1__c = dealerLocationMap.get(key).Address_Line_1__c;
					inv.Billed_To_City__c = dealerLocationMap.get(key).City__c;
					inv.Billed_To_State__c = dealerLocationMap.get(key).State__c;
					inv.Billed_To_Postal_Code__c = dealerLocationMap.get(key).Postal_Code__c;
				}
			}
		} else {
			if(ENTITY_DEALER.equalsIgnoreCase(splitParty1Name)){
				String key = th.Virtual_Account__r.Dealer_Code__c;
                if(String.isNotBlank(key) && dealerLocationMap.containskey(key)){
                    inv.Billed_To_Account_Number__c = dealerLocationMap.get(key).OEBS_Account_Number__c;
                    inv.Dealer_Location_ID__c = dealerLocationMap.get(key).Id;
					inv.Billed_To_Address_1__c = dealerLocationMap.get(key).Address_Line_1__c;
					inv.Billed_To_City__c = dealerLocationMap.get(key).City__c;
					inv.Billed_To_State__c = dealerLocationMap.get(key).State__c;
					inv.Billed_To_Postal_Code__c = dealerLocationMap.get(key).Postal_Code__c;
                    inv.Invoice_To_Email_List__c = dealerLocationMap.get(key).Program_Owner_Email_List__c;
                    inv.Billed_To_Program_Owner__c = dealerLocationMap.get(key).Program_Owner__c;
				}
				inv.Billed_To_Dealer_Code__c = th.Virtual_Account__r.Dealer_Code__c;
				inv.Invoice_Note_Text__c = INV_DEALER_NOTE_TEXT;
			}
		}

        if(inv?.Print_Invoice__c && String.isBlank(inv.Invoice_To_Email_List__c)) inv.Invoice_To_Email_List__c = GC_CPC_InvoiceService__c.getOrgDefaults()?.CC_Invoice_Email_List__c;
        if(String.isBlank(inv.Billed_To_Program_Owner__c)) inv.Billed_To_Program_Owner__c = GC_CPC_InvoiceService__c.getOrgDefaults()?.Billed_To_Program_Owner__c;
    }
    
    /**
     * @description Generates the OEBS Invoice Number string.
     */
    private String generateOebsInvoiceNumber(CPC_Invoice__c inv, Transaction_History__c th) {
        String dealerCode = '';
        String sp1Name = th.Account__r.Split_Party_1_Name__c;
        String sp2Name = th.Account__r.Split_Party_2_Name__c;
        String legalEntity = th.Account__r.Sponsor_Legal_Entity__c;

        if (inv.Invoice_Party_Type__c == PARTY_TYPE_OWNER) {
            if (ENTITY_DEALER.equalsIgnoreCase(legalEntity)) {
                // Case 3: Program Owner invoice, Sponsor IS Dealer. Use Program's funding code.
                // dealerCode = String.isBlank(th.Account__r.Program_Funding_Accounting_Distribution__c) ? '' : th.Account__r.Program_Funding_Accounting_Distribution__c;
            } else { 
                // Sponsor is NOT Dealer
                if (String.isBlank(sp2Name)) {
                    // Case 1: Single party billing, non-dealer. No leg info needed.
                    dealerCode = '';
                } else {
                    // Case 2: Split billing, Program Owner leg, non-dealer.
                    dealerCode = 'L1';
                }
            }
        } else if (inv.Invoice_Party_Type__c == PARTY_TYPE_OTHER) {
            if (ENTITY_DEALER.equalsIgnoreCase(sp1Name)) {
                // Case 4: Other party invoice, Party 1 IS Dealer. Use Virtual Account's dealer code.
                dealerCode = String.isBlank(th.Virtual_Account__r.Dealer_Code__c) ? '' : th.Virtual_Account__r.Dealer_Code__c;
            } else { 
                // Party 1 is NOT Dealer
                // Case 5: Split billing, "Other" leg, non-dealer.
                dealerCode = 'L2';
            }
        }

        String programNamePart = '';
        String programName = th.Account__r?.Program_Name__c;

        if (String.isNotBlank(programName)) {
            // programNamePart = programName.length() >= 4 ? programName.substring(0, 4) : programName;
            programNamePart = programName;
        }
        
        // Format: (Mon)YY + ProgramName(4) + (DealerCode or LegInfo)
        String oebsNum = System.now().addMonths(-1).format('MMM') + System.now().addMonths(-1).format('yy') + programNamePart + dealerCode;
        
        return oebsNum;
    }
    
    /**
     * @description Constructs and populates a new CPC_Invoice_Line_Item__c record.
     */
    private CPC_Invoice_Line_Item__c createNewLineItem(Transaction_History__c th, Decimal proportion) {
        return new CPC_Invoice_Line_Item__c(
            Account_Number__c = th.Virtual_Account__r.Van__c,
            Virtual_Account_ID__c = th.Virtual_Account__c,
            Account_Name__c = th.Virtual_Account__r.Name,
            CCID__c = th.Virtual_Account__r.RR_CCID__c,
            DCN__c = th.Virtual_Account__r.DCN__c,
            Transaction_Date__c = th.Transaction_Date__c,
            Transaction_Amount__c = th.Original_Amount_TSYS__c,
            Split_Proportion__c = proportion,
            Billed_Amount__c = (proportion * th.Original_Amount_TSYS__c).setScale(2, RoundingMode.HALF_UP),
            Dealer_Invoice_Number__c = th.Dealer_Inv_Number_TSYS__c,
            Transaction_History_ID__c = th.Id,
            Serial_Number__c = th.Virtual_Account__r.Serial_Number__c,
            CurrencyIsoCode = th.CurrencyIsoCode
        );
    }
	
	/**
     * @description Inserts invoices and line items within a single, safe transaction.
     * Uses a Savepoint to ensure that if any part fails, the entire operation is rolled back.
     */
    private void insertInvoicesAndLines(Map<String, CPC_Invoice__c> keyToInvoiceMap, Map<String, List<CPC_Invoice_Line_Item__c>> keyToInvoiceLinesMap) {
        // Set a savepoint before starting DML. This is our "undo" point if anything goes wrong.
        Savepoint sp = Database.setSavepoint();
        try {
            // Insert the parent Invoice records
            List<CPC_Invoice__c> invoicesToInsert = keyToInvoiceMap.values();
            insert as user invoicesToInsert;
            
            // Prepare and insert the child Line Item records
            List<CPC_Invoice_Line_Item__c> linesToInsert = new List<CPC_Invoice_Line_Item__c>();
            for (String key : keyToInvoiceMap.keySet()) {
                CPC_Invoice__c parentInvoice = keyToInvoiceMap.get(key);
                for (CPC_Invoice_Line_Item__c line : keyToInvoiceLinesMap.get(key)) {
                    line.CPC_Invoice_ID__c = parentInvoice.Id; // Link child to parent
                    linesToInsert.add(line);
                }
            }
            
            insert as user linesToInsert;

        } catch (Exception e) {
            // If any error occurs in the 'try' block, roll back all DML to the savepoint.
            Database.rollback(sp);
            
            // Log the error for debugging and monitoring.
            System.debug('An error occurred during invoice creation. Rolling back transaction. Error: ');
            
            // Re-throw the exception to ensure the job is marked as failed in the system.
            throw e;
        }
    }

    // ******** Data Access Methods (SOQL) ********

    /**
     * @description Retrieves Transaction History records based on instance date range and program IDs.
     * Uses Dynamic SOQL to build the query.
     * @return List of Transaction_History__c records.
     */
    private List<Transaction_History__c> getTransactionHistories() {
        Date bindStartDate = this.startDate;
        Date bindEndDate   = this.endDate;
        List<Id> bindProgramIds = this.programIds;

        // Transform the iso2CharCountryCodes list to a Source DB Set
        Set<String> bindSourceSet = new Set<String>();
        if (this.iso2CharCountryCodes != null && !this.iso2CharCountryCodes.isEmpty()) {
            for (String countryCode : this.iso2CharCountryCodes) {
                if ('US'.equalsIgnoreCase(countryCode)) {
                    bindSourceSet.add('TSYS_US');
                } else if ('CA'.equalsIgnoreCase(countryCode)) {
                    bindSourceSet.add('TSYS_CA');
                }
            }
        }

        String baseQuery = 'SELECT Id, CurrencyIsoCode, Account__c, Dealer_Inv_Number_TSYS__c, Original_Amount_TSYS__c, Transaction_Date__c, Virtual_Account__c, ' +
                           'Account__r.Name, Account__r.Business_Unit__c, Account__r.Program_Name__c, Account__r.Program_Funding_Accounting_Distribution__c, Account__r.Program_Owner__c, ' +
                           'Account__r.Split_Party_1_Name__c, Account__r.Split_Party_2_Name__c, Account__r.Sponsor_Legal_Entity__c, Account__r.Program_Owner_Email__c, ' +
                           'Account__r.Supplier_Code__c, Account__r.Accounting_Dist_Number_Expense_Code__c, Account__r.Source__c, ' +
                           'Virtual_Account__r.Dealer_Code__c, Virtual_Account__r.Name, Virtual_Account__r.Van__c, Virtual_Account__r.RR_CCID__c, ' +
                           'Virtual_Account__r.Split_Party_1_Name__c, Virtual_Account__r.Split_Party_2_Name__c, Virtual_Account__r.DCN__c, Virtual_Account__r.GC_CA_Dealer_Amount__c, Virtual_Account__r.Prepaid_Credit_Amount__c, ' +
                           'Virtual_Account__r.Split_Party_2_Issued_Amts__c, Virtual_Account__r.Serial_Number__c, Processing_Date__c ' +
                           'FROM Transaction_History__c ' +
                           'WHERE Account__r.Account_Classification_TSYS__c = \'Individual\' ' +
                           'AND Account__r.Product_Type_TSYS__c = \'Prepaid\' ' +
                           'AND Virtual_Account__c != null AND Account__r.Program_Name__c != null';
                           //'AND CreatedDate >= 2025-03-01T00:00:00-05:00 AND CreatedDate <= 2025-04-30T00:00:00-05:00';
        if (!Test.isRunningTest()) {
        	baseQuery += ' AND Processing_Date__c >= :bindStartDate AND Processing_Date__c <= :bindEndDate';
        }
        
        if (bindProgramIds != null && !bindProgramIds.isEmpty()) {
            baseQuery += ' AND Account__c IN :bindProgramIds';
        }

        if (!bindSourceSet.isEmpty()) {
            baseQuery += ' AND Account__r.Source__c IN :bindSourceSet';
        }
        
        baseQuery += ' WITH USER_MODE';

        // PMD suppression: Dynamic SOQL is safe because all injected values are handled via Bind Variables:
        // - Processing_Date__c: Handled via bind variables :bindStartDate and :bindEndDate
        // - Account__c: Handled via bind variable :bindProgramIds (List<Id> is strongly typed)
        // - Account__r.Source__c: Handled via bind variable :bindSourceSet (Derived from internal logic)
        // - Query Structure: Clauses are added conditionally; no raw user input is concatenated
        // - All other values: Base query is hardcoded string
        // User input never reaches this query string directly - all parameters are parameterized and safe
        return Database.query(baseQuery); // NOPMD
    }
    
    /**
     * @description Retrieves and maps all legal entity metadata records.
     * @return A map of lowercase entity labels to their metadata records.
     */
    private Map<String, GC_CPC_Sponser_legal_Entity_Mapping__mdt> getLegalEntityMappings() {
        Map<String, GC_CPC_Sponser_legal_Entity_Mapping__mdt> resultMap = new Map<String, GC_CPC_Sponser_legal_Entity_Mapping__mdt>();
        for (GC_CPC_Sponser_legal_Entity_Mapping__mdt mdt : [
            SELECT Label, Remit_To__c, Remit_To_Address_1__c, Remit_To_Address_2__c, Remit_To_City__c, Remit_To_State__c, Remit_To_Postal_Code__c,
                   Billed_To_Address1__c, Billed_To_Address2__c, Billed_To_City__c, Billed_To_State__c, Billed_to_Postal_Code__c, OEBS_Account_Number__c, OEBS_Invoice_Entry__c,
                   OEBS_Operating_Unit__c, OEBS_Source__c, OEBS_Type__c, Print_Invoice__c, Consolidate_Invoice__c, Country_Code__c
            FROM GC_CPC_Sponser_legal_Entity_Mapping__mdt WITH USER_MODE
        ]) {
            String key = String.isNotBlank(mdt.Country_Code__c) ? mdt.Label.toLowerCase().trim() + mdt.Country_Code__c.toLowerCase().trim() : mdt.Label.toLowerCase().trim();
            resultMap.put(key, mdt);
        }
        return resultMap;
    }
    
    /**
     * @description Gathers all unique dealer codes from the transaction list and queries for them.
     * @param transactions The list of transactions to scan for dealer codes.
     * @return A map of dealer code (Name field) to the Dealer_Location__c record.
     */
    private Map<String, Dealer_Location__c> getDealerLocations(List<Transaction_History__c> transactions) {
        Set<String> dealerCodes = new Set<String>();
        for (Transaction_History__c th : transactions) {
            if (String.isNotBlank(th.Virtual_Account__r.Dealer_Code__c)) {
                dealerCodes.add(th.Virtual_Account__r.Dealer_Code__c);
            }
            if (String.isNotBlank(th.Account__r.Program_Funding_Accounting_Distribution__c)) {
                dealerCodes.add(th.Account__r.Program_Funding_Accounting_Distribution__c);
            }
        }
        
        if (dealerCodes.isEmpty()) {
            return new Map<String, Dealer_Location__c>();
        }
        
        Map<String, Dealer_Location__c> nameTolocationMap = new Map<String, Dealer_Location__c>();

        for (Dealer_Location__c dl : [
            SELECT Name, Dealer_Code__c, Dealer_Name__c, Program_Owner__c, Dealer_Location_Name__c, Address_Line_1__c, City__c, State__c, Postal_Code__c, Program_Owner_Email_List__c, OEBS_Account_Number__c
            FROM Dealer_Location__c
            WHERE Name IN :dealerCodes WITH USER_MODE
        ]) {
            nameTolocationMap.put(dl.Name, dl);
        }

        return nameTolocationMap;
    }
}