({
    init: function (component, event, helper) {
        //console.log('is mobile = ' + component.get("v.ocamobile"));
		var steps =  component.get('v.progressStepper');
        var currentIndex = component.get('v.SectionIndex');
        helper.getCountrySettings(component, event, helper);
        var UsedOptions = $A.get("$Label.c.GC_OCA_is_mobile");
		component.set('v.UsedOptions', (typeof UsedOptions === 'object') ? UsedOptions : JSON.parse(UsedOptions.replace(/\r\n/gi,'').replace(/\s+/g, ' ')))
      var PriorBankruptcyOptions = $A.get("$Label.c.GC_OCA_is_mobile");
                    component.set('v.PriorBankruptcyOptions', (typeof PriorBankruptcyOptions === 'object') ? PriorBankruptcyOptions : JSON.parse(PriorBankruptcyOptions.replace(/\r\n/gi,'').replace(/\s+/g, ' ')));
        helper.checkOwnerLabel(component, event, helper);
        helper.fetchDLStates(component, event, helper);
        helper.getUpdatedEquiFaxValues(component, event, helper);
        // var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
        //     console.log('in 15'+inputCmp.get('v.value'));
        // });
        // console.log('isMasculineLabel 1');
     //   var isMasculineLabel = $A.get("$Label.c.GC_OCA_Masculine");
      //  var isFeminineLabel = $A.get("$Label.c.GC_OCA_Femenino");
       //  console.log('isMasculineLabel'+isMasculineLabel);
        // // Initialize picklist options using custom labels for both value and label
         var picklistOptions = [
            { value: $A.get("$Label.c.GC_OCA_Masculine"), label: $A.get("$Label.c.GC_OCA_Masculine") },
             { value: $A.get("$Label.c.GC_OCA_Femenino"), label: $A.get("$Label.c.GC_OCA_Femenino") }
         ];
         component.set("v.picklistOptions", picklistOptions);
  
        try{
            helper.getUpdatedOCAfromChild(component, event, helper).then(
                function(resolveHandler){
                 //console.log('business types :'+ component.get('v.ocaRegistration.Business_Type__c') );
                    if(component.get('v.formSettings.Locale__c')!= undefined && component.get('v.formSettings.Locale__c').includes(component.get('v.ocaRegistration.OCA_Locale__c'))){
                        component.set('v.countryLocale',true);
                    }else{
                        component.set('v.countryLocale',false);
                    }
                //added by ankita to handle are you owner functionality
                if (component.get('v.ocaRegistration.Prior_Bankruptcy__c') != 'No' && component.get('v.ocaRegistration.Prior_Bankruptcy__c') != undefined){
                    component.set('v.displayBankruptcyReason', true);
                    var element = document.getElementById("bankruptcy");
                    var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
                        // console.log('in 643'+element);
                        if(component.get('v.ocaRegistration.Bankruptcy_Description__c') == undefined && inputCmp.get('v.name').includes("BankruptcyDescription")){
                                        //  console.log('in 645'+inputCmp.get('v.name'));
                                        inputCmp.set("v.variant", "label-hidden");
                                    }
                      });
             
                   }

                   // Added to get the Mx Business type
                   //console.log('v.ocaRegistration.Mexico_Business_type__c '+ component.get('v.ocaRegistration.Mexico_Business_type__c' ));
                   if(component.get('v.ocaRegistration.Mexico_Business_type__c') == true){
                    component.set('v.countryMexico', true);

                    //We are not saving YES/No value at sf side so adding Serial Number default value depending on Nationality 
                    if(component.get('v.primeOCAOwner.Nationality__c') == undefined || component.get('v.primeOCAOwner.Nationality__c') == null || component.get('v.primeOCAOwner.Nationality__c') == ''){
                        component.set('v.AppSerialNumberOption','');
                    }else{
                        if(component.get('v.primeOCAOwner.Applicant_Serial_Number__c') == undefined || component.get('v.primeOCAOwner.Applicant_Serial_Number__c') == null || component.get('v.primeOCAOwner.Applicant_Serial_Number__c') == ''){
                            component.set('v.AppSerialNumberOption','No');

                        }else{
                            component.set('v.AppSerialNumberOption','Yes');
                        }
                    }

                    if(component.get('v.primeOCAOwner.Second_Last_Name__c') == undefined || component.get('v.primeOCAOwner.Second_Last_Name__c') == null || component.get('v.primeOCAOwner.Second_Last_Name__c') == '' )
                    {
                    component.set('v.ownersecondlast', component.get('v.ocaRegistration.Business_Contact__r.Second_Last_Name__c'));
                    }else{
                        component.set('v.ownersecondlast', component.get('v.primeOCAOwner.Second_Last_Name__c'));
                    }
                    //console.log('Are you 41 '+component.get('v.ocaRegistration.Are_you_oca_owner__c'));
                    if(component.get('v.primeOCAOwner.Social_Security_Number__c')!= undefined || component.get('v.primeOCAOwner.Individual_Tax_Id__c')!= undefined || component.get('v.ocaRegistration.Owner_Type__c') != undefined){
                    if(component.get('v.ocaRegistration.Are_you_oca_owner__c')!= undefined && component.get('v.ocaRegistration.Are_you_oca_owner__c')== true)
                    {
                        //console.log('Are you oca owner inside if '+ component.get('v.ocaRegistration.Are_you_oca_owner__c'));
                        component.set('v.valueOfAreYouOwner','Yes'); 
                    }
                    else if(component.get('v.ocaRegistration.Are_you_oca_owner__c')!= undefined && component.get('v.ocaRegistration.Are_you_oca_owner__c')== false)
                    {
                    //    console.log('Are you 49 '+component.get('v.ocaRegistration.Are_you_oca_owner__c'));
                        component.set('v.valueOfAreYouOwner','No'); 
                    }
                  }
                   // component.set('v.ocaRegistration.Are_you_oca_owner__c',true); 
                 //   component.set('v.primeOCAOwner.Is_Primary__c',true);
                 //   component.set('v.ocaRegistration.Owner_Type__c', null); 
                   if(component.get('v.ocaRegistration.Business_Type__c') == 'Sole Proprietor'){
                    component.set('v.individualBusinessType',true);
                    component.set('v.displayfieldForFisicaMx',false);
                    
                    //console.log('v.individualBusinessType '+ component.get('v.individualBusinessType' ));
                    }
                    else if(component.get('v.ocaRegistration.Business_Type__c') == 'Individual with business activity')
                    {
                        component.set('v.individualBusinessType',true);
                        component.set('v.displayfieldForFisicaMx',false);
                        //console.log('Indi with business act 51');
                    }
                    else{
                        //console.log('v.individualBusinessType '+ component.get('v.individualBusinessType' ));
                        component.set('v.individualBusinessType',false);
                        component.set('v.displayfieldForFisicaMx',true);

                    }
                }else{
                   //component.set('v.ocaBusinessType',component.get('v.ocaRegistration.Business_Type__c'));
                   component.set('v.individualBusinessType',false);
                }
                if (component.get('v.primeOCAOwner.Gender__c') === undefined || component.get('v.primeOCAOwner.Gender__c')===''){
                    component.set('v.genderDefault', true);
                }
                else{
                    component.set('v.genderSelectedValue',component.get('v.primeOCAOwner.Gender__c'));
                }
                //console.log('v.Owner_Type__c '+ component.get('v.ocaRegistration.Owner_Type__c' ));
                if(component.get('v.ocaRegistration.Owner_Type__c')!= undefined)
                {
                    component.set('v.ownertypeValue',true);
                   // console.log('v.Owner_Type__c 62 '+ component.get('v.ocaRegistration.Owner_Type__c' ));
                }

                    // Added to not set Are you owner as default
                    if(component.get('v.ocaRegistration.Prior_Bankruptcy__c')!= undefined){
                    if(component.get('v.ocaRegistration.Are_you_oca_owner__c')!= undefined && component.get('v.ocaRegistration.Are_you_oca_owner__c')== true)
                    {
                        //console.log('Are you oca owner inside if '+ component.get('v.ocaRegistration.Are_you_oca_owner__c'));
                        component.set('v.valueOfAreYouOwner','Yes'); 
                    }
                    else if(component.get('v.ocaRegistration.Are_you_oca_owner__c')!= undefined && component.get('v.ocaRegistration.Are_you_oca_owner__c')== false)
                    {
                        component.set('v.valueOfAreYouOwner','No'); 
                    }
                         if(component.get('v.primeOCAOwner.Politically_Exposed__c')!= undefined && component.get('v.primeOCAOwner.Politically_Exposed__c')== true)
                    {
                        //console.log('Are you oca owner inside if '+ component.get('v.primeOCAOwner.Politically_Exposed__c'));
                        component.set('v.PEPOptionValue','Yes'); 
                    }
                    else if(component.get('v.primeOCAOwner.Politically_Exposed__c')!= undefined && component.get('v.primeOCAOwner.Politically_Exposed__c')== false)
                    {
                        //console.log('Are you 49 '+component.get('v.primeOCAOwner.Politically_Exposed__c'));
                        component.set('v.PEPOptionValue','No'); 
                    }
                    }
                    if(component.get('v.ocaRegistration.Business_Contact__r.MobilePhone') != undefined && component.get('v.phoneNumber') == undefined){
                    
                        component.set('v.phoneNumber', component.get('v.ocaRegistration.Business_Contact__r.MobilePhone'));
                        //console.log('phoneNumber p2=== ' + component.get('v.phoneNumber'));
                        component.set('v.UsedOption', 'Yes');
                    }
                    if(component.get('v.ocaRegistration.Business_Contact__r.Phone') != undefined && component.get('v.phoneNumber') == undefined){
                      
                        component.set('v.phoneNumber', component.get('v.ocaRegistration.Business_Contact__r.Phone'));
                        //console.log('phoneNumber p3=== ' + component.get('v.phoneNumber'));
                        component.set('v.UsedOption', 'No');
                    }
                  //  console.log('in 32');
                  if(component.get('v.ocaRegistration.Mexico_Business_type__c') == false){
                    //console.log('Inside owner');
                    var selectedValue;
                    helper.checkifOwner(component,helper,event,selectedValue);
                  }
                    
                    if(component.get('v.ocaRegistration.Prior_Bankruptcy__c')!= undefined && component.get('v.ocaRegistration.Prior_Bankruptcy__c')== 'Yes')
                    {
                        component.set('v.PriorBankruptcyOption','Yes');
                      //  console.log('bankruptcy in if');
                    }
                    else if(component.get('v.ocaRegistration.Prior_Bankruptcy__c')!= undefined && component.get('v.ocaRegistration.Prior_Bankruptcy__c')== 'No')
                    {
                        component.set('v.PriorBankruptcyOption','No');
                       // console.log('bankruptcy in else');
                    }
                    
                    //console.log('bankruptcyocaRegistration= ' + component.get('v.PriorBankruptcyOption') );

                if (component.get('v.ocaRegistration.Prior_Bankruptcy__c') != 'No' && component.get('v.ocaRegistration.Prior_Bankruptcy__c') != undefined){
                    component.set('v.displayBankruptcyReason', true);
                }
                   // component.set('v.UsedOption', component.get('v.primeOCAOwner.Is_this_a_mobile_phone__c'));
                 //   console.log('UsedOption === ' + component.get('v.UsedOption'));
                
                    if (typeof(component.get('v.ocaRegistration.Business_Contact__r.MailingCountry')) === 'undefined' || component.get('v.ocaRegistration.Business_Contact__r.MailingCountry') === null || component.get('v.ocaRegistration.Business_Contact__r.MailingCountry') === ''){
                        component.set('v.ocaRegistration.Business_Contact__r.MailingCountry',$A.get("$Locale.country"));
                        //console.log('country=== ' + component.get('v.ocaRegistration.Business_Contact__r.MailingCountry'));
                         helper.stateCheck(component, $A.get("$Locale.country"), "v.enableContactState", "Contact_State", "v.contactStateList", "v.stateDefault", "v.ocaRegistration.Business_Contact__r.MailingState");
                        }
                    if(component.get('v.ocaRegistration.Business_Contact__r.MailingCountry')!=''){
                        component.set('v.enablePhysicalState', true);
                        if(component.get('v.primeOCAOwner.Previous_Home_Country__c') == undefined){
                            component.set('v.primeOCAOwner.Previous_Home_Country__c', component.get('v.ocaRegistration.Business_Contact__r.MailingCountry'));
                            component.set('v.enablePreviousHomeState', true);
                            
                        }
                    }
                    if (component.get('v.ocaRegistration.Business_Contact__r.MailingCountry') === undefined || component.get('v.ocaRegistration.Business_Contact__r.MailingCountry')===''){
                        component.set('v.countryDefault', true);
                    }
                    if (component.get('v.ocaRegistration.Business_Contact__r.MailingState') === undefined || component.get('v.ocaRegistration.Business_Contact__r.MailingState')=='' ){
                        component.set('v.stateDefault', true);
                       // component.set('v.ocaRegistration.Business_Contact__r.MailingState', '23456');
                    }
                    if (component.get('v.primeOCAOwner.Previous_Home_Country__c') === undefined || component.get('v.primeOCAOwner.Previous_Home_Country__c')=='' ){
                            //console.log('in prime owner');
                  
                        }
                    if (component.get('v.primeOCAOwner.Previous_Home_State__c') === undefined || component.get('v.primeOCAOwner.Previous_Home_State__c')=='' ){
                        component.set('v.prevStateDefault', true);
                    }
                    
                    /* Added by DP for country list*/
                    let countriesList = libphonenumber.getCountries();
                    
                    /* MCF UI: princmr - initialize new list to combine country with country code */
                    let countryAndCodeList = [];
                    
                    /* Loop through country list and append country code */
                    countriesList.forEach(function(item) {
                        let countryCode= libphonenumber.getCountryCallingCode(item);
                        let countryAndCode = item + ' (+' + countryCode + ')';
                            
                        countryAndCodeList.push(countryAndCode);
                        
                    });
                    
                    component.set('v.countriesList', countryAndCodeList);
                    //helper.validateAllFieldsHelper(component, event, helper);
                    //console.log('countries list in controller' + component.get('v.countriesList'));
                    try{
                         //console.log('in 150');
                        //var requiredFields = component.get('v.requiredFields');
                        var requiredFields = new Map ();
                        var isValidAge = true;
                        var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
                            var fieldName = inputCmp.get('v.name');
                             //console.log('country list = '+fieldName);
                            if ( !inputCmp.get('v.name').includes("Phone") && !inputCmp.get('v.name').includes("DOB_Requied__c")){
                                if (inputCmp.get('v.value') == null || inputCmp.get('v.value') == '' || inputCmp.get('v.value') == 'undefined' || inputCmp.get('v.value') === undefined){
                                    inputCmp.set('v.variant', "label-hidden");
                                }else{
                                    inputCmp.set('v.variant', "");
                                }
                            }
                                
                            if( inputCmp.get('v.name').includes("DOB_Requied__c") 
                               && ( inputCmp.get('v.value') != null && inputCmp.get('v.value') != undefined ) && inputCmp.get('v.value') != '') {
                                
                                var inputVal = inputCmp.get("v.value");
                                //console.log('inputVal: ', inputVal);
                                if(inputVal){
                                    if(!$A.util.hasClass(inputCmp,'value-added')){
                                        $A.util.addClass(inputCmp,'value-added');
                                    }
                                }else{
                                    if($A.util.hasClass(inputCmp,'value-added')){
                                        $A.util.removeClass(inputCmp,'value-added');  
                                    }
                                }
                                                                
                                var currentDate = new Date().toJSON().slice(0,10)+' 01:00:00';
                                var optimizedBirthday = inputVal.replace(/-/g, "/");
                                var myBirthday = new Date(optimizedBirthday);
                                
                                //console.log('currentDate =' + currentDate);
                                //console.log('myBirthday =' + myBirthday);
                                
                                var myAge = ~~((Date.now(currentDate) - myBirthday) / (31557600000));
                                var target = inputCmp;
                                //console.log('myAge =' + myAge);
                                if(myAge < 18) {
                                    isValidAge = false;
                                    component.set('v.DisableNextSection', true);
                                    target.setCustomValidity( $A.get( "$Label.c.GC_OCA_ErrorMessage_Age" ) );
                                    target.reportValidity();
                                }
                                else{                                        
                                    target.setCustomValidity('');
                                    target.reportValidity();
                                }            
                                
                            }
                            
                            
                            if(inputCmp.get('v.required') ){
                                //console.log('Rohit====>'+inputCmp.get('v.name')+':::::::::::'+inputCmp.get('v.value'));
                                if(!$A.util.isEmpty(inputCmp.get('v.value'))){
                                    requiredFields[inputCmp.get('v.name')] = inputCmp.get('v.value');
                                }else{
                                    requiredFields[inputCmp.get('v.name')] = '';
                                } 
                            }
                        }, true);
                        ////console.log('required fields value is:'+JSON.stringify(requiredFields));
                        component.set('v.requiredFields',requiredFields);
                        
                        var fieldValues = Object.values(requiredFields);
                        
                        if(isValidAge){
                            for(var i=0; i< fieldValues.length; i++){
                                if(fieldValues[i] == null || fieldValues[i] == ''){
                                    component.set('v.DisableNextSection', true);
                                    break;
                                }else{
                                    component.set('v.DisableNextSection', false);
                                }
                            }
                        }
                        else
                        {
                             component.set('v.DisableNextSection', true);
                        }
                        // console.log('form setting locale'+component.get('v.formSettings.Locale__c'));
                        // console.log('oca maailing state'+component.get('v.ocaRegistration.Business_Contact__r.MailingState'));
                        

                    }
                    catch (e){
                        //console.log('error is:'+e.message);
                    }
                }
            );
        
        }catch (e){
        //console.log(e.message)
    }
        
    },
	
    saveAndExit : function(component, event, helper) {
        if(component.get('v.ocaRegistration.Mexico_Business_type__c') == true ){
            var buttonSelection = 'saveAndExit';
         //   helper.updateAccountName(component, event, helper);
              helper.setownersformx(component, event, helper,buttonSelection);
              helper.saveAndExitHelper(component, event, helper);
          }else{
     //   helper.saveAndExitHelper(component, event);
         helper.saveAndExitHelper(component, event, helper);
          }
    },
    gotoPrevious : function(component) {
        try{
            var sectionIndex = component.get('v.SectionIndex');
            var previousSection = String(sectionIndex-1);
            //console.log('previous section index:'+previousSection);
            var ownerList = new Array();
            //console.log('owner at go back = ' + component.get('v.primeOCAOwner'));
            if(component.get('v.primeOCAOwner.email') != null){
                //console.log('years as owner = ' + component.get('v.primeOCAOwner.Contact__r.Years_As_Owner__c'));
                //console.log('social = ' + component.get('v.primeOCAOwner.Social_Security_Number__c'));
                ownerList.push(component.get('v.primeOCAOwner'));
            }
            component.set('v.ocaOwners', ownerList);
            component.set('v.ocaRegistration.Prior_Bankruptcy__c', component.get('v.PriorBankruptcyOption'))
            if(component.get('v.ocaRegistration.Are_you_oca_owner__c')!= undefined && component.get('v.ocaRegistration.Are_you_oca_owner__c')== true)
            {
                //console.log('Are you oca owner 19 '+ component.get('v.ocaRegistration.Are_you_oca_owner__c'));
                component.set('v.valueOfAreYouOwner','Yes'); 
            }
            else if(component.get('v.ocaRegistration.Are_you_oca_owner__c')!= undefined && component.get('v.ocaRegistration.Are_you_oca_owner__c')== false){
                //console.log('Are you oca owner 22 '+ component.get('v.ocaRegistration.Are_you_oca_owner__c'));
                component.set('v.valueOfAreYouOwner','No'); 
            }
             if(component.get('v.primeOCAOwner.Politically_Exposed__c')!= undefined && component.get('v.primeOCAOwner.Politically_Exposed__c')== true)
            {
                //console.log('PEP Previous '+ component.get('v.primeOCAOwner.Politically_Exposed__c'));
                component.set('v.PEPOptionValue','Yes'); 
            }
            else if(component.get('v.primeOCAOwner.Politically_Exposed__c')!= undefined && component.get('v.primeOCAOwner.Politically_Exposed__c')== false){
                //console.log('PEP Previous '+ component.get('v.primeOCAOwner.Politically_Exposed__c'));
                component.set('v.PEPOptionValue','No'); 
            }
            var jumpToSectionEvent = component.getEvent("goBack");
            jumpToSectionEvent.setParams({
                "currentStep": previousSection
            });
            jumpToSectionEvent.fire();
        }catch (e){
            //console.log('go back page error is: '+e.message);
        }
    
    },

    saveAndExitEvt : function(component, event, helper) {
        
        var screenDescription = event.getParam("description");
        var buttonDesc = event.getParam("buttonDesc");
    
        if(screenDescription == "CoApplicant" && buttonDesc == "SaveAndExit"){
            var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
                inputCmp.showHelpMessageIfInvalid();

               // console.log(`~~~ ${inputCmp.get('v.name')} -> ${inputCmp.get('v.value')}`);
        		if(inputCmp.get('v.value') == null || inputCmp.get('v.value') == ""){
                    return true && validSoFar;
        		}
        		else{
                	return validSoFar && inputCmp.get('v.validity').valid;
        		}
            }, true);
            if(allValid){
                // if(component.get('v.ocaRegistration.Mexico_Business_type__c') == true ){
                //     var buttonSelection = 'saveAndExit';
                //       helper.setownersformx(component, event, helper,buttonSelection);
                //   }
                 helper.saveAndExitHelper(component, event);
                
            }
            else {
                var resultsToast = $A.get("e.force:showToast");
                resultsToast.setParams({
                    "type": "error",
                    "mode": "sticky",
                    "title": $A.get("$Label.c.GC_OCA_Application_Title"),
                    "message": $A.get("$Label.c.GC_OCA_Invalid_Form_Error_Message")
                }); 
                resultsToast.fire();
                // Close the action panel
                var dismissActionPanel = $A.get("e.force:closeQuickAction");
                dismissActionPanel.fire();
            }
        }
	},
	nextSection : function(component, event, helper) {
        if(component.get('v.ocaRegistration.Mexico_Business_type__c') == true){
            var buttonSelection = 'next';
           // helper.updateAccountName(component, event, helper);
            helper.setownersformx(component, event, helper,buttonSelection);
         //   helper.updateAccountName(component, event, helper);
        }else{
		helper.nextSectionHelper(component, event, false);
        }
	},
    nextSectionEvt: function(component, event, helper){
          
        var screenDescription = event.getParam("description");
        var buttonDesc = event.getParam("buttonDesc");
		var coApplicantValid = event.getParam("isAllValid");

        // if(component.get('v.ocaRegistration.Mexico_Business_type__c') == true && screenDescription == "CoApplicant" && buttonDesc == "NextSection"){
        //  //console.log('in show coapp 342');  
        // //  if(component.get('v.valueOfAreYouOwner') == 'Yes')
        // //  {
        // //      helper.getUpdatedOCAfromChild(component, event, helper); 
        // //      console.log('inside updateOwner sucess:');
        // //  }
        // var buttonSelection = 'next';
        //  helper.setownersformx(component, event, helper,buttonSelection);
        //    }
        //  //helper.handleNextSectionFromLWC(component, event,helper,coApplicantValid);
        // else
         if(screenDescription == "CoApplicant" && buttonDesc == "NextSection"){
           
            helper.nextSectionHelper(component, event, coApplicantValid);
           
        }
    },
    
    checkContactCountry: function(component, event, helper) {
        var country = event.getSource().get('v.value');
        // console.log('at 309'+country);
        component.set('v.ocaRegistration.Business_Contact__r.MailingCountry',country);
        helper.stateCheck(component, country, "v.enableContactState", "Contact_State", "v.contactStateList", "v.stateDefault", "v.ocaRegistration.Business_Contact__r.MailingState");
    },
    checkPreviousHomeCountry: function(component, event, helper) {
        var country = event.getSource().get('v.value');
        helper.stateCheck(component, country, "v.enablePreviousHomeState", "Previous_Home_State", "v.previousHomeStateList","v.prevStateDefault", "v.primeOCAOwner.Previous_Home_State__c");
    },
    checkBirthCountry: function(component, event, helper){
        var country = event.getSource().get('v.value');
        //console.log('in 320=' + country);
        component.set('v.primeOCAOwner.Country_of_Birth__c',country);
		helper.stateCheck(component, country,"v.BirthEnableState","ownerBirthState","v.BirthStateList","v.StateBirthDefault","v.primeOCAOwner.State_of_Birth__c");
     },
      
    validateAllFields : function(component, event, helper){
        helper.itemsChangeHelper (component, event);
        helper.validateAllFieldsHelper(component, event, helper);

        //  console.log('isCatCard == '+component.get("v.isCatCard")); 
     if(component.get("v.isCatCard") == true){
        var percentOfOwner = component.get('v.primeOCAOwner.of_Ownership__c');
          //console.log('percentOfOwner11='+percentOfOwner);
        var appEvent = $A.get("e.c:OCA_CoApplicant_Evt"); 
        appEvent.setParams({"percentOfOwnership": percentOfOwner }); 
        appEvent.fire();       
     }   
  
       component.set('v.primeOCAOwner.Is_this_a_mobile_phone__c',component.get('v.UsedOption'));
    
    },
    validatePhone : function(component, event, helper){
        helper.validatePhoneHelper(component, event, helper);
    },
    updateCountryCode: function (component, event, helper) {
        var target = event.getSource();
        var inputVal = target.get("v.value");
        var code = inputVal.slice(0, 2);
        component.set('v.phoneCountryCode', code);
       // console.log('code: ', +code);
        component.set('v.ocaRegistration.Business_Contact__r.Phone', '');
    },

    onChangePriorBankruptcy: function(component, event, helper) {
        var target = event.getSource();
        var inputVal = target.get("v.value");
        //console.log('inputVal: ', inputVal);
        component.set('v.PriorBankruptcyOption',inputVal);
        component.set('v.ocaRegistration.Prior_Bankruptcy__c', component.get('v.PriorBankruptcyOption'));
                //console.log('pb' + component.get('v.PriorBankruptcyOption'));
                var pb = component.get('v.ocaRegistration.Prior_Bankruptcy__c');         
                if (pb == 'No' || pb === undefined){
                    component.set('v.displayBankruptcyReason', false);
                    component.set('v.ocaRegistration.Bankruptcy_Description__c','');
                }else{
                    component.set('v.displayBankruptcyReason', true);
                    
                }
        helper.validateAllFieldsHelper(component, event, helper);
        helper.itemsChangeHelper (component, event);
    },

     onChangePEP: function(component, event, helper) {
        var target = event.getSource();
        var inputVal = target.get("v.value");
        //console.log('inputVal: ', inputVal);
        //console.log('target: ', target);
        component.set('v.PEPOptionValue',inputVal);
        component.set('v.primeOCAOwner.Politically_Exposed__c', component.get('v.PEPOptionValue'));
        //console.log('pb' + component.get('v.PEPOptionValue'));

        helper.validateAllFieldsHelper(component, event, helper);
        //helper.itemsChangeHelper (component, event);
    },

    onChange: function(component, event, helper) {
         //console.log("In all valid ");
        var target = event.getSource();
        var inputVal = target.get("v.value");
       
        if(inputVal){
            if(!$A.util.hasClass(target,'value-added')){
                $A.util.addClass(target,'value-added');
            }
        }else{
            if($A.util.hasClass(target,'value-added')){
                $A.util.removeClass(target,'value-added');
            }
        }
        helper.validateAllFieldsHelper(component, event, helper);
    },

    showEquiFaxPopup: function (component, event, helper) {
        var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
          inputCmp.showHelpMessageIfInvalid();
          return validSoFar && inputCmp.get('v.validity').valid;
        }, true);
        component.set('v.showSuccessMsg', false);
        component.set('v.showFailMsg', false);
        component.set("v.isSpinner",true);

        if (allValid) {
            //console.log("In all valid ");
        var oca = component.get('v.ocaRegistration');
        var owners =  component.get('v.ocaOwners');
       var getApplication = component.get("c.EIDCallout");
   
       getApplication.setParams({
        "ocaRecord" : JSON.stringify(oca),
        "owner" : JSON.stringify(owners)
    });
   
       getApplication.setCallback(this, function(actionResult) { 
           var state = actionResult.getState();
           var error = actionResult.getError();

           if (state === "SUCCESS") {
               var application = actionResult.getReturnValue();
             
                 if(typeof application == '' || application == null || application == 'undefined'|| application.status.statusCode != '200' ){
                   component.set('v.showFailMsg', true);
                   component.set('v.showEquiFaxModal', false);
                   component.set("v.isSpinner", false);
               }
               else {
                    // console.log('check response1 222--' + application);
                   component.set('v.QuestionnaireResponse', application);
                   component.set('v.QuestionnaireResponseStr', JSON.stringify(application));
                
                   component.set('v.showEquiFaxModal', true);
                   component.set("v.isSpinner", false);

               }
           }
       });
            $A.enqueueAction(getApplication);
    }else {
          	var resultsToast = $A.get("e.force:showToast");
            resultsToast.setParams({
                "type": "error",
                "mode": "pester",
                "title": $A.get("$Label.c.GC_OCA_Application_Title"),
                "message": $A.get("$Label.c.GC_OCA_Invalid_Form_Error_Message"),
                "duration" : 5000
            }); 
            resultsToast.fire();
            component.set("v.isSpinner", false);
            // Close the action panel
            var dismissActionPanel = $A.get("e.force:closeQuickAction");
            dismissActionPanel.fire();
        }
    },

    handleChange: function (component, event, helper) {
        //component.set(event.getSource().get('v.id'), event.getSource().get('v.value'));       
      
         var toggle = event.getSource().get('v.value');
         var ocaRegistration = JSON.parse(JSON.stringify(component.get("v.ocaRegistration")));
        // console.log('toggle' + toggle);
         if(toggle = 'No') {
            component.set('v.ocaRegistration.Bankruptcy_Description__c', "");
         }    else {          
                     component.set(event.getSource().get('v.id'), event.getSource().get('v.value'));
         }
         helper.validateAllFieldsHelper(component, event, helper);
         //helper.hideFieldLabel(component, event, helper);

     },
     handleGenderChange: function (component, event, helper) {
        //component.set(event.getSource().get('v.id'), event.getSource().get('v.value'));       
         var selectedValue = event.getSource().get('v.value');
          component.set('v.genderSelectedValue',selectedValue);
          helper.validateAllFieldsHelper(component, event, helper);
     },
    hideEquiFaxPopup: function (component, event, helper) {
        component.set('v.showEquiFaxModal', false);
   
    },
   
    handleValidate : function (cmp, event, helper){
        var target = event.getSource();
        var inputVal = target.get("v.value");
        // console.log('value'+inputVal);
   // var val = num.get("v.value");
 if (inputVal != null &&  inputVal != 'undefined' && inputVal.length < 9){
   
    cmp.set("v.minValue",9);
        
    } 
},
handleValidateForCurf : function (cmp, event, helper){
    var target = event.getSource();
    var inputVal = target.get("v.value");
     var regex = /^[a-zA-Z0-9]+$/;
     var containsAlphaNum = inputVal.match(regex);
    if (target.get("v.name").includes("Tax_ID_Required__c") && (containsAlphaNum == null)) {
         var errorLabel = $A.get("$Label.c.GC_OCA_CA_EighteenDigit_Error");
         target.setCustomValidity(errorLabel);
         target.reportValidity();
      }
   else if (inputVal != null &&  inputVal != 'undefined' && inputVal.length != 18){
     cmp.set("v.minValue",18);
     var errorLabel = $A.get("$Label.c.GC_OCA_CA_EighteenDigit_Error");
    //console.log('target= ' + target);
     //var phoneInput = component.find("Social_Security_Number__c");
     target.setCustomValidity(errorLabel);

      target.reportValidity();
    }
   else{
   //console.log('target 407= ');
   target.setCustomValidity('');
    target.reportValidity();
   }
    
 
},

handleValidateForRFC : function (cmp, event, helper){
    var target = event.getSource();
    var inputVal = target.get("v.value");
     var regex = /^[a-zA-Z0-9]+$/;
     var containsAlphaNum = inputVal.match(regex);
    if (target.get("v.name").includes("FederalTaxIDNumber") && (containsAlphaNum == null)) {
       var errorLabel = $A.get("$Label.c.GC_OCA_CA_ThirteenDigit_Error");
         target.setCustomValidity(errorLabel);
         target.reportValidity();
      }
   else if (inputVal != null &&  inputVal != 'undefined' && inputVal.length > 13){
     cmp.set("v.minValue",18);
    var errorLabel = $A.get("$Label.c.GC_OCA_CA_ThirteenDigit_Error");
     target.setCustomValidity(errorLabel);
     target.reportValidity();
   }
  else{
   //console.log('target 407= ');
   target.setCustomValidity('');
   target.reportValidity();
  }
    
 
},

handleClick: function (cmp, event, helper) {
    // console.log('In handleClick');
     var isFrenchTabClicked = event.getParam('isFrenchTabClicked');
     cmp.set("v.isFrenchTabClicked", isFrenchTabClicked);
    //  component.set("v.isSpinner",true);
    if(!cmp.get("v.frenchTranslation"))
     helper.getLabelTranlations(cmp,event,helper);
    
     }, 

     setOwner : function(component, event, helper) {
        var selectedValue = event.getParam("value");
        //console.log('Selectedvalue: '+ selectedValue);
        component.set('v.valueOfAreYouOwner',selectedValue);
        if (selectedValue == 'Yes')
        {
            component.set('v.ocaRegistration.Owner_Type__c', 'Principal');    
            component.set('v.ocaRegistration.Are_you_oca_owner__c',true);
            component.set('v.primeOCAOwner.Is_Primary__c', true);
            component.set('v.primeOCAOwner.Related_Party_Type__c','Owner1');  
            var ocaId = component.get('v.ocaRegistration.Id');
            var child = 'GC_OCA_Primary_Applicant1';
            var updatedOCA = component.get('c.createOwner');
            updatedOCA.setParams({ ocaId: ocaId,
                                   child: child,
                                   areYouOwnerVal:true 
                                });
            updatedOCA.setCallback(this, function (updateOCAResponse) {
                //console.log('return value = ' + JSON.stringify(updateOCAResponse.getReturnValue()));
                var state = updateOCAResponse.getState();
                // console.log('in 341 parent method'+state);
                if (state === "SUCCESS") {
                    var UpdateOCAResult = updateOCAResponse.getReturnValue();
                     //console.log('model family result From server in OCA Component: ' + JSON.stringify(UpdateOCAResult));
                     // added specific to mexico
                    if(component.get('v.ocaRegistration.Mexico_Business_type__c') == false)
                    {

                    helper.getUpdatedOCAfromChild(component, event, helper);
                    }
                    //if (callback) callback(updateOCAResponse.getReturnValue());
                } else if (state === "ERROR") {
                    var errors = response.getError();
                    if (errors) {
                        if (errors[0] && errors[0].message) {
                            //console.log("Error message: " + errors[0].message);
                        }
                    } else {
                        //console.log("Unknown error");
                    }
                }
            });
            $A.enqueueAction(updatedOCA);
        } 
        else
        {
            component.set('v.primeOCAOwner.Is_Primary__c', false);
            component.set('v.ocaRegistration.Owner_Type__c', 'Owner'); 
            component.set('v.ocaRegistration.Are_you_oca_owner__c', false);   
            component.set('v.primeOCAOwner.Related_Party_Type__c','Primary');  
            component.set('v.primeOCAOwner.Politically_Exposed__c',false);
            component.set('v.PEPOptionValue',undefined); 
         //   console.log('im in else no:'+  component.get('v.ocaRegistration.Are_you_oca_owner__c') ); 
            helper.validateAllFieldsHelper(component, event, helper);
        }
      
        helper.checkifOwner(component,helper,event,selectedValue);
        helper.itemsChangeHelper (component, event);
        helper.validateAllFieldsHelper(component, event, helper);
        //console.log('Are you oca owner '+ component.get('v.ocaRegistration.Are_you_oca_owner__c'));          
        },
        handleNextSectionFromLWC : function(component, event, helper) {
            var ownerData = event.getParam("owner");
            //need to uncomment all commented code when Owner esection comeback
          //  console.log('message from lWC'+JSON.stringify(messageFromLWC));

          // if(component.get('v.ocaRegistration.Are_you_oca_owner__c')== true){
            component.set('v.ocaRegistration.Are_you_oca_owner__c',true);
           // component.set('v.ocaRegistration.Business_Contact__r.FirstName',ownerData.ownerFirstName);
         //   component.set('v.ocaRegistration.Business_Contact__r.LastName',ownerData.ownerLastName);
          //  component.set('v.ocaRegistration.Business_Contact__r.Middle_Name__c',ownerData.ownerMiddleName);
          //  component.set('v.primeOCAOwner.Second_Last_Name__c',ownerData.ownerSecondLastName);
            component.set('v.primeOCAOwner.Is_Primary__c',true);
            component.set('v.primeOCAOwner.of_Ownership__c',ownerData.owenerPercentage);
            component.set('v.primeOCAOwner.Individual_Tax_Id__c',ownerData.ownerRFC);
            component.set('v.primeOCAOwner.Politically_Exposed__c',ownerData.owenerPoliticalyExpose);
            component.set('v.primeOCAOwner.Related_Party_Type__c','');
          // }
          //  component.set('v.primeOCAOwner',messageFromLWC);
        //    }else{
        //      component.set('v.primeOCAOwner.Related_Party_Type__c','Primary');
        //    }
           // console.log('message from owner'+  component.get('v.primeOCAOwner.Related_Party_Type__c'));
            helper.nextSectionHelper(component, event, true);
        // Update the attribute in the Aura component
        //component.set("v.receivedMessage", messageFromLWC);
        },
        
        handleBackSectionFromLWC : function(component, event, helper) {
         var messageFromLWC = event.getParam("message");
         //console.log('message from lWC'+messageFromLWC);
         component.set("v.showAdditionalOwnerSection",false);
         component.set('v.removeDatePickerLabel',true);
        // var showCoappPage = component.get('v.showAdditionalOwnerSection');
         var showCoApplicantPage = $A.get("e.c:GC_OCA_AdditionalCoappEvent");
         showCoApplicantPage.setParams({ "showCoappPage": component.get('v.showAdditionalOwnerSection')});
         showCoApplicantPage.fire();
       
        }
})