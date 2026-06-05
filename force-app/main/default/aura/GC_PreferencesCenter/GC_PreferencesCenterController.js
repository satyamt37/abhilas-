({
	init: function (component, event, helper) {
        helper.getAccountTypes(component); //CA_6921
      
        var successMessage = _GCUtility.getURLParamValue('newLangMsg');
		if(successMessage){
			helper.showSuccess($A.get("$Label.c.GP_Information_successfully_changed"));
		}               
        
        //get users info
		var getcontactInfo = component.get('c.getcontactInfo');
		getcontactInfo.setCallback(this, function (response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var results = response.getReturnValue();
                console.log('countrySetting::', results.countrySetting);
				component.set('v.user', results.user);
				component.set('v.Email', results.Email);

                
				
                // MCF UI: princmr - Check if phone num is not populated
                // If not populated, set variant to label hidden
                if (results.phone == null || results.phone == undefined || results.phone == "") {
                    component.set('v.labelVariantPhone', 'label-hidden');
                }

                component.set('v.phone', results.phone);
                component.set('v.Unsubscribe', results.Unsubscribe);
                component.set('v.isDealerUser', results.isDealerUser);
                component.set('v.isInternalUser', results.isInternalUser);
                component.set('v.hasSMS', results.countrySetting.Enable_Mobile_Number__c);
                
                component.set('v.AlertsEmail1', results.AlertsEmail1);
                component.set('v.AlertsEmail2', results.AlertsEmail2);
                component.set('v.AlertsEmail3', results.AlertsEmail3);
                component.set('v.AlertsEmail4', results.AlertsEmail4);
                component.set('v.AlertsEmail5', results.AlertsEmail5);
                component.set('v.AlertsEmail6', results.AlertsEmail6);
                component.set('v.AlertsEmail7', results.AlertsEmail7);
                component.set('v.AlertsEmail8', results.AlertsEmail8);
                component.set('v.AlertsEmail9', results.AlertsEmail9);
                component.set('v.AlertsEmail10', results.AlertsEmail10);
                component.set('v.AlertsEmail11', results.AlertsEmail11);
                component.set('v.AlertsEmail12', results.AlertsEmail12);
				component.set('v.AlertsEmail13', results.AlertsEmail13);                  
                
                component.set('v.AlertsText1', results.AlertsText1);
                component.set('v.AlertsText2', results.AlertsText2);
                component.set('v.AlertsText3', results.AlertsText3);
                component.set('v.AlertsText4', results.AlertsText4);
                component.set('v.AlertsText5', results.AlertsText5);
                component.set('v.AlertsText6', results.AlertsText6);
                component.set('v.AlertsText7', results.AlertsText7);
                component.set('v.AlertsText8', results.AlertsText8);
                component.set('v.AlertsText9', results.AlertsText9);
                component.set('v.AlertsText10', results.AlertsText10);
                component.set('v.AlertsText11', results.AlertsText11);
                component.set('v.AlertsText12', results.AlertsText12);

                component.set('v.AlertCondition1', results.countrySetting.PC_paymentAlertCondition1__c);                
                component.set('v.AlertCondition2', results.countrySetting.PC_ContractAlertCondition2__c);
                component.set('v.AlertCondition3', results.countrySetting.PC_UsedEqipAlertCondition3__c);
                component.set('v.AlertCondition4', results.countrySetting.PC_AlertCondition4__c);
                component.set('v.AlertCondition5', results.countrySetting.PC_AlertCondition5__c);
                component.set('v.AlertCondition6', results.countrySetting.PC_AlertCondition6__c);
                component.set('v.AlertCondition7', results.countrySetting.PC_AlertCondition7__c);
                component.set('v.AlertCondition8', results.countrySetting.PC_AlertCondition8__c);
                component.set('v.AlertCondition9', results.countrySetting.PC_AlertCondition9__c);
                component.set('v.AlertCondition10', results.countrySetting.PC_AlertCondition10__c);
                component.set('v.AlertCondition11', results.countrySetting.PC_AlertCondition11__c);
                component.set('v.AlertCondition12', results.countrySetting.PC_AlertCondition12__c);
                component.set('v.AlertCondition13', results.countrySetting.PC_AlertCondition13__c);
                
                //Set PastDueDisableEmail - Joe Klemetson 4/11/2022 US-11196
                component.set('v.disableEmail', results.countrySetting.PC_EmailDisabledAlertCondition4__c);
                // Added by Prajakta,Niraj for US 10164
                component.set('v.isNoPreferenceAvailable', results.countrySetting.PC_noPreferenceAvailableMessage__c);

                component.set('v.DisabledAlertCondition1', results.countrySetting.PC_DisabledAlertCondition1__c);
                component.set('v.DisabledAlertCondition2', results.countrySetting.PC_DisabledAlertCondition2__c);
                component.set('v.DisabledAlertCondition3', results.countrySetting.PC_DisabledAlertCondition3__c);
                component.set('v.DisabledAlertCondition4', results.countrySetting.PC_DisabledAlertCondition4__c);
                component.set('v.DisabledAlertCondition5', results.countrySetting.PC_DisabledAlertCondition5__c);
                component.set('v.DisabledAlertCondition6', results.countrySetting.PC_DisabledAlertCondition6__c);
                component.set('v.DisabledAlertCondition7', results.countrySetting.PC_DisabledAlertCondition7__c);
                component.set('v.DisabledAlertCondition11', results.countrySetting.PC_DisabledAlertCondition11__c);
                component.set('v.DisabledAlertCondition12', results.countrySetting.PC_DisabledAlertCondition12__c);
                //component.set('v.DealerAlertCondition1', results.countrySetting.PC_Dealer_AlertCondition1__c);
                //component.set('v.DealerAlertCondition2', results.countrySetting.PC_Dealer_AlertCondition2__c);
                //component.set('v.DealerAlertCondition3', results.countrySetting.PC_Dealer_AlertCondition3__c); 
                
        		component.set('v.countryCode',results.countrySetting.Country_Code__c);	
                
                //add new role field configuration for US-9590 BY Amol on 18 sep 2021
                component.set('v.isRoleFieldEnable', results.countrySetting.GC_EnableRoleFieldOnManageNotification__c);
                
                component.set('v.selectedValue', results.role);               
                if(component.get("v.isRoleFieldEnable") == true){
                    helper.getRoleDependentPicklistValue(component, event, helper); 
                }
                //End added to get Dependent Picklist Value  By Amol Oct 20 US 9590     
                
                // START addded by Amit Amol for mobile field validation 26 OCT 2021
                if(results.MobileCountryCode !='' && results.MobileCountryCode!=undefined && results.MobileCountryCode!=null){
                     
                    var wholeCountryCode=results.MobileCountryCode;
                    var defCountryOnly =wholeCountryCode.split(" ")[0];
                    component.set("v.portalCountry",defCountryOnly);
                      
                }
                else{
                    component.set("v.portalCountry",results.PortalCountry);
                }
                 helper.checkValidity(component, event, helper);
                // END addded by Amit Amol for mobile field validation 26 OCT 2021
                
            } else if (state === "ERROR") {
				var errors = response.getError();
				if (errors) {
					for (var i = 0; i < errors.length; i++) {
						if (errors[i] && errors[i].message) {
							helper.showError(errors[i].message);
						}
					}
				} else {
					console.log("Unknown error");
				}
			}
		});
		$A.enqueueAction(getcontactInfo);
	},
    
    onSubmit : function(component, event, helper) {
         //component.get('v.isValidMobileNumber');
        component.set('v.savingForm', true);
        var action = component.get('c.updateUserData');
       
        //START addded this to remove the null error in JS code. Added by Amit Amot 27 OCT 2021 User story 9699
        var contactData=[];
        var auraContractData=component.find('contactdata');
        for(var i = 0; i < auraContractData.length; i++) {
             contactData.push(auraContractData[i]);
        }
        
        //END addded this to remove the null error in JS code. Added by Amit Amot 27 OCT 2021 User story 9699 
		var allValid = ( contactData || []).reduce(function (validSoFar, inputCmp) {
            inputCmp.showHelpMessageIfInvalid();
            return validSoFar && inputCmp.get('v.validity').valid;
        }, true);
        console.log('allValid:',allValid);
        //var checkMobile=(!component.get("v.isValidMobileNumber") && component.get('v.hasSMS')? true:false);
		if (allValid) {
            var phone = component.get('v.phone');
            var phoneNumber;
            if(phone != '' && phone != undefined && phone != null){
                phoneNumber = phone.replace(/\D/g,"");
            }else{
                phoneNumber = phone;
            }
            
         	//console.log('phoneNumber-->'+phoneNumber);
			
            //set method parameters
            var jsonObj = {
                usrRec: component.get('v.user'),            
                userEmail: component.get('v.Email'),
                //userPhone: component.get('v.phone'),
                userPhone: phoneNumber,
                
                AlertsEmail1: component.get('v.AlertsEmail1'),
                AlertsEmail2: component.get('v.AlertsEmail2'),
                AlertsEmail3: component.get('v.AlertsEmail3'),
                AlertsEmail4: component.get('v.AlertsEmail4'),
                AlertsEmail5: component.get('v.AlertsEmail5'),
                AlertsEmail6: component.get('v.AlertsEmail6'),
                AlertsEmail7: component.get('v.AlertsEmail7'),
                AlertsEmail8: component.get('v.AlertsEmail8'),
                AlertsEmail9: component.get('v.AlertsEmail9'),
                AlertsEmail10: component.get('v.AlertsEmail10'),
                AlertsEmail11: component.get('v.AlertsEmail11'),
                AlertsEmail12: component.get('v.AlertsEmail12'),
                AlertsEmail13: component.get('v.AlertsEmail13'),
                
                AlertsText1: component.get('v.AlertsText1'),
                AlertsText2: component.get('v.AlertsText2'),
                AlertsText3: component.get('v.AlertsText3'),
                AlertsText4: component.get('v.AlertsText4'),
                AlertsText5: component.get('v.AlertsText5'),
                AlertsText6: component.get('v.AlertsText6'),
                AlertsText7: component.get('v.AlertsText7'),
                AlertsText8: component.get('v.AlertsText8'),
                AlertsText9: component.get('v.AlertsText9'),
                AlertsText10: component.get('v.AlertsText10'),
                AlertsText11: component.get('v.AlertsText11'),
                AlertsText12: component.get('v.AlertsText12'),
                
                role: component.get('v.selectedValue') // added to save role Picklist Value  By Amol Oct 20 US 9590 
            }
            
        } else {      
            var resultsToast = $A.get("e.force:showToast");
            resultsToast.setParams({
                "type": "error",
                "mode": "sticky",
                "message": $A.get("$Label.c.GC_OCA_Invalid_Form_Error_Message")
            }); 
            resultsToast.fire();
        }
        
        //START added this logic to  if Enable_Mobile_Number__c is enabled on country check for mobile entered or not. Added by Amit Amot 27 OCT 2021 User story 9699
        var isSubmitRequest=true;
        
        if(component.get('v.hasSMS')){
            console.log('valid mobile', component.get("v.phone"));
            if(component.get("v.phone") && component.get("v.isValidMobileNumber")){
            //if(component.get("v.isValidMobileNumber")){
                var resultsToast = $A.get("e.force:showToast");
                resultsToast.setParams({
                    "type": "error",
                    "mode": "sticky",
                    "message": $A.get("$Label.c.PC_MobilePhonePatternMismatch") 
                }); 
                resultsToast.fire();
                isSubmitRequest=false; 
                component.set('v.savingForm', false);
            }
        }
        //END added this logic to  i f Enable_Mobile_Number__c is enabled on country check for mobile entered or not. Added by Amit Amot 27 OCT 2021 User story 9699
        var jsonStr = JSON.stringify(jsonObj);
        if(isSubmitRequest){
            action.setParams({jsonStr: jsonStr});
            action.setCallback(this, function (response) {
              //  component.set('v.savingForm', false);
                var state = response.getState();
                if (state === "SUCCESS") {
                    var results = response.getReturnValue();
                    // Start updated this for user story 9670 by Amit and Amol on Oct 21 2021
                    var results = response.getReturnValue();
                    var url = window.location.href.split('?')[0];
                    window.location = encodeURI(url) + '?newLangMsg=true';
                    // End updated this for user story 9670 by Amit and Amol on Oct 21 2021
                    component.set('v.savingForm', false);
                } else if (state === "ERROR") {
                    var errors = response.getError();
                    console.log('errors',errors);
                    if (errors) {
                        for (var i = 0; i < errors.length; i++) {
                            if (errors[i] && errors[i].message) {
                                helper.showError(errors[i].message);
                            }
                        }
                    } 
                    component.set('v.savingForm', false);
                }
            });
            $A.enqueueAction(action);
        }
    },
 
    
	onCheck: function(component, event) {
        // TODO: Do we still need this?
		 var checkCmp = component.find("emailCheckboxPayments");
		 resultCmp = component.find("checkResult");
		 resultCmp.set("v.value", ""+checkCmp.get("v.value"));
	 },
    
    navigateToContactUs : function(component, event, helper){
		//var url1 = component.get('v.navigateToContactUs'); //why go to the custom setting? its incorrect in sbx
		//var url1 = 'contactsupport';
        var url1 = encodeURI('contactsupport'); //Added for US 11085
		var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
        	"url": url1
        });
        urlEvent.fire();
	},
    
    navigateToLinkAcct: function (component, event, helper) {
		//var url1 = 'gc-validate-contract';
        var url1 = encodeURI('gc-validate-contract'); //Added for US 11085
		var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
          "url": url1
        });
        urlEvent.fire();
	},
    
    /* MCF UI: princmr - Check if input field has changed, if so then remove label */
    itemsChange: function (component, event) {
        var targetCheck = event.getSource();
        var inputVal = targetCheck.get("v.value");
        var auraID = targetCheck.get("v.id");
        
        // princmr - labels are never shown for search fields so no need to run through logic to show/hide labels
        if (auraID != "enter-search") {
            if (inputVal == null || inputVal == '' || inputVal == 'undefined') {
                targetCheck.set("v.variant", "label-hidden");
            }
            else {
                targetCheck.set("v.variant", "");
        	}
        }
      
        // START addded by Amit Amol for mobile field validation 26 OCT 2021
        var target = event.getSource();
        var inputVal = target.get("v.value");        
        var auraID = target.get("v.id");
        var country = component.get("v.portalCountry");
        //console.log('***'+inputVal.length);
        // MCF UI: princmr - if mobile device and phone num is blank, set label to hidden & add placeholder text
        var mq = window.matchMedia( "(max-width: 570px)" );
        if (mq.matches) { 
            // window width is at less than 570px
            
            if (inputVal == null || inputVal == '' || inputVal == 'undefined') {
                target.set("v.variant", "label-hidden");
                //var mobilePlaceholder = $A.get("$Label.c.GC_MobilePhone");
                //component.set('v.phonePlaceholder', mobilePlaceholder);
            }
            else {
                target.set("v.variant", "");
                // component.set('v.phonePlaceholder', "");
            }
        }
        
        // Check if user is typing alphabetic chars in mobile num field
        var regex = /[a-zA-Z]/g;
        var containsAlpha = inputVal.match(regex);
        // If input is phone, format phone number only when length is greater than 4 and length is != 6
        // Has to be done this way or it will not let you backspace/delete all digits from input
        // Verify inputVal does not contain a-z, A-Z
        //if (auraID == "phone" && inputVal.length > 4 && containsAlpha == null) {
        //console.log('**auraID*'+auraID+'**len*'+inputVal.length+'**containsAlpha*'+containsAlpha)
        if (auraID == "contactPhone" && inputVal.length > 4 && inputVal.length != 6 && containsAlpha == null) {
            // Get country code
            var cmpTarget = component.get("v.portalCountry");
            
            // Format phone number based on country code
            let phonenum = new libphonenumber.AsYouType(cmpTarget).input(inputVal);
            
            // Set value on input field
            target.set("v.value", phonenum);
        }
        
        // Runs if input field contains alphabetic chars
        else if (auraID == "contactPhone" && (inputVal.length <= 4 && containsAlpha != null)) {
            var errorLabel = $A.get("$Label.c.GC_Mobile_Only_Nums_Error");
            
            var phoneInput = component.find("contactPhone");
            phoneInput.setCustomValidity(errorLabel);
            
            phoneInput.reportValidity();
        }
        
        // Entering mobile number is not required, so set current inputVal even if blank
            else {
                target.set('v.value', inputVal);  
            }
        
        // END addded by Amit Amol for mobile field validation 26 OCT 2021
	},
     onChange: function(component, event, helper) {
       // Get user selected
       var selection = component.find('contactRoledata').get('v.value');
       component.set("v.selectedValue", selection); 
       //console.log('selection###'+ selection); 
     },
    // START addded by *Amit Amol* for mobile field validation 26 OCT 2021
     
  // MCF UI: princmr - Check if phone num entered is valid
    checkValidity: function (component, event, helper) {
        helper.checkValidity(component, event, helper);
    }
// END addded by Amit Amol for mobile field validation 26 OCT 2021
})