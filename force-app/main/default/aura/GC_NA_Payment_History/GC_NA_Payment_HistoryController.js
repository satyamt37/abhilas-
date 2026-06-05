({
    init : function(component, event, helper) {
        var contractId = _GCUtility.getURLParamValue('contractId');
        var recordId = component.get("v.recordId");
        if(contractId){
            component.set("v.contractId", contractId);
        }
        else{
            component.set("v.contractId", recordId);
            contractId = recordId;
        }
        var action = component.get('c.getCountrySettings');
        action.setParams({contractId : contractId});
        action.setCallback(this, function(actionResult) {
            var returnValue = actionResult.getReturnValue();
            if (returnValue != null) {
                var curCode = returnValue.currencyIsoCode;
                var results = returnValue.country;

                component.set("v.countrySetting", results);

				component.set("v.isOffSystem", true);
				component.set("v.pdfURL", "/CP_PayHistory?renderAs=PDF&contractId=" + contractId + '&type=pdf');
				component.set('v.Columns', [
					{label:$A.get("$Label.c.Check_Memo"), fieldName:'checkNumberX', type:'string', sortable: true, cellAttributes: { alignment: 'left' }},
					{label:$A.get("$Label.c.GP_Date_Due"), fieldName: 'dueDateX', type: 'date', typeAttributes: { timeZone: "GMT"}, sortable: true},
					{label:$A.get("$Label.c.GP_Date_Received"), fieldName:'dateReceivedX', type:'date', typeAttributes: { timeZone: "GMT"}, sortable: true},
					{label:$A.get("$Label.c.GP_Amount_Received"), fieldName:'paymentAmountX', type:'currency', typeAttributes: { currencyCode: curCode, currencyDisplayAs : "code"}, sortable: true}
				]);
				component.set('v.defaultSortbyColumn', 'dateReceivedX');

                helper.getDataContent(component, helper);
            }
        });
        $A.enqueueAction(action);

        var getContractDetails = component.get("c.getContractDetails");
        getContractDetails.setParams({cId: component.get("v.contractId")});
        getContractDetails.setCallback(this, function(actionResult) {
            var results = actionResult.getReturnValue();
            if (results != null) {
                component.set("v.contract", results);
                component.set("v.currency", results.CurrencyIsoCode);
            }
        });
        $A.enqueueAction(getContractDetails);
    },
    setStartDate: function (component, event, helper) {
        var startDate = event.getParam("startDate");
        component.set("v.dataStartDate", startDate);
    },
    setEndDate: function (component, event, helper) {
        var endDate = event.getParam("endDate");
        component.set("v.dataEndDate", endDate);
    },
    filterData: function (component, event, helper) {
        helper.filterData(component, event, helper);
    }
})