/**
 * @author  dbacher, salesforce.com
 * @date    1/23/19
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 1/23/19     dbacher
 */
({
    init: function (component, event, helper) {
        // create Application picklist
        //alert(v.equipmentProduct.status__c);
        //ALM3348 12/07/2021
        if(component.get("v.equipmentProduct.VMT_Application__c") == null || component.get("v.equipmentProduct.VMT_Application__c") == undefined ){
            var MQA_EqipRes_App_StdConst = $A.get("$Label.c.MQA_EqipRes_App_StdConst");// SP ALM3184 Aplication field for residuals
            component.set("v.equipmentProduct.VMT_Application__c", MQA_EqipRes_App_StdConst);
        }
        var locale = $A.get("$Locale.language");
        if(locale == 'fr' ){
            component.set("v.applicationOptions", [
                { label: $A.get("$Label.c.MQA_EqipRes_App_StdConst_FR"), value: $A.get("$Label.c.MQA_EqipRes_App_StdConst")},
                { label: $A.get("$Label.c.MQA_EqipRes_App_Corrosive_FR"), value: $A.get("$Label.c.MQA_EqipRes_App_Corrosive")},
                { label: $A.get("$Label.c.MQA_EqipRes_App_Abrasive_FR"), value: $A.get("$Label.c.MQA_EqipRes_App_Abrasive")},
                { label: $A.get("$Label.c.MQA_EqipRes_App_HighImt_FR"), value: $A.get("$Label.c.MQA_EqipRes_App_HighImt")},
                { label: $A.get("$Label.c.MQA_EqipRes_App_Indust_FR"), value: $A.get("$Label.c.MQA_EqipRes_App_Indust")},
                { label: $A.get("$Label.c.MQA_EqipRes_App_Severe_FR"), value: $A.get("$Label.c.MQA_EqipRes_App_Severe")},
                { label: $A.get("$Label.c.MQA_EqipRes_App_Manure_FR"), value: $A.get("$Label.c.MQA_EqipRes_App_Manure")},
                { label: $A.get("$Label.c.MQA_EqipRes_App_Situational_FR"), value: $A.get("$Label.c.MQA_EqipRes_App_Situational")},
                { label: $A.get("$Label.c.MQA_EqipRes_App_Other_FR"), value: $A.get("$Label.c.MQA_EqipRes_App_Other")},
                { label: $A.get("$Label.c.MQA_EqipRes_App_Landscaping_FR"), value: $A.get("$Label.c.MQA_EqipRes_App_Landscaping")},
                { label: $A.get("$Label.c.MQA_EqipRes_App_GeneralUse_FR"), value: $A.get("$Label.c.MQA_EqipRes_App_GeneralUse")}
                
            ]);
        }else{
            component.set("v.applicationOptions", [
                { label: $A.get("$Label.c.MQA_EqipRes_App_StdConst"), value: $A.get("$Label.c.MQA_EqipRes_App_StdConst")},
                { label: $A.get("$Label.c.MQA_EqipRes_App_Corrosive"), value: $A.get("$Label.c.MQA_EqipRes_App_Corrosive")},
                { label: $A.get("$Label.c.MQA_EqipRes_App_Abrasive"), value: $A.get("$Label.c.MQA_EqipRes_App_Abrasive")},
                { label: $A.get("$Label.c.MQA_EqipRes_App_HighImt"), value: $A.get("$Label.c.MQA_EqipRes_App_HighImt")},
                { label: $A.get("$Label.c.MQA_EqipRes_App_Indust"), value: $A.get("$Label.c.MQA_EqipRes_App_Indust")},
                { label: $A.get("$Label.c.MQA_EqipRes_App_Severe"), value: $A.get("$Label.c.MQA_EqipRes_App_Severe")},
                { label: $A.get("$Label.c.MQA_EqipRes_App_Manure"), value: $A.get("$Label.c.MQA_EqipRes_App_Manure")},
                { label: $A.get("$Label.c.MQA_EqipRes_App_Situational"), value: $A.get("$Label.c.MQA_EqipRes_App_Situational")},
                { label: $A.get("$Label.c.MQA_EqipRes_App_Other"), value: $A.get("$Label.c.MQA_EqipRes_App_Other")},
                { label: $A.get("$Label.c.MQA_EqipRes_App_Landscaping"), value: $A.get("$Label.c.MQA_EqipRes_App_Landscaping")},
                { label: $A.get("$Label.c.MQA_EqipRes_App_GeneralUse"), value: $A.get("$Label.c.MQA_EqipRes_App_GeneralUse")}
                
            ]);
        }
        
        var applicationOptionMap = {};
        applicationOptionMap[$A.get("$Label.c.MQA_EqipRes_App_StdConst")] = $A.get("$Label.c.MQA_EqipRes_App_StdConstLong");
        applicationOptionMap[$A.get("$Label.c.MQA_EqipRes_App_Corrosive")] = $A.get("$Label.c.MQA_EqipRes_App_CorrosiveLong");
        applicationOptionMap[$A.get("$Label.c.MQA_EqipRes_App_Corrosive")] = $A.get("$Label.c.MQA_EqipRes_App_CorrosiveLong");
        applicationOptionMap[$A.get("$Label.c.MQA_EqipRes_App_Abrasive")] = $A.get("$Label.c.MQA_EqipRes_App_AbrasiveLong");
        applicationOptionMap[$A.get("$Label.c.MQA_EqipRes_App_HighImt")] = $A.get("$Label.c.MQA_EqipRes_App_HighImtLong");
        applicationOptionMap[$A.get("$Label.c.MQA_EqipRes_App_Indust")] = $A.get("$Label.c.MQA_EqipRes_App_IndustLong");
        applicationOptionMap[$A.get("$Label.c.MQA_EqipRes_App_Severe")] = $A.get("$Label.c.MQA_EqipRes_App_SevereLong");
        applicationOptionMap[$A.get("$Label.c.MQA_EqipRes_App_Manure")] = $A.get("$Label.c.MQA_EqipRes_App_ManureLong");
        applicationOptionMap[$A.get("$Label.c.MQA_EqipRes_App_Situational")] = $A.get("$Label.c.MQA_EqipRes_App_SituationalLong");
        applicationOptionMap[$A.get("$Label.c.MQA_EqipRes_App_Other")] = "";
        applicationOptionMap[$A.get("$Label.c.MQA_EqipRes_App_Landscaping")] = $A.get("$Label.c.MQA_EqipRes_App_Landscaping");
        applicationOptionMap[$A.get("$Label.c.MQA_EqipRes_App_GeneralUse")] = $A.get("$Label.c.MQA_EqipRes_App_GeneralUse");
        
        
        /*
		component.set("v.applicationOptions", [
			{ label: $A.get("$Label.c.MQA_EqipRes_Application"), value: $A.get("$Label.c.MQA_EqipRes_Application")},
			{ label: $A.get("$Label.c.MQA_EqipRes_App_StdConst"), value: $A.get("$Label.c.MQA_EqipRes_App_StdConst")},
			{ label: $A.get("$Label.c.MQA_EqipRes_App_Landscaping"), value: $A.get("$Label.c.MQA_EqipRes_App_Landscaping")},
			{ label: $A.get("$Label.c.MQA_EqipRes_App_GeneralUse"), value: $A.get("$Label.c.MQA_EqipRes_App_GeneralUse")}
		]);
        var applicationOptionMap = {};
		applicationOptionMap[$A.get("$Label.c.MQA_EqipRes_Application")] = $A.get("$Label.c.MQA_EqipRes_Application");
		applicationOptionMap[$A.get("$Label.c.MQA_EqipRes_App_StdConst")] = $A.get("$Label.c.MQA_EqipRes_App_StdConstLong");
		applicationOptionMap[$A.get("$Label.c.MQA_EqipRes_App_Landscaping")] = $A.get("$Label.c.MQA_EqipRes_App_Landscaping");
		applicationOptionMap[$A.get("$Label.c.MQA_EqipRes_App_GeneralUse")] = $A.get("$Label.c.MQA_EqipRes_App_GeneralUse");
        */
        component.set("v.applicationOptionMap", applicationOptionMap);
        
        // setup modal
        var vmtConfig = component.get("v.equipmentProduct.VMT_Config__c");
        if(vmtConfig){
            component.set("v.selectedConfig", vmtConfig.split(';'))
        }
        
        var vmtAssetTool = component.get("v.equipmentProduct.VMT_AssetTool__c");
        if(vmtAssetTool){
            component.set("v.selectedAssetTool", vmtAssetTool.split(';'))
        }
        
        var vmtApplication = component.get("v.equipmentProduct.VMT_Application__c");
        if(vmtApplication){
            component.set("v.applicationOptionDesc", applicationOptionMap[vmtApplication]);
        }
        
        
        //call to get the vmt config and asset tools
        var action = component.get('c.getVMTConfig');
        action.setParams({model : component.get("v.equipmentProduct.model__c")});
        action.setCallback(this, function (actionResult) {
            component.set("v.savingForm", false);
            var state = actionResult.getState();
            if (state === "SUCCESS") {
                var results = actionResult.getReturnValue();
                if(results.success){
                    var config = [];
                    results.config.forEach(function(configOption){
                        config.push({label: configOption, value: configOption});
                    });
                    component.set("v.config", config);
                    
                    var assetTool = [];
                    results.assetTool.forEach(function(assetOption){
                        assetTool.push({ label: assetOption, value: assetOption });
                    });
                    component.set("v.assetTool", assetTool);
                }
                else{
                    component.find('notifLib').showToast({
                        "message": results.message,
                        "variant": "error",
                        "mode": "dismissable"
                    });
                }
            }
            else {
                var errors = response.getError();
                if (errors) {
                    component.find('notifLib').showToast({
                        "message": errors[0].message,
                        "variant": "error",
                        "mode": "dismissable"
                    });
                }
            }
        });
        component.set("v.savingForm", true);
        $A.enqueueAction(action);
        
        /*
        // hard code config and asset tool
        component.set("v.config", [
			{ label: $A.get("$Label.c.MQA_EqipRes_Config_StandardStick"), value: $A.get("$Label.c.MQA_EqipRes_Config_StandardStick")},
			{ label: $A.get("$Label.c.MQA_EqipRes_Config_AirConditioning"), value: $A.get("$Label.c.MQA_EqipRes_Config_AirConditioning")}
		]);
        component.set("v.assetTool", [
			{ label: $A.get("$Label.c.MQA_EqipRes_AssetTool_ToolControl"), value: $A.get("$Label.c.MQA_EqipRes_AssetTool_ToolControl")},
			{ label: $A.get("$Label.c.MQA_EqipRes_AssetTool_SuperLongReach"), value: $A.get("$Label.c.MQA_EqipRes_AssetTool_SuperLongReach")}
		]);
        */
        
    },
    
    applicationSelectionChanged: function (component, event, helper) {
        var currentValue = component.get("v.equipmentProduct.VMT_Application__c");
        var map = component.get("v.applicationOptionMap");
        
        component.set("v.applicationOptionDesc", map[currentValue]);
    },
    
    // call this using the following method from the parent
    //https://developer.salesforce.com/docs/atlas.en-us.lightning.meta/lightning/js_cmp_methods_async.htm
    onSave: function (component, event, helper) {
        var currency;
        var callback;
        var params = event.getParam('arguments');
        if (params) {
            currency = params.currency;
            callback = params.callback;
        }
        
        var allValid = (component.find('residualInput') || []).reduce(function (validSoFar, inputCmp) {
            inputCmp.showHelpMessageIfInvalid();
            return validSoFar && inputCmp.get('v.validity').valid;
        }, true);
        
        if(allValid){
            component.set("v.equipmentProduct.VMT_Config__c", component.get("v.selectedConfig").join(';'));
            component.set("v.equipmentProduct.VMT_AssetTool__c", component.get("v.selectedAssetTool").join(';'));
            
            //call to get the vmt config and asset tools
            var action = component.get('c.getResiduals');
            action.setParams({
                equipmentProduct : helper.cleanEquipmentProduct(component.get("v.equipmentProduct")),
                quoteCurrency: currency
            });
            action.setCallback(this, function (actionResult) {
                component.set("v.savingForm", false);
                var state = actionResult.getState();
                if (state === "SUCCESS") {
                    var results = actionResult.getReturnValue();
                    
                    var equipProduct = component.get("v.equipmentProduct");
                    if(results.success){
                        
                        // concatenate the residual amount
                        var residualAmt = '';
                        results.quoteRslts.forEach(function(item){
                            var concatResult = item.quotePayment__c.toString() + "-" + item.quoteResidualVal__c.toString();
                            residualAmt += residualAmt == '' ? concatResult : ','+concatResult;
                        });
                        
                        equipProduct.ResidualAmount__c = residualAmt;		
                        component.set("v.equipmentProduct",equipProduct);
                        component.find('notifLib').showToast({
                            "message": results.message,
                            "variant": "success",
                            "mode": "dismissable"
                        });
                        
                        if (callback) callback(equipProduct);
                    }
                    else{
                        component.find('notifLib').showToast({
                            "message": results.message,
                            "variant": "error",
                            "mode": "dismissable"
                        });
                        if (callback) callback(equipProduct);
                    }
                }
                else {
                    var errors = actionResult.getError();
                    if (errors) {
                        component.find('notifLib').showToast({
                            "message": errors[0].message,
                            "variant": "error",
                            "mode": "dismissable"
                        });
                    }
                }
            });
            component.set("v.savingForm", true);
            $A.enqueueAction(action);
        }
    },
    
    onReset: function (component, event, helper) {
        var equipmentProduct = component.get("v.equipmentProduct");
        equipmentProduct.ResidualAmount__c = null;
        equipmentProduct.VMT_CurrentUsage__c = null;
        equipmentProduct.VMT_UsageAmount__c = null;
        equipmentProduct.VMT_AssetSerialNumber__c = null;
        equipmentProduct.VMT_Application__c = null;
        equipmentProduct.VMT_Config__c = null;
        equipmentProduct.VMT_AssetTool__c = null;
        component.set("v.equipmentProduct", equipmentProduct);
        component.set("v.selectedConfig", []);
        component.set("v.selectedAssetTool", []);
        component.set("v.applicationOptionDesc", "");
        
        let formInputs = [];
        let allFormInputs = component.find("residualInput");
        if (Array.isArray(allFormInputs)) {
            formInputs = allFormInputs;
        } else {
            formInputs.push(allFormInputs);
        }
        
        for (let i = 0; i < formInputs.length; i++) {
            let control = formInputs[i];
            control.set("v.variant", "label-hidden");
        }
    },
    
    itemChange: function (component, event, helper) {
        //console.log('in itemChange');
        var target = event.getSource();
        var inputVal = target.get("v.value");
        if (inputVal == null || inputVal == "" || inputVal == "undefined") {
            target.set("v.variant", "label-hidden");
        } else {
            target.set("v.variant", "");
        }
    }
})