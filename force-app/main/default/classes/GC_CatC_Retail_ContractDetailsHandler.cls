/**
 * @description       : Handler for GET /contracts/{contractId} - returns full contract details.
 *                      Implements business logic for contract balance, next payment date/amount,
 *                      auto pay day, equipment, billing info, and payment options (wire instructions).
 * @author            : rodrigo.tornielli@perficient.com
 * @date              : Feb 2026
 */
public with sharing class GC_CatC_Retail_ContractDetailsHandler {

    public static GC_MCF_API_Utility.ApiResponse handle(RestRequest req) {
        try {
            String contractId = GC_MCF_API_Utility.extractParamIdFromUri('contracts', req.requestURI);
            if (String.isBlank(contractId)) {
                return GC_MCF_API_Utility.buildMissingFieldError(GC_MCF_API_Constants.FIELD_CONTRACT_ID);
            }

            // Validate contractId is valid Salesforce Id and type Contract_c__c
            try {
                Id cId = Id.valueOf(contractId);
                if (cId.getSObjectType() != Contract_c__c.SObjectType) {
                    return new GC_MCF_API_Utility.ApiResponse(
                        GC_MCF_API_Constants.HTTP_404,
                        GC_MCF_API_Constants.ERROR_SUB_CODE_404_001,
                        GC_MCF_API_Constants.MSG_CONTRACT_NOT_FOUND
                    );
                }
            } catch (Exception e) {
                return new GC_MCF_API_Utility.ApiResponse(
                    GC_MCF_API_Constants.HTTP_404,
                    GC_MCF_API_Constants.ERROR_SUB_CODE_404_001,
                    GC_MCF_API_Constants.MSG_CONTRACT_NOT_FOUND
                );
            }

            // Query contract with Account name; restrict to user's account
            List<Contract_c__c> contracts = [
                SELECT Id, Name, Account__c, Account__r.Name, MCF_Custom_Contract_Title__c, SOURCE__c,
                       Net_Investment__c, Balance_Remaining__c, Book_Classification__c,
                       Gross_Equipment_Cost__c, Customer_Rate__c,
                       Last_Contract_Payment_Paid__c, Last_Payment_Received_Amount__c,
                       Next_Payment_Amount__c, Total_OEBS_Contract_Due__c,
                       Next_Invoice_Date__c, Oldest_Reportable_Open_Billable_Date__c,
                       First_Payment_Date__c, Reportable_Collection_Status__c,
                       Contract_Bill_To_Address1__c, Contract_Bill_To_Address2__c, currencyIsoCode,
                       Contract_Bill_To_City__c, Contract_Bill_To_State_Province__c, Contract_Bill_To_Zip_Postal_Code__c
                FROM Contract_c__c
                WHERE Id = :contractId 
                WITH USER_MODE
                LIMIT 1
            ];

            if (contracts.isEmpty()) {
                return new GC_MCF_API_Utility.ApiResponse(
                    GC_MCF_API_Constants.HTTP_404,
                    GC_MCF_API_Constants.ERROR_SUB_CODE_404_001,
                    GC_MCF_API_Constants.MSG_CONTRACT_NOT_FOUND
                );
            }

            Contract_c__c contract = contracts[0];
            String countryCode = GC_MCF_API_Utility.getCountryCode();
            Boolean isPastDue = (contract.Reportable_Collection_Status__c == 'Past Due');

            // Equipment: Asset__c via Assets2 relationship
            List<Asset__c> assets = [
                SELECT Model__c, Description__c, ProductDescription__c, SerialNumber__c
                FROM Asset__c
                WHERE Contract_Number__c = :contract.Id
                WITH USER_MODE
                ORDER BY Name
            ];

            GC_CatCentral_RetailApiModels.ContractDetailsResponse response = buildContractDetails(
                contract, countryCode, isPastDue, assets
            );

            return new GC_MCF_API_Utility.ApiResponse(response);

        } catch (Exception e) {
            return new GC_MCF_API_Utility.ApiResponse(
                GC_MCF_API_Constants.HTTP_500,
                GC_MCF_API_Constants.ERROR_SUB_CODE_500_001,
                GC_MCF_API_Constants.MSG_UNCAUGHT_ERROR
            );
        }
    }

    /**
     * @description       : Builds ContractDetailsResponse with all business logic applied.
     */
    private static GC_CatCentral_RetailApiModels.ContractDetailsResponse buildContractDetails(
        Contract_c__c contract,
        String countryCode,
        Boolean isPastDue,
        List<Asset__c> assets
    ) {
        GC_CatCentral_RetailApiModels.ContractDetailsResponse res = new GC_CatCentral_RetailApiModels.ContractDetailsResponse();


        /// Straightforward Mapping Contract_c__c fields to ContractDetailsResponse fields

        res.accountName = contract.Account__r != null ? contract.Account__r.Name : null;
        res.contractNumber = contract.Name;
        res.nickname = contract.MCF_Custom_Contract_Title__c;
        res.operatingUnit = contract.SOURCE__c;
        res.grossEquipmentCost = contract.Gross_Equipment_Cost__c;
        res.interestRate = contract.Customer_Rate__c != null ? String.valueOf(contract.Customer_Rate__c) : null;
        res.lastPaymentDate = formatDateYMD(contract.Last_Contract_Payment_Paid__c);
        res.lastPaymentAmount = contract.Last_Payment_Received_Amount__c;
        


        // Beautiful Business Logic Starts Here

        // Contract Balance: US/Canada use Net_Investment__c; do not display if Operating Lease. Mexico/Australia use Balance_Remaining__c.
        res.contractBalance = resolveContractBalance(contract, countryCode);

        // Next Payment Date: current -> Next_Invoice_Date__c; past due -> Oldest_Reportable_Open_Billable_Date__c
        if (isPastDue) {
            res.nextScheduledPaymentDate = formatDateYMD(contract.Oldest_Reportable_Open_Billable_Date__c);
        } else {
            res.nextScheduledPaymentDate = formatDateYMD(contract.Next_Invoice_Date__c);
        }

        // Next Payment Amount: US/CA/AU past due -> Total_OEBS_Contract_Due__c, else Next_Payment_Amount__c; Mexico always Next_Payment_Amount__c
        if (countryCode == 'MX') {
            res.nextScheduledPaymentAmount = contract.Next_Payment_Amount__c;
        } else {
            res.nextScheduledPaymentAmount = isPastDue ? contract.Total_OEBS_Contract_Due__c : contract.Next_Payment_Amount__c;
        }

        // Auto Pay Day: day from First_Payment_Date__c (e.g. 01/27/26 -> "27")
        res.autoPayDay = firstPaymentDay(contract.First_Payment_Date__c);

        // Equipment: model=Model__c, name=Description__c or ProductDescription__c, serialNumber=SerialNumber__c
        res.equipment = new List<GC_CatCentral_RetailApiModels.ContractEquipmentItem>();
        for (Asset__c a : assets) {
            GC_CatCentral_RetailApiModels.ContractEquipmentItem item = new GC_CatCentral_RetailApiModels.ContractEquipmentItem();
            item.model = a.Model__c;
            item.name = String.isNotBlank(a.Description__c) ? a.Description__c : a.ProductDescription__c;
            item.serialNumber = a.SerialNumber__c;
            res.equipment.add(item);
        }

        // Billing: addressLine1/2, city, state, zipCode from Contract_Bill_To_* fields
        res.billingInformation = new GC_CatCentral_RetailApiModels.ContractBillingInfo();
        res.billingInformation.addressLine1 = contract.Contract_Bill_To_Address1__c;
        res.billingInformation.addressLine2 = contract.Contract_Bill_To_Address2__c;
        res.billingInformation.city = contract.Contract_Bill_To_City__c;
        res.billingInformation.state = contract.Contract_Bill_To_State_Province__c;
        res.billingInformation.zipCode = contract.Contract_Bill_To_Zip_Postal_Code__c;

        // Payment Options: from GC_WireInstruction_Mapping__mdt if country GC_Enable_Contract_Wire_Instructions__c && GC_Enabled_Wire_Instruction_s__c == 'Make A Payment'
        res.paymentOptionsHtml = getPaymentOptionsFromMetadata();
        res.currencyCode = contract.currencyIsoCode; // Currency code from Contract's currencyIsoCode field
        return res;
    }

    /**
     * @description       : Contract balance: US/Canada Net_Investment__c (hide if Book_Classification__c = Operating Lease); Mexico/Australia Balance_Remaining__c.
     */
    private static Decimal resolveContractBalance(Contract_c__c contract, String countryCode) {
        if (countryCode == 'US' || countryCode == 'CA') {
            if (contract.Book_Classification__c == 'Operating Lease') {
                return null;
            }
            return contract.Net_Investment__c;
        }
        if (countryCode == 'MX' || countryCode == 'AU') {
            return contract.Balance_Remaining__c;
        }
        // Default: same as US/CA
        if (contract.Book_Classification__c == 'Operating Lease') {
            return null;
        }
        return contract.Net_Investment__c;
    }

    /**
     * @description       : Day of month from First_Payment_Date__c as string (e.g. 27).
     */
    private static String firstPaymentDay(Date firstPaymentDate) {
        if (firstPaymentDate == null) return null;
        Integer day = firstPaymentDate.day();
        return String.valueOf(day);
    }

    /**
     * @description       : Payment options HTML from GC_WireInstruction_Mapping__mdt by user language.
     *                      Only if country GC_Enable_Contract_Wire_Instructions__c == true && GC_Enabled_Wire_Instruction_s__c == 'Make A Payment'.
     */
    private static String getPaymentOptionsFromMetadata() {
        TA_Country__c country = GC_Utility.getCountrySettings();
        if (country == null) return null;
        if (country.GC_Enable_Contract_Wire_Instructions__c != true) return null;
        if (String.isBlank(country.GC_Enabled_Wire_Instruction_s__c) || country.GC_Enabled_Wire_Instruction_s__c != 'Make A Payment') {
            return null;
        }

        String languageCode = UserInfo.getLanguage();
        if (String.isBlank(languageCode)) {
            languageCode = 'en_US';
        }

        List<GC_WireInstruction_Mapping__mdt> mappings = [
            SELECT Payment_Instructions__c
            FROM GC_WireInstruction_Mapping__mdt
            WHERE Language__c = :languageCode
            LIMIT 1
        ];
        if (mappings.isEmpty()) {
            // Fallback to en_US
            mappings = [
                SELECT Payment_Instructions__c
                FROM GC_WireInstruction_Mapping__mdt
                WHERE Language__c = 'en_US'
                LIMIT 1
            ];
        }
        return mappings.isEmpty() ? null : mappings[0].Payment_Instructions__c;
    }
    /**
     * @description       : Date as YYYY-MM-DD per Swagger spec.
     */
    private static String formatDateYMD(Date d) {
        if (d == null) return null;
        return String.valueOf(d.year()) + '-' +
               String.valueOf(d.month()).leftPad(2, '0') + '-' +
               String.valueOf(d.day()).leftPad(2, '0');
    }
}