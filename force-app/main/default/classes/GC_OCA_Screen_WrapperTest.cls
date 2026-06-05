@isTest
private class GC_OCA_Screen_WrapperTest {

        // Test setting and getting all @AuraEnabled properties
        @isTest static void testFieldDataProperties() {
            GC_OCA_Screen_Wrapper.FieldData fieldData = new GC_OCA_Screen_Wrapper.FieldData('text','Account__r.name','Business Information'); 
    
            // Setting properties
            fieldData.fieldSequence = 1;
            fieldData.supportedBusniessTypes = 'Type1';
            fieldData.objectApiName = 'Account';
            fieldData.fieldApiName = 'Name';
            fieldData.fieldValue = 'Sample Value';
            fieldData.fieldLabel = 'Sample Label';
            fieldData.placeholderLabel = 'Placeholder';
            fieldData.type = 'String';
            fieldData.isRequired = true;
            fieldData.variant = 'Standard';
            fieldData.sectionHeader = 'Header';
            fieldData.displayTypeInputField = true;
            fieldData.displayTypeHeader = true;
            fieldData.isPicklist = false; // Assuming default false
            fieldData.isFullLengthField = false;
            fieldData.fieldDataType = 'String';
            fieldData.booleanValue = true;
            // Assuming picklistOptions is initialized somewhere within the class or externally
            fieldData.picklistOptions = new List<GC_OCA_Screen_Wrapper.SelectOption>{
                new GC_OCA_Screen_Wrapper.SelectOption('Value1', 'Label1'),
                new GC_OCA_Screen_Wrapper.SelectOption('Value2', 'Label2', true)
            };
    
            // Verifying properties
            System.assertEquals(1, fieldData.fieldSequence);
            System.assertEquals('Type1', fieldData.supportedBusniessTypes);
            System.assertEquals('Account', fieldData.objectApiName);
            System.assertEquals('Name', fieldData.fieldApiName);
            System.assertEquals('Sample Value', fieldData.fieldValue);
            System.assertEquals('Sample Label', fieldData.fieldLabel);
            System.assertEquals('Placeholder', fieldData.placeholderLabel);
            System.assertEquals('String', fieldData.type);
            System.assertEquals(true, fieldData.isRequired);
            System.assertEquals('Standard', fieldData.variant);
            System.assertEquals('Header', fieldData.sectionHeader);
            System.assertEquals(true, fieldData.displayTypeInputField);
            System.assertEquals(true, fieldData.displayTypeHeader);
            System.assertEquals(false, fieldData.isPicklist);
            System.assertEquals(false, fieldData.isFullLengthField);
            System.assertEquals('String', fieldData.fieldDataType);
            System.assertEquals(true, fieldData.booleanValue);
            System.assertEquals(2, fieldData.picklistOptions.size());
            System.assertEquals('Value1', fieldData.picklistOptions[0].value);
            System.assertEquals('Label1', fieldData.picklistOptions[0].label);
            System.assertEquals(true, fieldData.picklistOptions[1].disabled);
        }

        @isTest static void testFieldDataInitialization() {
            // Test FieldData with different field types
            testFieldDataType('RADIO', true, false, false, false);
            testFieldDataType('PHONE', false, true, false, false);
            testFieldDataType('checkbox', false, false, true, false);
            testFieldDataType('text', false, false, false, true); // other type
        }
    
        //method to test FieldData initialization with different field types
        private static void testFieldDataType(String fieldType, Boolean expectedRadio, Boolean expectedPhone, Boolean expectedCheckbox, Boolean expectedOther) {
            String fieldApiName = '';
            GC_OCA_Screen_Wrapper.FieldData fieldData = new GC_OCA_Screen_Wrapper.FieldData(fieldType,fieldApiName,'Business Information');
    
            System.assertEquals(expectedRadio, fieldData.isradio, fieldType + ': isradio does not match expected');
            System.assertEquals(expectedPhone, fieldData.isphone, fieldType + ': isphone does not match expected');
            System.assertEquals(expectedCheckbox, fieldData.isCheckbox, fieldType + ': isCheckbox does not match expected');
            System.assertEquals(expectedOther, fieldData.isOther, fieldType + ': isOther does not match expected');
        }

        @isTest static void testPageDataInitializationAndProperties() {
            // Instantiate PageData
            GC_OCA_Screen_Wrapper.PageData pageData = new GC_OCA_Screen_Wrapper.PageData();
    
            // Verify objects initialized in the constructor are not null
            System.assertNotEquals(null, pageData.ocaDataObj, 'ocaDataObj should be initialized');
            System.assertNotEquals(null, pageData.primaryContact, 'primaryContact should be initialized');
            System.assertNotEquals(null, pageData.primaryOwner, 'primaryOwner should be initialized');
    
            // Set and verify all @AuraEnabled properties
            pageData.screenName = 'Test Screen Name';
            System.assertEquals('Test Screen Name', pageData.screenName, 'screenName was not set correctly');
    
            pageData.Sequence = 42;
            System.assertEquals(42, pageData.Sequence, 'Sequence was not set correctly');
    
            pageData.screenTitle = 'Test Screen Title';
            System.assertEquals('Test Screen Title', pageData.screenTitle, 'screenTitle was not set correctly');
    
            pageData.objectApiName = 'TestObjectApiName';
            System.assertEquals('TestObjectApiName', pageData.objectApiName, 'objectApiName was not set correctly');
    
            pageData.fieldApiName = 'TestFieldApiName';
            System.assertEquals('TestFieldApiName', pageData.fieldApiName, 'fieldApiName was not set correctly');
    
            pageData.fieldValue = 'Test Field Value';
            System.assertEquals('Test Field Value', pageData.fieldValue, 'fieldValue was not set correctly');
    
            pageData.fieldLabel = 'Test Field Label';
            System.assertEquals('Test Field Label', pageData.fieldLabel, 'fieldLabel was not set correctly');
    
            pageData.recordId = 'a01XXXXXXXXXXXXXXX'; // Example Salesforce record ID format
            System.assertEquals('a01XXXXXXXXXXXXXXX', pageData.recordId, 'recordId was not set correctly');

            pageData.fieldDisplayList = new List<GC_OCA_Screen_Wrapper.FieldData>();
            GC_OCA_Screen_Wrapper.FieldData sampleFieldData = new GC_OCA_Screen_Wrapper.FieldData('RADIO','','Business Information');
            pageData.fieldDisplayList.add(sampleFieldData);
            System.assertEquals(true, pageData.fieldDisplayList[0].isradio, 'fieldDisplayList item isradio was not set correctly based on fieldType');
    
            // MockWrapper mockWrapper = new MockWrapper();
            // pageData.ocaWrapper = mockWrapper;
            // System.assertEquals(mockWrapper, pageData.ocaWrapper, 'ocaWrapper property was not set correctly');

            pageData.accountSobj = new Account(Name = 'Test Account');
            System.assertEquals('Test Account', pageData.accountSobj.Name, 'accountSobj.Name was not set correctly');
        }
}