/**
 * $Label.c.CP_WU_QuickPay
 * $Label.c.Other_Amount
 *
 * @author  dbacher, salesforce.com
 * @date    12/20/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 12/20/18     dbacher
 */
({
    init: function (component, event, helper) {
        if (!component.get('v.isBuyout')) {
            var browserLanguage = _GCUtility.getBrowserLanguageLocale();

            var currencyCode = component.get('v.currencyCode');
            var totalDue = component.get('v.totalDue');
            var invoiceDetailsColumns = [
                { label: $A.get("$Label.c.GP_Invoice_Line_Type"), fieldName: 'invoiceLineType', type: 'text', sortable: false },
                { label: $A.get("$Label.c.Due_Date"), fieldName: 'dueDate', type: 'date', sortable: false, typeAttributes: { timeZone: "GMT" } },
                { label: $A.get("$Label.c.GP_Total_Due"), fieldName: 'remainingAmount', type: 'currency', fixedWidth: 120, alignment: 'right', sortable: false, typeAttributes: { currencyCode: currencyCode, currencyDisplayAs: 'code' } },


            ];


            component.set('v.invoiceDetailsColumns', invoiceDetailsColumns);
            var totalDueFormatted = parseFloat(totalDue.replace(/\,/g, '')).toLocaleString('en', {
                style: 'currency',
                currency: currencyCode,
                currencyDisplay: 'code',
                minimumFractionDigits: 2
            });

            var payRadioOptions = [
                {
                    'label': $A.get("$Label.c.CP_WU_QuickPay") + " (" + totalDueFormatted + ")",
                    'value': 'totalDue'
                },
                { 'label': $A.get("$Label.c.GP_Open_Billables"), 'value': 'otherAmount' }
            ];
            component.set('v.payRadioOptions', payRadioOptions);
            
            var prRadioOptions = [
                {
                    'label': $A.get("$Label.c.GC_Reduce_Payment"),
                    'value': 'Reduced Payment'
                },
                { 
                    'label': $A.get("$Label.c.GC_Reduce_Term"), 
                    'value': 'Reduced Term'
                }
            ];
            component.set('v.prRadioOptions', prRadioOptions);

            component.set('v.amountToPay', parseFloat(totalDue.replace(/\,/g, '')));
        }

        var action = component.get("c.initSpeedPay");
        action.setParams({
            contractId: component.get("v.contract").Id,
            speedpay: component.get("v.speedpay")
        });

        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var result = response.getReturnValue();
                if (result.isSuccess) {
                    component.set("v.walletOptions", result.walletOptions);
                    component.set("v.speedpay", result.speedpay);
                    component.set("v.allowPR", result.allowPR);
                }
                else {
                    if (result.message) {
                        helper.postToast(component, "error", result.message);
                    }
                }
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                var errorMessage = '';
                if (errors) {
                    for (var i = 0; i < errors.length; i++) {
                        if (errors[i] && errors[i].message) {
                            errorMessage += errors[i].message;
                        }
                    }
                }
                else {
                }

                helper.redirectToExceptionPage(component, errorMessage, "Payoff or Disposed Contract");
            }
            else {
                helper.redirectToExceptionPage(component, null, "Payoff or Disposed Contract");
            }
        });
        $A.enqueueAction(action);

        var dateVal = component.get("v.throughDate");
        if (dateVal) {
            component.set("v.dateClasses", "null-value date-picker datePicker_label value-added");
        }

        var action = component.get("c.isInternalUser");
        action.setCallback(this, function (response) {
            var responsevalue = response.getReturnValue();
            // do any operation needed here
            if (responsevalue) {
                component.set("v.isInternalUser", responsevalue);
            }
        });
        $A.enqueueAction(action);

        var action = component.get("c.getContractinfo");
        action.setParams({
            contractId: component.get("v.contract").Id,
        });

        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var result = response.getReturnValue();
                if (result) {
                    component.set("v.pastDueContracts", result.Account__r.Total_Past_Due_Contracts__c);
                    component.set("v.nextPaymentAmount", result.Next_Payment_Amount__c);
                }
            }
        });
        $A.enqueueAction(action);
        var action = component.get("c.getLocale");
        action.setCallback(this, function (response) {
            var responsevalue = response.getReturnValue();
            if (responsevalue) {
                component.set("v.locale", responsevalue);
            }
        });
        $A.enqueueAction(action);

        var action = component.get("c.getPathPrefix");
        action.setCallback(this, function (response) {
            var responsevalue = response.getReturnValue();
            if (responsevalue) {
                component.set("v.pathPrefix", responsevalue);
            }
        });
        $A.enqueueAction(action);


        var action = component.get("c.getPrincipalReductionFAQ");
        action.setParams({
            userLocal: component.get("v.locale")
        });
        action.setCallback(this, function (response) {
            var responsevalue = response.getReturnValue();
            if (responsevalue) {
                component.set("v.principalReductionFAQ", responsevalue.ContentDocumentId);

            }
        });
        $A.enqueueAction(action);
    },
    

    submitPayment: function (component, event, helper) {
        var allValid = helper.checkValidity(component);
        if (allValid) {
            component.set("v.openAuthorizeDialog", true);
        }
    },

    processPayment: function (component, event, helper) {
        var customerFirstName = component.get("v.customerFirstname");
        var customerLastName = component.get("v.customerLastname");
        var customerEmail = component.get("v.customerEmail");
        
        component.set("v.openAuthorizeDialog", false);

        var allValid = helper.checkValidity(component);

        if (allValid) {
            var totalDue = component.get('v.totalDue');
            var amountToPay = component.get('v.amountToPay');
            var isAdditionalAmountEmpty = $A.util.isEmpty(component.get("v.additionalAmount"));
            var isdescriptionAmountEmpty = $A.util.isEmpty(component.get("v.dataItemsSelected"));
            var isBuyout = $A.util.isEmpty(component.get("v.payoffReason"));
            if ((totalDue == amountToPay) || !(isBuyout)) {
                additionalAmount = 0.0;
                description = '';
            }
            else {
                var additionalAmount = component.find("additionalAmount").get("v.value");
                var description = component.get("v.dataItemsSelected");
            }

          
            var selectedRowsDetail = component.get("v.selectedInvoices");
            

            var action = component.get("c.pay");
            action.setParams({
                contractId: component.get("v.contract").Id,
                throughDateString: component.get("v.throughDate"),
                walletId: component.get("v.selectedWallet"),
                authorized: component.get("v.authorized"),
                paymentAmount: component.get("v.amountToPay"),
                payHistoryItems: component.get("v.payHistoryItems"),
                isBuyout: component.get("v.isBuyout"),
                customerFirstName: component.get("v.customerFirstname"),
                customerLastName: component.get("v.customerLastname"),
                customerEmail: component.get("v.customerEmail"),
                totalAmountToPay: component.get('v.totalDue'),
                additionalAmount: additionalAmount,
                description: description,
                selectedRowsDetail: component.get("v.selectedInvoices"),
                prAmount: component.get("v.prAmount"),
                prReason: component.get("v.prReason")
            });

            component.set("v.serverAction", true);
            action.setCallback(this, function (response) {
                component.set("v.serverAction", false);
                var state = response.getState();
                if (state === "SUCCESS") {
                    var result = response.getReturnValue();
                    if (result.isSuccess) {
                        //helper.postToast(component, "success", result.message);
                        component.find('notifLib').showNotice({
                            "header": $A.get("$Label.c.GC_BuyoffSuccessHeader"),
                            "title": $A.get("$Label.c.GC_BuyoffSuccessTitle"),
                            "message": result.message,
                            "variant": "info",
                            closeCallback: function () {
                                helper.redirectToMakeAPaymentPage(component);
                            }
                        });
                    }
                    else {
                        if (result.message) {
                            helper.postToast(component, "error", result.message);
                        }
                    }
                }
                else if (state === "ERROR") {
                    var errors = response.getError();
                    var errorMessage = '';
                    if (errors) {
                        for (var i = 0; i < errors.length; i++) {
                            if (errors[i] && errors[i].message) {
                                errorMessage += errors[i].message;
                            }
                        }
                    }
                    else {
                    }

                    helper.redirectToExceptionPage(component, errorMessage, "Payoff or Disposed Contract");
                }
                else {
                    helper.redirectToExceptionPage(component, null, "Payoff or Disposed Contract");
                }
            });
            $A.enqueueAction(action);
        }
    },

    payAmountChanged: function (component, event, helper) {
        var changeValue = event.getParam("value");
        var accountPastDueContract = component.get('v.pastDueContracts');
        switch (changeValue) {
            case 'totalDue':
                component.set('v.showOpenItems', false);
                var totalDue = component.get('v.totalDue');
                component.set('v.amountToPay', parseFloat(totalDue.replace(/\,/g, '')));
                component.set('v.checkflag', true);                              
                            
                break;
            case 'otherAmount':
                component.set('v.showOpenItems', true);
                component.set('v.amountToPay', 0);
                //helper.checkRowItems(component, event, helper);
                component.set('v.checkflag', false);
                if (accountPastDueContract != null && accountPastDueContract > 0) {
                    component.set('v.prDisabled', true);   
                }
                break;
        }
    },

    prChanged: function (component, event, helper) {
        var changeValue = event.getParam("value");
        switch (changeValue) {
            case 'Reduced Payment':
                component.set('v.prReason', 'Reduced Payment');
                
                break;
            case 'Reduced Term':
                component.set('v.prReason', 'Reduced Term');
                
                break;
        }
    },

    /* MCF UI: princmr - Check if input field has changed, if so then remove label */
    itemsChange: function (component, event) {
        var target = event.getSource();
        var inputVal = target.get("v.value");
        var auraID = target.get("v.id");

        // princmr - labels are never shown for search fields so no need to run through logic to show/hide labels
        if (auraID != "enter-search") {
            if (inputVal == null || inputVal == '' || inputVal == 'undefined') {
                target.set("v.variant", "label-hidden");
            }
            else {
                target.set("v.variant", "");
            }
        }
        else {
            return;
        }

    },

    paymentDateChanged: function (component, event, helper) {
        var paymentDate = new Date(event.getParam('value'));
        var dueDate = new Date(component.get('v.contract.Oldest_Reportable_Open_Billable_Date__c'));
        var numberOfDaysToAdd = 10;
        dueDate.setDate(dueDate.getDate() + numberOfDaysToAdd);
        component.set('v.isPaymentScheduledLate', paymentDate > dueDate);
        const today = new Date();
        if (paymentDate > today){
            component.set('v.adDisabled', false);
            component.set('v.prDisabled', true);
            component.set('v.prvalue', 0);
        }else{
            component.set('v.adDisabled', true);
            component.set('v.prDisabled', false);
            component.set('v.futurePayValue', 0);
        }
        var target = event.getSource();
        var inputVal = target.get("v.value");
        if (inputVal) {
            $A.util.addClass(target, 'value-added');
        } else {
            if ($A.util.hasClass(target, 'value-added')) {
                $A.util.removeClass(target, 'value-added');
            }
        }
    },

    changeAdditionalAmount: function (component, event, helper) {
        helper.setTotalAmount(component, event, helper);
    },
    onClickofPR: function (component, event, helper) {
        var accountPastDueContract = component.get('v.pastDueContracts');
        if (accountPastDueContract != null && accountPastDueContract > 0) {
            component.set('v.hasPastDueContracts', true);
        }
   },
    changePrincipleReduction: function (component, event, helper) {
        var nextMonthlyPaymentAmount = component.get('v.nextPaymentAmount');
        var correctPRValue = nextMonthlyPaymentAmount * 3;
        var inputValue = parseFloat(event.getSource().get('v.value'));        
        correctPRValue = Math.round(correctPRValue * 100) / 100;
        var correctValueDisplay = $A.localizationService.formatCurrency(correctPRValue);
        if (!isNaN(inputValue)&& inputValue!=0) {
            if (inputValue < correctPRValue) {
                component.set('v.isPRAmoutNotvalid', true);
                component.set('v.errorMsg', $A.get("$Label.c.GC_WU_Principal_Reduction_Info") + ' (' + correctValueDisplay + ')');
                component.set('v.isSubmitPaymentDisabled', true);
            }
            else {
                component.set('v.isPRAmoutNotvalid', false);
                component.set('v.isSubmitPaymentDisabled', false);
            }
        }
        else {
            component.set('v.isPRAmoutNotvalid', false);
            component.set('v.isSubmitPaymentDisabled', false);
        }
        if (!isNaN(inputValue) && inputValue >= correctPRValue) {
            component.set('v.prAmount', inputValue);
            helper.setTotalAmount(component, event, helper);
        }
        else {
            inputValue = 0;
            component.set('v.prAmount', inputValue);
            helper.setTotalAmount(component, event, helper);
        }
        if (parseFloat(event.getSource().get('v.value'))>0 || (parseFloat(event.getSource().get('v.value')) == 0 && component.get('v.futurePayRows').length == 0 && component.get("v.selectedInvoices").length > 0)){
            component.set('v.adDisabled', true);
        	component.set('v.futurePayValue', 0);
        }else{
        	component.set('v.adDisabled', false);    
        } 
    },
    handleRowSelected: function (component, event, helper) {
        var tableIdentifier = event.getParam('tableIdentifier');
        var selectedRows = event.getParam('selectedRows');
        

        var setRows = [];
        var testRows = [];
        for (var i = 0; i < selectedRows.length; i++) {

            setRows.push(selectedRows[i]);

        }
        var today = new Date();
        var targetDate = today.setDate(today.getDate() + 2);
        var totalRows = component.get('v.openItems');
        var futurepayrows = totalRows.filter(e => e.dueDate <= targetDate);
        component.set('v.futurePayRows', futurepayrows);
        component.set('v.adDisabled', true); 
        if (component.get('v.throughDate') > today && ((selectedRows.length > 0 && JSON.stringify(selectedRows) === JSON.stringify(futurepayrows))|| (component.get('v.prAmount') == 0 && futurepayrows.length == 0 && selectedRows.length == 0))) {
            component.set('v.adDisabled', false);               
        }else{
            component.set('v.adDisabled', true); 
            component.set('v.futurePayValue', 0);
        }
        component.set("v.selectedInvoices", setRows);
        var records = component.get("v.selectedInvoices");
        var d = new Date(0);
        for (var i = 0; i < records.length; i++) {

            var month = new Array();
            month[0] = "Jan";
            month[1] = "Feb";
            month[2] = "Mar";
            month[3] = "Apr";
            month[4] = "May";
            month[5] = "Jun";
            month[6] = "Jul";
            month[7] = "Aug";
            month[8] = "Sep";
            month[9] = "Oct";
            month[10] = "Nov";
            month[11] = "Dec";
            var d = new Date(records[i].dueDate);
            var yr = d.getUTCFullYear();
            var mth = month[d.getUTCMonth()];
            var dt = d.getUTCDate();
            var dateDisplay = mth.toString() + " " + dt.toString() + ", " + yr.toString();
            var amount = records[i].remainingAmount;

            testRows.push((records[i].invoiceLineType + ' ' + dateDisplay + ' ' + amount.toFixed(2)));

        }
        var test = JSON.stringify(testRows);
        component.set("v.dataItemsSelected", test);
        if (tableIdentifier == 'invoiceDetails') {
            var totalAmount = selectedRows.flatMap(function (num) { return num.remainingAmount != null ? num.remainingAmount : 0; }).reduce(function (sum, num) { return sum + num; }, 0);
            component.set('v.selectedAmount', totalAmount);
            helper.setTotalAmount(component, event, helper);
        }

    },

    closeDialog: function (component, event, helper) {
        component.set("v.openAuthorizeDialog", false);
    },

    openUrl: function (component, event, helper) {
        var baseUrl = event.currentTarget.dataset.url;
        var contractIdParam = "contractId=" + component.get("v.contract").Id;
        var url = "/" + baseUrl + "?" + contractIdParam;

        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url": url
        });
        urlEvent.fire();
    },
    openForms: function (component, event, helper) {
        var prifix = component.get('v.pathPrefix').replace('/s','');
        var encodedUrl = encodeURI(prifix +"/sfc/servlet.shepherd/document/download/" + component.get('v.principalReductionFAQ') + "?operationContext=S1");
        window.open(encodedUrl);
        },
    
})