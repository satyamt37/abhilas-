/**
 * @author  dbacher, salesforce.com
 * @date    1/28/19
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 1/28/19     dbacher
 */
({
	cleanEquipmentProduct: function (equipment){
		var cleanEquipment = {
			sobjectType: "TA_Products__c",
			family__c: equipment.family__c,
			model__c: equipment.model__c,
			productId__c: equipment.productId__c,
			quantity__c: equipment.quantity__c,
			ResidualAmount__c: equipment.ResidualAmount__c,
			salePrice__c: equipment.salePrice__c,
			status__c: equipment.status__c,
			VMT_Application__c: equipment.VMT_Application__c,
			VMT_AssetSerialNumber__c: equipment.VMT_AssetSerialNumber__c,
			VMT_AssetTool__c: equipment.VMT_AssetTool__c,
			VMT_AssetVinNumber__c: equipment.VMT_AssetVinNumber__c,
			VMT_Config__c: equipment.VMT_Config__c,
			VMT_CurrentUsage__c: equipment.VMT_CurrentUsage__c,
			VMT_ResidualAmt_Terms__c: equipment.VMT_ResidualAmt_Terms__c,
			VMT_UsageAmount__c: equipment.VMT_UsageAmount__c,
			year__c: equipment.year__c
		};

		return cleanEquipment;
	}
})