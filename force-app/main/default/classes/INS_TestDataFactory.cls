/**======================================================================================
* @name: INS_TestDataFactory
* @author: Toluwani Aina-Badejo
* @date: 3rd October 2025
* @description: Centralized factory for building SObjects for tests with
*               predefined defaults, optional insertion, and list creation. 
*
* Usage Notes:
*   // Single record without insert (defaults retrieved from INS_TestDataFactoryDefaults)
*   Account a = (Account) INS_TestDataFactory.createSObject(new Account());
*
*   // Single record with specified defaults provider class and insert
*   Contact c = (Contact) INS_TestDataFactory.createSObject(
*       new Contact(),
*       'INS_TestDataFactoryDefaults.ContactDefaults',
*       true
*   );
*
*   // List of 5 Accounts with automatically applied defaults, without insert
*   SObject[] accounts = INS_TestDataFactory.createSObjectList(new Account(), 5);
*
* Date  Modified   Modified By            Description of the update
  03 Oct 2025      Toluwani Aina-Badejo   Created
=========================================================================================*/

@IsTest
public class INS_TestDataFactory {
    
    // Initialize constants, static, and instance variables
    
    // Map of SObjectType -> preferred "name" field for uniqueness when not autonumber (override defaults)
    private static Map<Schema.SObjectType, Schema.SObjectField> nameFieldOverrideMap = new Map<Schema.SObjectType, Schema.SObjectField>{
        Contact.sObjectType => Contact.LastName,
        Case.sObjectType => Case.CaseNumber // Autonumber; used only to signal no manual increment is required
    };
    
    // Cache of field describes per SObjectType to reduce repeated describe calls
    private static Map<Schema.SObjectType, Map<String, Schema.DescribeFieldResult>> describeCacheMap = 
        new Map<Schema.SObjectType, Map<String, Schema.DescribeFieldResult>>();
    
    /**
* @description Returns (and caches) the field describe map for an SObjectType.
*
* @param sObjType - The SObjectType to inspect and cache describe metadata for.
* @return Map<String, Schema.DescribeFieldResult> - A map of field API names to their DescribeFieldResult.
*/
    private static Map<String, Schema.DescribeFieldResult> getFieldDescribes(Schema.SObjectType sObjType) {
        // Check if the describe map is already cached for this SObjectType
        if (describeCacheMap.containsKey(sObjType)) {
            // If cached, return the existing map
            return describeCacheMap.get(sObjType);
        }
        
        // Initialize a new map to store field describe results
        Map<String, Schema.DescribeFieldResult> fieldDescribeMap = new Map<String, Schema.DescribeFieldResult>();
        
        // Retrieve the field metadata for the SObject
        Map<String, Schema.SObjectField> fieldsMap = sObjType.getDescribe().fields.getMap();
        
        // Loop through each field and add its describe result to the map
        for (String fieldApiName : fieldsMap.keySet()) {
            Schema.DescribeFieldResult fieldDescribe = fieldsMap.get(fieldApiName).getDescribe();
            fieldDescribeMap.put(fieldDescribe.getName(), fieldDescribe);
        }
        
        // Cache the newly populated describe map for future use
        describeCacheMap.put(sObjType, fieldDescribeMap);
        
        // Return the describe map
        return fieldDescribeMap;
    } // End of getFieldDescribes method
    
    /**
* @description Returns the full name of the defaults class for a given SObject.
*              The class name is built using the SObject type and a defaults container class name.
* 
* Example:
* - Account -> INS_TestDataFactoryDefaults.AccountDefaults
* - INS_Rates__c -> INS_TestDataFactoryDefaults.INSRatesDefaults
*
* @param sObj - The SObject to get the defaults class name for.
* @param defaultsContainerClass - The name of the container class that holds defaults classes.
* @return String - The full name of the defaults class.
*/
    private static String getDefaultsClassName(SObject sObj, String defaultsContainerClass) {
        // Get the SObject type name (e.g., Account, INS_Rates__c)
        String objectName = String.valueOf(sObj.getSObjectType());
        
        // Construct the default class name
        // Remove '__c' or '__C' suffix from custom object names
        // Remove all underscores (including namespace separators '__')
        // Append 'Defaults' to form the class name
        // Example: 'INS_Rates__c' -> 'INSRatesDefaults'
        String defaultClassName = objectName.replaceAll('__(c|C)$|__|_', '') + 'Defaults';
        
        // Combine with defaults container class name if provided
        return String.isNotBlank(defaultsContainerClass) ? defaultsContainerClass + '.' + defaultClassName : defaultClassName;
    } // End of getDefaultsClassName method
    
    /**
* @description Creates an SObject and applies default values using a matching defaults class, if available.
*              No DML operations are performed.
*
* @param sObj - The SObject to populate with default values.
* @return SObject - The SObject with default values applied (if a matching defaults class exists).
*/
    public static SObject createSObject(SObject sObj) {
        // Construct the full name of the defaults class using the object name 
        // and defaults container class name, i.e., 'INS_TestDataFactoryDefaults'
        String defaultClassName = getDefaultsClassName(sObj, 'INS_TestDataFactoryDefaults');
        
        // If the defaults class exists, use it to apply default values
        if (Type.forName(defaultClassName) != null) {
            return createSObject(sObj, defaultClassName);
        }
        
        // If no defaults class is found, return the original SObject
        return sObj;
    } // End of createSObject method
    
    /**
* @description Creates an SObject using default values and optionally inserts it.
*
* @param sObj - The SObject to populate with default values.
* @param doInsert - A flag indicating whether to perform an insert operation on the SObject.
* @return SObject - The populated (and optionally inserted) SObject.
*/
    public static SObject createSObject(SObject sObj, Boolean doInsert) {
        // Call method to apply default values
        SObject newSObject = createSObject(sObj);
        
        // Insert the SObject if requested
        if (doInsert) {
            insert newSObject;
        }
        
        // Return the populated SObject (optionally inserted based on the doInsert flag)
        return newSObject;
    } // End of createSObject method
    
    /**
* @description Creates an SObject using a specific defaults provider class.
*              No DML operations are performed.
*
* @param sObj - The SObject to populate with default values.
* @param defaultClassName - The full name of the class that provides default values
*                           and implements the FieldDefaults interface.
*                           Example: 'INS_TestDataFactoryDefaults.AccountDefaults'.
* @return SObject - The SObject with default values applied.
* @throws TestFactoryException - Throws an exception if the specified defaults provider class is not found.
*/
    public static SObject createSObject(SObject sObj, String defaultClassName) {
        // Get the Type corresponding to the class name
        Type t = Type.forName(defaultClassName);
        
        // Check if the class was found
        if (t == null) {
            // If not, throw a custom exception indicating the class is invalid or doesn't exist
            throw new TestFactoryException('Invalid defaults class: ' + defaultClassName);
        }
        
        // Create an instance of the defaults provider class
        // This class must implement the FieldDefaults interface
        FieldDefaults defaults = (FieldDefaults) t.newInstance();
        
        // Apply default values to fields that are not already set
        addFieldDefaults(sObj, defaults.getFieldDefaults());
        
        // Return the SObject, with defaults applied if available
        return sObj;
    } // End of createSObject method
    
    /**
* @description Creates an SObject using a specific defaults provider class and optionally inserts it.
*
* @param sObj - The SObject to populate with default values.
* @param defaultClassName - The full name of the class that provides default values
*                           and implements the FieldDefaults interface.
*                           Example: 'INS_TestDataFactoryDefaults.AccountDefaults'.
* @param doInsert - A flag indicating whether to perform an insert operation on the SObject.
* @return SObject - The populated (and optionally inserted) SObject.
*/
    public static SObject createSObject(SObject sObj, String defaultClassName, Boolean doInsert) {
        // Call method to apply default values using the specified defaults provider class
        SObject newSObject = createSObject(sObj, defaultClassName);
        
        // Insert the SObject if requested
        if (doInsert) {
            insert newSObject;
        }
        
        // Return the populated SObject (optionally inserted based on the doInsert flag)
        return newSObject;
    } // End of createSObject method
    
    /**
* @description Create a list of SObjects using default values.
*              No DML operations are performed.
*
* @param sObj - The SObject to populate with default values.
* @param numberOfSObjects - The number of SObjects to create.
* @return SObject[] - A list of populated SObjects.
*/
    public static SObject[] createSObjectList(SObject sObj, Integer numberOfSObjects) {
        // Call method to create a list of SObjects (with null defaults provider class name)
        return createSObjectList(sObj, numberOfSObjects, (String) null);
    } // End of createSObjectList method
    
    /**
* @description Create a list of SObjects using default values and optionally inserts them.
*
* @param sObj - The SObject to populate with default values.
* @param numberOfSObjects - The number of SObjects to create.
* @param doInsert - A flag indicating whether to perform an insert operation on the list of SObjects.
* @return SObject[] - A list of populated (and optionally inserted) SObjects.
*/
    public static SObject[] createSObjectList(SObject sObj, Integer numberOfSObjects, Boolean doInsert) {
        // Call method to create a list of SObjects (with null defaults provider class name)
        SObject[] sObjList = createSObjectList(sObj, numberOfSObjects, (String) null);
        
        // Insert the list of SObjects if requested
        if (doInsert) {
            insert sObjList;
        }
        
        // Return the populated list of SObjects (optionally inserted based on the doInsert flag)
        return sObjList;
    } // End of createSObjectList method
    
    /**
* @description Creates a list of SObjects using a specific defaults provider class and optionally inserts them.
*
* @param sObj - The SObject to populate with default values.
* @param numberOfSObjects - The number of SObjects to create.
* @param defaultClassName - The full name of the class that provides default values
*                           and implements the FieldDefaults interface.
*                           Example: 'INS_TestDataFactoryDefaults.AccountDefaults'.
* @param doInsert - A flag indicating whether to perform an insert operation on the list of SObjects.
* @return SObject[] - A list of populated (and optionally inserted) SObjects.
*/    
    public static SObject[] createSObjectList(SObject sObj, Integer numberOfSObjects, String defaultClassName, Boolean doInsert) {
        // Call method to create a list of SObjects using the specified defaults provider class
        SObject[] sObjList = createSObjectList(sObj, numberOfSObjects, defaultClassName);
        
        // Insert the list of SObjects if requested
        if (doInsert) {
            insert sObjList;
        }
        
        // Return the populated list of SObjects (optionally inserted based on the doInsert flag)
        return sObjList;
    } // End of createSObjectList method
    
    /**
* @description Create a list of SObjects using default values from a defaults provider class (if specified).
*              No DML operations are performed.
*
* @param sObj - The SObject to populate with default values.
* @param numberOfSObjects - The number of SObjects to create.
* @param defaultClassName - Optional name of the defaults provider class.
* @return SObject[] - A list of populated SObjects.
*/
    public static SObject[] createSObjectList(SObject sObj, Integer numberOfSObjects, String defaultClassName) {
        // Initialize a list to hold created SObjects
        SObject[] sObjList = new SObject[]{};
            
        // Create a base SObject with default values (from defaults provider class if specified)
        SObject newSObject = defaultClassName == null ? createSObject(sObj) : createSObject(sObj, defaultClassName);
        
        // Get the SObject type and field describe metadata
        Schema.SObjectType sObjType = sObj.getSObjectType();
        Map<String, Schema.DescribeFieldResult> fieldDescribes = getFieldDescribes(sObjType);
        
        // Find the name field to use (preferred override or the standard 'Name' field)
        String nameFieldApiName = findNameField(sObjType, fieldDescribes);
        
        // Decide whether to increment the name field (skip if it's auto-numbered or missing)
        Boolean shouldIncrementName = false;
        if (String.isNotBlank(nameFieldApiName) && fieldDescribes.containsKey(nameFieldApiName)) {
            shouldIncrementName = !fieldDescribes.get(nameFieldApiName).isAutoNumber();
        }
        
        // Create the requested number of SObjects
        for (Integer i = 0; i < numberOfSObjects; i++) {
            // Clone the base object (shallow clone, preserving field values)
            SObject clone = newSObject.clone(false, true, false, false);
            
            // If applicable, update the name field to make each record unique
            if (shouldIncrementName) {
                Object value = clone.get(nameFieldApiName);
                String currVal = value == null ? '' : String.valueOf(value);
                clone.put(nameFieldApiName, currVal + ' ' + i);
            }
            sObjList.add(clone);
        }
        
        // Return the list of populated SObjects
        return sObjList;
    } // End of createSObjectList method
    
    /**
* @description Finds the most appropriate 'name-like' field for an SObject.
*              Tries a configured override first, then defaults to the standard 'Name' field.
*              Returns null if neither is available.
*
* @param sObjType - The SObject type to inspect.
* @param fieldDescribeMap - A map where the key is the field's API name (String),
*                           and the value is the field’s describe metadata (Schema.DescribeFieldResult).
*
* @return String - The API name of the chosen 'Name' field, or null if no suitable field exists.
*/
    private static String findNameField(Schema.SObjectType sObjType, Map<String, Schema.DescribeFieldResult> fieldDescribeMap) {
        // Check if there's a preferred name field for this SObject type (e.g., Contact.LastName)
        // using the override map
        Schema.SObjectField preferredField = nameFieldOverrideMap.get(sObjType);
        
        // Check if a preferred field was found for this SObject type
        if (preferredField != null) {
            // Convert the field token to its API name (e.g., 'LastName')
            String preferredFieldApiName = String.valueOf(preferredField);
            
            // Use the preferred field if it exists on this SObject
            if (fieldDescribeMap.containsKey(preferredFieldApiName)) {
                return preferredFieldApiName;
            }
        }
        
        // Default to the standard 'Name' field if no preferred field is found
        // and the 'Name' field exists on this SObject
        if (fieldDescribeMap.containsKey('Name')) {
            return 'Name';
        }
        
        // Return null if no suitable name field found
        return null;
    } // End of findNameField method
    
    /**
* @description Applies default values to fields that are not already set on the provided SObject.
*
* @param sObj - The SObject to update.
* @param defaults - A map where the key is the field API name, and the value is the field token. 
*/ 
    private static void addFieldDefaults(SObject sObj, Map<Schema.SObjectField, Object> defaults) {
        // Validate input parameters and return early if invalid
        if (sObj == null || INS_Utils.isEmpty(defaults)) {
            return;
        }
        
        // Get the fields that already have values populated
        Map<String, Object> populated = sObj.getPopulatedFieldsAsMap();
        
        // Loop through each default field
        for (Schema.SObjectField field : defaults.keySet()) {
            // Convert the field token to its API name
            String fieldApiName = String.valueOf(field);
            
            // Only set the default value if the field is not already populated
            if (!populated.containsKey(fieldApiName)) {
                sObj.put(field, defaults.get(field));
            }
        }
    } // End of addFieldDefaults method
    
    /**
* @description Custom exception class used to indicate issues encountered during test data factory operations.
*              i.e., invalid defaults provider class.
*/
    public class TestFactoryException extends Exception {}
    
    /**
* @description Interface for providing default field values for SObjects.
*              All defaults provider classes must implement this interface.
*              Example:
*              public class AccountDefaults implements INS_TestDataFactory.FieldDefaults {
*                  public Map<Schema.SObjectField, Object> getFieldDefaults() {
*                      return new Map<Schema.SObjectField, Object> {
*                          Account.Name => 'Test Account'
*                      };
*                  }
*              }
*/
    public interface FieldDefaults {
        // Returns a map of default field values for an SObject
        Map<Schema.SObjectField, Object> getFieldDefaults();
    }
}