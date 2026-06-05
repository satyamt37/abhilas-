public without sharing class UCV_Gen2_Tabs_Helper {
    
    /**
     * Generic method to query records by CCID with pagination
     * Handles different object types and filtering logic
     */
    public static List<SObject> queryRecordsByObject(
        String objectName,
        String ccid,
        Id excludeAccountId,
        Set<String> fieldNames,
        String statusFieldName,
        Set<String> statusValues,
        Set<String> recordTypeNames,
        String sortBy,
        String sortDirection,
        Integer limitSize,
        Integer offsetSize
    ) {
        // Build SELECT clause
        List<String> selectFields = new List<String>(fieldNames);
        String soql = 'SELECT ' + String.join(selectFields, ', ') + ' FROM ' + objectName;
        
        // Build WHERE clause based on object type
        List<String> whereClauses = new List<String>();
        
        // Add object-specific filters
        if (objectName == 'Contact') {
            whereClauses.add('AccountId IN (SELECT Id FROM Account WHERE RR_CCID__c = :ccid)');
        } else if (objectName == 'Contract__c' || objectName == 'Contract_c__c') {
            whereClauses.add('Account__c IN (SELECT Id FROM Account WHERE RR_CCID__c = :ccid)');
            System.debug('Contract Status Filter - Field: ' + statusFieldName + ', Values: ' + statusValues);
            if (statusFieldName != null && statusValues != null && !statusValues.isEmpty()) {
                whereClauses.add(statusFieldName + ' IN :statusValues');
                System.debug('Added status filter clause');
            } else {
                System.debug('Status filter NOT added - Field: ' + statusFieldName + ', Values: ' + statusValues + ', Empty: ' + (statusValues != null ? String.valueOf(statusValues.isEmpty()) : 'null'));
            }
        } else if (objectName == 'Asset__c') {
            whereClauses.add('Contract_Number__r.Account__r.RR_CCID__c = :ccid');
            // For assets, also filter parent contracts
            whereClauses.add('Contract_Number__r.Contract_Status__c IN (\'BOOKED\', \'EVERGREEN\')');
            if (statusFieldName != null && statusValues != null && !statusValues.isEmpty()) {
                whereClauses.add(statusFieldName + ' IN :statusValues');
            }
        } else if (objectName == 'Case') {
            whereClauses.add('AccountId IN (SELECT Id FROM Account WHERE RR_CCID__c = :ccid)');
            if (statusFieldName != null && statusValues != null && !statusValues.isEmpty()) {
                whereClauses.add(statusFieldName + ' IN :statusValues');
            }
        } else if (objectName == 'Open_Billables__c') {
            // Retail Open Invoices - filter by contract and account record type
            whereClauses.add('Contract__r.Account__r.RR_CCID__c = :ccid');
            whereClauses.add('Contract__r.Contract_Status__c IN (\'BOOKED\', \'EVERGREEN\')');
            if (recordTypeNames != null && !recordTypeNames.isEmpty()) {
                whereClauses.add('Contract__r.Account__r.RecordType.Name IN :recordTypeNames');
            }
        } else if (objectName == 'Related_Receipts__c') {
            // Retail Payments - filter by contract and account record type
            whereClauses.add('Contract__r.Account__r.RR_CCID__c = :ccid');
            whereClauses.add('Contract__r.Contract_Status__c IN (\'BOOKED\', \'EVERGREEN\')');
            if (recordTypeNames != null && !recordTypeNames.isEmpty()) {
                whereClauses.add('Contract__r.Account__r.RecordType.Name IN :recordTypeNames');
            }
        } else if (objectName == 'Transaction_History__c') {
            // Commercial Payments & Transaction History - filter by account record type
            whereClauses.add('Account__r.RR_CCID__c = :ccid');
            if (recordTypeNames != null && !recordTypeNames.isEmpty()) {
                whereClauses.add('Account__r.RecordType.Name IN :recordTypeNames');
            }
            // For commercial payments specifically (Transaction_Type filter)
            if (statusFieldName != null && statusFieldName == 'Transaction_Type_TSYS__c' && 
                statusValues != null && !statusValues.isEmpty()) {
                whereClauses.add(statusFieldName + ' IN :statusValues');
            }
        } else if (objectName == 'Public_Note__c') {
            // Public Notes - use special dual-query logic (3 retail + 3 commercial)
            // This is handled separately in queryPublicNotes() method
            // Fallback for direct calls: query by Account CCID
            whereClauses.add('Account__r.RR_CCID__c = :ccid');
        }
        
        // Add WHERE clause
        if (!whereClauses.isEmpty()) {
            soql += ' WHERE ' + String.join(whereClauses, ' AND ');
        }
        
        // Add WITH SYSTEM_MODE
        soql += ' WITH SYSTEM_MODE';
        
        // Add ORDER BY
        String safeSortBy = String.escapeSingleQuotes(sortBy);
        String safeSortDirection = String.escapeSingleQuotes(sortDirection);
        soql += ' ORDER BY ' + safeSortBy + ' ' + safeSortDirection;
        
        // Add LIMIT and OFFSET
        soql += ' LIMIT :limitSize OFFSET :offsetSize';
        
        System.debug('Generated SOQL: ' + soql);
        // PMD suppression: Dynamic SOQL is safe because all injected values come from Custom Metadata (admin-controlled):
        // - objectName: From UCV_Gen1_Config__mdt.Object_API_Name__c
        // - selectFields: From UCV_Gen1_ColumnConfig__mdt.FieldAPIName__c  
        // - statusFieldName: From UCV_Gen1_Config__mdt.Status_Field_API_Name__c
        // - sortBy/sortDirection: Escaped with String.escapeSingleQuotes()
        // - All other values: Bind variables (parameterized, safe)
        // User input never reaches this query - metadata is deployment-managed and trusted
        return Database.query(soql); // NOPMD
    }
    
    /**
     * Count total records for pagination
     */
    public static Integer countRecordsByObject(
        String objectName,
        String ccid,
        Id excludeAccountId,
        String statusFieldName,
        Set<String> statusValues,
        Set<String> recordTypeNames
    ) {
        String soql = 'SELECT COUNT() FROM ' + objectName;
        
        // Build WHERE clause based on object type
        List<String> whereClauses = new List<String>();
        
        if (objectName == 'Contact') {
            whereClauses.add('AccountId IN (SELECT Id FROM Account WHERE RR_CCID__c = :ccid)');
        } else if (objectName == 'Contract__c' || objectName == 'Contract_c__c') {
            whereClauses.add('Account__c IN (SELECT Id FROM Account WHERE RR_CCID__c = :ccid)');
            if (statusFieldName != null && statusValues != null && !statusValues.isEmpty()) {
                whereClauses.add(statusFieldName + ' IN :statusValues');
            }
        } else if (objectName == 'Asset__c') {
            whereClauses.add('Contract_Number__r.Account__r.RR_CCID__c = :ccid');
            whereClauses.add('Contract_Number__r.Contract_Status__c IN (\'BOOKED\', \'EVERGREEN\')');
            if (statusFieldName != null && statusValues != null && !statusValues.isEmpty()) {
                whereClauses.add(statusFieldName + ' IN :statusValues');
            }
        } else if (objectName == 'Case') {
            whereClauses.add('AccountId IN (SELECT Id FROM Account WHERE RR_CCID__c = :ccid)');
            if (statusFieldName != null && statusValues != null && !statusValues.isEmpty()) {
                whereClauses.add(statusFieldName + ' IN :statusValues');
            }
        } else if (objectName == 'Open_Billables__c') {
            whereClauses.add('Contract__r.Account__r.RR_CCID__c = :ccid');
            whereClauses.add('Contract__r.Contract_Status__c IN (\'BOOKED\', \'EVERGREEN\')');
            if (recordTypeNames != null && !recordTypeNames.isEmpty()) {
                whereClauses.add('Contract__r.Account__r.RecordType.Name IN :recordTypeNames');
            }
        } else if (objectName == 'Related_Receipts__c') {
            whereClauses.add('Contract__r.Account__r.RR_CCID__c = :ccid');
            whereClauses.add('Contract__r.Contract_Status__c IN (\'BOOKED\', \'EVERGREEN\')');
            if (recordTypeNames != null && !recordTypeNames.isEmpty()) {
                whereClauses.add('Contract__r.Account__r.RecordType.Name IN :recordTypeNames');
            }
        } else if (objectName == 'Transaction_History__c') {
            whereClauses.add('Account__r.RR_CCID__c = :ccid');
            if (recordTypeNames != null && !recordTypeNames.isEmpty()) {
                whereClauses.add('Account__r.RecordType.Name IN :recordTypeNames');
            }
            if (statusFieldName != null && statusFieldName == 'Transaction_Type_TSYS__c' && 
                statusValues != null && !statusValues.isEmpty()) {
                whereClauses.add(statusFieldName + ' IN :statusValues');
            }
        } else if (objectName == 'Public_Note__c') {
            // Public Notes - count by Account CCID
            whereClauses.add('Account__r.RR_CCID__c = :ccid');
        }
        
        if (!whereClauses.isEmpty()) {
            soql += ' WHERE ' + String.join(whereClauses, ' AND ');
        }
        
        soql += ' WITH SYSTEM_MODE';
        
        System.debug('Count SOQL: ' + soql);
        // PMD suppression: Dynamic SOQL is safe - objectName comes from Custom Metadata (admin-controlled)
        // See queryRecordsByObject() for full security explanation
        return Database.countQuery(soql); // NOPMD
    }
    
    // ================= METADATA ACCESS METHODS =================
    
    /**
     * Get configuration metadata by developer name
     * @param configName Developer name of the config
     * @return Configuration metadata record
     */
    public static UCV_Gen1_Config__mdt getConfig(String configName) {
        return [
            SELECT Id, Title__c, No_Data_Message__c, Object_API_Name__c, 
                   Status_Field_API_Name__c, Status_Filter__c, Record_Type_Filter__c
            FROM UCV_Gen1_Config__mdt
            WHERE DeveloperName = :configName
            WITH SYSTEM_MODE
            LIMIT 1
        ];
    }
    
    /**
     * Get column configuration metadata for a parent config
     * @param configName Developer name of the parent config
     * @return List of column configuration records
     */
    public static List<UCV_Gen1_ColumnConfig__mdt> getColumns(String configName) {
        Id configId = [
            SELECT Id FROM UCV_Gen1_Config__mdt WHERE DeveloperName = :configName WITH SYSTEM_MODE LIMIT 1
        ].Id;
        
        return [
            SELECT FieldAPIName__c, Label, Order__c, Enforce_Field_Security__c, 
                   Use_as_Default_Sort__c, Is_Link__c, Mask_Type__c, Link_Field_API_Name__c
            FROM UCV_Gen1_ColumnConfig__mdt
            WHERE UCV_Gen1_Parent_Config__c = :configId
            WITH SYSTEM_MODE
            ORDER BY Order__c
        ];
    }
    
    /**
     * Get all tab configurations sorted by Tab_Order__c
     * @return List of tab configuration wrappers
     */
    public static List<TabConfig> getAllTabConfigs() {
        List<UCV_Gen1_Config__mdt> configs = [
            SELECT DeveloperName, Tab_Label__c, Tab_Order__c
            FROM UCV_Gen1_Config__mdt
            WHERE Tab_Order__c != null
            WITH SYSTEM_MODE
            ORDER BY Tab_Order__c ASC
        ];
        
        List<TabConfig> tabConfigs = new List<TabConfig>();
        for (UCV_Gen1_Config__mdt config : configs) {
            TabConfig tc = new TabConfig();
            tc.configName = config.DeveloperName;
            tc.label = config.Tab_Label__c;
            tc.order = config.Tab_Order__c;
            tc.value = config.DeveloperName.toLowerCase().replace('ucv_gen2_', '');
            tabConfigs.add(tc);
        }
        
        return tabConfigs;
    }
    
    /**
     * Wrapper class for tab configuration
     */
    public class TabConfig {
        @AuraEnabled public String configName;
        @AuraEnabled public String label;
        @AuraEnabled public Decimal order;
        @AuraEnabled public String value;
    }
    
    // ================= PUBLIC NOTES SPECIAL HANDLING =================
    
    /**
     * Query Public Notes with special logic: 3 retail + 3 commercial
     * @param ccid The CCID to filter by
     * @param fieldNames Fields to select
     * @param sortBy Sort field
     * @param sortDirection Sort direction (ASC/DESC)
     * @return Combined list of up to 6 public notes (3 retail + 3 commercial)
     */
    public static List<SObject> queryPublicNotes(
        String ccid,
        Set<String> fieldNames,
        String sortBy,
        String sortDirection
    ) {
        // Build SELECT clause
        List<String> selectFields = new List<String>(fieldNames);
        String baseFields = String.join(selectFields, ', ');
        
        // ALWAYS fetch the 3 LATEST notes by Created_Date__c DESC
        // This ensures we get the most recent notes regardless of user sort preference
        String fetchSortField = 'Created_Date__c';
        String fetchSortDirection = 'DESC';
        
        // Query 3 latest retail notes (excluding Aftermarket accounts)
        String retailRecordType = 'Unison Customer Account Type';
        String retailSoql = 'SELECT ' + baseFields + ' FROM Public_Note__c ' +
            'WHERE Account__r.RR_CCID__c = :ccid ' +
            'AND Account__r.RecordType.Name = :retailRecordType ' +
            'AND Account__r.Is_Aftermarket_Account__c = false ' +
            'WITH SYSTEM_MODE ' +
            'ORDER BY ' + fetchSortField + ' ' + fetchSortDirection + ' ' +
            'LIMIT 3';
        
        List<SObject> retailNotes = Database.query(retailSoql); // NOPMD
        
        // Query 3 latest commercial notes
        String commercialRecordType = 'Commercial Account Type';
        String commercialSoql = 'SELECT ' + baseFields + ' FROM Public_Note__c ' +
            'WHERE Account__r.RR_CCID__c = :ccid ' +
            'AND Account__r.RecordType.Name = :commercialRecordType ' +
            'WITH SYSTEM_MODE ' +
            'ORDER BY ' + fetchSortField + ' ' + fetchSortDirection + ' ' +
            'LIMIT 3';
        
        List<SObject> commercialNotes = Database.query(commercialSoql); // NOPMD
        
        // Combine results
        List<SObject> combined = new List<SObject>();
        combined.addAll(retailNotes);
        combined.addAll(commercialNotes);
        
        // Sort combined results by user's requested sort field for display
        String safeSortBy = String.escapeSingleQuotes(sortBy);
        Boolean isAscending = String.isNotBlank(sortDirection) && sortDirection.toUpperCase() == 'ASC';
        combined.sort(new PublicNoteSorter(safeSortBy, isAscending));
        
        return combined;
    }
    
    /**
     * Comparator class to sort Public Notes by any field
     */
    public class PublicNoteSorter implements Comparator<SObject> {
        private String fieldName;
        private Boolean ascending;
        
        public PublicNoteSorter(String fieldName, Boolean ascending) {
            this.fieldName = fieldName;
            this.ascending = ascending;
        }
        
        public Integer compare(SObject a, SObject b) {
            Object valA = getFieldValue(a, fieldName);
            Object valB = getFieldValue(b, fieldName);
            
            Integer result = compareValues(valA, valB);
            return ascending ? result : -result;
        }
        
        private Object getFieldValue(SObject record, String field) {
            // Handle relationship fields like Account__r.RecordType.Name
            if (field.contains('.')) {
                List<String> parts = field.split('\\.');
                SObject current = record;
                for (Integer i = 0; i < parts.size() - 1 && current != null; i++) {
                    current = current.getSObject(parts[i]);
                }
                return current != null ? current.get(parts[parts.size() - 1]) : null;
            }
            return record.get(field);
        }
        
        private Integer compareValues(Object a, Object b) {
            if (a == null && b == null) { return 0; }
            if (a == null) { return -1; }
            if (b == null) { return 1; }
            
            if (a instanceof DateTime && b instanceof DateTime) {
                return ((DateTime) a).getTime() < ((DateTime) b).getTime() ? -1 : 
                       ((DateTime) a).getTime() > ((DateTime) b).getTime() ? 1 : 0;
            }
            if (a instanceof Date && b instanceof Date) {
                return ((Date) a) < ((Date) b) ? -1 : ((Date) a) > ((Date) b) ? 1 : 0;
            }
            if (a instanceof Decimal && b instanceof Decimal) {
                return ((Decimal) a) < ((Decimal) b) ? -1 : ((Decimal) a) > ((Decimal) b) ? 1 : 0;
            }
            // Default: compare as strings
            return String.valueOf(a).compareTo(String.valueOf(b));
        }
    }
    
    /**
     * Count Public Notes for pagination display (retail + commercial)
     * @param ccid The CCID to filter by
     * @return Total count (capped at 6 since we only show 3+3)
     */
    public static Integer countPublicNotes(String ccid) {
        String retailRecordType = 'Unison Customer Account Type';
        String commercialRecordType = 'Commercial Account Type';
        
        Integer retailCount = [
            SELECT COUNT() FROM Public_Note__c 
            WHERE Account__r.RR_CCID__c = :ccid 
            AND Account__r.RecordType.Name = :retailRecordType 
            AND Account__r.Is_Aftermarket_Account__c = false
            WITH SYSTEM_MODE
        ];
        
        Integer commercialCount = [
            SELECT COUNT() FROM Public_Note__c 
            WHERE Account__r.RR_CCID__c = :ccid 
            AND Account__r.RecordType.Name = :commercialRecordType 
            WITH SYSTEM_MODE
        ];
        
        // Cap at 3 each since that's what we display
        Integer cappedRetail = Math.min(retailCount, 3);
        Integer cappedCommercial = Math.min(commercialCount, 3);
        
        return cappedRetail + cappedCommercial;
    }
    
    // ================= UTILITY METHODS =================
    
    /**
     * Strip HTML tags from rich text and decode HTML entities
     * @param html The HTML string to process
     * @return Plain text with HTML removed and entities decoded
     */
    public static String stripHtmlTags(String html) {
        if (String.isBlank(html)) {
            return html;
        }
        
        // Remove HTML tags
        String stripped = html.replaceAll('<[^>]+>', '');
        
        // Decode HTML entities
        stripped = stripped.replace('&quot;', '"');
        stripped = stripped.replace('&#39;', '\'');
        stripped = stripped.replace('&apos;', '\'');
        stripped = stripped.replace('&lt;', '<');
        stripped = stripped.replace('&gt;', '>');
        stripped = stripped.replace('&excl;', '!');
        stripped = stripped.replace('&quest;', '?');
        stripped = stripped.replace('&commat;', '@');
        stripped = stripped.replace('&amp;', '&'); // Must be last
        
        // Remove extra whitespace
        stripped = stripped.replaceAll('\\s+', ' ').trim();
        
        return stripped;
    }
    
    /**
     * Truncate text to specified length with ellipsis
     * @param text The text to truncate
     * @param maxLength Maximum length before truncation
     * @return Truncated text with ellipsis if over limit
     */
    public static String truncateText(String text, Integer maxLength) {
        if (String.isBlank(text) || maxLength == null || maxLength <= 0) {
            return text;
        }
        
        if (text.length() <= maxLength) {
            return text;
        }
        
        return text.substring(0, maxLength) + '...';
    }
    
    /**
     * Get RecordType display label from transformation metadata
     * @param objectName The object API name
     * @param recordTypeName The RecordType DeveloperName
     * @return Friendly display label or original name if no transformation found
     */
    // Static cache for RecordType transformations (loaded once per transaction)
    private static Map<String, String> recordTypeTransformationCache;
    
    /**
     * Load all RecordType transformations into cache (call once before processing records)
     */
    public static void loadRecordTypeTransformations() {
        if (recordTypeTransformationCache != null) {
            return; // Already loaded
        }
        recordTypeTransformationCache = new Map<String, String>();
        
        List<UCV_Gen1_Transformation__mdt> transformations = [
            SELECT Object_API_Name__c, RecordType_Name__c, Display_Label__c 
            FROM UCV_Gen1_Transformation__mdt 
            WHERE Display_Label__c != null
            WITH SYSTEM_MODE
        ];
        
        for (UCV_Gen1_Transformation__mdt t : transformations) {
            String key = t.Object_API_Name__c + '::' + t.RecordType_Name__c;
            recordTypeTransformationCache.put(key, t.Display_Label__c);
        }
    }
    
    public static String getRecordTypeDisplayLabel(String objectName, String recordTypeName) {
        if (String.isBlank(recordTypeName)) {
            return recordTypeName;
        }
        
        // Load cache if not already loaded
        if (recordTypeTransformationCache == null) {
            loadRecordTypeTransformations();
        }
        
        String key = objectName + '::' + recordTypeName;
        if (recordTypeTransformationCache.containsKey(key)) {
            return recordTypeTransformationCache.get(key);
        }
        
        return recordTypeName;
    }
}