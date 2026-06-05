/**
* @author  CAT FI Perficient
* @date    18 April 2023
* @group
*
* @description
* This controller is used for getting/updating various debug flags
* @log
* =======================================================================================
* Date            Developer                               Description
* =======================================================================================
* 18 April 2023     CAT FI Perficient(Sean Begna)          Initial Creation
*/
public with sharing class GC_DebugUtilitiesController {
    private static final String NAME = 'JS_Setting';
    private static final String LABEL = 'ConsoleLog';
    private static final String FIELD = 'Disabled__c';

	@AuraEnabled
    public static Boolean getConsoleLogStatus() {
		JS_Setting__mdt jsSetting = JS_Setting__mdt.getInstance(LABEL);
		if (jsSetting != null) {
			return jsSetting.Disabled__c;
		}
		return false;
    }

	@AuraEnabled
    public static void updateConsoleLogStatus(Boolean isDisabled) {
        Metadata.CustomMetadata customMetadata = new Metadata.CustomMetadata();
        customMetadata.fullName = NAME + '.' + LABEL;
        customMetadata.label = LABEL;
        Metadata.CustomMetadataValue customField = new Metadata.CustomMetadataValue();
        customField.field = FIELD;
        customField.value = isDisabled;
        customMetadata.values.add(customField);
       	Metadata.DeployContainer container = new Metadata.DeployContainer();
        container.addMetadata(customMetadata);
        MetadataServiceCallback callback = new MetadataServiceCallback();
        Id jobId = Test.isRunningTest() ? null : Metadata.Operations.enqueueDeployment(container, callback);
        System.debug('Deployment ID: '+ jobId);
    }

    public class MetadataServiceCallback implements Metadata.DeployCallback {
        public void handleResult(
            Metadata.DeployResult result,
            Metadata.DeployCallbackContext context
        ) {
            if (result.status == Metadata.DeployStatus.Succeeded) {
                System.debug('success: ' + result);
            } else {
                // Deployment was not successful
                System.debug('failed: ' + result.errorMessage);
            }
        }
    }
}