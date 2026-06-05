({
	init : function(component, event, helper) {
        var device = $A.get("$Browser.formFactor");
        if(device == 'PHONE')
            component.set("v.isMobile", true);
        else
            component.set("v.isMobile", false);
        //console.log('is mobile? ' + component.get("v.isMobile"));
       // var urlString = (window.location.href.replace("+", "%20"))
        var urlString = (window.location.href.replace(/\+/g, "%20"))
        //console.log('current page = ' + urlString);
        var url = new URL(urlString);
        var urlParams = url.searchParams.get("link");
        var locale = url.searchParams.get("language");
		//console.log('locale = ' + locale);
        component.set('v.language', locale);
        var allSettings = {};          
        helper.fetchCoAppLocaleCountry(component, event, helper);
        //console.log('urlParams = ' + urlParams);
        if (urlParams){
            //console.log('i am here in callout');
            var encyptedString = urlParams;
            
            var getdecryptedString = component.get('c.decryptParams');
            getdecryptedString.setParams({
                params: encyptedString
            });           
            //console.log('get callout');
            getdecryptedString.setCallback(this, function(response) {
                var state = response.getState();
				//console.log('this is the state ' + state);    
                
                if (state== "SUCCESS"){
                	var result = response.getReturnValue();
                    //console.log('invalid reason = ' + result.invalidReason);
					component.set('v.invalidReason', result.invalidReason); 
                    //console.log('result.owner = ' +  result.owner);
                    component.set('v.ocaOwner', result.owner);
                    //component.set('v.dualEnabled', result.isDualApp);
                    if (result.invalidReason == 'none'){
                        component.set('v.ocaOwner', result.owner);
                        component.set('v.hasValidId', true);
                        component.set('v.coappType', result.owner.Co_Applicant_Type__c);
                        component.set('v.cosignerType', result.owner.Co_Signer_Type__c);
                        console.log('co-signer type = ' + result.owner.Online_Credit_Application__r.OCA_Locale__c);
                        component.set('v.dualDesign',result.owner.Online_Credit_Application__r.Dual_Design_OCA__c);

                        var ownerCountry = result.owner.Online_Credit_Application__r.OCA_Locale__c;
                        if (result.owner.Online_Credit_Application__r.OCA_Locale__c.includes('_')){
                            ownerCountry = result.owner.Online_Credit_Application__r.OCA_Locale__c.split('_')[1];
                        }
                        
                        //console.log('owner country = ' + ownerCountry);
                        var getCountryList = component.get('c.getCountryList');
                        getCountryList.setCallback(this, function(actionResult) {
                            //console.log('before results');
                            var results = actionResult.getReturnValue();
                            //console.log('results' + results);
                            component.set('v.getCountryList',results);
                        });
                        $A.enqueueAction(getCountryList);
                        var getCreditApplicationSetting = component.get('c.getCreditApplicationSettingBusinessType');
                        getCreditApplicationSetting.setParams({
                            
                            countryCode: ownerCountry,
                            businessType: result.owner.Online_Credit_Application__r.Business_Type__c
                        });

                        getCreditApplicationSetting.setCallback(this, function(actionResult) {	
                            var state = actionResult.getState();
                            if (state === "SUCCESS") {
                                var results = actionResult.getReturnValue();
                                allSettings = Object.assign(allSettings, results);
                                component.set('v.formSettings', allSettings);
                                //console.log('v.formSettings = ' + JSON.stringify(allSettings));

                                if(results.Display_CoApp_Form__c){
                                    var getCoAppSettings = component.get('c.getCoAppFormSetting');
                                    getCoAppSettings.setParams({
                                        creditAppSettingId: results.Id
                                    });
                                    getCoAppSettings.setCallback(this, function(response) {
                                        var settingResults = response.getReturnValue();
                                        ////console.log('second setting results = ' + JSON.stringify(settingResults));
                                        allSettings = Object.assign(allSettings, settingResults);
                                		component.set('v.formSettings', allSettings);
                                        //console.log('v.formSettings 2 = ' + allSettings);

                                        component.set('v.formLoaded', true);
                                    });
                                    $A.enqueueAction(getCoAppSettings);    
                                }
                            }
                        });
                        $A.enqueueAction(getCreditApplicationSetting);
                         
                        var getCountryList = component.get('c.getCountryList');
                        getCountryList.setCallback(this, function(actionResult) {
                            var results = actionResult.getReturnValue();
                            component.set('v.getCountryList',results);
                        });
                        $A.enqueueAction(getCountryList);
                    }else{
                        component.set('v.hasValidId', false);
                        component.set('v.invalidReason', result.invalidReason);
                    }
                    
                }else{
                    component.set('v.hasValidId', false);
                    component.set('v.invalidReason', $A.get("$Label.c.GC_OCA_CoApp_Error_Invalid_ID"));
                }
            });
                            
			$A.enqueueAction(getdecryptedString);

        }
        
	},
    printApp: function (component, event, helper) {
    	var printAppAction= component.get("c.generateOCALetter");
        //var currentUser = component.get('v.user');
        var currentOwner = component.get('v.ocaOwner');
        //console.log('oca owner = ' + currentOwner);
        var primaryLetterType = '';
        printAppAction.setParams({
            ocaOwner: currentOwner
        });
        
        printAppAction.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                //window.open("", "myUniqueWindow");
                var document = response.getReturnValue();
                if(document.docPublicUrl !=null )
                    window.open(document.docPublicUrl, "myUniqueWindow");
                else
                {
                    //console.log('PDF generation error'); 
                    
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        title : 'Error Message',
                        message:'Failed to Generate PDF, please try after sometime',
                        type: 'error',
                        mode: 'pester'
                    });
                    toastEvent.fire();
                }
                /*   var res = response.getReturnValue(); 
                   //console.log(res);
                    component.set('v.pdfURL',res);
                    helper.goToLink(component);
                    //var url = 'https://quoteapp-catfinancialna.cs66.force.com/CVA_QuoteGenerate';
                    window.open(res);
                  */  
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        //console.log("Error message: " + 
                                    //errors[0].message);
                    }
                } 
                else {
                    //console.log("Unknown Error");
                }
            }
        });
        $A.enqueueAction(printAppAction);
    }, 
    
     /*printApp: function (component, event, helper) {

    	var printAppAction= component.get("c.generateOCALetter");
                              //console.log(JSON.stringify(printAppAction) + 'printAppAction');

        var currentUser = component.get('v.user');
                              //console.log(currentUser + 'currentUser');

        var currentOca = component.get('v.onlineCreditApp');
                              //console.log(currentOca + 'currentOca');
           
		var currentlocale = 'en_CA';
           
        var primaryLetterType = '';
        printAppAction.setParams({
            oca: currentOca,
            countryLocale: currentlocale
        });
        //console.log(oca + 'oca');
                   //console.log(countryLocale + 'countryLocale');

        printAppAction.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                //window.open("", "myUniqueWindow");
                var document = response.getReturnValue();
                if(document.docPublicUrl !=null )
                    window.open(document.docPublicUrl, "myUniqueWindow");
                else
                {
                    //console.log('PDF generation error'); 
                    
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        title : 'Error Message',
                        message:'Failed to Generate PDF, please try after sometime',
                        type: 'error',
                        mode: 'pester'
                    });
                    toastEvent.fire();
                }
                
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        //console.log("Error message: " + 
                                    errors[0].message);
                    }
                } 
                else {
                    //console.log("Unknown Error");
                }
            }
        });
        $A.enqueueAction(printAppAction);
    },*/
    closeModal: function(component, event, helper) {
		component.set('v.closeModal', false);
	}
})