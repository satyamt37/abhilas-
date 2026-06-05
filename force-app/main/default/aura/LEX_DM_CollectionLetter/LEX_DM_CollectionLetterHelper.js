({
    getLetterTypes: function (component, event, helper) {
        var getLetterTypes = component.get('c.getLetterTypes');
        var contractId = component.get('v.recordId');
        getLetterTypes.setParams({contractId: contractId});
        getLetterTypes.setCallback(this, function(result) {
            var value = result.getReturnValue();
            component.set('v.letterTypes',value);
        });
        $A.enqueueAction(getLetterTypes);
    },
    getSelectedLetter: function (component, event, helper) {
        var getSelectedLetter = component.get('c.getSelectedLetter');
        var selectedLetterType = component.get('v.selectedLetterType');
        var contractId = component.get('v.recordId');
        component.set('v.contractLetter', {'sobjectType': 'Contract_Letter__c'});

        getSelectedLetter.setParams({selectedLetterType: selectedLetterType, contractId: contractId});
        getSelectedLetter.setCallback(this, function(result) {
            var value = result.getReturnValue();
            if (value.isSuccess) {
                component.set('v.letterTypeData',value.refClass);
                component.set('v.insurances',value.insurances);
                component.set('v.assets',value.assets);
            } else {
                helper.showError(value.message);
            }
        });
        $A.enqueueAction(getSelectedLetter);
    },
    getDealerAddressList: function (component, event, helper) {
        //get contract type picklist
        var getDealerAddressList = component.get('c.getDealerAddressList');
        getDealerAddressList.setCallback(this, function(result) {
            var results = result.getReturnValue();
            component.set('v.dealerAddressList',results);
        });
        $A.enqueueAction(getDealerAddressList);
    },
    getContractTypeList: function (component, event, helper) {
        //get contract type picklist
        var getContractTypeList = component.get('c.getContractTypeList');
        getContractTypeList.setCallback(this, function(result) {
            var results = result.getReturnValue();
            component.set('v.contractTypeList',results);
        });
        $A.enqueueAction(getContractTypeList);
    },
    getAgreementInstructionList: function (component, event, helper) {
        //get agreement instruction picklist
        var getAgreementInstructionList = component.get('c.getAgreementInstructionList');
        getAgreementInstructionList.setCallback(this, function(result) {
            var results = result.getReturnValue();
            component.set('v.agreementInstructionList',results);
        });
        $A.enqueueAction(getAgreementInstructionList);
    },
    getDealerList: function (component, event, helper) {
        //get dealer picklist
        var getDealerList = component.get('c.getDealerList');
        getDealerList.setCallback(this, function(result) {
            var results = result.getReturnValue();
            component.set('v.dealerList',results);
        });
        $A.enqueueAction(getDealerList);
    },
    getFieldLabels: function (component, event, helper) {
        //get field labels
        var getFieldLabels = component.get('c.getFieldLabels');
        getFieldLabels.setCallback(this, function(actionResult) {
            var results = actionResult.getReturnValue();
            component.set('v.fieldLabels',results);
        });
        $A.enqueueAction(getFieldLabels);
    },

    handleSubmit: function(component, event, helper) {
        //event.preventDefault();
        var inputFields = component.find("recordForm").find({ instancesOf : "lightning:input" });
        var allValid = (inputFields || []).reduce(function (validSoFar, inputCmp) {
            inputCmp.showHelpMessageIfInvalid();
            return validSoFar && inputCmp.get('v.validity').valid;
        }, true);

        var selectFields = component.find("recordForm").find({ instancesOf : "lightning:select" });
        var selectValid = (selectFields || []).reduce(function (validSoFar, inputCmp) {
            inputCmp.showHelpMessageIfInvalid();
            return validSoFar && inputCmp.get("v.validity").valid;
        }, true);
        var selectedLetterType = component.get('v.selectedLetterType');
        var npa = component.get('v.contractLetter.New_Payment_Amount__c');
        var ntd = component.get('v.contractLetter.New_Termination_Date__c');
        
            //console.log('npa = ' + npa);
        
            //console.log('ntd = ' + ntd);
        

        if(selectedLetterType == 'US - Principal Reduction Letters - OEBS'){
            if(npa!= null  && ntd!=null)
            {
                helper.showError($A.get("$Label.c.Onemustbenull"));
                return false;
            }
            if ((npa=== undefined && ntd=== undefined) || (npa == '' && ntd == null)){
                helper.showError($A.get("$Label.c.Onemustbenull"));
                return false;
            }
            
        }
        if (allValid && selectValid) {
            component.set('v.savingForm', true);

            var generateLetter = component.get('c.generateLetter');
            // var letter = event.getParam("fields");
            var letter = component.get('v.contractLetter');
            var selectedLetterType = component.get('v.selectedLetterType');
            var selectedAssets = component.get('v.selectedAssets');
            var selectedLInsurances = component.get('v.selectedInsurances');
            var contractId = component.get('v.recordId');

            generateLetter.setParams({
                contractLetter: letter,
                contractId: contractId,
                selectedLetterType: selectedLetterType,
                selectedAssetList: selectedAssets,
                selectedInsuranceList: selectedLInsurances
            });
            generateLetter.setCallback(this, function (result) {
                component.set('v.savingForm', false);
                var value = result.getReturnValue();
                if (value.isSuccess) {
                    helper.resetLetter(component, event, helper);
                    // $A.get('e.force:refreshView').fire();
                }
            });

            $A.enqueueAction(generateLetter);
        }
    },
    getLetterList: function(component, event, helper) {
        var getLetterList = component.get('c.getLetterList');
        var contractId = component.get('v.recordId');

        getLetterList.setParams({contractId: contractId});
        getLetterList.setCallback(this, function (result) {
            var value = result.getReturnValue();
            component.set('v.letterList', value);
        });
        $A.enqueueAction(getLetterList);
    },
    resetLetter: function(component, event, helper) {
        component.set('v.selectedLetterType', "");
        component.set('v.letterTypeData', {});
        component.set('v.contractLetter', {'sobjectType': 'Contract_Letter__c'});
        helper.getLetterList(component, event, helper);
    },
    showError: function(message){
        var resultsToast = $A.get("e.force:showToast");
        resultsToast.setParams({
            "type": "Error",
            "mode": "sticky",
            "title": "",
            "message": message
        });
        resultsToast.fire();
    },
})