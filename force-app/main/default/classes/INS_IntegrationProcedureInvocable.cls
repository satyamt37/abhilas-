/**==================================================================================================
* @name: INS_IntegrationProcedureInvocable
* @author: Toluwani Aina-Badejo
* @date: 22nd August 2025
* @description: Class provides an invocable Apex method to execute OmniStudio Integration Procedures
*               using configurable input parameters and execution options.
*
* Date  Modified   Modified By            Description of the update
  22 Aug 2025      Toluwani Aina-Badejo   Created
=====================================================================================================*/

public with sharing class INS_IntegrationProcedureInvocable {
    
    /**
* @description Invokes an Integration Procedure using the provided input and options, and returns the output.
* 
* @param integrationProcedureInputs - A list of IntegrationProcedureOutput instances containing the Procedure API name, JSON-formatted string representing input parameters, 
*                                     and a JSON-formatted string representing execution options.
* @return List<IntegrationProcedureOutput> - A list of IntegrationProcedureOutput instances containing the serialized result of the Integration Procedure execution.
* @throws IllegalArgumentException - Throws an exception if the input list is null or empty.
*/
    @InvocableMethod(
        label='Integration Procedure'
        description='Invokes an Integration Procedure with input and execution options, and returns the output.'
        category='OmniStudioUtilities'
    )
    public static List<IntegrationProcedureOutput> runIntegrationServiceInvocable(List<IntegrationProcedureInput> integrationProcedureInputs) {
        // Validate to ensure the input list is not null or empty
        if (INS_Utils.isEmpty(integrationProcedureInputs)) {
            throw new IllegalArgumentException('Invalid input details. Please supply all the required details.');
        }
        
        // Extract Integration Procedure details from the first input object
        String ipName = integrationProcedureInputs[0].procedureAPIName;
        String inputJson = integrationProcedureInputs[0].input;
        String optionsJson = integrationProcedureInputs[0].options;
        
        // Deserialize input JSON into a Map if valid
        Map<String, Object> inputMap = new Map<String, Object>();
        if (INS_Utils.isValidJson(inputJson)) {
            inputMap = (Map<String, Object>) JSON.deserializeUntyped(inputJson);
        }
        
        // Create an instance of IntegrationProcedureServiceRunInputRepresentation to store input for the integration procedure execution
        ConnectAPI.IntegrationProcedureServiceRunInputRepresentation apexInput = new ConnectAPI.IntegrationProcedureServiceRunInputRepresentation();
        
        // Serialize input map and add to input list
        String serializedInputMap = JSON.serialize(inputMap);
        List<String> stringList = new List<String>();
        stringList.add(serializedInputMap);
        apexInput.input = stringList;
        
        // Deserialize options JSON into a Map if valid
        Map<String, Object> optionsMap = new Map<String, Object>{'isDebug' => false}; // Default execution options
        if (INS_Utils.isValidJson(optionsJson)) {
            optionsMap = (Map<String, Object>) JSON.deserializeUntyped(optionsJson);
        }
        
        // Create an instance of IntegrationProcedureServiceRunOptionsRepresentation to store options for the Integration Procedure execution
        ConnectAPI.IntegrationProcedureServiceRunOptionsRepresentation options = new ConnectAPI.IntegrationProcedureServiceRunOptionsRepresentation();
        
        // Apply provided options into options representation
        setOptions(options, optionsMap);
        options.shouldSendLegacyResponse = true;  // Set legacy response option
        apexInput.options = options;
        
        // Execute Integration Procedure and capture the output
        ConnectAPI.IntegrationProcedureServiceRunOutputRepresentation output = ConnectAPI.OmniDesignerConnect.integrationProcedureExecute(ipName, apexInput);
        
        // Extract the response from the output
        List<String> responseList = output?.response;
        String currentSerResponse = !INS_Utils.isEmpty(responseList) ? responseList[0] : null;
        
        // Deserialize response into a Map
        Map<String, Object> currentResponseMap =
            String.isNotBlank(currentSerResponse) ? (Map<String, Object>) JSON.deserializeUntyped(currentSerResponse) : new Map<String, Object>();
        
        // Extract the result from the response
        Object ipOutput = currentResponseMap.get('result');
        String serializedResult = JSON.serialize(ipOutput) ?? null;
        
        // Create an instance of IntegrationProcedureOutput to store the result
        IntegrationProcedureOutput result = new IntegrationProcedureOutput();
        result.output = serializedResult;
        
        // Return list containing output if not blank, otherwise return null
        return String.isNotBlank(result.output) ? new List<IntegrationProcedureOutput>{result} : null;
    } // End of runIntegrationServiceInvocable method
    
    /**
* @description Sets various run options for a ConnectAPI IntegrationProcedureServiceRunOptionsRepresentation
*              using key-value pairs from the provided options map.
*
* @param options - The IntegrationProcedureServiceRunOptionsRepresentation object to configure.
* @param optionsMap - A map containing option names as keys and their corresponding values.
*/  
    @TestVisible
    private static void setOptions(ConnectAPI.IntegrationProcedureServiceRunOptionsRepresentation options, Map<String, Object> optionsMap) {
        // Validate input parameters and return early if invalid
        if (options == null || INS_Utils.isEmpty(optionsMap)) {
            return;
        }
        
        // Loop through each entry in the options map
        for (String key : optionsMap.keySet()) {
            // Use a switch statement to match keys to corresponding fields in the options object
            switch on key {
                when 'isDebug' {
                    options.isDebug = (Boolean) optionsMap.get(key);
                }
                when 'chainable' {
                    options.chainable = (Boolean) optionsMap.get(key);
                }
                when 'resetCache' {
                    options.resetCache = (Boolean) optionsMap.get(key);
                }
                when 'ignoreCache' {
                    options.ignoreCache = (Boolean) optionsMap.get(key);
                }
                when 'queueableChainable' {
                    options.queueableChainable = (Boolean) optionsMap.get(key);
                }
                when 'useQueueableApexRemoting' {
                    options.useQueueableApexRemoting = (Boolean) optionsMap.get(key);
                }
                when 'vlcApexResponse' {
                    options.vlcApexResponse = (Boolean) optionsMap.get(key);
                }
                when 'useFuture' {
                    options.useFuture = (Boolean) optionsMap.get(key);
                }
                when 'useQueueable' {
                    options.useQueueable = (Boolean) optionsMap.get(key);
                }
                when 'vlcIPData' {
                    options.vlcIPData = (String) optionsMap.get(key);
                }
                when 'vlcStatus' {
                    options.vlcStatus = (String) optionsMap.get(key);
                }
                when 'vlcMessage' {
                    options.vlcMessage = (String) optionsMap.get(key);
                }
                when else {
                    // Log or handle unsupported option key scenario
                    System.debug(LoggingLevel.WARN, 'Unsupported option key: ' + key);
                }
            }
        }
    } // End of setOptions method
    
    /**
* @description Wrapper class to define the input parameters required for executing an Integration Procedure.
*/  
    public class IntegrationProcedureInput {
        
        // Invocable variable to store the API name of the Integration Procedure to execute in the format 'Type_SubType'
        @InvocableVariable(label='Procedure Name' description='The API name of the Integration Procedure to execute in the format \'Type_SubType\'.' required=true)
        public String procedureAPIName;
        
        // Invocable variable to store a JSON-formatted string representing the input data to be passed to the Integration Procedure
        // Example: {"claimId": "0ZkO20000001OBZKA2"}
        @InvocableVariable(label='Input' description='JSON-formatted string containing input data for the Integration Procedure.')
        public String input;
        
        // Invocable variable to store a JSON-formatted string representing execution options for the Integration Procedure
        // These options control behavior such as caching, debugging, and chaining
        // Example: {"isDebug": true, "resetCache": false, "chainable": false}
        @InvocableVariable(label='Options' description='JSON-formatted string containing execution options for the Integration Procedure.')
        public String options;
    } // End of IntegrationProcedureInput class
    
    /**
* @description Wrapper class to define the output parameters returned after executing an Integration Procedure.
*/  
    public class IntegrationProcedureOutput {
        
        // Invocable variable to store a JSON-formatted string containing the result of the Integration Procedure execution
        @InvocableVariable(label='Output' description='JSON-formatted string containing the result of the Integration Procedure execution.')
        public String output;
    } // End of IntegrationProcedureOutput class
}