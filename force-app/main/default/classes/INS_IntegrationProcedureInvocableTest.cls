/**=================================================================
* @name: INS_IntegrationProcedureInvocableTest
* @author: Toluwani Aina-Badejo
* @date: 22nd August 2025
* @description: Test class for INS_IntegrationProcedureInvocable.
*
* Date  Modified   Modified By            Description of the update
  22 Aug 2025      Toluwani Aina-Badejo   Created
====================================================================*/

@IsTest(SeeAllData=true) // Requires SeeAllData=true because ConnectAPI.OmniDesignerConnect methods need access to real org data and do not support mocking
public with sharing class INS_IntegrationProcedureInvocableTest {
    
    /**
* @description Tests the behavior of the runIntegrationServiceInvocable method in the INS_IntegrationProcedureInvocable class.
*/ 
    @IsTest
    private static void runIntegrationServiceInvocableTest() {
        // Start the test context
        Test.startTest();
        
        // Execute runIntegrationServiceInvocable method test with a null input
        Boolean isExceptionThrown = false;
        List<INS_IntegrationProcedureInvocable.IntegrationProcedureOutput> ipOutputList;
        try {
            ipOutputList = INS_IntegrationProcedureInvocable.runIntegrationServiceInvocable(null);
        } catch (Exception e) {
            // Set flag to true if an exception is caught
            isExceptionThrown = true;
        }
        
        // Perform an assertion to ensure that an exception was thrown for a null input
        Assert.areEqual(true, isExceptionThrown, 'An exception should have been thrown for a null input.');
        
        // Create a new IntegrationProcedureInput instance to store Integration Procedure input details for the runIntegrationServiceInvocable method
        INS_IntegrationProcedureInvocable.IntegrationProcedureInput ipInput = new INS_IntegrationProcedureInvocable.IntegrationProcedureInput();
        
        // Populate the input with valid details
        ipInput.procedureAPIName = 'Insurance_RetrieveClaimDetails';
        ipInput.input = '{"claimId": "000000000000000000"}'; // Invalid Claim ID
        
        // Execute runIntegrationServiceInvocable method with a valid input
        ipOutputList = null;
        ipOutputList = INS_IntegrationProcedureInvocable.runIntegrationServiceInvocable(
            new List<INS_IntegrationProcedureInvocable.IntegrationProcedureInput>{ipInput}
        );
        
        // Perform an assertion to ensure that the Integration Procedure output list returned is not empty for a valid input
        Assert.areEqual(false, ipOutputList.isEmpty(), 'The Integration Procedure output list should not be empty for a valid input.');
        
        // End the test context
        Test.stopTest();
    } // End of runIntegrationServiceInvocableTest method
    
    /**
* @description Tests the behavior of the setOptions method in the INS_IntegrationProcedureInvocable class.
*/ 
    @IsTest
    private static void setOptionsTest() {
        // Start the test context
        Test.startTest();
        
        // Create an instance of IntegrationProcedureServiceRunOptionsRepresentation to hold execution options
        ConnectAPI.IntegrationProcedureServiceRunOptionsRepresentation options = new ConnectAPI.IntegrationProcedureServiceRunOptionsRepresentation();
        
        // Execute setOptions method with a null options map
        INS_IntegrationProcedureInvocable.setOptions(options, null);
        
        // Perform an assertion to ensure that the isDebug flag remains unchanged (null) when a null options map is provided
        Assert.areEqual(null, options.isDebug, 'The isDebug flag should remain unchanged when a null options map is provided.');
                
        // Execute setOptions method with valid inputs
        Map<String, Object> optionsMap = new Map<String, Object>{
            'isDebug' => false,
            'chainable' => false,
            'resetCache' => false,
            'ignoreCache' => false,
            'queueableChainable' => false,
            'useQueueableApexRemoting' => false,
            'vlcApexResponse' => false,
            'useFuture' => false,
            'useQueueable' => false,
            'vlcIPData' => '{"key": "value"}',
            'vlcStatus' => 'Success',
            'vlcMessage' => 'Integration Procedure executed successfully.'
        };
        INS_IntegrationProcedureInvocable.setOptions(options, optionsMap);
        
        // Perform an assertion to ensure that the isDebug flag is correctly set to false based on the provided options map
        Assert.areEqual(false, options.isDebug, 'The isDebug flag should be set to false as specified in the options map.');
        
        // End the test context
        Test.stopTest();
    } // End of setOptionsTest method
}