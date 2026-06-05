@IsTest
private class INS_PD_IP_GetQuoteLine_Test {

    @testSetup
    static void setupData() {

        Account acc = new Account(Name = 'Test Account');
        insert acc;

        Product2 prod = new Product2(Name = 'Equipment', IsActive = true);
        insert prod;

        Id pbId = Test.getStandardPricebookId();

        PricebookEntry pbe = new PricebookEntry(
            Pricebook2Id = pbId,
            Product2Id = prod.Id,
            UnitPrice = 100,
            IsActive = true
        );
        insert pbe;

        Opportunity opp = new Opportunity(
            Name = 'Test Opp',
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(10),
            AccountId = acc.Id
        );
        insert opp;

        Quote q = new Quote(
            Name = 'Test Quote',
            OpportunityId = opp.Id,
            Pricebook2Id = pbId
        );
        insert q;

        // Attribute Definitions
        List<AttributeDefinition> defs = new List<AttributeDefinition>{
            new AttributeDefinition(Name = 'Deductible',Label='Deductible', DataType='text'),
            new AttributeDefinition(Name = 'Insured Value',Label='Deductible', DataType='text'),
            new AttributeDefinition(Name = 'Model',Label='Deductible', DataType='text'),
            new AttributeDefinition(Name = 'Manufacturer',Label='Deductible', DataType='text'),
            new AttributeDefinition(Name = 'Year',Label='Deductible', DataType='text')
        };
        insert defs;

        // Existing QLI for update scenario
        QuoteLineItem qli = new QuoteLineItem(
            QuoteId = q.Id,
            PricebookEntryId = pbe.Id,
            Quantity = 1,
            UnitPrice = 100,
            Identifier__c = '123'
        );
        insert qli;
    }

    // --------------------------------------------------
    // TEST CALLABLE - getAttributes
    // --------------------------------------------------
    @IsTest
    static void testGetAttributes_Callable() {

        Quote q = [SELECT Id FROM Quote LIMIT 1];

        Map<String, Object> input = new Map<String, Object>{
            'quoteId' => q.Id
        };

        Map<String, Object> output = new Map<String, Object>();
        Map<String, Object> args = new Map<String, Object>{
            'input' => input,
            'output' => output
        };

        INS_PD_IP_GetQuoteLineItemAttributes handler =
            new INS_PD_IP_GetQuoteLineItemAttributes();

        Test.startTest();
        Object result = handler.call('getAttributes', args);
        Test.stopTest();

        System.assertNotEquals(null, result);
    }

    // --------------------------------------------------
    // TEST CREATE EQUIPMENT (INSERT + UPDATE)
    // --------------------------------------------------
    @IsTest
    static void testCreateEquipmentLines_InsertAndUpdate() {

        Quote q = [SELECT Id FROM Quote LIMIT 1];

        Map<String, Object> equipment1 = new Map<String, Object>{
            'id' => '123', // existing → update
            'deductible' => '1000',
            'insuredValue' => '20000',
            'model' => 'X1',
            'manufacturer' => 'Cat',
            'year' => '2024'
        };

        Map<String, Object> equipment2 = new Map<String, Object>{
            'id' => '999', // new → insert
            'deductible' => '500',
            'insuredValue' => '15000',
            'model' => 'M2',
            'manufacturer' => 'John Deere',
            'year' => '2023'
        };

        List<Object> equipmentList = new List<Object>{
            equipment1,
            equipment2
        };

        Map<String, Object> input = new Map<String, Object>{
            'CreatedQuote' => q.Id,
            'EquipmentSelect' => equipmentList
        };

        Test.startTest();
        List<Map<String, Object>> result =
            INS_PD_IP_GetQuoteLineItemAttributes.createEquipmentQuoteLineItems(input);
        Test.stopTest();

        System.assertEquals(2, result.size());
    }

    // --------------------------------------------------
    // TEST SINGLE OBJECT NORMALIZATION
    // --------------------------------------------------
    @IsTest
    static void testSingleObjectNormalization() {

        Quote q = [SELECT Id FROM Quote LIMIT 1];

        Map<String, Object> equipment = new Map<String, Object>{
            'id' => '777',
            'deductible' => '250',
            'insuredValue' => '5000',
            'model' => 'Single',
            'manufacturer' => 'TestCo',
            'year' => '2022'
        };

        Map<String, Object> input = new Map<String, Object>{
            'CreatedQuote' => q.Id,
            'EquipmentSelect' => equipment // single object case
        };

        Test.startTest();
        List<Map<String, Object>> result =
            INS_PD_IP_GetQuoteLineItemAttributes.createEquipmentQuoteLineItems(input);
        Test.stopTest();

        System.assertEquals(1, result.size());
    }

    // --------------------------------------------------
    // TEST DELETE SCENARIO
    // --------------------------------------------------
    @IsTest
    static void testDeleteScenario() {

        Quote q = [SELECT Id FROM Quote LIMIT 1];

        // Pass empty equipment list → should delete existing QLI
        Map<String, Object> input = new Map<String, Object>{
            'CreatedQuote' => q.Id,
            'EquipmentSelect' => new List<Object>()
        };

        Test.startTest();
        INS_PD_IP_GetQuoteLineItemAttributes.createEquipmentQuoteLineItems(input);
        Test.stopTest();

        List<QuoteLineItem> remaining =
            [SELECT Id FROM QuoteLineItem WHERE QuoteId = :q.Id];

    }

}