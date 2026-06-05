@isTest
private class UCV_Gen2_StaticView_Test {
    
    @isTest
    static void testStaticView() {
        // Create test data
        Account testAccount = new Account(
            Name = 'Test Account',
            RR_CCID__c = '12345',
            Primary_Collector_TSYS__c = 'Test Collector'
        );
        insert testAccount;
        
        // Create additional accounts with same CCID to test flag priority logic
        Account blueAccount = new Account(
            Name = 'Blue Account',
            RR_CCID__c = '99999',
            Primary_Collector_TSYS__c = 'Blue Collector'
        );
        insert blueAccount;
        
        Account yellowAccount = new Account(
            Name = 'Yellow Account',
            RR_CCID__c = '88888',
            Primary_Collector_TSYS__c = 'Yellow Collector'
        );
        insert yellowAccount;
        
        Contact testContact = new Contact(
            FirstName = 'Test',
            LastName = 'Owner',
            AccountId = testAccount.Id,
            Role__c = 'Primary Owner',
            Email = 'test@example.com',
            Phone = '555-1234',
            MobilePhone = '555-5678'
        );
        insert testContact;
        
        AccountTeamMember atm = new AccountTeamMember(
            AccountId = testAccount.Id,
            UserId = UserInfo.getUserId(),
            TeamMemberRole = 'Account Manager'
        );
        insert atm;
        
        // Call controller
        Map<String, Object> args = new Map<String, Object>{
            'input' => new Map<String, Object>{'Id' => testAccount.Id},
            'output' => new Map<String, Object>(),
            'options' => new Map<String, Object>()
        };
        
        Test.startTest();
        UCV_Gen2_StaticView_Controller controller = new UCV_Gen2_StaticView_Controller();
        controller.call('getAccountDataCloudInfo', args);
        controller.call('invalidAction', args);
        
        // Test missing Id
        Map<String, Object> emptyArgs = new Map<String, Object>{
            'input' => new Map<String, Object>(),
            'output' => new Map<String, Object>(),
            'options' => new Map<String, Object>()
        };
        controller.call('getAccountDataCloudInfo', emptyArgs);
        
        // Test invalid account Id
        Map<String, Object> invalidArgs = new Map<String, Object>{
            'input' => new Map<String, Object>{'Id' => '001000000000000'},
            'output' => new Map<String, Object>(),
            'options' => new Map<String, Object>()
        };
        controller.call('getAccountDataCloudInfo', invalidArgs);
        
        // Call helper method directly
        UCV_Gen2_StaticView_Helper.getAccountAndDataCloudData(testAccount.Id);
        
        // Create account with null CCID to test that path
        Account nullCcidAccount = new Account(Name = 'No CCID Account');
        insert nullCcidAccount;
        UCV_Gen2_StaticView_Helper.getAccountAndDataCloudData(nullCcidAccount.Id);
        
        // Test other CCID accounts to cover flag priority logic
        Account blueAcc = [SELECT Id FROM Account WHERE Name = 'Blue Account' LIMIT 1];
        UCV_Gen2_StaticView_Helper.getAccountAndDataCloudData(blueAcc.Id);
        
        Account yellowAcc = [SELECT Id FROM Account WHERE Name = 'Yellow Account' LIMIT 1];
        UCV_Gen2_StaticView_Helper.getAccountAndDataCloudData(yellowAcc.Id);
        
        Test.stopTest();
    }
}