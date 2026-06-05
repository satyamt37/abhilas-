({
    afterScriptsLoaded: function (component, event, helper) {
        var paramValue = _GCUtility.getURLParamValue('type');
        var type = paramValue ? paramValue.toLowerCase() : null;
        if (type != null) {
            component.set("v.type", type);
        }

        var contractId = _GCUtility.getURLParamValue('contractId');
        if (contractId != null) {
            component.set("v.recordId", contractId);
        }
        
        helper.getContractData(component, event, helper);
        
        var pathPrefix;
        var action = component.get("c.getPathPrefix");
        action.setCallback(this, function(response){
            var state = response.getState();
            if(state == 'SUCCESS') {
                pathPrefix = response.getReturnValue();
                pathPrefix = pathPrefix.replace('/s','');
                console.log('getPathPrefix: '+response.getReturnValue());
                
                var urlOpenItemDetailsOffsystm = encodeURI(pathPrefix + "/GP_OpenItemDetails_Offsystm?renderAs=PDF&contractId=" + contractId + '&type=pdf');
                var urlOpenItemDetailsLC = encodeURI(pathPrefix + "/GP_OpenItemDetailsLC?renderAs=PDF&contractId=" + contractId + '&type=pdf');
                var urlOpenItemDetails = encodeURI(pathPrefix + "/GP_OpenItemDetails?renderAs=PDF&contractId=" + contractId + '&type=pdf');
                
                switch (type) {
                case "offsystem":
                    component.set("v.isOffSystem", true);
                    component.set("v.pdfUrl", urlOpenItemDetailsOffsystm); // Added for user Story #11084
                    //component.set("v.pdfUrl", "../GP_OpenItemDetails_Offsystm?renderAs=PDF&contractId=" + contractId  + '&type=pdf');
                    break;
                case "lc":
                    component.set("v.isOffSystem", false);
                    component.set("v.pdfUrl", urlOpenItemDetailsLC); // Added for user Story #11084
                    //component.set("v.pdfUrl", "../GP_OpenItemDetailsLC?renderAs=PDF&contractId=" + contractId  + '&type=pdf');
                    break;
                default:
                    component.set("v.isOffSystem", false);
                    component.set("v.pdfUrl", urlOpenItemDetails); // Added for user Story #11084
                    //component.set("v.pdfUrl", "../GP_OpenItemDetails?renderAs=PDF&contractId=" + contractId  + '&type=pdf');
            	}
            }
        });
        $A.enqueueAction(action);
                
                
         var action = component.get('c.getCountrySettings');
        action.setParams({contractId : contractId});

        action.setCallback(this, function(actionResult) {
            var results = actionResult.getReturnValue();
            if (results != null) {
                var currencyIsoCode = results.currencyIsoCode;

                switch (type) {
                    case "offsystem":
                        component.set("v.columns", [
                            {
                                label: $A.get("$Label.c.GP_Date_Due"),
                                fieldName: 'dueDate',
                                type: 'date', typeAttributes: { timeZone: "GMT"},
                                sortable: true
                            },
                            {
                                label: $A.get("$Label.c.GP_Invoice_Number"),
                                fieldName: 'invoiceNumber',
                                type: 'text',
                                sortable: true
                            },
                            {
                                label: $A.get("$Label.c.GP_Invoice_Amount"),
                                fieldName: 'invoiceAmount',
                                type: 'currency', typeAttributes: { currencyCode: currencyIsoCode, currencyDisplayAs : "code"},
                                sortable: true
                            },
                        ]);
                        break;
                    case "lc":
                        component.set("v.columns", [
                            {
                                label: $A.get("$Label.c.GP_Date_Due"),
                                fieldName: 'dueDate',
                                type: 'date', typeAttributes: { timeZone: "GMT"},
                                sortable: true
                            },
                            {
                                label: $A.get("$Label.c.GP_Total_Due"),
                                fieldName: 'totalDueAmount',
                                type: 'currency', typeAttributes: { currencyCode: currencyIsoCode, currencyDisplayAs : "code"},
                                sortable: true
                            },
                            {
                                label: $A.get("$Label.c.GP_Invoice_Line_Type"),
                                fieldName: 'invoiceLineType',
                                type: 'text',
                                sortable: true
                            },
                            {
                                label: $A.get("$Label.c.GP_Applied"),
                                fieldName: 'lineAmountApplied',
                                type: 'currency', typeAttributes: { currencyCode: currencyIsoCode, currencyDisplayAs : "code"},
                                sortable: true
                            },
                            {
                                label: $A.get("$Label.c.GP_Remaining"),
                                fieldName: 'remainingAmount',
                                type: 'currency', typeAttributes: { currencyCode: currencyIsoCode, currencyDisplayAs : "code"},
                                sortable: true
                            },
                        ]);
                        break;
                    default:
                        component.set("v.columns", [
                            {
                                label: $A.get("$Label.c.GP_Date_Due"),
                                fieldName: 'dueDate',
                                type: 'date', typeAttributes: { timeZone: "GMT"},
                                sortable: true
                            },
                            {
                                label: $A.get("$Label.c.GP_Line_Amount"),
                                fieldName: 'lineAmount',
                                type: 'currency', typeAttributes: { currencyCode: currencyIsoCode, currencyDisplayAs : "code"},
                                sortable: true
                            },
                            {
                                label: $A.get("$Label.c.GP_Line_Tax"),
                                fieldName: 'lineTaxAmount',
                                type: 'currency', typeAttributes: { currencyCode: currencyIsoCode, currencyDisplayAs : "code"},
                                sortable: true
                            },
                            {
                                label: $A.get("$Label.c.GP_Total_Due"),
                                fieldName: 'totalDueAmount',
                                type: 'currency', typeAttributes: { currencyCode: currencyIsoCode, currencyDisplayAs : "code"},
                                sortable: true
                            },
                            {
                                label: $A.get("$Label.c.GP_Invoice_Line_Type"),
                                fieldName: 'invoiceLineType',
                                type: 'text',
                                sortable: true
                            },
                            {
                                label: $A.get("$Label.c.GP_Applied"),
                                fieldName: 'lineAmountApplied', typeAttributes: { currencyCode: currencyIsoCode, currencyDisplayAs : "code"},
                                type: 'currency',
                                sortable: true
                            },
                            {
                                label: $A.get("$Label.c.GP_Remaining"),
                                fieldName: 'remainingAmount',
                                type: 'currency', typeAttributes: { currencyCode: currencyIsoCode, currencyDisplayAs : "code"},
                                sortable: true
                            },
                        ]);
                        break;
                }
            }
            helper.getItemData(component, event, helper);
            //helper.getOpenItemVerbiage(component, event, helper);
        
            var currentUserCountry = results.country.Country_Code__c;
            helper.getIsTH(component, currentUserCountry);
        });
        $A.enqueueAction(action);   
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