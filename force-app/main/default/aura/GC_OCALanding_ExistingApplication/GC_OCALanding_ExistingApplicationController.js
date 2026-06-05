/**
 * @author  dbacher, salesforce.com
 * @date    7/30/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 7/30/18     dbacher
 */
({
    doInit: function (component, event, helper) {
        var currentOCA = component.get("v.onlineCreditApp");
        let date = new Date(currentOCA.LastModifiedDate); 
                    let shortMonth = String(date.getUTCMonth()+1).padStart(2,'0');
                    let dated = String(date.getUTCDate()).padStart(2,'0');
                    let year=date.getUTCFullYear();
                    var lastDate=year+"-"+shortMonth+"-"+dated;
      //  currentOCA.LastModifiedDate = lastDate;
       component.set("v.dateLastModifiedFormat",lastDate);
        var ocaDetailPage = "/online-credit-application/" + currentOCA.Id;
        var ocaPage = "/gc-online-credit-application";
        // console.log('existing app = ' + JSON.stringify(currentOCA));
        component.set('v.coOwners', currentOCA.Online_Credit_Application_Owners__r);
        if (currentOCA != null) {
            var currentUser = component.get("v.user");
            var ocaDetailPage = "/online-credit-application/" + currentOCA.Id;
            var ocaPage = "/gc-online-credit-application";
            var additionalOwnerPage = "/gc-oca-additional-owner-form?id=" + currentOCA.Id;
            var allSettings = {};
            //var requiredFields = {};
            var steps = [];
            var index = 0;
            var total = 0;
            
            var isOwner = currentOCA.OwnerId == currentUser.Id;
            var coOwnerLength = component.get("v.coOwners");

            //console.log('owner length ' + coOwnerLength);
            if(coOwnerLength){
                helper.checkCoOwnersHelper(component, event, helper);
            }
            component.set("v.isOwner", isOwner);

            if(currentOCA.Mexico_Business_type__c == true)
            {
                component.set('v.isMexico', true);
            }
            
            if(currentOCA.Status__c == 'Approved' || currentOCA.Status__c == 'Declined' || currentOCA.Status__c == 'Submitted' || currentOCA.Status__c == 'Waiting on Co-Applicants'||(currentOCA.Status__c == 'DocuSign Pending')||(currentOCA.Status__c == 'DocuSign Submitted')||(currentOCA.Status__c == 'DocuSign Completed')){
                component.set("v.DisplayPrintAppButton",true);
            } 
            // console.log('currentOCA App status page:::'+JSON.stringify(currentOCA));
            if (currentOCA.Status__c == 'Submitted'){
                currentOCA.Status__c = 'In Review';
            }else if((currentOCA.Mexico_Business_type__c == true) && ((currentOCA.Status__c == 'DocuSign Pending')|| (currentOCA.Status__c == 'DocuSign Submitted')||(currentOCA.Status__c == 'DocuSign Completed'))){
                currentOCA.Status__c = 'In Review';
            }
            if(currentOCA.Status__c == 'Approved with Conditions'|| currentOCA.Status__c == 'Approved'|| currentOCA.Status__c == 'Declined'){
                currentOCA.Status__c = 'Decision';
                component.set('v.isDecisioned', true); 
            }
            steps.push({name: $A.get("$Label.c.GC_OCAStatus_Primary_Application"), component:'Primary Application', completed: false});
            if(coOwnerLength){
                steps.push({name: $A.get("$Label.c.GC_OCAStatus_Waiting"), component:'Waiting on Co-Applicants', completed: false});
            }
            //steps.push({name: $A.get("$Label.c.GC_OCAStatus_Submitted"), component:$A.get("$Label.c.GC_OCAStatus_Submitted"), completed: false});
            steps.push({name: $A.get("$Label.c.GC_OCAStatus_InReview"), component:'In Review', completed: false});
            steps.push({name: $A.get("$Label.c.GC_OCAStatus_Decision"), component:'Decision', completed: false});
            total = steps.length - 1;

            index = steps.map(function(e) { return e.component; }).indexOf(currentOCA.Status__c);

            helper.updateState(component, steps, index, total);
            // define the text that will display on the screen based on the current status
           // console.log('check rec ttype---'+JSON.stringify(currentOCA.RecordType));
            if (typeof currentOCA.RecordType != 'undefined' && currentOCA.RecordType.Name === 'Cat Card Record Type') {
                    helper.setDisplayTextForCatCardApplication(component,helper,currentOCA);
                    component.set("v.hasCatCard",true);
                	component.set("v.hasOCADual", false);
                    component.set("v.LastDateLabelForTable", $A.get("$Label.c.GC_CA_LastSavedLabel"));                    
            } else  if (typeof currentOCA.RecordType != 'undefined' && currentOCA.RecordType.Name === 'OCA Dual Record Type') {
                helper.setDisplayTextForDualApplication(component,helper,currentOCA);
                component.set("v.hasCatCard",false);
                component.set("v.hasOCADual", true);  
                component.set("v.LastDateLabelForTable", $A.get("$Label.c.GC_CA_LastSavedLabel")); 
            } else {
                helper.setDisplayTextForRetailApplication(component,helper,currentOCA);
                component.set("v.hasCatCard",false);
                component.set("v.hasOCADual", false);
                component.set("v.LastDateLabelForTable", $A.get("$Label.c.GC_LastSavedLabel"));
            }
            //US 20906
           // if( component.get("v.hasOCADual")||  component.get("v.hasCatCard")) {
            //    component.set("v.hasCatCardOrDual",true);
           // } 
            
           
        } 
        
        var currentOCA = component.get("v.onlineCreditApp");
  	    var getCardInfoAction = component.get("c.getCardInfo");
        getCardInfoAction.setParams({
			ocaId: currentOCA.Id
		});
        getCardInfoAction.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {

                var detailedResponse = response.getReturnValue();
                    //console.log('detailedResponse'+ JSON.strigify(detailedResponse));
                    component.set('v.applicantNameParam',detailedResponse.applicantNameValue); 
             		component.set('v.cardNameParam',detailedResponse.cardNameValue);
                    component.set('v.cardExpDateParam',detailedResponse.cardExpDateValue);
                    component.set('v.postalCodeParam',detailedResponse.postalCodeValue);
                    component.set('v.statusParam',detailedResponse.status);
                	component.set('v.ocaLocale',detailedResponse.ocaLocale);
                    component.set('v.isVisible',detailedResponse.isVisible);
                  //  component.set('v.dualDesignTrue',detailedResponse.ocaStartedAsDual);
                    //component.set('v.dualEnrollPillotEnabled',detailedResponse.dualEnrolledPillotEnabled);
                  //  console.log ('####### pillot'+detailedResponse.dualEnrolledPillotEnabled);
                    console.log ('## at 125'+detailedResponse.ocaStartedAsDual);


                    var today = $A.localizationService.formatDate(new Date(), "YYYY-MM-DDThh:mm:ss-hh:mm");
                    // console.log ('#######'+today);
                    // console.log ('Decision date'+detailedResponse.cardDecisionDate);
                   
                    if(today < detailedResponse.cardInfoDecisionDate)
                    {   
                        //alert(detailedResponse.cardDecisionDate+'show'+today);	
                        component.set('v.showCardView30Days','Yes');
                	}
                	else
                    {
                       // alert(detailedResponse.cardDecisionDate+'dont'+today);
                    }
            }
            else{
                //console.log("Unknown error");
            }
        });
        $A.enqueueAction(getCardInfoAction);
       
    //}
},
    
    checkCoOwners: function (component, event, helper) {
        helper.checkCoOwnersHelper(component, event, helper);
    },
    goToContactUs: function (component, event, helper) {
        window.open("gc-globalcontact", "_self");
    },    
    /*cancelOnlineCreditApp: function (component, event, helper) {
		var currentOCA = component.get("v.onlineCreditApp");

		var cancelApplicationAction = component.get("c.cancelApplication");
		cancelApplicationAction.setParams({
			ocaId: currentOCA.Id
		});
		cancelApplicationAction.setCallback(this, function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var detailedResponse = response.getReturnValue();

				if(detailedResponse.isSuccess){
					component.find('notifLib').showToast({
						"message": detailedResponse.message,
						"variant": "success",
						"mode": "sticky"
					});

					var urlEvent = $A.get("e.force:navigateToURL");
					urlEvent.setParams({
						"url": '/gc-oca-tab'
					});
					urlEvent.fire();
				}
				else{
					component.find('notifLib').showToast({
						"message": detailedResponse.message,
						"variant": "error",
						"mode": "sticky"
					});
				}
			}
			else{
				//console.log("Unknown error");
			}
		});
		$A.enqueueAction(cancelApplicationAction);
	},*/
    deleteOnlineCreditApp: function (component, event, helper) {
        var currentOCA = component.get("v.onlineCreditApp");
        
        var deleteApplicationAction = component.get("c.deleteApplication");
        deleteApplicationAction.setParams({
            ocaId: currentOCA.Id
        });
        deleteApplicationAction.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var detailedResponse = response.getReturnValue();
                
                if(detailedResponse.isSuccess){
                    component.find('notifLib').showToast({
                        "message": detailedResponse.message,
                        "variant": "success",
                        "mode": "sticky"
                    });
                    
                    var urlEvent = $A.get("e.force:navigateToURL");
                    urlEvent.setParams({
                        "url": '/gc-oca-tab'
                    });
                    urlEvent.fire();
                }
                else{
                    component.find('notifLib').showToast({
                        "message": detailedResponse.message,
                        "variant": "error",
                        "mode": "sticky"
                    });
                }
            }
            else{
                //console.log("Unknown error");
            }
        });
        $A.enqueueAction(deleteApplicationAction);
    },
    
    navigate: function (component, event, helper) {
        var pageLink = event.getSource().get("v.value");
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({ "url" : pageLink });
        urlEvent.fire();
    },
    
    openModal: function(component, event, helper) {
        component.set('v.closeModal', true);
    },
    
    closeModal: function(component, event, helper) {
        component.set('v.closeModal', false);
    },
    
    showSpinner: function(component, event, helper) {
        component.set("v.isSpinner",true);
    },
    
    hideSpinner: function(component, event, helper) {
        component.set("v.isSpinner",false);
    },
    handleRowAction: function (component, event, helper) {
        var tableIdentifier =  event.getParam('tableIdentifier');
        var draftValue = event.getParam('draftValues');
        var ownerlist = [];
        ////console.log('draft value is:'+draftValue[0].dataLine.id);
        draftValue.forEach(val => {
            ////console.log(val.Business_Email__c);
            var owner = {Id: val.dataLine.Id, Business_Email__c: val.Business_Email__c};
                           //console.log('owner  = ' + JSON.stringify(owner));
        ownerlist.push(owner);
    });
    //console.log('owner list to update =' + JSON.stringify(ownerlist));
    var updateOwners = component.get("c.updateEmail");
    updateOwners.setParams({
    ownerList: ownerlist
});
updateOwners.setCallback(this, function(response) {
    var state = response.getState();
    if (state === "SUCCESS") {                
        //console.log('updated = ' + response.getReturnValue());
        $A.get('e.force:refreshView').fire();
    }
});
$A.enqueueAction(updateOwners);
},
    openEmailModal: function (component, event, helper) {
        var tableIdentifier =  event.getParam('tableIdentifier');
        //var action = event.getParam('action');
        //console.log('action is:'+JSON.stringify(action));
        var row = event.getParam('row');
        //console.log('row is ' + JSON.stringify(row));
        component.set('v.resendEmailOwner', row);
        //console.log('owner id = ' + component.get('v.resendEmailOwner').Id);
        //console.log('status = ' + component.get('v.onlineCreditApp.Status__c'));
        component.set('v.closeResendModal', true);
        
    },
        openEmailModalNew: function (component, event, helper) {
            /*var tableIdentifier =  event.getParam('tableIdentifier');
        //var action = event.getParam('action');
        //console.log('action is:'+JSON.stringify(action));
        var row = event.getParam('row');
        //console.log('row is ' + JSON.stringify(row));
        */
            
            var selectedOwnerId = event.currentTarget.dataset.ownerid;
            var selectedOwnerName = event.currentTarget.dataset.ownername;
            var selectedOwnerEmail = event.currentTarget.dataset.owneremail;
            var row = '{"Id":"' + selectedOwnerId + '", "name": "' + selectedOwnerName + '", "Business_Email__c": "' + selectedOwnerEmail + '"}';
            row = JSON.parse(row);
            component.set('v.resendEmailOwner', row);
            //console.log('owner id = ' + component.get('v.resendEmailOwner').id);
            //console.log('status = ' + component.get('v.onlineCreditApp.Status__c'));
            component.set('v.closeResendModal', true);
            
        },
            handleEditEmail: function (component, event, helper) {
                var selectedOwnerId = event.currentTarget.dataset.ownerid;
                var coOwners = [];
                var ocaOwners = component.get("v.coOwners");
                for(var i = 0; i < ocaOwners.length; i++){
                    if(ocaOwners[i].Id == selectedOwnerId){
                        ocaOwners[i].iseditemailmode = true;
                    }
                }
                component.set("v.coOwners", ocaOwners);
                
            },
                handleCancelEmail: function (component, event, helper) {
                    var selectedOwnerId = event.currentTarget.dataset.ownerid;
                    var coOwners = [];
                    var ocaOwners = component.get("v.coOwners");
                    for(var i = 0; i < ocaOwners.length; i++){
                        if(ocaOwners[i].Id == selectedOwnerId){
                            ocaOwners[i].iseditemailmode = false;
                        }
                    }
                    component.set("v.coOwners", ocaOwners);
                },
                handleSaveEmail: function (component, event, helper) {
                    var selectedOwnerId = event.currentTarget.dataset.ownerid;
                    var selectedOwnerEmail = '';
                    var coOwners = [];
                    var ocaOwners = component.get("v.coOwners");
                    for(var i = 0; i < ocaOwners.length; i++){
                        if(ocaOwners[i].Id == selectedOwnerId){
                            selectedOwnerEmail = ocaOwners[i].Business_Email__c;
                        }
                    }
                    var validUnique = true;
                    var primaryApplicatEmail = component.get("v.onlineCreditApp.Business_Contact__r.Email");
                    for(var i = 0; i < ocaOwners.length; i++){
                        if((selectedOwnerEmail == ocaOwners[i].Business_Email__c && 
                           selectedOwnerId != ocaOwners[i].Id) ||
                           (primaryApplicatEmail == ocaOwners[i].Business_Email__c)
                          ){
                            var toastEvent = $A.get("e.force:showToast");
                            toastEvent.setParams({
                                title : 'Error Message',
                                message:'Email address has already been used. Please enter a different email address.',
                                type: 'error',
                                mode: 'pester'
                            });
                            toastEvent.fire();
                            validUnique = false;
                        }
                    }
                    if(validUnique){
                        var row = '{"Id":"' + selectedOwnerId + '", "Business_Email__c": "' + selectedOwnerEmail + '"}';
                        var owner = JSON.parse(row);
                        var saveEmailAction = component.get("c.saveCoApEmail");
                        saveEmailAction.setParams({
                            owner: owner
                        });
                        saveEmailAction.setCallback(this, function(response) {
                            var state = response.getState();
                            if (state === "SUCCESS") {
                                for(var i = 0; i < ocaOwners.length; i++){
                                    if(ocaOwners[i].Id == selectedOwnerId){
                                        ocaOwners[i].iseditemailmode = false;
                                    }
                                }
                                component.set("v.coOwners", ocaOwners);
                                //console.log('updated');
                            }
                        });
                        $A.enqueueAction(saveEmailAction);
                    
                    }
                },
                    
                    closeResendModalFunc: function (component, event, helper) {
                        component.set('v.closeResendModal', false);
                    },
                        resendEmail : function (component, event, helper) {
                            var resendEmailAction = component.get("c.resendCoApEmail");
                            var owner = component.get('v.resendEmailOwner');
                            //console.log('owner id = ' + owner.id);
                            resendEmailAction.setParams({
                                owner: owner
                            });
                            resendEmailAction.setCallback(this, function(response) {
                                var state = response.getState();
                                if (state === "SUCCESS") {
                                    component.set('v.closeResendModal', false);
                                    //console.log('updated');
                                }
                            });
                            $A.enqueueAction(resendEmailAction);
                        },
                            printApp: function (component, event, helper) {
                                //console.log("I am here");
                                var printAppAction= component.get("c.generateOCALetter");
                                var currentUser = component.get('v.user');
                                var currentOca = component.get('v.onlineCreditApp');
                                var primaryLetterType = '';
                                //console.log("countryLocale=" + currentUser.Portal_Language__c);
                                //console.log("oca=" + JSON.stringify(currentOca));
                                printAppAction.setParams({
                                    oca: currentOca,
                                    locale: currentUser.Portal_Language__c
                                  
                                });
                              
                                printAppAction.setCallback(this, function(response) {
                                    //console.log("I am printAppApplication");
                                    var state = response.getState();
                                    if (state === "SUCCESS") {
                                        //console.log("state =" +state);
                                        //window.open("", "myUniqueWindow");
                                        var document = response.getReturnValue();
                                        //console.log("document =" +JSON.stringify(document));
                                        //console.log("docPublicUrl =" +document.docPublicUrl);
                                        if(document.docPublicUrl !=null )
                                        
                                           window.open(document.docPublicUrl, "myUniqueWindow");
                                        //window.open(document.docPublicUrl, "_blank");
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
                                                //console.log("Error message: " + errors[0].message);
                                            }
                                        } 
                                        else {
                                            //console.log("Unknown Error");
                                        }
                                    }
                                });
                                $A.enqueueAction(printAppAction);
                            },
                                
                                
                        continueApplication: function (component, event, helper) {
                          
                                var getFieldValue = component.get("c.getFieldAccountChange"); 
                                // console.log('get value==---'+ JSON.stringify(getFieldValue));
                                var currentOca = component.get('v.onlineCreditApp');
                                // console.log('currentOca=='+ JSON.stringify(currentOca));
                                getFieldValue.setParams({
                                    ocaId: currentOca.Id                               
                                  
                                });
                           
                            getFieldValue.setCallback(this, function(response) {
                                var state = response.getState();
                                if (state == "SUCCESS") {
                                    // console.log("state =" +state);
                                    var responseData = response.getReturnValue();
                                    var currentOca = component.get('v.onlineCreditApp');
                                    //console.log("currentOCA.Id =" +currentOca.Id);
                                  //  //console.log("pageLink =" +pageLink);
                                    var urlEvent = $A.get("e.force:navigateToURL");
                                    var hasCatCard = component.get("v.hasCatCard");
                                    var hasOCADual = component.get("v.hasOCADual");
                                         
                                   
                                            if(responseData.dualEnabled == true && responseData.ocaStartedAsDual == true ) {
                                                if(hasOCADual) {
                                                    urlEvent.setParams({
                                                       "url": responseData.dualUrl
                                                    });
                                                } else if(hasCatCard) {
                                                   
                                                  //  console.log('in 505'+dualCatCardUrl);

                                                    urlEvent.setParams({
                                                       "url": responseData.dualCatCardUrl 
                                                    });
                                                } else {
                                                    urlEvent.setParams({
                                                       "url": responseData.dualRetailUrl
                                                    });
                                                }
                                            } else {
                                                if(hasOCADual) {
                                                    urlEvent.setParams({
                                                       "url": responseData.nonDualUrl
                                                    });
                                                } else if(hasCatCard) {
                                                    urlEvent.setParams({
                                                       "url": responseData.nonDualCatCardUrl
                                                    });
                                                } else {
                                                    urlEvent.setParams({
                                                       "url": responseData.nonDualRetailUrl
                                                    });
                                                }
                                            }
                                            
                                    urlEvent.fire();
                                    // var ocaPage = "/gc-online-credit-application";
                                    // component.set("v.buttonURL", ocaPage);

                                    component.set("v.currentApplicationStep", currentOca.Last_Saved_Step__c);  
                                    var stepCount = currentOca.OCA_Saved_State_Index_Number__c + 1;
                                    component.set("v.currentApplicationStepCount", stepCount);
                                }
                                 else if (state === "ERROR") {
                                    var errors = response.getError();
                                    if (errors) {
                                        if (errors[0] && errors[0].message) {
                                            // log the error passed in to AuraHandledException
                                            // console.log("Error message: " + errors[0].message);
                                                        
                                        }
                                     }
                                 }
                                });
                             $A.enqueueAction(getFieldValue);
                        },
                        callCardPage : function(component, event, helper) {
                          
                              component.find('childLwc').openModal();   
					 
                    //component.set("v.showSearchComponent", true);
                    //Dynamic creation of lightningModalChild component and appending its markup in a div
		/* $A.createComponent( "c:CardDetailModal", {
                'headerText' : 'This text is passed from Parent'
            },
            function(modalComponent, status, errorMessage) {
                if (status === "SUCCESS") {
                    //Appending the newly created component in div
                    var body = component.find( 'showChildModal' ).get("v.body");
                    body.push(modalComponent);
                    component.find( 'showChildModal' ).set("v.body", body);
                } else if (status === "INCOMPLETE") {
                	//console.log('Server issue or client is offline.');
                } else if (status === "ERROR") {
                	//console.log('error');
                }
            }
        ); */
	}
      		,
                 handleClick : function(component, event, helper) {  
     //console.log("Parent aura component method invoked");  
     component.find('childLwc').childFunction();   
    },
    //added to change status to old oca 
    changeStatusOldOcaDual: function (component, event, helper) {
        var currentOCA = component.get("v.onlineCreditApp");
        var changeOCA= component.get("c.changeStatusOldOca");
        changeOCA.setParams({
            ocaId: currentOCA.Id
        });
        changeOCA.setCallback(this, function(response) {
            var state = response.getState();
           // console.log("state>>>>>>"+state); 
            if (state === "SUCCESS") {
              //  console.log("INSIDE STATE>>>>>>"); 
                var urlEvent = $A.get("e.force:navigateToURL");
                urlEvent.setParams({
                    "url": '/gc-oca-tab?displayTilePage=true'
                });
                urlEvent.fire();

            }
        });
        $A.enqueueAction(changeOCA);
    },

})