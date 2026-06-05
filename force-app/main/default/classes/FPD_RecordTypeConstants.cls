/**
* FileName 		: FPD_RecordTypeConstants.cls
* Created By	: Someswara RaoVudattula
* Created On	: 23th DEC 2015
* Overview		: This file contains all Record types in system, we have to refer this file for accessing the Record types.
**/

public with sharing class FPD_RecordTypeConstants {
	
		public static final String CUSTOMER_ACCOUNT_TYPE = 'Customer_Account_Type';
		public static final String PROSPECT_ACCOUNT_TYPE = 'Prospect_Account_Type';
		public static final String COMPETITOR_ACCOUNT_TYPE = 'Competitor_Account_Type';
		public static final String DEALER_ACCOUNT_TYPE = 'Dealer_Account_Type';
		public static final String FPD_COMPETITOR = 'FPD_Competitor';
		public static final String STANDARD_LEAD_RECORD_TYPE = 'Standard_Lead_Record_Type';
		public static final String STANDARD_CAMPAIGN_RECORD_TYPE = 'Standard_Campaign_Record_Type';
		public static final String STANDARD_EVENT_RECORD_TYPE = 'Standard_Event_Record_Type';
		public static final String STANDARD_CASE_RECORD_TYPE = 'Standard_Case_Record_Type';
		public static final String STANDARD_OPPORTUNITY_RECORD_TYPE = 'Standard_Opportunity_Record_Type';
		public static final String STANDARD_CONTRACT_RECORD_TYPE = 'Standard_Contract_Record_Type';
		public static final String STANDARD_SOLUTION_RECORD_TYPE = 'Standard_Solution_Record_Type';
		public static final String STANDARD_PRODUCT_RECORD_TYPE = 'Standard_Product_Record_Type';
		public static final String STANDARD_CONTACT_RECORD_TYPE = 'Standard_Contact_Record_Type';
		public static final String CONTRACT_RECORD_TYPE = 'Contract_Record_Type';
		public static final String FLEET_RECORD_TYPE = 'Fleet_Record_Type';
		public static final String BUSINESS_PARTNER_ACCOUNT_TYPE = 'Business_Partner_Account_Type';
		public static final String LOC_OPPORTUNITY_RECORD_TYPE = 'LOC_Opportunity_Record_Type';
		public static final String BUSINESS_PARTNER = 'Business_Partner';
		public static final String RELATED_PARTY = 'Related_Party';
		public static final String BASIC_PRICING = 'Basic_Pricing';
		public static final String PROJECT_PRICING_CONSTRUCTION = 'Project_Pricing_Construction';
		public static final String PROJECT_PRICING_TERM = 'Project_Pricing_Term';
		public static final String IL_RELATED_PARTIES = 'IL_Related_Parties';
		public static final String SPECIAL_DEALER_ACCOUNT_TYPE = 'Special_Dealer_Account_Type';
		public static final String OSA_SOLUTIONS = 'OSA_Solutions';
		public static final String CRM_TEAM_INTERNAL = 'CRM_Team_Internal';
		public static final String ACCOUNTCALLHISTORY = 'AccountCallHistory';
		public static final String UNISON_CUSTOMER_ACCOUNT_TYPE = 'Unison_Customer_Account_Type';
		public static final String UNISON_DEALER_ACCOUNT_TYPE = 'Unison_Dealer_Account_Type';
		public static final String UNISON_CONTRACT_RECORD_TYPE = 'Unison_Contract_Record_Type';
		public static final String RELATED_PARTY_COMPETITORS = 'Related_Party_Competitors';
		public static final String LOCAL_COMPETITOR_ACCOUNT_TYPE = 'Local_Competitor_Account_Type';
		public static final String NON_VISIONLINK = 'Non_VisionLink';
		public static final String VISIONLINK = 'VisionLink';
		public static final String CANCELATION = 'Cancelation';
		public static final String MASTER_SCHEDULE = 'Master_Schedule';
		public static final String PENDING_SCHEDULE = 'Pending_Schedule';
		public static final String REGISTRATION = 'Registration';
		public static final String SCHEDULE = 'Schedule';
		public static final String TIANZA_LEGACY_IMPORT = 'Tianza_Legacy_Import';
		//public static final String COMMERCIAL_ACCOUNT_TYPE = 'Commercial_Account_Type'; - Commercial account removal - SM
		public static final String PARTNER_EVENT_RECORD_TYPE = 'Partner_Event_Record_Type';
		public static final String STANDARD_TASK_RECORD_TYPE = 'Standard_Task_Record_Type';
		public static final String PARTNER_TASK_RECORD_TYPE = 'Partner_Task_Record_Type';
		public static final String PARTNER_OPPORTUNITY = 'Partner_Opportunity';
		public static final String LEASE_TERMINATION_TYPE = 'Lease_Termination_Type';
		public static final String ACCOUNT_PROFILE = 'Account_Profile';
		public static final String ACCOUNT_VISION = 'Account_Vision';
		public static final String OPPORTUNITY_LANDSCAPE = 'Opportunity_Landscape';
		public static final String RELATIONSHIP_STRATEGY = 'Relationship_Strategy';
		public static final String CALL_PLAN = 'Call_Plan';
		public static final String PORTALERROR = 'PortalError';
		public static final String CUSTOMER_SURVEY = 'Customer_Survey';
		public static final String CONTRACT_SERVICES = 'Contract_Services';
		public static final String CUSTOMER_SERVICE = 'Customer_Service';
		public static final String SPECIAL_ACCOUNTS = 'Special_Accounts';
		public static final String CAPITAL_MARKETS_SYN_RECORD_TYPE = 'Capital_Markets_SYN_Record_Type';
		public static final String ADDITIONAL_COLLATERAL = 'Additional_Collateral';
		public static final String COMBINED_TOOLS = 'Combined_Tools';
		public static final String MANUAL_BUYOUT = 'Manual_Buyout';
		public static final String SA_MANUAL_BUYOUT = 'SA_Manual_Buyout';
		public static final String SA_TAX_LEASE_BUYOUT = 'SA_Tax_Lease_Buyout';
		public static final String TAX_LEASE_BUYOUT = 'Tax_Lease_Buyout';
		public static final String COLLECTIONS = 'Collections';
		public static final String CUSTOMER_SERVICES = 'Customer_Services';
		public static final String GLOBAL_ORIGINATION = 'Global_Origination';
		public static final String NABC_ORIGINATION = 'NABC_Origination';
		public static final String ORIGINATION = 'Origination';
		public static final String PORTFOLIO_MANAGEMENT = 'Portfolio_Management';
		public static final String CASE_CONTRACTS = 'Case_Contracts';
		public static final String COLLECTION_CONTRACTS = 'Collection_Contracts';
		public static final String CREDIT_APP = 'Credit_App';
		public static final String LINE_OF_CREDIT = 'Line_of_Credit';
		public static final String CREDIT_ASSET = 'Credit_Asset';
		public static final String ASSET_LIEN_SEARCH = 'Asset_Lien_Search';
		public static final String CREDIT_APP_LIEN_SEARCH = 'Credit_App_Lien_Search';
		public static final String ACCOUNTS_PAYABLE = 'Accounts_Payable';
		public static final String SALES_INVOICE = 'Sales_Invoice';
		public static final String INVENTORY_HOLD = 'Inventory_Hold';
		public static final String LEGAL_HOLD = 'Legal_Hold';
		public static final String REDEMPTION = 'Redemption';
		public static final String FREIGHT = 'Freight';
		public static final String INSPECTION = 'Inspection';
		public static final String REPAIR = 'Repair';
		public static final String COLLECTIONS_CALL_WRAP_UP = 'Collections_Call_Wrap_Up';
		public static final String CUSTOMER_SERVICE_CALL_WRAP_UP = 'Customer_Service_Call_Wrap_Up';
		public static final String GENERAL_NOTE = 'General_Note';
		public static final String HISTORICAL_COLLECTION_CALL = 'Historical_Collection_Call';
		public static final String TITLE_DETAIL = 'Title_Detail';
		public static final String TITLE_STATUS = 'Title_Status';
		public static final String DATA_LOAD_UCC_DETAILS = 'Data_Load_UCC_Details';
		public static final String MANUALLY_ENTERED_UCC_DETAIL = 'Manually_Entered_UCC_Detail';

}