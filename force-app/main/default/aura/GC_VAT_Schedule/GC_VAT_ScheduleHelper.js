({
    loadContract : function(component, event, helper) {
        
        var contractId = component.get("v.contractId");
        
        var action = component.get("c.getContract");
        action.setParams({
            contractId: contractId
        });
        console.log('***loadContract**');
        //rmeda ALM 2592 setting serveraction to show spinner symbol while the page is loading.        
        // component.set("v.serverAction",true);
        action.setCallback(this, function(actionResult) {
            var state = actionResult.getState();
            
            if (state === "SUCCESS") {
                var results = actionResult.getReturnValue();
                console.log('***results**',results);
                component.set('v.contractSimpleRecord', results);
                //rmeda ALM 2592 setting serveraction to hide spinner symbol after the page is loaded completely.
                // Set the year range to be this year and four previous years
                //component.set('v.VAT_SheduleMessage', results.userCountryDetails.VAT_Message__c);
                helper.createYearOptions(component, results.Country_Code__c, helper);
                component.set("v.serverAction",false);
                var device = $A.get("$Browser.formFactor");
            }
            else if (state === "ERROR") {
                var errors = actionResult.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.postErrorToast(component, errors[0].message);
                    }
                }
                else {
                    console.log("Unknown error");
                }
            }else{
                console.log("***Unknown error**");
            }
        });
        $A.enqueueAction(action);
    },
    postErrorToast: function (component, message){
        component.find('notifLib').showToast({
            "message": message,
            "variant": "error",
            "mode": "sticky"
        });
    },
    
    createYearOptions : function(component, country, helper){
        /*var currentYear = new Date().getFullYear();
        var today = new Date();
        var dd = today.getDate();
        var mm = today.getMonth() + 1;
        var startYear;
        var endYear;
        var yearOptions = [];
        
        if(country === 'UK'){
            if(mm > 3){
                startYear =  (currentYear - 2).toString();
                endYear = (currentYear-1).toString();
            }else{
                startYear =  (currentYear - 3).toString();
                endYear = (currentYear-2).toString();
            }
        }else if(country === 'FR'){
            component.set("v.showYear", false);
        }else{
            startYear =  (currentYear - 2).toString();
            endYear = (currentYear-1).toString();
        }
        if(endYear && startYear){
            for (var year = endYear; year >= startYear ; year-- ) {  
                yearOptions.push({ label: year, value: String(year)});
            }
            component.set("v.showYear", true);
            component.set("v.yearOptions", yearOptions);
        }*/
        if(country == 'UK' || country == 'IE' || country == 'GB'){
            component.set("v.countryUKIE", true);
        }else if(country === 'FR'){
            component.set("v.countryFR", true);
        }    
    },

    // New Implementation for VAT Schedule 
    createVATSchedule:function(component, event, helper) {
        var contractId = component.get("v.contractId");
        var contract = component.get("v.contractSimpleRecord");
        var date = new Date().toLocaleString();
        var pdfName = contract.Name +'-'+$A.get("$Label.c.GC_VAT")+'-'+date; 
    
        if(contractId){
            
            var action = component.get("c.generateLetter");
            action.setParams({
                contractId: contractId
            });
            component.set("v.serverAction", true);
            action.setCallback(this, function(actionResult) {
                var state = actionResult.getState();
                component.set("v.serverAction", false);
                if (state === "SUCCESS") {
                    var results = actionResult.getReturnValue();
                    if(results != null){
                        if(component.get('v.isMobile')){
                            window.open("data:application/pdf;base64," + results, '_self');
                        }else{
                            var base64String = results; 
                            var byteCharacters = atob(base64String);
                            var byteNumbers = new Array(byteCharacters.length);
                            for (var i = 0; i < byteCharacters.length; i++) {
                                byteNumbers[i] = byteCharacters.charCodeAt(i);
                            }
                            var byteArray = new Uint8Array(byteNumbers);
                            var blob = new Blob([byteArray], {type: 'application/pdf'});                   
                            var fileURL = window.URL.createObjectURL(blob);

                            window.open(fileURL, '_blank');
                        }
                    }
                }
                else if (state === "ERROR") {
                    var errors = actionResult.getError();
                    if (errors) {
                        if (errors[0] && errors[0].message) {
                            helper.gotoURL(errors[0].message);
                        }
                    }
                    else {
                        console.log("Unknown error");
                    }
                }else{
                    console.log("***Unknown error**");
                }
            });
            $A.enqueueAction(action);   
            
        }else{
            helper.postErrorToast(component, 'Please make sure to have correct contract.'); 
        }
    },
    
    gotoURL : function (url) {
        var fullUrl = window.location.origin+url;
        console.log('Redirect to exp--'+fullUrl);
        if(window.location.pathname.split('/')[1] == 'mycatfinancial'){
            window.open(fullUrl, '_self');
        }else{
            fullUrl = window.location.origin + url.replace('/mycatfinancial','');
            window.open(fullUrl, '_self');
        }
    }
})