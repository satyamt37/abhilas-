({
    init : function(component, event, helper) {
        var device = $A.get("$Browser.formFactor");
		if (device == "PHONE"){ 
            component.set("v.target", "_parent"); 
        }
		else {
            component.set("v.target", "_blank");
        }
        
        var contractId = _GCUtility.getURLParamValue('contractId');
        var recordId = component.get("v.recordId");
        if(contractId){
            component.set("v.contractId", contractId);
        }
        else{
            component.set("v.contractId", recordId);
            contractId = recordId;
        }
        
        var pathPrefix;
        var action = component.get("c.getPathPrefix");
        action.setCallback(this, function(response){
            var state = response.getState();
            if(state == 'SUCCESS') {
                pathPrefix = response.getReturnValue();
                pathPrefix = pathPrefix.replace('/s','');
                console.log('getPathPrefix: '+response.getReturnValue());
            }
        });
        $A.enqueueAction(action);
        
        var action = component.get('c.getCountrySettings');
        action.setParams({contractId : contractId});
        action.setCallback(this, function(actionResult) {
            var returnValue = actionResult.getReturnValue();
            if (returnValue != null) {
                var curCode = returnValue.currencyIsoCode;
                var results = returnValue.country;

                component.set("v.countrySetting", results);
                 if (results.GC_CEA_PayHistoryView__c){
                    component.set("v.isOffSystem", false);
                    //rmeda INC0792530. Receiving URL No longer exists error. So added /apex to the begining of URL. All visualforce page should start with /apex/ page name otherwise salesforce cannot recognize it.

                    var urlRelatedReceiptsNoRR = encodeURI(pathPrefix + "/apex/GP_RelatedReceiptsNoRR?renderAs=PDF&contractId=" + contractId + '&type=pdf');
                    component.set("v.pdfURL", urlRelatedReceiptsNoRR); // Added for user Story #11084
                    //component.set("v.pdfURL", "../apex/GP_RelatedReceiptsNoRR?renderAs=PDF&contractId=" + contractId  + '&type=pdf');
                    component.set('v.Columns', [
                        //{label:$A.get("$Label.c.GC_ReceiptNumber"), fieldName:'receiptNumberx', type:'string', sortable: true, cellAttributes: { alignment: 'left' }},
                        {label:$A.get("$Label.c.GP_Date_Due"), fieldName: 'dueDatex', type: 'date', typeAttributes: { timeZone: "GMT"}, sortable: true},
                        {label:$A.get("$Label.c.GP_Receipt_Date"), fieldName:'receiptDatex', type:'date', typeAttributes: { timeZone: "GMT"}, sortable: true, cellAttributes: { alignment: 'left' }},
                        {label:$A.get("$Label.c.GP_Payment_Method"), fieldName:'paymentMethodx', type:'string', sortable: true},
                        {label:$A.get("$Label.c.GP_Applied_Amount"), fieldName:'appliedAmountx', type:'currency', typeAttributes: { currencyCode: curCode, currencyDisplayAs : "code"}, sortable: true},
                        {label:$A.get("$Label.c.GP_Item"), fieldName:'invoicelinetypex', type:'string', sortable: true, cellAttributes: { alignment: 'left' }}]
                    );
                    component.set('v.defaultSortbyColumn', 'receiptDatex');
                }
                else if(results.GP_ContractView5__c) {
                    
					var urlRelatedreceiptsOffsystm = encodeURI(pathPrefix + "/gp_relatedreceipts_offsystm?renderAs=PDF&contractId=" + contractId + '&type=pdf');
                    component.set("v.isOffSystem", true);
                    component.set("v.pdfURL", urlRelatedreceiptsOffsystm); // Added for user Story #11084
                    //component.set("v.pdfURL", "../gp_relatedreceipts_offsystm?renderAs=PDF&contractId=" + contractId  + '&type=pdf');
                    component.set('v.Columns', [
                        {label:$A.get("$Label.c.GP_Date_Due"), fieldName: 'dueDateBR', type: 'date', typeAttributes: { timeZone: "GMT"}, sortable: true},
                        {label:$A.get("$Label.c.GP_Invoice_Number"), fieldName:'invoicenumberBR', type:'string', sortable: true, cellAttributes: { alignment: 'left' }},
                        {label:$A.get("$Label.c.GP_Date_Received"), fieldName:'daterecievedBR', type:'date', typeAttributes: { timeZone: "GMT"}, sortable: true},
                        {label:$A.get("$Label.c.GP_Amount_Received"), fieldName:'AmountRecievedBR', type:'currency', typeAttributes: { currencyCode: curCode, currencyDisplayAs : "code"}, sortable: true}
                    ]);
                    component.set('v.defaultSortbyColumn', 'daterecievedBR');
                } else if(results.GP_Is_Receipt_date_required__c) {
                    var urlRelatedReceipts = encodeURI(pathPrefix + "/GP_RelatedReceipts?renderAs=PDF&contractId=" + contractId + '&type=pdf');
                    component.set("v.isOffSystem", false);
                    component.set("v.pdfURL", urlRelatedReceipts); // Added for user Story #11084
                    //component.set("v.pdfURL", "../GP_RelatedReceipts?renderAs=PDF&contractId=" + contractId  + '&type=pdf');
                    component.set('v.Columns', [
                        {label:$A.get("$Label.c.GP_Date_Due"), fieldName: 'dueDatex', type: 'date', typeAttributes: { timeZone: "GMT"}, sortable: true},
                        {label:$A.get("$Label.c.GP_Applied_Amount"), fieldName:'appliedAmountx', type:'currency', typeAttributes: { currencyCode: curCode, currencyDisplayAs : "code"}, sortable: true},
                        {label:$A.get("$Label.c.GP_Item"), fieldName:'invoicelinetypex', type:'string', sortable: true, cellAttributes: { alignment: 'left' }}]
                    );
                    component.set('v.defaultSortbyColumn', 'dueDatex');
                } else {
                    component.set("v.isOffSystem", false);
                    //rmeda INC0792530. Receiving URL No longer exists error. So added /apex to the begining of URL. All visualforce page should start with /apex/ page name otherwise salesforce cannot recognize it.

                    var urlRelatedReceiptsNoRR = encodeURI(pathPrefix + "/apex/GP_RelatedReceiptsNoRR?renderAs=PDF&contractId=" + contractId + '&type=pdf');
                    component.set("v.pdfURL", urlRelatedReceiptsNoRR); // Added for user Story #11084
                    //component.set("v.pdfURL", "../apex/GP_RelatedReceiptsNoRR?renderAs=PDF&contractId=" + contractId  + '&type=pdf');
                    component.set('v.Columns', [
                        {label:$A.get("$Label.c.GC_ReceiptNumber"), fieldName:'receiptNumberx', type:'string', sortable: true, cellAttributes: { alignment: 'left' }},
                        {label:$A.get("$Label.c.GP_Date_Due"), fieldName: 'dueDatex', type: 'date', typeAttributes: { timeZone: "GMT"}, sortable: true},
                        {label:$A.get("$Label.c.GP_Receipt_Date"), fieldName:'receiptDatex', type:'date', typeAttributes: { timeZone: "GMT"}, sortable: true, cellAttributes: { alignment: 'left' }},
                        {label:$A.get("$Label.c.GP_Payment_Method"), fieldName:'paymentMethodx', type:'string', sortable: true},
                        {label:$A.get("$Label.c.GP_Applied_Amount"), fieldName:'appliedAmountx', type:'currency', typeAttributes: { currencyCode: curCode, currencyDisplayAs : "code"}, sortable: true},
                        {label:$A.get("$Label.c.GP_Item"), fieldName:'invoicelinetypex', type:'string', sortable: true, cellAttributes: { alignment: 'left' }}]
                    );
                    component.set('v.defaultSortbyColumn', 'receiptDatex');
                }
                helper.getDataContent(component, helper, results.GP_ContractView5__c);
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