({
	init : function(component, event, helper) {
   
        var device = $A.get("$Browser.formFactor");
        if(device == 'PHONE')
            component.set("v.ocamobile", "yes");
        else
            component.set("v.ocamobile", "no");
		var parentMethod = component.get('v.parentMethod');
        var componentName = 'GC_OCA_Review';
        var ocaId = component.get('v.ocaRegistration.Id');
        var ocaData = component.get('v.ocaRegistration');

        var steps =  component.get('v.progressStepper');
        var currentIndex = component.get('v.SectionIndex');
       
      
        if (ocaData.CA_BillingState__c == true) {
            component.set('v.containsCAandNY',true);
        }else{
            component.set('v.containsCAandNY', false);
        }

        var isCatCard = component.get('v.isCatCard');
        var isConfirmed = component.get('v.isConfirmed');
        // console.log('isCatCard:',isCatCard);
        if (isCatCard == true && isConfirmed == false){
            component.set('v.DisableNextSection', false);
        }
     
      //  component.set('v.nextSectionLabel', steps[currentIndex + 1].name);
        //console.log('Next Step = ' + component.get('v.nextSectionLabel'));
        parentMethod.getUpdatedOCA(ocaId, componentName, function(result){
            //console.log('~~~ updated oca = ' + JSON.stringify(result.updatedOCA));                	
            // component.set('v.ocaRegistration', result.updatedOCA);
            var ownerlist =  result.ownerList;
            // console.log('owner list = ' + JSON.stringify(ownerlist));

            if (ownerlist.length>0){
                //console.log('owner list 40');
                let ownersMex = [];
                var primeOwnerList = [];
               // console.log('mexico field'+component.get('v.ocaRegistration.Mexico_Business_type__c'));
                if(component.get('v.ocaRegistration.Mexico_Business_type__c')== true){
                ownerlist.forEach(item => { 
                 if(item.Related_Party_Type__c == 'Primary'||item.Is_Primary__c == true ){
                    // console.log('prime owner = '); 
                     primeOwnerList = ownerlist.splice(0,1);
                    //  console.log('prime owner = ' +primeOwnerList); 
                 }
                });
            }
                 else {
                   if(result.updatedOCA.Are_you_oca_owner__c == true){
                    primeOwnerList = ownerlist.splice(0,1);
                   }
                }
                 if (primeOwnerList.length>0){
                    component.set('v.primeOCAOwner', primeOwnerList[0]);
                    var primeowner =  primeOwnerList[0];
                    ownersMex.push(primeowner);
                    // console.log('prime owner = ' + component.get('v.primeOCAOwner')); 
                }

                if(component.get('v.primeOCAOwner.Applicant_Serial_Number__c') == ''||component.get('v.primeOCAOwner.Applicant_Serial_Number__c')== undefined){
                    component.set('v.isPrimeSerialNumber',true)
                }

                //console.log('~~~ prime owner = '+ocaData.Mexico_Business_type__c);
               if(ocaData.Mexico_Business_type__c == true){
                    let coApplicants = [];
                    
                   let realPropMailing = {};
                    //console.log('coApplicants after each 50'+JSON.stringify(ownerlist));
                    ownerlist.forEach(item => { 
                       // console.log('~~~ coApplicants after each'+item);
                        if (item.Co_Applicant_Type__c !=''&&item.Co_Applicant_Type__c !=undefined ){
                            coApplicants.push(item);
                            //console.log('~~~ coApplicants after each = ' + JSON.stringify(coApplicants));
                            component.set('v.ocaOwners',coApplicants);
                    	}//console.log(`~~~~222 ${item.Related_Party_Type__c}`);
                        if(item.Related_Party_Type__c && item.Related_Party_Type__c == 'Real Propreitator'){
                        	//console.log(`~~~~ ${item.Related_Party_Type__c}`);
                        	component.set('v.realPropreitator',item);
                        	const mailingStreetValue = item.Contact__r.MailingStreet;
                        	const values = mailingStreetValue.split(';');
                        	
                        	realPropMailing.street = values.length > 0 ? values[0] : '';
                       	 	realPropMailing.houseNumberExternal = values.length > 1 ? values[1] : '';
      						realPropMailing.houseNumberInternal = values.length > 2 ? values[2] : '';
      						realPropMailing.neighborhood = values.length > 3 ? values[3] : '';
                        	component.set('v.realPropreitatorMailing',realPropMailing);
                        	//console.log(`~~~~11 ${item.Related_Party_Type__c}`);
                    	}
                        if(item.Related_Party_Type__c && item.Related_Party_Type__c.startsWith('Owner')){
                            //console.log(`~~~ qq ${item.Related_Party_Type__c}`);
                        	ownersMex.push(item);
                    	}
                   		if(item.Related_Party_Type__c && item.Related_Party_Type__c == 'Resource Provider'){
                            //helper.getStateList(component, event, helper, item.Country_of_Birth__c).then(
                                //function(result){
                                    let resourceProviderValues = {};
                                    //console.log(`1 ~~~ `);
                                	//var steList = result.states.map(item => ({ label: item.Name, value: item.Abbreviation__c }));
                                    //console.log(`1.1 ~~~ ${item.State_of_Birth__c}`);
                            		//const selectedState = steList.find(state => state.value === item.State_of_Birth__c);
                                    //console.log(`1.2 ~~~ ${steList}`);
                            		//console.log(`2 ~~~ Selected State ${selectedState.label}`);
                            		//resourceProviderValues.Country_of_Birth__c = result.country.Name;
                            		//resourceProviderValues.State_of_Birth__c = selectedState.label;
                                    const mailingStreetValue = item.Contact__r.MailingStreet;
                                    const values = mailingStreetValue.split(';');
                                    // console.log('2 ~~~ ' + values);
                                    resourceProviderValues.street = values.length > 0 ? values[0] : '';
                                    resourceProviderValues.houseNumberExternal = values.length > 1 ? values[1] : '';
                                    resourceProviderValues.houseNumberInternal = (values.length > 2 && values[2] !== '#NA') ? values[2] : '';
                                    resourceProviderValues.neighborhood = values.length > 3 ? values[3] : '';
                                   
                            		component.set('v.resourceProviderValues',resourceProviderValues);
                                     
                   					//console.log('3 ~~~ ' + resourceProviderValues.houseNumberExternal);
                                //}
                            //);
                            //console.log(`4 ~~~ `);

                       		component.set('v.resourceProvider',item);
                            if(component.get('v.resourceProvider.Applicant_Serial_Number__c') == ''||component.get('v.resourceProvider.Applicant_Serial_Number__c')== undefined){
                                component.set('v.isSerialNumber',true)
                            }
                            //console.log(`5 ~~~ `);
                   		}
                    });
                //console.log(`6 ~~~ `);
                        //component.set('v.ownersMex',ownersMex);
                let isPrimary = false;
                let isOwner1 = false;
                ownersMex.forEach(item => {
                    if(item.Related_Party_Type__c && item.Related_Party_Type__c == 'Owner1'){
                    isOwner1 = true;
                }
                                  });
                ownersMex.forEach(item => {
                    if(item.Related_Party_Type__c && item.Related_Party_Type__c == 'Primary' && isOwner1 == false){
                    item.Related_Party_Type__c = 'Owner1';
                }
                                  });

                ownersMex.sort(function(a, b) {
                    var nameA = a.Related_Party_Type__c.toUpperCase(); // ignore upper and lowercase
                    var nameB = b.Related_Party_Type__c.toUpperCase(); // ignore upper and lowercase
                    if (nameA < nameB) {
                        return -1;
                    }
                    if (nameA > nameB) {
                        return 1;
                    }
                    return 0;
                });
                component.set('v.ownersMex',ownersMex);
                }else{
                component.set('v.ocaOwners', ownerlist);
                }
            }
            //console.log(`~~~ Mexico ${component.get('v.ocaRegistration.Mexico_Business_type__c')}`);
            if(component.get('v.ocaRegistration.Mexico_Business_type__c') == true){
                //console.log('im in mx review');
                component.set('v.countryMexico',true);
                helper.getShippingStreetAddressForMX(component,event,helper);
                helper.getBillingStreetAddressForMX(component,event,helper);
                if((component.get('v.ocaRegistration.Business_Type__c') == 'Sole Proprietor') || (component.get('v.ocaRegistration.Business_Type__c') == 'Individual with business activity'))
                {
                    component.set('v.individualBusinessType',false);
                }
                else{
                    component.set('v.individualBusinessType', true);
                    }
                }  
                else
                {
                helper.getStreetAddress(component,event,helper);
                }       	
        });
	},
    nextSection : function(component, event, helper) {
		helper.nextSectionHelper(component, event, false);
	},
    nextSectionEvt: function(component, event, helper){  
    // console.log('in next section evt');
        var screenDescription = event.getParam("description");
        var buttonDesc = event.getParam("buttonDesc");
		var signSubmitValid = event.getParam("isAllValid");
        if(screenDescription == "signSubmit" && buttonDesc == "NextSection"){
            helper.nextSectionHelper(component, event, signSubmitValid);
        }
    },
    // here Calling SetConfirmed
    setConfirmed : function(component, event, helper) {
    	var isConfirmed = component.get('v.isConfirmed');
        // console.log('is confirmed? '+ component.get('v.isConfirmed'));
        // console.log('checkbox value: ' + event.target.checked);
        component.set('v.ocaRegistration.IsReviewed__c', component.get('v.isConfirmed'));
    	if (isConfirmed === true){
            component.set('v.DisableNextSection', false);
        }
        else{
            component.set('v.DisableNextSection', true);
        }
	},
    gotoPrevious : function(component) {
        try{    
           // console.log('previous section index:');       
            component.set('v.ocaRegistration.IsReviewed__c', false); 
            var sectionIndex = component.get('v.SectionIndex');
            var previousSection = String(sectionIndex-1);
            //console.log('previous section index:'+previousSection);
            var jumpToSectionEvent = component.getEvent("goBack");
            jumpToSectionEvent.setParams({
                "currentStep": previousSection
            });
            jumpToSectionEvent.fire();
        }catch (e){
            //console.log('go back page error is: '+e.message);
        }
    
    },
    saveAndExit : function(component, event, helper) {
        var steps = component.get('v.progressStepper');
        var currentIndex = component.get('v.SectionIndex');
        steps[currentIndex].completed = false; 
        component.set('v.progressStepper', steps);
        component.set('v.ocaRegistration.OCA_Saved_State_Index_Number__c', currentIndex);
        component.set('v.ocaRegistration.IsReviewed__c', component.get('v.isConfirmed'));
		var saveAndExit = component.getEvent("saveAndExit");
		saveAndExit.fire();
	},
    jumpToSection : function(component, event, helper) {
		try{
			//component.set('v.ocaRegistration.isReviewed__c', false);            
            var id = event.target.id;
            //console.log('event id = ' + id);
            var steps = component.get('v.progressStepper');
            var index = steps.map(function(e) { return e.name; }).indexOf(id);
            //console.log('event index = ' + index);
            var currentIndex = component.get('v.SectionIndex');
            steps[currentIndex].completed = true; 
            component.set('v.progressStepper', steps);
            
            var jumpToSectionEvent = component.getEvent("goBack");
            jumpToSectionEvent.setParams({
                "currentStep": index
            });
            jumpToSectionEvent.fire();
        }catch (e){
            //console.log('go back page error is: '+e.message);
        }
	},

    
    handleFileUpload: function (component, event, helper) {
            //console.log('handleFileUpload: ');
            // Retrieve data sent from the LWC
            const dataReceived = event.getParam('data');

        },

})