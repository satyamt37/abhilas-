({
    init: function(component, event, helper) {
        console.log("SendQuoteModal init");
        component.set("v.errorMessage","");
        var initRec = { sobjectType: "Opportunity", Dealer_Email__c: "" };
        component.set("v.records", initRec);
        
        helper.resetValues(component, helper);
        
        // create a one-time use instance of the getContractTypesOptions action in the server-side controller
        var action = component.get("c.getPicklistOptions");
        // Create a callback that is executed after the server-side action returns
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var result = response.getReturnValue();
                component.set("v.languageOptions", result.langOptions);
                component.set("v.selectedLanguage", result.defaultLangauge);
            }
        });
        
        // Add the server-side action to the queue
        $A.enqueueAction(action);
         
        if (component.get("v.opportunityId")) {
            helper.getTheQuote(component, helper);
        }
        
        
       //??? helper.getURL(component, event,helper); 
        
        
    },
    
    sendEmail: function(component, event, helper) {
        try {
            //debugger;
            var pills = component.get('v.pills');
            
            if(pills.length >0){
                component.set("v.errorMessage","");
                var op = component.get("v.op");
                for(let i=0; i<pills.length; i++){
                    
                    if(i==0)
                        op.Contact_Primary_Email__c = pills[i].label;
                    if(i==1)
                        op.Additional_Email1__c = pills[i].label;
                    if(i==2)
                        op.Additional_Email2__c = pills[i].label;
                    if(i==3)
                        op.Additional_Email3__c = pills[i].label;
                }
                var language = component.get("v.selectedLanguage") || "english";
                component.set("v.op", op);
                helper.sendOpportunityEmail(component, helper, language);
            }
            else{
                component.set("v.errorMessage", $A.get("$Label.c.MQA_ContactEmail_Error"));
            }
            
        } catch (ex) {
            //debugger;
            console.log(ex);
        }
    },
    
    showEmailField: function(component, event, helper) {
        if (component.get("v.additionalEmail2")) {
            component.set("v.additionalEmail3", true);
            component.set("v.isDisabled", true);
            exit;
        }
        if (component.get("v.additionalEmail1")) {
            component.set("v.additionalEmail2", true);
            exit;
        }
        if (component.get("v.dealerEmail")) {
            component.set("v.additionalEmail1", true);
            exit;
        }
        component.set("v.dealerEmail", true);
    },
    
    onCancel: function(component, event, helper) {
        helper.goToLink(component);
    },
    
    getQuote: function(component, event, helper) {
        helper.getTheQuote(component, event, helper);
    },
    /*MNB 12/24/20  ***********************/
    removeEmailRow: function(component, event, helper) {
        //var indexPosition = event.target.name;
        var indexPosition = event.getSource().get("v.name");
        console.log("indexPositionrem", indexPosition);
        var existingRecords = component.get("v.records");
        existingRecords.splice(indexPosition, 1);
        component.set("v.records", existingRecords);
    },
    addEmailRow: function(component, event, helper) {
        if (
            !component.get("v.contactPrimaryEmail") ||
            (component.get("v.additionalEmail1Flag") &&
             component.get("v.additionalEmail1") == "") ||
            (component.get("v.additionalEmail2Flag") &&
             component.get("v.additionalEmail2") == "") ||
            (component.get("v.additionalEmail3Flag") &&
             component.get("v.additionalEmail3") == "")
        ) {
            component.find("notifLib").showToast({
                message: $A.get("$Label.c.GC_AdditionalEmailInsert"),//ALM3142 SP
                variant: "error",
                mode: "dismissable"
            });
            return;
        }
        
        if (!component.get("v.additionalEmail1Flag")) {
            component.set("v.additionalEmail1Flag", true);
            return;
        }
        if (!component.get("v.additionalEmail2Flag")) {
            component.set("v.additionalEmail2Flag", true);
            return;
        }
        if (!component.get("v.additionalEmail3Flag")) {
            component.set("v.additionalEmail3Flag", true);
            return;
        }
        component.find("notifLib").showToast({
            message: "You cannot add more than 3 additional contact email.",
            variant: "error",
            mode: "dismissable"
        });
    },
    deleteFirstRow: function(component, event, helper) {
        component.set("v.additionalEmail1Flag", false);
        component.set("v.additionalEmail1", "");
    },
    deleteSecondRow: function(component, event, helper) {
        component.set("v.additionalEmail2Flag", false);
        component.set("v.additionalEmail2", "");
    },
    deleteThirdRow: function(component, event, helper) {
        component.set("v.additionalEmail3Flag", false);
        component.set("v.additionalEmail3", "");
    },
    nextSection: function(component, event, helper) {
        var isValidEmail = true;
        var pills = cmp.get('v.pills');
        
        var fields = component.find("emailfield") || [];
        if (fields.length === undefined) {
            var inputCtrl = fields.get("v.validity");
            fields.showHelpMessageIfInvalid();
            isValidEmail = isValidEmail && inputCtrl.valid;
        } else {
            fields.forEach(function(item) {
                var emailVal = item.get("v.value");
                var inputCtrl = item.get("v.validity");
                item.showHelpMessageIfInvalid();
                isValidEmail = isValidEmail && inputCtrl.valid;
            });
        }
        var existingRecords = component.get("v.records") || [];
        if (existingRecords.length === undefined) {
            component.find("notifLib").showToast({
                message: $Label.c.TA_EmailErrMsg,
                variant: "error",
                mode: "dismissable"
            });
        }
        if (isValidEmail) {
            var nextSection = component.getEvent("nextSection");
            nextSection.fire();
        }
    },
    
    /* MCF UI: princmr - Check if input field has changed, if so then remove label */
    itemsChange: function(component, event) {
        var target = event.getSource();
        var inputVal = target.get("v.value");
        var auraID = target.get("v.id");
        
        // princmr - labels are never shown for search fields so no need to run through logic to show/hide labels
        if (auraID != "enter-search") {
            if (inputVal == null || inputVal == "" || inputVal == "undefined") {
                target.set("v.variant", "label-hidden");
            } else {
                target.set("v.variant", "");
            }
        } else {
            return;
        }
    },
    
    showletter: function(component, event) {
        var spinner = component.find("mySpinner");
        $A.util.removeClass(spinner, "slds-hide");
        
        /*
         if (component.get("v.opportunityId")) {
            helper.getTheQuote(component, helper);
        }else
        {
            
        }
        */
       // alert(component.get('v.opportunityId'));
        var action = component.get('c.viewQuoteLetter');
        action.setParams({
            oppId: component.get('v.opportunityId'),
            language : 'en_US'
        });
        action.setCallback(this, function (response) {
            var state = response.getState(); 
           // alert('edocs call success ??-->' +state);
            if (state === "SUCCESS") {
                /*var byteCharacters = atob(response.getReturnValue());
                var byteNumbers = new Array(byteCharacters.length);
                for (var i = 0; i < byteCharacters.length; i++) {
                    byteNumbers[i] = byteCharacters.charCodeAt(i);
                }
                var byteArray = new Uint8Array(byteNumbers);
                var file = new Blob([byteArray], { type: 'application/pdf;base64' });*/
                //var fileURL = URL.createObjectURL(file);
                //alert('URL -->' +response.getReturnValue());
                var finalurl = response.getReturnValue();
                var encodedUrl = encodeURI (finalurl);
                //var encodedUrl = encodeURI (window.location.origin + '/mycatfinancial/servlet/servlet.FileDownload?file='+finalurl+'&amp;type=pdf');
		
                component.set('v.newformedURL',encodedUrl);
 				//var finalurl = response.getReturnValue();
               // component.set('v.newformedURL',window.location.origin + '/mycatfinancial/servlet/servlet.FileDownload?file='+finalurl+'&amp;type=pdf');

                
                //window.open(response.getReturnValue());
               // alert('window open completed');
                var spinner = component.find("mySpinner");
                $A.util.addClass(spinner, "slds-hide");
                
            }
            else { 
                console.log('error -->' );
                console.log('state -->' +response.getError())
                
                component.find('notifLib').showToast({
                    "message": response.getError(),
                    "variant": "error",
                    "mode": "dismissable"
                });
            }
        });
        
        $A.enqueueAction(action);  
        
    },
    onKeyUpInput: function(cmp, event, helper) {
        var inputText = cmp.find('inputText').getElement();
        var currentInput = inputText.value;
         var pills = cmp.get('v.pills');
        cmp.set("v.errorMessage","");
        
        if (currentInput.length >=1 && event.keyCode === 13) {
            //var mailformat = /^\w+([\.-]?\w+)*@\w+([\.-]?\w+)*(\.\w{2,3})+$/;
            //Fix on regex for CodeQL security Issue scan
            var mailformat = /^\w+([\.-]?\w)*@\w+([\.-]?\w)*(\.\w{2,3})+$/;
            let result = mailformat.test(currentInput);
            if (currentInput == null || currentInput == "" || currentInput == "undefined" || !result) {
                cmp.set("v.errorMessage", $A.get("$Label.c.MQA_ContactEmail_Error"));
            }
            else
            {
				if(pills.length <= 3){
                helper.addNewPills(cmp, helper,currentInput);
                inputText.value = '';
                }
                else{
                    cmp.set("v.errorMessage",  $A.get("$Label.c.TA_EmailErrMsg"));
                }
                    
            }
        }
    },
    onBlurInput: function(cmp, event, helper) {
        var inputText = cmp.find('inputText').getElement();
        var currentInput = inputText.value;
        var pills = cmp.get('v.pills');
        cmp.set("v.errorMessage","");
          if (currentInput.length>=1 ) {
            //var mailformat = /^\w+([\.-]?\w+)*@\w+([\.-]?\w+)*(\.\w{2,3})+$/;
            //Fix on regex for CodeQL security Issue scan 
            var mailformat = /^\w+([\.-]?\w)*@\w+([\.-]?\w)*(\.\w{2,3})+$/;
            let result = mailformat.test(currentInput);
            if (currentInput == null || currentInput == "" || currentInput == "undefined" || !result) {
                cmp.set("v.errorMessage", $A.get("$Label.c.MQA_ContactEmail_Error"));
            }
            else
            {
				if(pills.length <= 3){
                helper.addNewPills(cmp, helper,currentInput);
                inputText.value = '';
                }
                else{
                    cmp.set("v.errorMessage",  $A.get("$Label.c.TA_EmailErrMsg"));
                }
                    
            }
          }
    },
    onRemovePill: function(cmp, event, helper) {
        var pillId = event.getSource().get('v.name'); //get label ID
        var pills = cmp.get('v.pills');
        for (var i = 0; i < pills.length; i++) {
            if (pillId === pills[i].id) {
                pills.splice(i, 1);
                break;
            }
        }
        cmp.set('v.pills', pills);
    },
       
    hideModal: function(component, event, helper) {
       /* if(component.get('v.isCancelAction')){
            var event = component.getEvent('
');
            event.fire();
        }*/
        //nextSection(component, event, helper);
        component.set('v.showModal',false);
        if(component.get('v.navrequired') ==  true){
         helper.goToLink(component);
        }
        /*var nextSection = component.getEvent("nextSection");
            nextSection.fire();*/
       
    } ,
    
    sanitizeUrl: function(cmp, event, helper) {
        var el = document.createElement('a'); 
        el.href = ('getParam' in event)? event.getParam('value'): cmp.get('v.newformedURL');    
        if (el.protocol!== 'https:') { 
            cmp.set('v.newformedURL', ' ');
        }
    },
});