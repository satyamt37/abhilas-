({
    doInit : function(component, event, helper) {
        var contractId = _GCUtility.getURLParamValue('contractId');

        if (contractId != null) {
            component.set("v.recordId", contractId);
        }

        helper.getLetterTypes(component, event, helper);
        helper.getLetterList(component, event, helper);
        helper.getFieldLabels(component, event, helper);
        helper.getDealerList(component, event, helper);
        helper.getAgreementInstructionList(component, event, helper);
        helper.getContractTypeList(component, event, helper);

        component.set("v.insuranceColumns", [
            {label: "Name", fieldName: 'Name', type: 'text', sortable: true},
            {label: "Coverage_Type__c", fieldName: 'Coverage_Type__c', type: 'text', sortable: true},
            {label: "Order_Number__c", fieldName: 'Order_Number__c', type: 'text', sortable: true},
            {label: "Insurance_Company__c", fieldName: 'Insurance_Company__c', type: 'text', sortable: true},
            {label: "Expiration_Date__c", fieldName: 'Expiration_Date__c', type: 'text', sortable: true},
        ]);

        component.set("v.assetColumns", [
            {label: "Name", fieldName: 'Name', type: 'text', sortable: true},
            {label: "Equipment_Type__c", fieldName: 'Equipment_Type__c', type: 'text', sortable: true},
            {label: "SerialNumber__c", fieldName: 'SerialNumber__c', type: 'text', sortable: true},
            {label: "Model__c", fieldName: 'Model__c', type: 'text', sortable: true},
        ]);

        component.set("v.letterListColumns", [
            {label: 'Letter Type',
            fieldName: 'link',
            type: 'url',
            typeAttributes: {
            label: { fieldName: 'label' }}},
            {label: "Letter Date", fieldName: 'createDateTime', type: 'date', sortable: true, typeAttributes: {year:'numeric', month:'numeric', day:'numeric', hour:'2-digit', minute:'2-digit', timeZoneName:'short'}},
        ]);
    },
    handleLoad: function(component, event, helper) {

    },
    resetAssetLetter: function(component, event, helper) {
        helper.getSelectedLetter(component, event, helper);
    },
    testAgreementInstruction: function(component, event, helper) {
        var agreementInstruction = component.find("Agreement_Instruction__c").get("v.value");
        if (agreementInstruction === 'Operating Lease') {
            component.set("v.testAgreementInstruction", true);
        } else {
            component.find("Fair_Market_Value__c").set("v.value","");
            component.set("v.testAgreementInstruction", false);
        }
    },
    handleSubmit: function(component, event, helper) {
        helper.handleSubmit(component, event, helper);
    },
    // handleSubmit: function(component, event, helper) {
    //    // helper.handleSubmit(component, event, helper);
    // },
    handleError: function(component, event, helper) {
		//console.log("Unknown error");
        //console.log(event);
    },
    rowSelected: function (component, event, helper) {
        // var object = event.data;
        // var action = event.getParam("action").name;
        var rows = event.getParam("selectedRows")[0];
        var tableIdentifier = event.getParam("tableIdentifier");
        switch (tableIdentifier) {
            case 'assets':
                component.set("v.selectedAssets",rows);
                break;
            case 'insurances':
                component.set("v.selectedInsurances",rows);
        }
    },
    navigateToContract : function(component, event, helper) {
        var contractId = component.get('v.recordId');
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId": contractId
        });
        navEvt.fire();
    },
})