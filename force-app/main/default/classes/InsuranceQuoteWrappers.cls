public with sharing class InsuranceQuoteWrappers {
    
    public class QuotePostRequest {
        public String quoteName;
        public String effectiveDate;
        public String expirationDate;
        public String transactionType;
        public String salesTransactionTypeId;
        public String priceBookId;
        public ConfigOptions configOptions = new ConfigOptions();
        public Options options = new Options();
        public AdditionalFields additionalFields = new AdditionalFields();
        public List<QuoteInput> quoteInputs = new List<QuoteInput>();
    }

    public class ConfigOptions {
        public Boolean executePricing = false;
        public Boolean validateProductCatalog = false;
        public Boolean executeConfigurationRules = false;
        public Boolean executeQualificationRules = false;
    }

    public class Options {
        public Boolean saveQuote = true;
        public String productSellingModel = 'One Time';
    }

    public class AdditionalFields {
        public String CurrencyIsoCode_std = 'USD';
    }

    public class QuoteInput {
        public String productCode = 'PD';
        public List<String> instanceKeys = new List<String>{'PD'};
        public List<Item> items = new List<Item>();
    }

    public class Item {
        public String productCode;
        public List<String> instanceKeys;
        public Map<String, Object> attributes;
        
        public Item(String prodCode, List<String> keys, Map<String, Object> attrs){
            this.productCode = prodCode;
            this.instanceKeys = keys;
            this.attributes = attrs;
        }
    }

    // --- PATCH (UPDATE) REQUEST ---

    public class QuotePatchRequest {
        public ConfigOptions configOptions = new ConfigOptions();
        public List<UpdatedNode> updatedNodes = new List<UpdatedNode>();
    }
    
    public class UpdatedNode {
        public List<String> instanceKeys;
        public String productCode;
        public Map<String, Object> attributes;

        public UpdatedNode(String prodCode, List<String> keys, Map<String, Object> attrs) {
            this.productCode = prodCode;
            this.instanceKeys = keys;
            this.attributes = attrs;
        }
    }
}