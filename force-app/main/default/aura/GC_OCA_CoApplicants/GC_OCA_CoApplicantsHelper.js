({
	getUpdatedApplicants : function(component, event, helper) {
        //console.log('in getUpdatedApplicants ');
        //return new Promise($A.getCallback(function (resolveHandler){
        var parentMethod = component.get('v.parentMethod');
        // console.log('Check Parent Method', parentMethod);
        var oca = component.get('v.ocaRegistration');
        var principalCount = 0;
        var totalOwnership = 0;
        var isPrimary = false; 
        var Cat_Card_Record_Type = 'Cat Card Record Type';
        var Partnership = 'Partnership';
        var triggerNextValidation = component.get("v.triggerNextValidation");
        var percentageOfPrimaryOwner = parseInt(component.get("v.percentageOfPrimeOwner"));
        //console.log('percentageOfPrimaryOwner 13'+ percentageOfPrimaryOwner);
        try{
            parentMethod.getApplicants(oca, isPrimary, function(result){
                var ownerList = result;
                /* START: #55858 - checking condition for OCA AU */
                /*console.log('[#] CheckValue >>> \n '
                            + 'ownerList >> ' + JSON.stringify(ownerList) + '\n\n'
                            + 'ownerList.length >> ' + ownerList.length + '\n\n'
                            + 'oca >> ' + JSON.stringify(oca) + '\n\n'
                            + 'OCA_Locale__c >> ' + oca.OCA_Locale__c + '\n\n'
                            + 'Business_Type__c >> ' + oca.Business_Type__c + '\n\n'
                            + 'Are_you_oca_owner__c >> ' + oca.Are_you_oca_owner__c + '\n\n'
                            + 'totalOwnership >> ' + totalOwnership + '\n\n'
                            + 'percentageOfPrimaryOwner >> ' + percentageOfPrimaryOwner + '\n\n'
                           );*/
                if(oca.OCA_Locale__c == 'en_AU' || oca.Are_you_oca_owner__c == false || ownerList.length>0){
                    component.set('v.checkCoAppli',false);
                }
                /* END: #55858 - checking condition for OCA AU */
                if(ownerList.length>0){
                    /* START: #55858 - Sending flag to controller.js to check coapplicant */
                    component.set('v.checkCoAppli',true);
                    /* END: #55858 - Sending flag to controller.js to check coapplicant */
                    var percentageOfPrimaryOwner = parseInt(component.get("v.percentageOfPrimeOwner"));
                    if(ownerList[0].isPrimary == 'true'){
                        var primeOwnerList = ownerList.splice(0,1);
                      //  console.log('applicant list after prime owner splice is:'+JSON.stringify(ownerList));
                        component.set('v.primeOwner', primeOwnerList);
                        principalCount++;
                        totalOwnership +=parseInt(primeOwnerList[0].owner.of_Ownership__c);
                        if (isNaN(totalOwnership)){
                            totalOwnership = 0;
                        }
                        //console.log('triggerNextValidation 29= ' + triggerNextValidation);
                       // console.log('percentageOfPrimaryOwner 30 ' + percentageOfPrimaryOwner);

                        
                      
                    }
                    if(triggerNextValidation && percentageOfPrimaryOwner != 0 ){
                           // console.log('in 33');
                            totalOwnership = percentageOfPrimaryOwner;
                        	principalCount++;
                            //console.log('totalOwnership 33'+ totalOwnership);
                    }
                    ownerList.forEach(item => {
                        totalOwnership = isNaN(totalOwnership) ? 0 :totalOwnership;
                        if (item.owner.Co_Applicant_Type__c == 'Individual'){
							principalCount++;
						}
						if (item.owner.of_Ownership__c){
                        	totalOwnership += parseInt(item.owner.of_Ownership__c);
                    	}              
                        
                      //  console.log('ownership after each = ' + JSON.stringify(ownerList));
                    });
                    // added for mx 
                     if(oca.Mexico_Business_type__c == true){
                        // console.log('in Mexico_Business_type__c 1 ');
                         let coApplicants = [];
                      //   console.log('ownerList after each = ' +isEmpty(ownerList));
                       //  if(ownerList != ''|| ownerList != null){
                        if (ownerList && ownerList.length > 0) {
                         ownerList.forEach(item => { 
                            //console.log('ownerList after each = ' + item.owner);
                             if (item.owner.Co_Applicant_Type__c !='' && item.owner.Co_Applicant_Type__c !=undefined ){
                                 coApplicants.push(item);
                                // console.log('coApplicants after each = ' + JSON.stringify(coApplicants));
                                 component.set('v.coApplicantList',coApplicants);
                            }else{
                              
                                component.set('v.coApplicantList',coApplicants);
                            }
                        });
                    //     console.log('in Mexico_Business_type '+JSON.stringify(coApplicants));
                      }
                         else{
                            //console.log('ownerList after each in else = ' +ownerList);
                        component.set('v.coApplicantList',ownerList);
                       }
                    } else{
                     component.set('v.coApplicantList',ownerList);
                     }
                  
                }
                else if(triggerNextValidation){
                    var percentageOfPrimaryOwner = parseInt(component.get("v.percentageOfPrimeOwner"));
                    //totalOwnership +=parseInt(primeOwnerList[0].owner.of_Ownership__c);
                    //console.log('percentageOfPrimaryOwner50-->'+ percentageOfPrimaryOwner);
                    if (isNaN(percentageOfPrimaryOwner)){
                      //  console.log('here in Nan');
                       // console.log('v.ocaRegistration.Owner_Type__c = '+component.get('v.ocaRegistration.Owner_Type__c'));
                        totalOwnership = 0;
                    }
                    else if(triggerNextValidation && percentageOfPrimaryOwner != 0 ){
                			principalCount++;
                            totalOwnership = percentageOfPrimaryOwner;
                          //  console.log('ownership after primary 53 = ' + totalOwnership);
                        }
                        else if(percentageOfPrimaryOwner == 0){
                            totalOwnership = percentageOfPrimaryOwner;
                           // console.log('ownership after primary 53 = ' + totalOwnership);
                        } 
                    component.set('v.primeOwner', []);
                    component.set('v.coApplicantList', []);
                }
               
                 //console.log('Co-Applicants data is:'+JSON.stringify(component.get('v.coApplicantList')));
                //console.log('total ownership % = '+ totalOwnership);
              //  console.log('nubmer of principals = ' + principalCount);
             //console.log('v.ocaRegistration.Owner_Type__c = '+component.get('v.ocaRegistration.Owner_Type__c'));
                if (component.get('v.ocaRegistration.Owner_Type__c') == 'Principal') {
                   // console.log('~~~ record Type = '+component.get('v.ocaRegistration.Owner_Type__c'));
                   // console.log('~~~ Busiess Type = '+component.get('v.ocaRegistration.Business_Type__c'));
                   // console.log('~~~ record Type = '+component.get('v.coApplicantList').length);
                  
                    /* if (principalCount < 1 ){
                         component.set('v.DisableNextSection', true);                    
                     }else{
                         component.set('v.DisableNextSection', false); 
                     }*/

                    if ((component.get('v.ocaRegistration.RecordType.Name') == Cat_Card_Record_Type) &&
                        (component.get('v.ocaRegistration.Business_Type__c') == Partnership) &&
                        ((component.get('v.coApplicantList').length <= 0))) {
                        component.set('v.DisableNextSection', true);
                    }
                    else if (totalOwnership >= component.get('v.formSettings.Co_Ownership__c') && principalCount > 0) {
                        //console.log('Im inside the catcard owner 96'+totalOwnership );
                        component.set('v.DisableNextSection', false);
                    }else if(component.get('v.ocaRegistration.Mexico_Business_type__c') == true){
                        component.set('v.DisableNextSection', false);
                    } else {
                       // console.log('Im inside the catcard owner 99'+totalOwnership );
                        component.set('v.DisableNextSection', true);
                    }
                }

                
               else if (component.get('v.ocaRegistration.Owner_Type__c') == 'Owner') {
                  
                    if ((component.get('v.ocaRegistration.RecordType.Name') == Cat_Card_Record_Type) &&
                        (component.get('v.ocaRegistration.Business_Type__c') == Partnership) &&
                        ((component.get('v.coApplicantList').length <= 0))) {
                            //console.log('inside partnership')
                        component.set('v.DisableNextSection', true);
                    }
                    else if (totalOwnership >= component.get('v.formSettings.Co_Ownership__c') && principalCount > 0 && percentageOfPrimaryOwner != 0) {
                       // console.log('Im inside the catcard owner else if 114'+component.get('v.OwnershipPercentage'));
                        
                                component.set('v.DisableNextSection', false);
                            
                        
                    } else if(percentageOfPrimaryOwner == 0 && component.get('v.OwnershipPercentage') >= component.get('v.formSettings.Co_Ownership__c')){
                        component.set('v.DisableNextSection', false);
                        component.set('v.PrimaryApplicantNextDisabled',false)
                    }
                    else {
                       // console.log('Im inside the catcard 132');
                        var  totalOwnershipOfCoapp = 0;
                        //console.log('Im inside the catcard 134'+JSON.stringify(ownerList));
                            ownerList.forEach(item => {    
                                if (item.owner.Is_Primary__c == false){
                                    //console.log('Im inside the catcard 135');
                                    totalOwnershipOfCoapp += parseInt(item.owner.of_Ownership__c);
                                   //console.log('Im inside the catcard 138'+totalOwnershipOfCoapp);
                                } 
                            });
                    if ((component.get('v.ocaRegistration.RecordType.Name') == Cat_Card_Record_Type)){
                      if (totalOwnershipOfCoapp >= component.get('v.formSettings.Co_Ownership__c') && principalCount > 0){
                         component.set('v.DisableNextSection', false);
                        component.set('v.PrimaryApplicantNextDisabled',false)
                        } else if(component.get('v.ocaRegistration.Mexico_Business_type__c') == true){
                            component.set('v.DisableNextSection', false);
                        } else {
                            //console.log('Im inside the catcard 167');
                            component.set('v.DisableNextSection', true);
                        }

                    }
                    
                }



                } else   if ((component.get('v.ocaRegistration.RecordType.Name') == Cat_Card_Record_Type) &&
                    (component.get('v.ocaRegistration.Business_Type__c') == Partnership)) {
                    if  ((component.get('v.coApplicantList').length <= 0)) {
                       // console.log('Im inside the catcard 180');
                        component.set('v.DisableNextSection', true);
                   
                }
                  else{
                   
                    if (totalOwnership >= component.get('v.formSettings.Co_Ownership__c') && principalCount > 0) {
                        //console.log('Im inside the catcard owner 96'+totalOwnership );
                        component.set('v.DisableNextSection', false);
                    } else {
                       // console.log('Im inside the catcard 190');
                        component.set('v.DisableNextSection', true);
                    }
                   
                  }
                
                  } 

                  else if(component.get('v.ocaRegistration.Mexico_Business_type__c') == true)
                  {
                    component.set('v.DisableNextSection', false);
                  }  
                  else{
                   
                     if ((totalOwnership >= component.get('v.formSettings.Co_Ownership__c') && principalCount > 0 && component.get('v.ocaRegistration.Business_Type__c') != Partnership))  {
                        //console.log('new if');
                        component.set('v.DisableNextSection', false);
                    } 
                    else {
                        //console.log('new else');
                        component.set('v.DisableNextSection', true);
                    }
                }
                
                //resolveHandler('Nested Promise Resolved:::::');
            });
        }catch(e){
            // console.log('error isssss:'+e.message);
        }
        //}));
	},
    manageApplicants : function(component, event, helper, owner, actionName) {
        //return new Promise($A.getCallback(function(resolve) {
            //console.log('in manageApplicants');
            var parentMethod = component.get('v.parentMethod');
            var self = this;
            var ocaId = component.get('v.ocaRegistration.Id');
            try{
                parentMethod.manageApplicantInfo(owner, ocaId, actionName, function(result){
                    //console.log('applicant status?:'+JSON.stringify(result));
                    if(result == 'success'){
                        self.getUpdatedApplicants(component, event, helper);/*.then(
                            function(resolveHandler){
                                resolve('Resolved');
                            }
                        );*/
                    }
                });
            }catch(e){
                //console.log('error isssss:'+e.message);
            }
        //}));
	},
    requiredFields : function(component, event, helper){
        var requiredFields = new Map ();
        //component.set('v.requiredFields',{});
        var reqFieldsObj = component.get('v.requiredFields');
        for (var member in reqFieldsObj) delete reqFieldsObj[member];
        var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
            if(inputCmp.get('v.required') ){
                var fieldName = inputCmp.get('v.name');
                if (!inputCmp.get('v.name').includes("Country") && !inputCmp.get('v.name').includes("State") ){
                    if (inputCmp.get('v.value') == null || inputCmp.get('v.value') == '' || inputCmp.get('v.value') == 'undefined' || inputCmp.get('v.value') === undefined){
                        inputCmp.set('v.variant', "label-hidden");
                    }else{
                        inputCmp.set('v.variant', "");
                    }
                }            
                //console.log(inputCmp.get('v.name')+':::::::::::'+inputCmp.get('v.value'));
                if(!$A.util.isEmpty(inputCmp.get('v.value'))){
                    requiredFields[inputCmp.get('v.name')] = inputCmp.get('v.value');
                }else{
                    requiredFields[inputCmp.get('v.name')] = '';
                } 
                
            }
        }, true);
        component.set('v.requiredFields', requiredFields);
        var fieldValues = Object.values(requiredFields);
        
        for(var i=0; i< fieldValues.length; i++){
            if(fieldValues[i] == null || fieldValues[i] == ''){
                component.set('v.DisableSaveButton', true);
                break;
            }else{
                component.set('v.DisableSaveButton', false);
            }
        }
        //console.log('required fields value is:'+JSON.stringify(component.get('v.requiredFields')));
    
    },
    resetFormFields : function (component, event, helper){
        component.set('v.FirstName', '');
        component.set('v.LastName', '');
        component.set('v.SecondLastName', '');
        component.set('v.MiddleName', '');
        component.set('v.Email', '');
        component.set('v.OwnershipPercentage', '');
        component.set('v.DriversLicenseState', '');
        component.set('v.DriversLicenseNumber', '');
        component.set('v.BusinessName', '');
    },
    resetCoApplicantType : function (component, event, helper){
        if(component.get('v.ocaRegistration.Owner_Type__c') == 'Owner' ){
            component.set('v.CoApplicantTypeOption' , 'Owner');
        }else{
            component.set('v.CoApplicantTypeOption' , 'Principal');
        }
		//console.log('coapp option == ' + component.get('v.CoApplicantTypeOption'));
        if(component.get('v.CoApplicantTypeOption') == 'Owner' ){
            component.set('v.displayCoSinger', false);
            component.set('v.displayBusinessName', false);
            component.set('v.firstNameRequired', true);
            component.set('v.lastNameRequired', true);
            component.set('v.MiddleNameRequired', true);
            component.set('v.SecondLastNameRequired', true);
            component.set('v.ownershipRequired', true);
            component.set('v.businessNameRequired', false);
        }else if(component.get('v.CoApplicantTypeOption') == 'Principal'){
            component.set('v.displayCoSinger', false);
            component.set('v.displayBusinessName', false);
            component.set('v.firstNameRequired', true);
            component.set('v.lastNameRequired', true);
            component.set('v.MiddleNameRequired', true);
            component.set('v.SecondLastNameRequired', true);
            component.set('v.businessNameRequired', false);
       }else{
            component.set('v.displayCoSinger', true);
            component.set('v.displayBusinessName', false);
           	component.set('v.businessNameRequired', false);
       }
    },
    confirmDelete : function (component, event, helper){
		component.set('v.closeModal', true);       
    },
    
    handleCoApplicantHelper_old : function (component, event, helper){       
        if(component.get('v.CoApplicantTypeOption') == 'Owner' || component.get('v.CoApplicantTypeOption') == 'Principal' ){
           if (component.get('v.CoApplicantTypeOption') == 'Owner' ){
                component.set('v.displayOwnership', true);
                if (component.get('v.formSettings.Ownership_Percentage_Required__c') == true){
                    component.set('v.ownershipRequired', true);
                }else{
                    component.set('v.ownershipRequired', false);
                    
                }
           }
           else {
                component.set('v.displayOwnership', false);
            }
            
            if (component.get('v.formSettings.First_Name_Required__c') == true){
                component.set('v.firstNameRequired', true);            	
            }else{
                component.set('v.firstNameRequired', false);        	
            }
            if (component.get('v.formSettings.Last_Name_Required__c') == true){
                component.set('v.lastNameRequired', true);            	
            }else{
                component.set('v.lastNameRequired', false);        	
            }
            if (component.get('v.formSettings.Middle_Name_Required__c') == true){
                component.set('v.MiddleNameRequired', true);            	
            }else{
                component.set('v.MiddleNameRequired', false);        	
            }
            if (component.get('v.formSettings.Second_Last_Name_Required__c') == true){
                component.set('v.SecondLastNameRequired', true);            	
            }else{
                component.set('v.SecondLastNameRequired', false);        	
            }

            component.set('v.displayCoSinger', false);
            component.set('v.displayBusinessName', false);
            component.set('v.businessNameRequired', false);
            
            //component.set('v.CoSignerTypeOption', '');
            component.set('v.coSignerTypeRequired', false);
                    //console.log('cosigner required in owner section? ' + component.get('v.coSignerTypeRequired'));
            
        }else if(component.get('v.CoApplicantTypeOption') == 'Principal'){
            component.set('v.displayCoSinger', false);
            component.set('v.displayBusinessName', false);
            component.set('v.displayOwnership', false);
			//component.set('v.CoSignerTypeOption', '');
            component.set('v.coSignerTypeRequired', false);        
        }else{
            component.set('v.displayCoSinger', true);
            component.set('v.displayBusinessName', false);
            component.set('v.displayOwnership', false);
            component.set('v.ownershipRequired', false);        
            if (component.get('v.formSettings.Co_Signer_Type_Required__c') == true){
                component.set('v.coSignerTypeRequired', true);
            }else{
                component.set('v.coSignerTypeRequired', false);
            }          
        }
		//console.log('cosigner required? ' + component.get('v.coSignerTypeRequired'));
        //console.log('ownership required? ' +component.get('v.ownershipRequired'));  
        //helper.requiredFields(component, event, helper);
    },
     handleCoApplicantHelper : function (component, event, helper){
        //helper.resetFormFields(component, event, helper);
        if(component.get('v.CoApplicantTypeOption') == 'Individual' ){
            component.set('v.displayCoSinger', true);
            component.set('v.displayBusinessName', false);
            component.set('v.displayOwnership', true);
           // if(component.get("v.ocaRegistration.Business_Type__c") == 'Corporation' && 
           //     component.get("v.ocaRegistration.Account__r.ShippingCountry") == 'CA'){
           //     component.set('v.displayOwnership', false);
           // }
            component.set('v.ownershipRequired', true); 
        }else{
            component.set('v.displayCoSinger', true);
            component.set('v.displayBusinessName', true);
            component.set('v.displayOwnership', false);
            component.set('v.ownershipRequired', false); 
        }
		if (component.get('v.formSettings.Business_Name_Required__c') == true && component.get('v.CoApplicantTypeOption') == 'Business'){                    	
            component.set('v.firstNameRequired', false);
            component.set('v.lastNameRequired', false);
            component.set('v.MiddleNameRequired', false);
            component.set('v.SecondLastNameRequired', false);
            component.set('v.businessNameRequired', true);                   		
		}else {
			component.set('v.businessNameRequired', false);
		}
		if (component.get('v.formSettings.First_Name_Required__c')&& component.get('v.CoApplicantTypeOption') == 'Individual'){
			component.set('v.firstNameRequired', true);
			component.set('v.businessNameRequired', false);	
		}else{
			component.set('v.firstNameRequired', false);
		}
        if (component.get('v.formSettings.Last_Name_Required__c')&& component.get('v.CoApplicantTypeOption') == 'Individual'){
			component.set('v.lastNameRequired', true);
			component.set('v.businessNameRequired', false);	
		}else{
			component.set('v.lastNameRequired', false);
		}
        if (component.get('v.formSettings.Middle_Name_Required__c')&& component.get('v.CoApplicantTypeOption') == 'Individual'){
			component.set('v.MiddleNameRequired', true);
			component.set('v.businessNameRequired', false);	
		}else{
			component.set('v.MiddleNameRequired', false);
		}
        if (component.get('v.formSettings.Second_Last_Name_Required__c')&& component.get('v.CoApplicantTypeOption') == 'Individual'){
			component.set('v.SecondLastNameRequired', true);
			component.set('v.businessNameRequired', false);	
		}else{
			component.set('v.SecondLastNameRequired', false);
		}
        //helper.requiredFields(component, event, helper);
    },
    validateAllFieldsHelper : function(component, event, helper){
        try{
            if(event.getSource().get('v.required')){
                
                var fieldValue = event.getSource().get('v.value');
                var fieldName = event.getSource().get('v.name');
                component.set('v.isDuplicateEmail', false);
                
                var regExpEmailformat = /^(([^<>()\[\]\\.,;:\s@"]+(\.[^<>()\[\]\\.,;:\s@"]+)*)|(".+"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$/;                  	
                var fieldNameValueMap = component.get('v.requiredFields');
                fieldNameValueMap[fieldName] = fieldValue;
                component.set('v.requiredFields',fieldNameValueMap);
                //console.log('map values is:'+JSON.stringify(fieldNameValueMap));
                var validEmail = false;
                var fieldValues = Object.values(fieldNameValueMap);
                //console.log('email map value = ' +fieldNameValueMap['Email_Required__c']);

                // 72297: Start: Check field validity
                var isValidFieldInputs = true;
                if(fieldNameValueMap['First_Name_Required__c'] != '' || fieldNameValueMap['Last_Name_Required__c'] != '' ||
                   fieldNameValueMap['Email_Required__c'] != '' || fieldNameValueMap['Ownership_Percentage_Required__c'] != ''
                ) {
                    // console.log('OCA Registration', component.find('ocaRegistration'));
                    var ocaInputComp = component.find('ocaRegistration');
                    for(var i=0;i<ocaInputComp.length;i++) { 
                        if(ocaInputComp[i].get("v.validity").valid == false) {
                            isValidFieldInputs = false;
                            break;
                        }
                    }
                    // console.log('isValidFieldInputs ', isValidFieldInputs);
                }
                // End: Check field validity
                
                if(fieldNameValueMap['Email_Required__c'].match(regExpEmailformat)){
                    var txtEmail;
					var txtEmailValue;
                    var allComp = component.find('ocaRegistration');
                    for(var i=0;i<allComp.length;i++){
                        if(allComp[i].get("v.name") == "Email_Required__c"){
                            txtEmail = allComp[i];
							txtEmailValue = allComp[i].get("v.value");
                            break;
                        }
                    }
                    
                    var emailDiffMessage = $A.get("$Label.c.GC_OCA_CoApplicantEmail_Diff");
                    if(component.get("v.ocaRegistration.Business_Contact__r.Email") != undefined){
                        var primaryApplicantEmail = component.get("v.ocaRegistration.Business_Contact__r.Email");
                        if(txtEmailValue === primaryApplicantEmail){
                            validEmail = false;
                            component.set('v.DisableSaveButton', true);
                            txtEmail.setCustomValidity(emailDiffMessage);                     
                            return;
                        }else{
                            // If email is valid, then remove validation message.
                            component.set('v.DisableSaveButton', false);
                            txtEmail.setCustomValidity("");
                    		validEmail = true;
                        }
                    }
                    
                    if(component.get('v.coApplicantList').length > 0){
                        for (var i = 0; i < component.get('v.coApplicantList').length; i++) {
                            var coApplicantEmail = component.get("v.coApplicantList")[i].owner.Business_Email__c;
                            var coApplicantRecId = component.get("v.coApplicantList")[i].owner.Id;
                            var coApplicantUpdateId = component.get('v.curretCoAppEditRecId');
                            if(txtEmailValue == coApplicantEmail && coApplicantRecId != coApplicantUpdateId){
                                validEmail = false;
                                component.set('v.DisableSaveButton', true);
                                txtEmail.setCustomValidity(emailDiffMessage);                   
                                return;
                            }
                        }
                    }
                }else{
                    validEmail = false;
                    component.set('v.DisableSaveButton', true);
                }
                if(validEmail == true && isValidFieldInputs == true){
                    for(var i=0; i< fieldValues.length; i++){
                        if(fieldValues[i] == null || fieldValues[i] == ''){
                            component.set('v.DisableSaveButton', true);
                            break;
                        }else{
                            component.set('v.DisableSaveButton', false);
                        }
                	}
                } else {
                    component.set('v.DisableSaveButton', true);
                }
            }
            
        }catch (e){
            //console.log(e.message);
        } 
    },
    itemsChangeHelper: function (component, event) {

        var target = event.getSource();
        var inputVal = target.get("v.value");
        if (!target.get("v.name").includes("Country") && !target.get("v.name").includes("State")
            && !target.get("v.name").includes("Phone")){
            if (inputVal == null || inputVal == '' || inputVal == 'undefined') {
                //console.log('Im here in if item helper');
                target.set("v.variant", "label-hidden");
            }
            else {
                //console.log('Im here in else item helper');
                target.set("v.variant", "");
            }
        }
         if (target.get("v.name") == "DirectorDOB") {
           if (inputVal != null && inputVal != undefined && inputVal != '') {
               var currentDate = new Date().toJSON().slice(0,10)+' 01:00:00';
               var optimizedBirthday = target.get('v.value').replace(/-/g, "/");
               var myBirthday = new Date(optimizedBirthday);
               var myAge = ~~((Date.now(currentDate) - myBirthday) / (31557600000));
               var target = event.getSource();
               if(myAge < 18) {
                   isValidAge = false;
                   component.set('v.DisableNextSection', true);
                   target.setCustomValidity( $A.get( "$Label.c.GC_OCA_ErrorMessage_Age" ) );
                   target.reportValidity();
               }else{
                 //  component.set('v.DisableNextSection', false);
                   target.setCustomValidity('');
                   target.reportValidity();
               }
             // console.log('#######'+event.getSource().get("v.value"));
              
           }else{
               if(event.getSource().get('v.name').includes("DirectorDOB")){
                   //component.set('v.DisableNextSection', false);
                   target.setCustomValidity('');
                   target.reportValidity();   
               }
           }
       }



        // helper.validateInputFields(component,event,helper);
    },
    validateDirectorInputFields: function(component,event,helper) {
    var directorFields = component.find('directorId');
    var allValid = true;
    if (directorFields) {
        if (!Array.isArray(directorFields)) {
            directorFields = [directorFields];
        }
        for (var i = 0; i < directorFields.length; i++) {
            var field = directorFields[i];
            field.showHelpMessageIfInvalid();
            if (!field.get('v.validity').valid) {
                allValid = false;
            } else {
            }
        }
       } 
    //to enable and disable save button 
     if(allValid == true ){
         component.set('v.isSaving', true);
      }else{
    //    console
        component.set('v.isSaving', false);
      }
    // ✅ ADD THIS LINE!
    return allValid;
   },
 //  },
//    var allValid = (component.find('directorId') || []).reduce(function (validSoFar, inputCmp) {
//             console.log('in 584');
//             inputCmp.showHelpMessageIfInvalid();
//                         console.log('in 586');

//             return validSoFar && inputCmp.get('v.validity').valid;
//         }, true);
//    var firstNameCmp = component.find("DirectorFirstNameId");
//     var lastNameCmp = component.find("DirectorLastName");
//     var isValid = true;

//     if (firstNameCmp) {
//         firstNameCmp.showHelpMessageIfInvalid();
//         if (!firstNameCmp.get("v.validity").valid) {
//             isValid = false;
//         }
//     }

//     if (lastNameCmp) {
//         lastNameCmp.showHelpMessageIfInvalid();
//         if (!lastNameCmp.get("v.validity").valid) {
//             isValid = false;
//         }
//     }
    //  if(allValid == true ){
    //     component.set('v.isSaving', true);

    //  }else{
    //     console
    //     component.set('v.isSaving', false);

    //  }

    
//to get country setting of login user
        getCountrySettings : function(component, event, helper) {
            var action = component.get('c.getCountrySettingvalue');        
            action.setCallback(this, function(response){
                var state = response.getState(); // get the response state
                if(state == 'SUCCESS') {
                    component.set('v.countrySettings', response.getReturnValue());
                }
            });
            $A.enqueueAction(action);
        },

    
    handleRowActionForCoApplicant: function (component, event, helper) {
        var action = event.getParam('action');
        //console.log('action is:'+JSON.stringify(action));
        var row = event.getParam('row');

        //console.log('row is:'+JSON.stringify(row));
        switch (action.name) {
            case 'delete':
                //helper.manageApplicants(component, event, helper, row.owner, action.name);
                component.set('v.manageOwner',row.owner);
                helper.confirmDelete(component, event, helper);
                break;
            case 'edit':
                component.set('v.manageOwner', row.owner);
                component.set('v.CoApplicantTypeOption', row.owner.Co_Applicant_Type__c);
                //component.set('v.CoSignerTypeOption', row.owner.Co_Signer_Type__c); 
                //component.set('v.CoSignerTypeOption', row.owner.Co_Applicant_Type__c); 
                component.set('v.FirstName', row.owner.First_Name__c);
                component.set('v.LastName', row.owner.Last_Name__c);
                component.set('v.SecondLastName', row.owner.Second_Last_Name__c);
                component.set('v.MiddleName', row.owner.Middle_Name__c);
                component.set('v.BusinessName', row.owner.Business_Name__c); 
                component.set('v.Email', row.owner.Business_Email__c);
                component.set('v.OwnershipPercentage', row.owner.of_Ownership__c);
              //  console.log('OwnershipPercentage js 130'+component.get('v.OwnershipPercentage'));
                if(component.get('v.OwnershipPercentage') >= component.get('v.formSettings.Co_Ownership__c')){
                        //console.log('Im inside the 133');
                        component.set('v.DisableNextSection', false);
                    component.set('v.PrimaryApplicantNextDisabled',false);
                }
                component.set('v.DisplayAddCoapplicants', true);
                component.set('v.closeAddCoAppModal', true);
                component.set('v.curretCoAppEditRecId', row.id);
                component.set('v.HomeOwnerOption', row.owner.Are_you_a_Homeowner__c); 
				helper.handleCoApplicantHelper(component, event, helper);
				//if (component.get('v.CoApplicantTypeOption') == 'Co-Signer'){
                    //helper.handleCoSignerHelper(component, event, helper);
				//}   
				helper.requiredFields(component, event, helper);   
				helper.validateAllFieldsHelper(component, event, helper);
                //helper.itemsChangeHelper (component, event);
                break;
        }
       
        var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
            var fieldName = inputCmp.get('v.name');	
          //  console.log('r' + component.get(row.owner.Middle_Name__c));
            if (fieldName == 'Middle_Name_Required__c') {
                if(row.owner.Middle_Name__c != undefined || row.owner.Middle_Name__c!= '')
                {
                //console.log('Im here in if item helper 157');
                inputCmp.set("v.variant", "");
            }
            else {
                //console.log('Im here in else item helper');
                inputCmp.set("v.variant", "label-hidden");
            }
        }
        });
    },

    handleRowActionForDirectors: function(component, event, helper) {
        var action = event.getParam('action');
        // console.log('action is:'+JSON.stringify(action));
        var row = event.getParam('row');
        // console.log('action is:'+JSON.stringify(row));
        switch (action.name) {
            case 'delete':
                component.set('v.newDirector', Object.assign({ sobjectType: 'Director__c' }, row));
                helper.confirmDirectorDelete(component, event, helper);
                break;
            case 'edit':
                component.set('v.newDirector', Object.assign({ sobjectType: 'Director__c' }, row));
                component.set('v.displayDirectorSection', true);
                break;
        }
    },
    confirmDirectorDelete: function(component, event, helper) {
        component.set('v.deleteDirectorModal', true);       
    },
    initializeDirectorSection: function(component, event, helper) {
        let directorColumns = [
            { label: $A.get("$Label.c.GC_OCA_Field_Label_Director_First_Name"), fieldName: 'FirstName__c', type: 'text', initialWidth: 200},
            { label: $A.get("$Label.c.GC_OCA_Field_Label_Director_Last_Name"), fieldName: 'LastName__c', type: 'text', initialWidth: 200},
            { 
                type:  'button-icon',
                sortable: false,
                initialWidth: 20,
                typeAttributes: {
                            label: '',
                            name: 'edit',
                            disabled: false,
                            title: $A.get("$Label.c.Edit"),
                            value:'delete',
                            iconName: 'utility:edit',
                            iconPosition:'center',
                            //variant:'bare'
                            
                }            
            },
            { 
                type:  'button-icon',
                sortable: false,
                initialWidth: 20,
                typeAttributes: {
                    label: '',
                    name: 'delete',
                    disabled: false,
                    title: $A.get("$Label.c.Delete"),
                    value:'delete',
                    iconName: 'utility:delete',
                    iconPosition:'center',
                    //variant:'bare'
                }            
            }
        ];
        component.set('v.directorsColumns', directorColumns);

         helper.setLabelForDirectorField(component, event,helper);

      //  this.loadDirectors(component);
    },

    setLabelForDirectorField : function(component,event,helper) {
       var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {            
              //console.log('target item init=== 2 '+inputCmp.get('v.name') );
                
                    if (inputCmp.get('v.value') == null || inputCmp.get('v.value') == '' || inputCmp.get('v.value') == 'undefined' || inputCmp.get('v.value') === undefined){
                        inputCmp.set('v.variant', "label-hidden");
                    }else{
                       
                        inputCmp.set('v.variant', "");
                    }
                
               // console.log('in target item init=== 359'+component.get('v.billingStateVal'));
            }, true);    
         
    },
    saveDirector : function(component,event,helper) {
        component.set('v.isSaving', true);
        const dir = component.get('v.newDirector');
        let oca = component.get('v.ocaRegistration');

        if(dir.PEPOptionValue == 'Yes') {
            dir.PoliticallyExposed__c = true;
        } else {
             dir.PoliticallyExposed__c = false;
        }

         // to check required field is not blank 
         var allValid = this.validateDirectorInputFields(component,event,helper);
        if(!allValid){
         return allValid; 
        }

        const action = component.get('c.upsertDirector');

        action.setParams({ director: dir, parentId: oca.Id });
        action.setCallback(this, resp => {
            component.set('v.isSaving', false);
            if (resp.getState() === 'SUCCESS') {
                this.showToast('Success', 'Director saved', 'success');
                let dirList = component.get("v.directorDraftValues");
                const idx = dirList.findIndex(d => d.Id === resp.getReturnValue().Id);
                if (idx > -1) {
                    dirList[idx] = resp.getReturnValue();
                } else {
                    dirList.push(resp.getReturnValue());
                }
                if (dirList && dirList.length > 0) {
                    for (var i = 0; i < dirList.length; i++) {
                        var dir = dirList[i];
                        // Convert boolean → Yes/No
                        if (dir.PoliticallyExposed__c == true) {
                            dir.PEPOptionValue = 'Yes';
                        } else {
                            dir.PEPOptionValue = 'No';
                        }
                    }
                }
                component.set('v.displayDirectorSection', false);
                component.set('v.directorDraftValues', dirList);
                /*if(dirList.length >0 ){
                    component.set("v.DisableNextSection",false);

                }else{
                     component.set("v.DisableNextSection",true);

                }*/

                // this.loadDirectors(component);
            } else {
                this.showToast('Error', this.getError(resp), 'error');
            }
        });
        $A.enqueueAction(action);
       
    },
    delDirector : function(component, event, helper) {
        // console.log('Deleting Director');
        component.set('v.deleteDirectorModal', false);
        const deletedDir = component.get('v.newDirector');
        const action = component.get('c.deleteDirectors'); 
        // console.log('Check for Deleted director',deletedDir);
        action.setParams({ id: deletedDir.Id });
        action.setCallback(this, resp => {
            if (resp.getState() === 'SUCCESS') {
                helper.showToast('Deleted', 'Director removed', 'success');
                let dirList = component.get("v.directorDraftValues");
                dirList = dirList.filter(item => item.Id !== deletedDir.Id);
                /*
                 if(dirList.length <= 0 && component.get('v.ocaRegistration.Business_Type__c') != 'Sole Proprietor'){
                    component.set("v.DisableNextSection",true);
                 }else {
                    component.set("v.DisableNextSection",false);

                 }*/
                component.set("v.directorDraftValues", dirList);
                component.set('v.displayDirectorSection',false);
               //  helper.loadDirectors(component);
            } else {
                helper.showToast('Error', this.getError(resp), 'error');
            }
        });
        $A.enqueueAction(action);
    },

    loadDirectors : function(component) {
    const action = component.get('c.getDirectors');
    let oca = component.get('v.ocaRegistration');

    action.setParams({ parentId: oca.Id });
    action.setCallback(this, resp => {
        if (resp.getState() === 'SUCCESS') {
            var dirList =  resp.getReturnValue();
            if (dirList && dirList.length > 0) {
                    for (var i = 0; i < dirList.length; i++) {
                        var dir = dirList[i];
                        // Convert boolean → Yes/No
                        if (dir.PoliticallyExposed__c == true) {
                            dir.PEPOptionValue = 'Yes';
                        } else {
                            dir.PEPOptionValue = 'No';
                        }
                    }
            }
            // console.log('Director Values', dirList);
            component.set("v.directorDraftValues", dirList);	
            if (component.get('v.directorDraftValues').length > 0 && 
                component.get('v.ocaRegistration.Business_Type__c') != 'Sole Proprietor') {
                component.set("v.isDirectorListEmpty", false);
            } else {
                component.set("v.isDirectorListEmpty", true);
            }
        } else {
            this.showToast('Error', this.getError(resp), 'error');
        }
    });
    $A.enqueueAction(action);
   },

    showToast : function(title, message, variant) {
        const toast = $A.get('e.force:showToast');
        if (toast) {
            toast.setParams({ title, message, type: variant || 'info', mode: 'dismissible' });
            toast.fire();
        } else {
            alert(`${title}: ${message}`);
        }
    },
    getError : function(resp) {
        try {
            const errs = resp.getError();
            if (errs && errs[0] && errs[0].message) return errs[0].message;
        } catch(e){}
        return 'Unknown error';
    }
  
})