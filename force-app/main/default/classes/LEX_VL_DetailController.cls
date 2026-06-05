/**
 * @author  dbacher, salesforce.com
 * @date    9/11/18
 * @group   
 *
 * @description
 * Summary:      Lightning conversion of VL_DetailController
 * Test Class:   LEX_VL_DetailControllerTest
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 9/11/18      dbacher             US544
 */

public with sharing class LEX_VL_DetailController {

	@AuraEnabled
	public static void updateStatus(Asset__c asset) {
		VL_Api vlApi = new VL_Api();
		system.debug('api test code: ' + vlApi.testResCode);

		asset.Start_Mode__c = asset.Start_Mode__c;
		asset.Tamper_Level__c = asset.Tamper_Level__c;
		asset.Schedule_Command__c = asset.Schedule_Command__c;

		vlApi.objAsset = asset;
		String result = vlApi.getMachineStatus();

		//Transfer the update values to this controller's Asset__c object then update
		asset = vlApi.objAsset;
		if (result == '0') {
			if(Schema.sObjectType.Asset__c.isUpdateable()) update asset;
		}
		else if (result == '403') {
			AuraHandledException e = new AuraHandledException('Error: Bad VL Credentials');
			e.setMessage('Error: Bad VL Credentials');
			throw e;
		}
		else if (result == '404') {
			AuraHandledException e = new AuraHandledException('Error:  VL Asset__c Not Found');
			e.setMessage('Error:  VL Asset__c Not Found');
			throw e;
		}
		else {
			AuraHandledException e = new AuraHandledException(result);
			e.setMessage(result);
			throw e;
		}
	}

	@AuraEnabled
	public static void setStartMode(Asset__c asset, String startMode) {
		Visionlink_History__c vlHistory = new Visionlink_History__c();
		VL_Api vlApi = new VL_Api();
		vlApi.objAsset = asset;

		vlApi.objAsset.Start_Mode__c = startMode;
		String result = vlApi.setStartMode();
		asset = vlApi.objAsset;
		if (result == '0') {
			if(Schema.SObjectType.Asset__c.isUpdateable()) update asset;

			vlHistory = vlApi.prepareHistory('StartMode');
			if(Schema.sObjectType.Visionlink_History__c.isCreateable()) insert vlHistory;
		}
		else {
			AuraHandledException e = new AuraHandledException(result);
			e.setMessage(result);
			throw e;
		}
	}

	@AuraEnabled
	public static void setTamperLevel(Asset__c asset, String tamperLevel) {
		Visionlink_History__c vlHistory = new Visionlink_History__c();
		VL_Api vlApi = new VL_Api();
		vlApi.objAsset = asset;

		vlApi.objAsset.Tamper_Level__c = tamperLevel;
		String result = vlApi.setTamperLevel();
		asset = vlApi.objAsset;
		if (result == '0') {
			if(Schema.SObjectType.Asset__c.isUpdateable()) update asset;

			vlHistory = vlApi.prepareHistory('TamperLevel');
			if(Schema.sObjectType.Visionlink_History__c.isCreateable()) insert vlHistory;
		}
		else {
			AuraHandledException e = new AuraHandledException(result);
			e.setMessage(result);
			throw e;
		}
	}

	//For individual machine scheduling
	@AuraEnabled
	public static void setSchedule(Asset__c asset, String startMode, String scheduleCommand) {
		Visionlink_History__c vlHistory = new Visionlink_History__c();
		VL_Api vlApi = new VL_Api();
		vlApi.objAsset = asset;

		asset.Start_Mode__c = startMode;
		asset.Schedule_Command__c = Datetime.newInstance(long.valueOf(scheduleCommand));

		//Do not allow changing start mode if Tamper Level is Off
		if (asset.Current_Tamper_Level__c == null || asset.Current_Tamper_Level__c == 'Off') {
			AuraHandledException e = new AuraHandledException('Error: Cannot set start mode if Tamper Level is Off.');
			e.setMessage('Error: Cannot set start mode if Tamper Level is Off.');
			throw e;
		}
		else {
			System.debug('Command set to be scheduled');
			asset.Pending_Start_Mode_Status__c = 'Scheduled';

			//Round time
			asset.Schedule_Command__c = VL_Utility.roundScheduleTimes(datetime.now(), asset.Schedule_Command__c);
			if(Schema.sObjectType.Asset__c.isUpdateable()) update asset;

			//Insert history entry
			vlApi.vlSettingText = asset.Start_Mode__c;
			vlApi.objAsset.Pending_Start_Mode_Status__c = 'Scheduled';
			vlApi.objAsset.Schedule_Command__c = asset.Schedule_Command__c;

			vlHistory = vlApi.prepareHistory('StartMode');
			vlHistory.Scheduled__c = true;  //Mark for a scheduled command
			vlHistory.Disable_Schedule_DateTime__c = asset.Schedule_Command__c;
			if(Schema.sObjectType.Visionlink_History__c.isCreateable()) insert vlHistory;
		}
	}

	@AuraEnabled
	public static void cancelSchedule(Asset__c asset) {
		Visionlink_History__c vlHistory = new Visionlink_History__c();
		VL_Api vlApi = new VL_Api();
		vlApi.objAsset = asset;

		asset.Schedule_Command__c = null;
		asset.Pending_Start_Mode_Status__c = null;
		asset.Start_Mode__c = null;
		if(Schema.sObjectType.Asset__c.isUpdateable()) update asset;

		//Insert history entry
		vlHistory = vlApi.prepareHistory('StartMode');
		vlHistory.Command_Value__c = 'Schedule cancelled';
		if(Schema.sObjectType.Visionlink_History__c.isCreateable()) insert vlHistory;
	}

}