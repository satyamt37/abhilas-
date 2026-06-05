public with sharing class UCV_Gen2_Tabs_Controller {
    
    public class RecordWrapper {
        @AuraEnabled public Id Id;
        @AuraEnabled public String Name;
        @AuraEnabled public String recordLink;
        @AuraEnabled public Boolean hasAccess;
        @AuraEnabled public Map<String, Object> fieldValues;
    }
    
    /**
     * Generic method to get paginated records for any object type
     * Validates user has access to the source Account, then queries in system mode
     */
    @AuraEnabled(cacheable=true)
    public static Map<String, Object> getPaginatedRecords(
        Id recordId,
        String ucvGen2Config,
        Integer pageSize,
        Integer pageNumber,
        String sortBy,
        String sortDirection
    ) {
        // Validate Account access
        if (recordId == null || recordId.getSObjectType() != Account.SObjectType) {
            throw new AuraHandledException('Invalid or missing Account ID.');
        }
        
        // Get CCID from current account (WITH USER_MODE for security)
        Account source;
        try {
            source = [
                SELECT RR_CCID__c
                FROM Account
                WHERE Id = :recordId
                WITH USER_MODE
                LIMIT 1
            ];
        } catch (Exception ex) {
            throw new AuraHandledException('Unable to retrieve Account: ' + ex.getMessage());
        }
        
        String ccid = source.RR_CCID__c;
        
        // Return empty if no CCID
        if (String.isBlank(ccid)) {
            return new Map<String, Object>{
                'records' => new List<RecordWrapper>(),
                'totalCount' => 0
            };
        }
        
        // Load metadata configuration from Helper (System Mode)
        UCV_Gen1_Config__mdt config = UCV_Gen2_Tabs_Helper.getConfig(ucvGen2Config);
        List<UCV_Gen1_ColumnConfig__mdt> columns = UCV_Gen2_Tabs_Helper.getColumns(ucvGen2Config);
        
        // Extract object name and filters from metadata
        String objectName = config.Object_API_Name__c;
        String statusFieldName = config.Status_Field_API_Name__c;
        Set<String> statusValues = parseCommaSeparatedValues(config.Status_Filter__c);
        Set<String> recordTypeNames = parseCommaSeparatedValues(config.Record_Type_Filter__c);
        
        // Build field set to query
        Set<String> fieldNames = buildFieldSet(objectName, columns);
        
        // Determine sort field and direction
        String defaultSortField = getDefaultSortField(columns);
        String safeSortField = String.isNotBlank(sortBy) ? sortBy : 
                              (String.isNotBlank(defaultSortField) ? defaultSortField : 'CreatedDate');
        
        // Determine sort direction: user-specified, or auto-detect based on field type
        String safeSortDir;
        if (String.isNotBlank(sortDirection)) {
            // User explicitly chose a direction
            safeSortDir = sortDirection.toLowerCase() == 'desc' ? 'DESC' : 'ASC';
        } else {
            // Auto-detect: date/datetime fields default to DESC (newest first), others to ASC
            String fieldType = detectFieldType(objectName, safeSortField);
            safeSortDir = (fieldType == 'date' || fieldType == 'date-local') ? 'DESC' : 'ASC';
        }
        
        // Set pagination
        Integer limitSize = pageSize != null ? pageSize : 10;
        Integer offsetSize = (pageNumber != null ? pageNumber : 0) * limitSize;
        
        // Query records using helper (system mode)
        List<SObject> rawRecords;
        Integer totalCount;
        
        // Special handling for Public Notes (3 retail + 3 commercial)
        if (objectName == 'Public_Note__c') {
            rawRecords = UCV_Gen2_Tabs_Helper.queryPublicNotes(
                ccid,
                fieldNames,
                safeSortField,
                safeSortDir
            );
            totalCount = UCV_Gen2_Tabs_Helper.countPublicNotes(ccid);
        } else {
            rawRecords = UCV_Gen2_Tabs_Helper.queryRecordsByObject(
                objectName,
                ccid,
                recordId,
                fieldNames,
                statusFieldName,
                statusValues,
                recordTypeNames,
                safeSortField,
                safeSortDir,
                limitSize,
                offsetSize
            );
            
            // Get total count
            totalCount = UCV_Gen2_Tabs_Helper.countRecordsByObject(
                objectName,
                ccid,
                recordId,
                statusFieldName,
                statusValues,
                recordTypeNames
            );
        }
        
        // Check which records user has access to (USER_MODE)
        Set<Id> visibleIds = getVisibleRecordIds(objectName, rawRecords);
        
        // Wrap records with field values
        List<RecordWrapper> wrapped = wrapRecords(rawRecords, columns, objectName, visibleIds);
        
        return new Map<String, Object>{
            'records' => wrapped,
            'totalCount' => totalCount
        };
    }
    
    /**
     * Get column configuration for the datatable
     */
    @AuraEnabled(cacheable=true)
    public static List<Map<String, Object>> getColumnConfig(String ucvGen2Config) {
        UCV_Gen1_Config__mdt config = UCV_Gen2_Tabs_Helper.getConfig(ucvGen2Config);
        List<UCV_Gen1_ColumnConfig__mdt> columnConfigs = UCV_Gen2_Tabs_Helper.getColumns(ucvGen2Config);
        
        String objectName = config.Object_API_Name__c;
        List<Map<String, Object>> columns = new List<Map<String, Object>>();
        
        for (UCV_Gen1_ColumnConfig__mdt col : columnConfigs) {
            String field = col.FieldAPIName__c;
            
            // Handle RecordType lookup
            if (field == 'RecordTypeId') {
                field = 'RecordType.Name';
            }
            
            // Detect field type dynamically
            String columnType = detectFieldType(objectName, field);
            
            Map<String, Object> column = new Map<String, Object>{
                'label' => col.Label,
                'fieldName' => field,
                'sortable' => true,
                'type' => columnType
            };
            
            // Override type for fields formatted in Apex
            if (columnType == 'date' || columnType == 'date-local' || columnType == 'currency') {
                column.put('type', 'text');
            }
            
            // Handle links
            if (col.Is_Link__c != null && col.Is_Link__c) {
                column.put('type', 'url');
                column.put('fieldName', field + '_Link');
                column.put('typeAttributes', new Map<String, Object>{
                    'label' => new Map<String, Object>{ 'fieldName' => field },
                    'target' => '_self'
                });
            }
            
            columns.add(column);
        }
        
        return columns;
    }
    
    @AuraEnabled(cacheable=true)
    public static String getCardTitle(String ucvGen2Config) {
        UCV_Gen1_Config__mdt config = UCV_Gen2_Tabs_Helper.getConfig(ucvGen2Config);
        return config.Title__c;
    }
    
    @AuraEnabled(cacheable=true)
    public static String getNoDataMessage(String ucvGen2Config) {
        UCV_Gen1_Config__mdt config = UCV_Gen2_Tabs_Helper.getConfig(ucvGen2Config);
        String message = config.No_Data_Message__c;
        return String.isNotBlank(message) ? message : 'No records were found.';
    }
    
    @AuraEnabled(cacheable=true)
    public static Integer getPageSize(String ucvGen2Config) {
        // Returns default page size of 20
        // Could be extended to read from metadata if needed
        return 20;
    }
    
    /**
     * Get all tab configurations sorted by Tab_Order__c
     * Delegates to Helper for data access
     */
    @AuraEnabled(cacheable=true)
    public static List<UCV_Gen2_Tabs_Helper.TabConfig> getAllTabConfigs() {
        return UCV_Gen2_Tabs_Helper.getAllTabConfigs();
    }
    
    // ================= PRIVATE HELPER METHODS =================
    
    private static Set<String> parseCommaSeparatedValues(String input) {
        if (String.isBlank(input)) return new Set<String>();
        Set<String> values = new Set<String>();
        for (String val : input.split(',')) {
            values.add(val.trim());
        }
        return values;
    }
    
    private static Set<String> buildFieldSet(String objectName, List<UCV_Gen1_ColumnConfig__mdt> columns) {
        Set<String> fieldNames = new Set<String>{'Id'};
        
        // Add Name field for objects that have it (Case doesn't have Name)
        if (objectName != 'Case') {
            fieldNames.add('Name');
        }
        
        // Add CurrencyIsoCode if multi-currency is enabled
        if (objectName != 'Case') { // Case doesn't have currency
            fieldNames.add('CurrencyIsoCode');
        } else {
            // For Case, always include CaseNumber
            fieldNames.add('CaseNumber');
        }
        
        for (UCV_Gen1_ColumnConfig__mdt col : columns) {
            String fieldName = col.FieldAPIName__c;
            
            if (fieldName == 'RecordTypeId') {
                fieldNames.add('RecordType.Name');
            } else if (fieldName == 'Name' && objectName == 'Case') {
                // Case doesn't have Name field, use CaseNumber instead
                fieldNames.add('CaseNumber');
            } else if (fieldName.contains('__r.') || fieldName.contains('.')) {
                // Handle lookup relationships (both custom and standard)
                // Custom: Contract_Number__r.Name
                // Standard: Account.Name, Contact.Email
                fieldNames.add(fieldName);
                // Also add the ID field for linking
                if (col.Is_Link__c && String.isNotBlank(col.Link_Field_API_Name__c)) {
                    fieldNames.add(col.Link_Field_API_Name__c);
                }
            } else if (fieldName == 'OwnerId') {
                fieldNames.add('Owner.Name');
                fieldNames.add('OwnerId');
            } else if (fieldName == 'Owner.Name') {
                // Handle Owner.Name directly (used in metadata)
                fieldNames.add('Owner.Name');
                fieldNames.add('OwnerId');
                // Also add link field if configured
                if (col.Is_Link__c && String.isNotBlank(col.Link_Field_API_Name__c)) {
                    fieldNames.add(col.Link_Field_API_Name__c);
                }
            } else {
                fieldNames.add(fieldName);
            }
        }
        
        return fieldNames;
    }
    
    private static String getDefaultSortField(List<UCV_Gen1_ColumnConfig__mdt> columns) {
        for (UCV_Gen1_ColumnConfig__mdt col : columns) {
            if (col.Use_as_Default_Sort__c) {
                return col.FieldAPIName__c == 'RecordTypeId' ? 'RecordType.Name' : col.FieldAPIName__c;
            }
        }
        return null;
    }
    
    private static String detectFieldType(String objectName, String fieldName) {
        if (fieldName == 'RecordType.Name' || fieldName.contains('__r.')) {
            return 'text';
        }
        
        Schema.SObjectType objType = Schema.getGlobalDescribe().get(objectName);
        if (objType == null) return 'text';
        
        Map<String, Schema.SObjectField> fieldMap = objType.getDescribe().fields.getMap();
        if (!fieldMap.containsKey(fieldName)) return 'text';
        
        Schema.DisplayType displayType = fieldMap.get(fieldName).getDescribe().getType();
        
        switch on displayType {
            when CURRENCY { return 'currency'; }
            when DATE { return 'date'; }
            when DATETIME { return 'date-local'; }
            when PERCENT { return 'percent'; }
            when DOUBLE, INTEGER { return 'number'; }
            when BOOLEAN { return 'boolean'; }
            when else { return 'text'; }
        }
    }
    
    private static Set<Id> getVisibleRecordIds(String objectName, List<SObject> records) {
        if (records.isEmpty()) return new Set<Id>();
        
        Set<Id> recordIds = new Map<Id, SObject>(records).keySet();
        // objectName comes from metadata (trusted source) and is validated by Schema.getGlobalDescribe()
        // This query intentionally uses WITH USER_MODE to check record visibility
        String soql = 'SELECT Id FROM ' + objectName + ' WHERE Id IN :recordIds WITH USER_MODE';
        
        return new Map<Id, SObject>(Database.query(soql)).keySet(); // NOPMD
    }
    
    private static List<RecordWrapper> wrapRecords(
        List<SObject> records,
        List<UCV_Gen1_ColumnConfig__mdt> columns,
        String objectName,
        Set<Id> visibleIds
    ) {
        List<RecordWrapper> output = new List<RecordWrapper>();
        Schema.SObjectType objType = Schema.getGlobalDescribe().get(objectName);
        Map<String, Schema.SObjectField> fields = objType.getDescribe().fields.getMap();
        
        // Cache field types ONCE before looping through records (performance optimization)
        Map<String, String> fieldTypeCache = new Map<String, String>();
        for (UCV_Gen1_ColumnConfig__mdt col : columns) {
            String fieldName = col.FieldAPIName__c;
            if (!fieldName.contains('.') && fieldName != 'RecordTypeId') {
                fieldTypeCache.put(fieldName, detectFieldType(objectName, fieldName));
            }
        }
        
        for (SObject rec : records) {
            RecordWrapper w = new RecordWrapper();
            w.Id = (Id) rec.get('Id');
            // Case doesn't have Name field, use CaseNumber instead
            if (objectName == 'Case') {
                w.Name = (String) rec.get('CaseNumber');
            } else {
                w.Name = (String) rec.get('Name');
            }
            w.recordLink = '/lightning/r/' + objectName + '/' + w.Id + '/view';
            w.hasAccess = visibleIds.contains(w.Id);
            
            Map<String, Object> fMap = new Map<String, Object>();
            fMap.put('Id', w.Id);
            fMap.put('Name', w.Name);
            fMap.put('recordLink', w.recordLink);
            
            // Add CurrencyIsoCode if available (not all objects have it)
            try {
                Object currencyVal = rec.get('CurrencyIsoCode');
                if (currencyVal != null) {
                    fMap.put('CurrencyIsoCode', currencyVal);
                }
            } catch (Exception e) {
                // Object doesn't have CurrencyIsoCode field
            }
            
            for (UCV_Gen1_ColumnConfig__mdt col : columns) {
                String fieldName = col.FieldAPIName__c;
                Object value = null;
                
                System.debug('Processing column: ' + fieldName + ' for object: ' + objectName);
                
                // Handle RecordType
                if (fieldName == 'RecordTypeId') {
                    value = rec.getSObject('RecordType')?.get('Name');
                    fMap.put('RecordType.Name', value);
                }
                // Handle nested lookup relationships like Account__r.RecordType.Name
                else if (fieldName.contains('.') && fieldName.split('\\.').size() > 2) {
                    List<String> parts = fieldName.split('\\.');
                    SObject current = rec;
                    // Navigate through the relationship chain
                    for (Integer i = 0; i < parts.size() - 1 && current != null; i++) {
                        current = current.getSObject(parts[i]);
                    }
                    value = current != null ? current.get(parts[parts.size() - 1]) : null;
                    
                    // Apply transformation for Account RecordType
                    if (fieldName == 'Account__r.RecordType.Name' && value != null) {
                        value = UCV_Gen2_Tabs_Helper.getRecordTypeDisplayLabel('Account', (String) value);
                    }
                    
                    fMap.put(fieldName, value);
                }
                // Handle lookup relationships (both custom and standard)
                else if (fieldName.contains('.') && fieldName != 'Owner.Name') {
                    // Custom: Contract_Number__r.Name
                    // Standard: Account.Name, Contact.Email
                    List<String> parts = fieldName.split('\\.');
                    SObject parent = rec.getSObject(parts[0]);
                    value = parent != null ? parent.get(parts[1]) : null;
                    fMap.put(fieldName, value);
                    
                    // Add link if configured
                    if (col.Is_Link__c && String.isNotBlank(col.Link_Field_API_Name__c)) {
                        Id linkId = (Id) rec.get(col.Link_Field_API_Name__c);
                        if (linkId != null) {
                            String linkObjectName = String.valueOf(linkId.getSObjectType());
                            fMap.put(fieldName + '_Link', '/lightning/r/' + linkObjectName + '/' + linkId + '/view');
                        }
                    }
                }
                // Handle OwnerId
                else if (fieldName == 'OwnerId') {
                    value = rec.getSObject('Owner')?.get('Name');
                    fMap.put('Owner.Name', value);
                    
                    // Add link if configured
                    if (col.Is_Link__c && String.isNotBlank(col.Link_Field_API_Name__c)) {
                        Id linkId = (Id) rec.get(col.Link_Field_API_Name__c);
                        if (linkId != null) {
                            String linkObjectName = String.valueOf(linkId.getSObjectType());
                            fMap.put('Owner.Name_Link', '/lightning/r/' + linkObjectName + '/' + linkId + '/view');
                        }
                    }
                }
                // Handle Owner.Name directly (from metadata)
                else if (fieldName == 'Owner.Name') {
                    System.debug('Processing Owner.Name field');
                    value = rec.getSObject('Owner')?.get('Name');
                    System.debug('Owner.Name value: ' + value);
                    fMap.put('Owner.Name', value);
                    
                    // Add link if configured
                    if (col.Is_Link__c && String.isNotBlank(col.Link_Field_API_Name__c)) {
                        System.debug('Adding link for Owner.Name with link field: ' + col.Link_Field_API_Name__c);
                        Id linkId = (Id) rec.get(col.Link_Field_API_Name__c);
                        System.debug('Link ID: ' + linkId);
                        if (linkId != null) {
                            String linkObjectName = String.valueOf(linkId.getSObjectType());
                            String linkUrl = '/lightning/r/' + linkObjectName + '/' + linkId + '/view';
                            fMap.put('Owner.Name_Link', linkUrl);
                            System.debug('Created link: ' + linkUrl);
                        }
                    }
                }
                // Handle CaseNumber for Case objects (needs special handling since it's also used as Name)
                else if (fieldName == 'CaseNumber' && objectName == 'Case') {
                    value = rec.get('CaseNumber');
                    fMap.put('CaseNumber', value);
                    System.debug('CaseNumber value: ' + value + ', added to fMap');
                    // Add link if configured
                    if (col.Is_Link__c) {
                        fMap.put('CaseNumber_Link', w.recordLink);
                    }
                }
                // Standard field
                else if (fieldName != 'Id' && fieldName != 'Name') {
                    value = rec.get(fieldName);
                    
                    // Get cached field type for formatting
                    String fieldType = fieldTypeCache.get(fieldName);
                    
                    // Format currency fields in Apex
                    if (fieldType == 'currency' && value != null) {
                        Decimal decimalValue = (Decimal) value;
                        String currencyCode = 'USD'; // Default
                        
                        // Try to get CurrencyIsoCode (not all objects have it)
                        try {
                            Object currencyIso = rec.get('CurrencyIsoCode');
                            if (currencyIso != null) {
                                currencyCode = (String) currencyIso;
                            }
                        } catch (Exception e) {
                            // Object doesn't have CurrencyIsoCode - use default
                        }
                        
                        // Format with 2 decimal places
                        Decimal rounded = decimalValue.setScale(2, System.RoundingMode.HALF_UP);
                        String formattedNumber = rounded.format();
                        
                        // Ensure .00 is always shown
                        if (!formattedNumber.contains('.')) {
                            formattedNumber += '.00';
                        } else if (formattedNumber.indexOf('.') == formattedNumber.length() - 2) {
                            formattedNumber += '0';
                        }
                        
                        value = currencyCode + ' ' + formattedNumber;
                    }
                    // Format date fields in Apex (prevents timezone issues)
                    else if (fieldType == 'date' && value != null) {
                        Date dateValue = (Date) value;
                        // Format as MM/DD/YYYY (US format)
                        value = String.valueOf(dateValue.month()).leftPad(2, '0') + '/' + 
                               String.valueOf(dateValue.day()).leftPad(2, '0') + '/' + 
                               dateValue.year();
                    }
                    // Format datetime fields in Apex (shows user's local time)
                    else if (fieldType == 'date-local' && value != null) {
                        DateTime dateTimeValue = (DateTime) value;
                        // Format as MM/DD/YYYY HH:MM AM/PM
                        value = dateTimeValue.format('MM/dd/yyyy hh:mm a');
                    }
                    
                    // Apply masking if configured
                    if (col.Mask_Type__c != null && col.Mask_Type__c != 'None' && value != null) {
                        value = maskValue(String.valueOf(value), col.Mask_Type__c);
                    }
                    
                    // Apply HTML stripping for rich text fields (like Comments__c)
                    if (value != null && value instanceof String) {
                        String stringValue = (String) value;
                        
                        // Strip HTML tags if the field contains HTML (rich text)
                        if (stringValue.contains('<') && stringValue.contains('>')) {
                            value = UCV_Gen2_Tabs_Helper.stripHtmlTags(stringValue);
                        }
                    }
                    
                    // Check field security
                    Boolean enforce = col.Enforce_Field_Security__c;
                    if (!enforce || (w.hasAccess && fields.containsKey(fieldName) && 
                        fields.get(fieldName).getDescribe().isAccessible())) {
                        fMap.put(fieldName, value);
                    } else {
                        fMap.put(fieldName, null);
                    }
                }
                
                // Add link for Name if configured
                if (fieldName == 'Name' && col.Is_Link__c) {
                    fMap.put('Name_Link', w.recordLink);
                }
            }
            
            w.fieldValues = fMap;
            output.add(w);
        }
        
        return output;
    }
    
    private static String maskValue(String value, String maskType) {
        if (String.isBlank(value)) return value;
        
        switch on maskType {
            when 'Email' {
                if (value.contains('@')) {
                    List<String> parts = value.split('@');
                    return parts[0].substring(0, 1) + '***@' + parts[1];
                }
                return value;
            }
            when 'Phone' {
                // Keep last 4 digits
                Integer len = value.length();
                if (len <= 4) return value;
                return value.substring(0, len - 4).replaceAll('[0-9]', '*') + value.substring(len - 4);
            }
            when 'SSN' {
                // Show last 4
                Integer len = value.length();
                if (len <= 4) return value;
                return '***-**-' + value.substring(len - 4);
            }
            when 'Last4' {
                // Generic last 4
                Integer len = value.length();
                if (len <= 4) return value;
                return '****' + value.substring(len - 4);
            }
            when else {
                return value;
            }
        }
    }
}