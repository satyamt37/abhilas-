public with sharing class UCV_Gen1_Controller {

    public class AccountWrapper {
        @AuraEnabled public Id Id;
        @AuraEnabled public String Name;
        @AuraEnabled public String recordLink;
        @AuraEnabled public Boolean hasAccess;
        @AuraEnabled public Map<String, Object> fieldValues;
    }

    @AuraEnabled(cacheable=true)
    public static Map<String, Object> getPaginatedAccountsByMatchingCCID(
        Id recordId,
        String ucvGen1Config,
        Integer pageSize,
        Integer pageNumber,
        String sortBy,
        String sortDirection,
        Boolean excludeCurrentAccount
    ) {
        // Sanitize ID (SF ensures this already for IDs but we'll check null and object)
        if (recordId == null || recordId.getSObjectType() != Account.SObjectType) {
        throw new AuraHandledException('Invalid or missing Account ID.');
        }

        // Get the CCID value from the current Account record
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

        // Return empty result if CCID is blank
        if (String.isBlank(ccid)) {
            return new Map<String, Object>{
                'records' => new List<AccountWrapper>(),
                'totalCount' => 0
            };
        }

        // Load metadata columns for table config
        List<UCV_Gen1_ColumnConfig__mdt> columns = getColumnMetadata(ucvGen1Config);

        Set<String> fieldNames = new Set<String>{'Id', 'Name', 'Is_Aftermarket_Account__c'};
        String defaultSortField;

        // Determine fields to query and find the default sort field
        for (UCV_Gen1_ColumnConfig__mdt col : columns) {
            String fieldName = col.FieldAPIName__c;

            if (fieldName == 'RecordTypeId') {
                fieldNames.add('RecordType.Name');
                if (col.Use_as_Default_Sort__c) defaultSortField = 'RecordType.Name';
            } else {
                fieldNames.add(fieldName);
                if (col.Use_as_Default_Sort__c) defaultSortField = fieldName;
            }
        }

        // Determine safe sort field and direction
        String safeSortField = String.isNotBlank(sortBy)
            ? sortBy
            : (String.isNotBlank(defaultSortField) ? defaultSortField : 'Name');

        Set<String> validSortFields = new Set<String>{'Name'};
        for (UCV_Gen1_ColumnConfig__mdt col : columns) {
            validSortFields.add(
                col.FieldAPIName__c == 'RecordTypeId'
                ? 'RecordType.Name'
                : col.FieldAPIName__c
            );
        }
        if (!validSortFields.contains(safeSortField)) {
            safeSortField = 'Name';
        }

        String safeSortDir = 'ASC';
        if (String.isNotBlank(sortDirection) && sortDirection.toLowerCase() == 'desc') {
            safeSortDir = 'DESC';
        }

        Integer limitSize = pageSize != null ? pageSize : 10;
        Integer offsetSize = (pageNumber != null ? pageNumber : 0) * limitSize;

        // Query related accounts using helper class
        List<Account> rawAccounts = UCV_Gen1_Helper.queryAccountsSystemModeWithPagination(
            ccid, recordId, fieldNames, safeSortField, safeSortDir, limitSize, offsetSize, excludeCurrentAccount
        );
        Integer totalCount = UCV_Gen1_Helper.countMatchingAccounts(ccid, recordId, excludeCurrentAccount);

        // Prepare display values
        Map<String, String> rtMap = getRecordTypeDisplayMap();
        Set<Id> visible = getVisibleAccountIds(rawAccounts);
        List<AccountWrapper> wrapped = wrapAccounts(rawAccounts, columns, rtMap, visible);

        return new Map<String, Object>{
            'records' => wrapped,
            'totalCount' => totalCount
        };
    }

    @AuraEnabled(cacheable=true)
    public static String getCardTitle(String ucvGen1Config) {
        return [
            SELECT Title__c
            FROM UCV_Gen1_Config__mdt
            WHERE DeveloperName = :ucvGen1Config
            WITH SYSTEM_MODE
            LIMIT 1
        ].Title__c;
    }

    @AuraEnabled(cacheable=true)
    public static String getNoDataMessage(String ucvGen1Config) {
        String message = [
            SELECT No_Data_Message__c
            FROM UCV_Gen1_Config__mdt
            WHERE DeveloperName = :ucvGen1Config
            WITH SYSTEM_MODE
            LIMIT 1
        ].No_Data_Message__c;
        return String.isNotBlank(message) ? message : 'No records were found.';
    }

    @AuraEnabled(cacheable=true)
    public static List<Map<String, Object>> getColumnConfig(String ucvGen1Config) {
        Id configId = [
            SELECT Id FROM UCV_Gen1_Config__mdt WHERE DeveloperName = :ucvGen1Config WITH SYSTEM_MODE LIMIT 1
        ].Id;

        List<UCV_Gen1_ColumnConfig__mdt> columnConfigs = [
            SELECT FieldAPIName__c, Label, Order__c
            FROM UCV_Gen1_ColumnConfig__mdt
            WHERE UCV_Gen1_Parent_Config__c = :configId
            WITH SYSTEM_MODE
            ORDER BY Order__c
        ];

        List<Map<String, Object>> columns = new List<Map<String, Object>>();
        for (UCV_Gen1_ColumnConfig__mdt col : columnConfigs) {
            String field = col.FieldAPIName__c == 'RecordTypeId' ? 'RecordType.Name' : col.FieldAPIName__c;
            Map<String, Object> column = new Map<String, Object>{
                'label' => col.Label,
                'fieldName' => field,
                'sortable' => true
            };

            if (field == 'Name') {
                column.put('type', 'url');
                column.put('fieldName', 'recordLink');
                column.put('typeAttributes', new Map<String, Object>{
                    'label' => new Map<String, Object>{ 'fieldName' => 'Name' },
                    'target' => '_self'
                });
            } else {
                column.put('type', 'text');
            }

            columns.add(column);
        }
        return columns;
    }

    private static List<UCV_Gen1_ColumnConfig__mdt> getColumnMetadata(String configName) {
        Id configId = [
            SELECT Id FROM UCV_Gen1_Config__mdt WHERE DeveloperName = :configName WITH SYSTEM_MODE LIMIT 1
        ].Id;

        return [
            SELECT FieldAPIName__c, Label, Order__c, Enforce_Field_Security__c, Use_as_Default_Sort__c
            FROM UCV_Gen1_ColumnConfig__mdt
            WHERE UCV_Gen1_Parent_Config__c = :configId
            WITH SYSTEM_MODE
            ORDER BY Order__c
        ];
    }

    private static Map<String, String> getRecordTypeDisplayMap() {
        Map<String, String> displayMap = new Map<String, String>();
        for (UCV_Gen1_Transformation__mdt m : [
            SELECT RecordType_Name__c, Display_Label__c
            FROM UCV_Gen1_Transformation__mdt
            WHERE Object_API_Name__c = 'Account'
            WITH SYSTEM_MODE
        ]) {
            displayMap.put(m.RecordType_Name__c, m.Display_Label__c);
        }
        return displayMap;
    }

    private static Set<Id> getVisibleAccountIds(List<Account> records) {
        return new Map<Id, Account>(
            [SELECT Id FROM Account WHERE Id IN :records WITH USER_MODE]
        ).keySet();
    }

    private static String detectFieldType(String fieldName) {
        Map<String, Schema.SObjectField> fields = Schema.SObjectType.Account.fields.getMap();
        if (fields.containsKey(fieldName)) {
            Schema.DisplayType fieldType = fields.get(fieldName).getDescribe().getType();
            if (fieldType == Schema.DisplayType.CURRENCY) {
                return 'currency';
            } else if (fieldType == Schema.DisplayType.DATE) {
                return 'date';
            }
        }
        return 'other';
    }

    private static List<AccountWrapper> wrapAccounts(
        List<Account> accounts,
        List<UCV_Gen1_ColumnConfig__mdt> columns,
        Map<String, String> recordTypeDisplayMap,
        Set<Id> visibleIds
    ) {
        Map<String, Schema.SObjectField> fields = Schema.SObjectType.Account.fields.getMap();
        List<AccountWrapper> output = new List<AccountWrapper>();

        // Cache field types ONCE before looping through records (performance optimization)
        Map<String, String> fieldTypeCache = new Map<String, String>();
        for (UCV_Gen1_ColumnConfig__mdt col : columns) {
            String fieldName = col.FieldAPIName__c;
            if (fieldName != 'RecordTypeId' && fieldName != 'Id' && fieldName != 'Name') {
                fieldTypeCache.put(fieldName, detectFieldType(fieldName));
            }
        }

        for (Account acc : accounts) {
            AccountWrapper w = new AccountWrapper();
            w.Id = acc.Id;
            w.Name = acc.Name;
            w.recordLink = '/lightning/r/Account/' + acc.Id + '/view';
            w.hasAccess = visibleIds.contains(acc.Id);

            Map<String, Object> fMap = new Map<String, Object>();
            
            // Add Name and recordLink to fieldValues for the URL column
            fMap.put('Name', acc.Name);
            fMap.put('recordLink', w.recordLink);
            
            // Add CurrencyIsoCode if available (not all objects have it)
            try {
                Object currencyVal = acc.get('CurrencyIsoCode');
                if (currencyVal != null) {
                    fMap.put('CurrencyIsoCode', currencyVal);
                }
            } catch (Exception e) {
                // Object doesn't have CurrencyIsoCode field - that's okay
            }
            
            for (UCV_Gen1_ColumnConfig__mdt col : columns) {
                String fieldName = col.FieldAPIName__c;

                if (fieldName == 'RecordTypeId') {
                    String rtName;

                    if (acc.Is_Aftermarket_Account__c) {
                        rtName = 'Is Aftermarket';
                    } else {
                        rtName = (String) acc.getSObject('RecordType')?.get('Name');
                    }

                    fMap.put(
                        'RecordType.Name',
                        recordTypeDisplayMap.containsKey(rtName) ? recordTypeDisplayMap.get(rtName) : rtName
                    );
                } else if (fieldName != 'Id' && fieldName != 'Name') {
                    Boolean enforce = col.Enforce_Field_Security__c;
                    Object val = acc.get(fieldName);
                    
                    // Format currency fields in Apex (using cached field type)
                    String fieldType = fieldTypeCache.get(fieldName);
                    if (fieldType == 'currency' && val != null) {
                        Decimal decimalValue = (Decimal) val;
                        String currencyCode = 'USD'; // Default
                        
                        // Try to get CurrencyIsoCode (not all objects have it)
                        try {
                            Object currencyIso = acc.get('CurrencyIsoCode');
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
                        
                        val = currencyCode + ' ' + formattedNumber;
                    }
                    
                    // Format date fields to MM/DD/YYYY
                    if (fieldType == 'date' && val != null) {
                        Date dateValue = (Date) val;
                        val = dateValue.month() + '/' + dateValue.day() + '/' + dateValue.year();
                    }
                    
                    if (!enforce || (w.hasAccess && fields.containsKey(fieldName) &&
                        fields.get(fieldName).getDescribe().isAccessible())) {
                        fMap.put(fieldName, val);
                    } else {
                        fMap.put(fieldName, null);
                    }
                }
            }

            w.fieldValues = fMap;
            output.add(w);
        }

        return output;
    }
}