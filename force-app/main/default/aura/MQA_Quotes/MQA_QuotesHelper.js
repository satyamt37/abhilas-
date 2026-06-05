({
    getDataContent : function(component, event, helper) {
        var action = component.get('c.searchQuotes');
        action.setParams({
            accountId: component.get('v.recordId')
        });
        action.setCallback(this, function(response) {
            component.set('v.IsLoading', false);
            var state = response.getState();
            if (state === "SUCCESS") {
                var returnValue = response.getReturnValue();
                component.set('v.activeTableData', returnValue.activeQuoteList);
                component.set('v.inactiveTableData', returnValue.closedQuoteList);
                component.set('v.Data', component.get('v.activeTableData'));
                 component.set('v.showState', returnValue.show_state);
            }
        });
        component.set('v.IsLoading', true);
        $A.enqueueAction(action);
    },
    
    setColumns: function (component, event, helper) {
        var active = component.get("v.isActive");
        var recordId = component.get('v.recordId');
        var curCode = component.get("v.currencyCode");
        
        //console.log("curCode: " + curCode);
        
        var columns = [];
        columns.push({label:$A.get("$Label.c.MQA_QuoteName"), fieldName:"quoteName", type:"text", sortable: true});
        //SP - ALM3288
        columns.push({label:$A.get("$Label.c.MQA_QuoteID"), fieldName:"quoteNumber", type:"text", sortable: true});
        if ((recordId == null || recordId === '')) {
            var companyFieldName = active ? 'companyName' : 'customerName';
            
            if(active) {
                columns.push({
                    label: $A.get("$Label.c.AccountName"), type: 'button', sortable: true, fieldName: companyFieldName,
                    typeAttributes: {
                        label: {fieldName: companyFieldName},
                        name: 'viewRecord',
                        title: {fieldName: companyFieldName},
                        disabled: false,
                        value: {fieldName: companyFieldName},
                        variant: 'base'
                    }
                });
            }
            else{
                columns.push({label:$A.get("$Label.c.AccountName"), fieldName: companyFieldName, type:'text', sortable: true});
            }
        }
        //date format
        columns.push({label:$A.get("$Label.c.MQA_CreationDate"), fieldName:'createdDate', type:'date', typeAttributes: { timeZone: "GMT"}, sortable: true});
        columns.push({label:$A.get("$Label.c.MQA_CreatedBy"), fieldName:'createdBy', type:'text', sortable: true});
        columns.push({label:$A.get("$Label.c.MQA_TotalPrice"), fieldName:'amount', type:'currency',
                      typeAttributes: { currencyCode: curCode , currencyDisplayAs : "code"}, sortable: true,cellAttributes: { alignment: 'right' }});
        columns.push({label:$A.get("$Label.c.MQA_TransactionNum"), fieldName:'transactionId', type:'Text', sortable: false});
        columns.push({label:$A.get("$Label.c.MQA_ProcessingStatus"), fieldName:'transactionStatus', type:'Text', sortable: false});
        
        if (active) {
            // bind row actions
            var actions = helper.getRowActions.bind(helper, component);
            columns.push({type: 'action', typeAttributes: {rowActions: actions}});
        }
        component.set('v.Columns', columns);
    },
    
    setSection: function(component, event, helper) {
        var section = component.get("v.activeLink");
        
        var data = component.get(section == 'active' ? 'v.activeTableData' : 'v.inactiveTableData');
        helper.setColumns(component, event, helper);
        component.set("v.Data",data)
    },
    
    getRowActions: function(cmp, row, doneCallback) {
        var actions = [];
        var quoteLetterAction = {
            'label': $A.get("$Label.c.MQA_Send_Quote_Letter"),
            'name': 'send_quote_letter'
        };
        var editAction = {
            'label': $A.get("$Label.c.MQA_EditQuote"),
            'name': 'edit'
        };
        //US12852
        var viewQuoteAction = {
            'label': $A.get("$Label.c.View_Quote_Summary"),
            'name': 'ViewQuoteSummary'
        };
        var finalQuoteAction = {
            'label': $A.get("$Label.c.MQA_Final_Quote"),
            'name': 'final_quote'
        };
        var showcsFunc= cmp.get('v.showcsFunc');
        
        if (row.transactionId) {
            //   quoteLetterAction['disabled'] = true;
            editAction['disabled'] = true;
            finalQuoteAction['disabled'] = true;
        }
        
        if (row.quoteType == "Final") {
            editAction['disabled'] = true;
            finalQuoteAction['disabled'] = true;
        }
        if(showcsFunc)
        {
            actions.push(finalQuoteAction);
        }
        
        actions.push(editAction);
        actions.push(viewQuoteAction);
        actions.push(quoteLetterAction);
        
        doneCallback(actions);
    },
    
    gotoURL : function (url) {
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url": url
        });
        urlEvent.fire();
    },
    
    showErrorToast: function(component, message){
        component.find('notifLib').showToast({
            "message": message,
            "variant": "error",
            "mode": "dismissable"
        });
    },
    
    //Added by Michael for 7105
    validateAddress: function(component, accId) {
       /* console.log("validateAddress begin");
        console.log("accId: ", accId);
        console.log("component: ", component) */
        var action = component.get('c.getAccountInfo');
        //console.log("action set");
        action.setParams({
            accId: accId
        });
       //console.log("before setCallback");
        action.setCallback(this, function (response) {
            var state = response.getState();            
            if (state === "SUCCESS") {
                var results = response.getReturnValue();    
                var isComplete = (
                    this.validate(results.acc.Name) &&
                    this.validate(results.acc.BillingCountry) &&
                    this.validate(results.acc.BillingStreet) &&
                    this.validate(results.acc.BillingCity) &&
                    this.validate(results.acc.BillingState) &&
                    this.validate(results.acc.BillingPostalCode)
                );
                
                if(isComplete) {
                    component.set('v.showAddressModal', false);
                    this.gotoURL('/mqa-final-quote?id=' + component.get("v.oppId"));
                } else {
                    component.set('v.showAddressModal', true);
                }
            } else {                
                component.find('notifLib').showToast({
                    "message": response.getError().reduce((accumulator, currentValue) => accumulator + currentValue.message),
                    "variant": "error",
                    "mode": "dismissable"
                });
            }
        });
        
        $A.enqueueAction(action);   
    },
    
    validate: function(value){
        return value != null && value != '';
    },
    
})