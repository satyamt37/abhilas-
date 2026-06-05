/**
 * @author  dbacher, salesforce.com
 * @date    7/31/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 7/31/18     dbacher
 */
 ({
	updateState: function(component, steps, index, total) {
        if(index != -1){
            component.set('v.currentStep', steps[index].component);
        }

        component.set('v.currentIndex',index);
        for (var i = 0; i < index; i++){            
            steps[i].completed = true; 
        }
        if (index != -1 && index == total){
            steps[index].completed = true;
            // console.log(steps[index].name +' ' + steps[index].completed);
        }
        
        component.set('v.progressStepper',steps);
        component.set('v.totalSteps',total);
        component.set('v.progressPercentage', (index/total) * 100);
    },
    getSignedString: function (isSigned) {
		return isSigned ? $A.get("$Label.c.GC_Signed") : $A.get("$Label.c.GC_OCA_Pending");
	},

	checkCoOwnersHelper: function (component, event, helper) {
		component.set("v.columns", [
            {label: $A.get("$Label.c.GC_OCA_CoApplicants"), fieldName: 'name', type: 'text', initialWidth: 100},
            {label: $A.get("$Label.c.GC_OCA_Field_Label_EmailAddress"), 
             				fieldName: 'Business_Email__c', 
             				type: 'email', 
             				editable: true, 
             				initialWidth: 150//,
             				//cellAttributes: { class: { fieldName: 'showEdit' } }
            				}, 
            {label: $A.get("$Label.c.GC_Status"), fieldName: 'signed', type: 'text', initialWidth: 75},
            {type:  'button',
                 sortable: false,
                 initialWidth: 100,
                 typeAttributes: {
                     label: $A.get("$Label.c.GC_OCALand_ResendEmail"),
                     name: 'resend',
                     disabled: false,
                      variant: 'brand-outline',
                     title: $A.get("$Label.c.GC_OCALand_ResendEmail"),
                     value:'resend',                     
                     class: {fieldName: 'showButton'}                 
                 }
            }
		]);
        var coOwners = [];
		var ocaOwners = component.get("v.coOwners");
        for(var i = 0; i < ocaOwners.length; i++){
            var coOwnerName = "";
            //console.log('cosigner type = ' + ocaOwners[i].Co_Signer_Type__c);
            //if (ocaOwners[i].Co_Signer_Type__c == "Business"){
            if (ocaOwners[i].Co_Applicant_Type__c == "Business"){
                coOwnerName = ocaOwners[i].Business_Name__c;
            }else{
                coOwnerName = ocaOwners[i].First_Name__c + ' ' +  ocaOwners[i].Last_Name__c;
            }
            var showButtonClass = 'slds-show';
            var showEdit = 'enable';
            if (ocaOwners[i].Signed__c == true){
                showButtonClass = 'slds-hide';
                showEdit = 'disable'
            }
            coOwners.push({
                Id: ocaOwners[i].Id,
                name: coOwnerName,
                Business_Email__c: ocaOwners[i].Business_Email__c,
                actualBusinessEmail: ocaOwners[i].Business_Email__c,
                signed: helper.getSignedString(ocaOwners[i].Signed__c),
                showButton: showButtonClass,
                showEdit: showEdit,
                iseditemailmode: false
            });
            
        }
        //console.log('co-owner list = ' + JSON.stringify(coOwners));
        component.set("v.coOwners", coOwners);
		/*if(component.get("v.isOwner")) {
			var currentUser = component.get("v.user");
			var coOwners = [];
			component.set("v.columns", [
				{label: $A.get("$Label.c.GC_CoOwnerName"), fieldName: 'name', type: 'text'},
				{label: $A.get("$Label.c.GC_Status"), fieldName: 'signed', type: 'text'}
			]);

			var ocaOwners = component.get("v.owners");
			for(var i = 0; i < ocaOwners.length; i++){
				if (ocaOwners[i].Contact__c && ocaOwners[i].Contact__c != currentUser.ContactId) {
					coOwners.push({
						id: ocaOwners[i].Contact__c,
						name: ocaOwners[i].Contact__r.Name,
						signed: helper.getSignedString(ocaOwners[i].Signed__c)
					});
				}
			}
			component.set("v.coOwners", coOwners);
		}*/
    },
    
    setDisplayTextForCatCardApplication: function (component, helper,currentOCA) {
        var ocaDetailPage = "/online-credit-application/" + currentOCA.Id;
        var ocaPage = "/gc-online-credit-application";
        var currentUser = component.get("v.user");
        var additionalOwnerPage = "/gc-oca-additional-owner-form?id=" + currentOCA.Id;
        var isOwner = currentOCA.OwnerId == currentUser.Id;
       
        
        if (currentOCA.Status__c == 'Primary Application') {
                    component.set("v.status", $A.get("$Label.c.GC_OCA_CA_Status_InProgress"));
                    component.set("v.tagline", $A.get("$Label.c.GC_OCA_CA_Land_InProgressTagline"));
                  //  var subtagline = $A.get("$Label.c.GC_OCA_CA_Land_InProgressTaglineTwo_PartOne") + ' ' + component.get("v.countryContactPhno") + ' ' + $A.get("$Label.c.GC_OCA_CA_Land_InProgressTaglineTwo_PartTwo");
                    component.set("v.subtagline", $A.get("$Label.c.GC_OCA_CA_Land_InProgressTaglineTwo_PartOne"));
                    component.set("v.icon", "utility:note");
                    component.set("v.buttonLabel", $A.get("$Label.c.GC_Continue"));
                    component.set("v.buttonVariant", "brand");
                    component.set("v.buttonURL", ocaPage);
                    component.set("v.currentApplicationStep", currentOCA.Last_Saved_Step__c);
                    var stepCount = currentOCA.OCA_Saved_State_Index_Number__c + 1;
                    component.set("v.currentApplicationStepCount", stepCount);
            }
            else if(currentOCA.Status__c == 'Waiting on Co-Applicants'){
                component.set("v.status", $A.get("$Label.c.GC_OCA_Landing_Their_Turn"));
                component.set("v.tagline", $A.get("$Label.c.GC_OCA_CA_Land_WaitingTagline"));
                component.set("v.subtagline", $A.get("$Label.c.GC_OCA_CA_Land_WaitingTaglineTwo"));
                component.set("v.icon", "utility:approval");
                component.set("v.buttonLabel", $A.get("$Label.c.GC_ViewDetails"));
                component.set("v.buttonVariant", "brand");
                component.set("v.buttonURL", (isOwner ? ocaPage : additionalOwnerPage));
            }
                else if(currentOCA.Status__c == 'In Review'){
                    component.set("v.tagline", $A.get("$Label.c.GC_OCA_CA_Land_InReviewTagline"));
                    component.set("v.status", $A.get("$Label.c.GC_OCALand_WaitingStatus"));
                    component.set("v.icon", "utility:approval");
                    component.set("v.buttonLabel", $A.get("$Label.c.GC_ViewDetails"));
                    component.set("v.buttonVariant", "brand");
                    component.set("v.buttonURL", ocaDetailPage);
                }  
                else if (currentOCA.Status__c == 'Decision'){
                    component.set("v.tagline", $A.get("$Label.c.GC_OCA_CA_Land_Decision_Tagline"));
                    component.set("v.tagline1", $A.get("$Label.c.GC_OCA_CA_Land_Decision_Tagline1"));
                    component.set("v.tagline2", $A.get("$Label.c.GC_OCA_CA_Land_Decision_Tagline2"));
                    component.set("v.status", $A.get("$Label.c.GC_OCA_CA_Land_Decision_Title"));
                    component.set("v.icon", "utility:success");
                    component.set("v.buttonLabel", $A.get("$Label.c.GC_ViewDetails"));
                    component.set("v.buttonVariant", "brand");
                    component.set("v.buttonURL", ocaDetailPage);
                }
              
                
        
        /*
        	else if(currentOCA.Status__c == 'Approved' || currentOCA.Status__c == 'Approved with Conditions'){
				component.set("v.tagline", $A.get("$Label.c.GC_OCA_ApprovedTagline"));
				component.set("v.status", $A.get("$Label.c.GC_OCA_CatCard_Status"));
                component.set("v.subtagline", $A.get("$Label.c.GC_OCA_ApprovedSubTagline"));
				component.set("v.icon", "utility:success");
				component.set("v.buttonLabel", $A.get("$Label.c.GC_ViewDetails"));
				component.set("v.buttonVariant", "brand");
				component.set("v.buttonURL", ocaDetailPage);
			}
        */
            /*
			else if(currentOCA.Status__c == 'Approved'){
				component.set("v.tagline", $A.get("$Label.c.GC_OCALand_ApprovedTagline"));
				component.set("v.status", $A.get("$Label.c.GC_OCAStatus_Approved"));
				component.set("v.icon", "utility:success");
				component.set("v.buttonLabel", $A.get("$Label.c.GC_ViewDetails"));
				component.set("v.buttonVariant", "brand");
				component.set("v.buttonURL", ocaDetailPage);
			}
			else if(currentOCA.Status__c == 'Approved with Conditions'){
				component.set("v.tagline", $A.get("$Label.c.GC_OCALand_ApprovedWConditionsTagline"));
				component.set("v.subtagline", $A.get("$Label.c.GC_OCALand_ApprovedWConditionsSubTagline"));
				component.set("v.status", $A.get("$Label.c.GC_OCAStatus_ApprovedWConditions"));
				component.set("v.icon", "utility:success");
				component.set("v.buttonLabel", $A.get("$Label.c.GC_ViewDetails"));
				component.set("v.buttonVariant", "brand");
				component.set("v.buttonURL", ocaDetailPage);
			}
			else if(currentOCA.Status__c == 'Declined'){
				component.set("v.tagline", $A.get("$Label.c.GC_OCALand_DeclinedTagline"));
				component.set("v.status", $A.get("$Label.c.GC_OCAStatus_Declined"));
				component.set("v.icon", "utility:clear");
				component.set("v.buttonLabel", $A.get("$Label.c.GC_ViewDetails"));
				component.set("v.buttonVariant", "neutral");
				component.set("v.buttonURL", ocaDetailPage);
			}*/
                    else if(currentOCA.Status__c == 'Expired'){
                        component.set("v.tagline", $A.get("$Label.c.GC_OCALand_ExpiredTagline"));
                        component.set("v.status", $A.get("$Label.c.GC_OCAStatus_Expired"));
                        component.set("v.icon", "utility:clear");
                        component.set("v.buttonLabel", $A.get("$Label.c.GC_ViewDetails"));
                        component.set("v.buttonVariant", "neutral");
                        component.set("v.buttonURL", ocaDetailPage);
                    }
            //console.log('owner list = ' + JSON.stringify(component.get("v.coOwners")));
            //console.log('im here');
    },

    setDisplayTextForRetailApplication: function (component, helper,currentOCA) {
        var ocaDetailPage = "/online-credit-application/" + currentOCA.Id;
        var ocaPage = "/gc-online-credit-application";
        var currentUser = component.get("v.user");
        var additionalOwnerPage = "/gc-oca-additional-owner-form?id=" + currentOCA.Id;
        var isOwner = currentOCA.OwnerId == currentUser.Id;

        if (currentOCA.Status__c == 'Primary Application') {
                    component.set("v.tagline", $A.get("$Label.c.GC_OCALand_InProgressTagline"));
                    component.set("v.status", $A.get("$Label.c.GC_OCAStatus_InProgress"));
                    component.set("v.icon", "utility:note");
                    component.set("v.buttonLabel", $A.get("$Label.c.GC_Continue"));
                    component.set("v.buttonVariant", "brand");
                    component.set("v.buttonURL", ocaPage);
                    component.set("v.currentApplicationStep", currentOCA.Last_Saved_Step__c);
                    var stepCount = currentOCA.OCA_Saved_State_Index_Number__c + 1;
                    component.set("v.currentApplicationStepCount", stepCount);
            }
            else if(currentOCA.Status__c == 'Waiting on Co-Applicants'){
                component.set("v.tagline", $A.get("$Label.c.GC_OCA_Land_WaitingTagline") + $A.get("$Label.c.GC_OCA_Land_WaitingTagline_Two"));
                component.set("v.status", $A.get("$Label.c.GC_OCA_Landing_Their_Turn"));
                component.set("v.icon", "utility:approval");
                component.set("v.buttonLabel", $A.get("$Label.c.GC_ViewDetails"));
                component.set("v.buttonVariant", "brand");
                component.set("v.buttonURL", (isOwner ? ocaPage : additionalOwnerPage));
            }
                else if(currentOCA.Status__c == 'In Review'){
                    component.set("v.tagline", $A.get("$Label.c.GC_OCALand_WaitingTagline"));
                    component.set("v.status", $A.get("$Label.c.GC_OCALand_WaitingStatus"));
                    component.set("v.icon", "utility:approval");
                    component.set("v.buttonLabel", $A.get("$Label.c.GC_ViewDetails"));
                    component.set("v.buttonVariant", "brand");
                    component.set("v.buttonURL", ocaDetailPage);
                }else if (currentOCA.Status__c == 'Decision'){
                    component.set("v.tagline", $A.get("$Label.c.GC_OCALand_Decision_Tagline"));
                    component.set("v.status", $A.get("$Label.c.GC_OCALand_Decision_Title"));
                    component.set("v.icon", "utility:success");
                    component.set("v.buttonLabel", $A.get("$Label.c.GC_ViewDetails"));
                    component.set("v.buttonVariant", "brand");
                    component.set("v.buttonURL", ocaDetailPage);
                }
 
			else if(currentOCA.Status__c == 'Approved'){
				component.set("v.tagline", $A.get("$Label.c.GC_OCALand_ApprovedTagline"));
				component.set("v.status", $A.get("$Label.c.GC_OCAStatus_Approved"));
				component.set("v.icon", "utility:success");
				component.set("v.buttonLabel", $A.get("$Label.c.GC_ViewDetails"));
				component.set("v.buttonVariant", "brand");
				component.set("v.buttonURL", ocaDetailPage);
			}
			else if(currentOCA.Status__c == 'Approved with Conditions'){
				component.set("v.tagline", $A.get("$Label.c.GC_OCALand_ApprovedWConditionsTagline"));
				component.set("v.subtagline", $A.get("$Label.c.GC_OCALand_ApprovedWConditionsSubTagline"));
				component.set("v.status", $A.get("$Label.c.GC_OCAStatus_ApprovedWConditions"));
				component.set("v.icon", "utility:success");
				component.set("v.buttonLabel", $A.get("$Label.c.GC_ViewDetails"));
				component.set("v.buttonVariant", "brand");
				component.set("v.buttonURL", ocaDetailPage);
			}
			else if(currentOCA.Status__c == 'Declined'){
				component.set("v.tagline", $A.get("$Label.c.GC_OCALand_DeclinedTagline"));
				component.set("v.status", $A.get("$Label.c.GC_OCAStatus_Declined"));
				component.set("v.icon", "utility:clear");
				component.set("v.buttonLabel", $A.get("$Label.c.GC_ViewDetails"));
				component.set("v.buttonVariant", "neutral");
				component.set("v.buttonURL", ocaDetailPage);
			} 
                    else if(currentOCA.Status__c == 'Expired'){
                        component.set("v.tagline", $A.get("$Label.c.GC_OCALand_ExpiredTagline"));
                        component.set("v.status", $A.get("$Label.c.GC_OCAStatus_Expired"));
                        component.set("v.icon", "utility:clear");
                        component.set("v.buttonLabel", $A.get("$Label.c.GC_ViewDetails"));
                        component.set("v.buttonVariant", "neutral");
                        component.set("v.buttonURL", ocaDetailPage);
                    }
            //console.log('owner list = ' + JSON.stringify(component.get("v.coOwners")));
            //console.log('im here');
    },

    setDisplayTextForDualApplication: function (component, helper,currentOCA) {
        var ocaDetailPage = "/online-credit-application/" + currentOCA.Id;
        var ocaPage = "/gc-online-credit-application";
        var currentUser = component.get("v.user");
        var additionalOwnerPage = "/gc-oca-additional-owner-form?id=" + currentOCA.Id;
        var isOwner = currentOCA.OwnerId == currentUser.Id;
        
        if (currentOCA.Status__c == 'Primary Application') {
                    component.set("v.status", $A.get("$Label.c.GC_OCA_CA_Status_InProgress"));
                    component.set("v.tagline", $A.get("$Label.c.GC_OCA_CA_Land_InProgressTagline"));
                  //  var subtagline = $A.get("$Label.c.GC_OCA_CA_Land_InProgressTaglineTwo_PartOne") + ' ' + component.get("v.countryContactPhno") + ' ' + $A.get("$Label.c.GC_OCA_CA_Land_InProgressTaglineTwo_PartTwo");
                    component.set("v.subtagline", $A.get("$Label.c.GC_OCA_CA_Land_InProgressTaglineTwo_PartOne"));
                    component.set("v.icon", "utility:note");
                    component.set("v.buttonLabel", $A.get("$Label.c.GC_Continue"));
                    component.set("v.buttonVariant", "brand");
                    component.set("v.buttonURL", ocaPage);
                    component.set("v.currentApplicationStep", currentOCA.Last_Saved_Step__c);
                    var stepCount = currentOCA.OCA_Saved_State_Index_Number__c + 1;
                    component.set("v.currentApplicationStepCount", stepCount);
            }
            else if(currentOCA.Status__c == 'Waiting on Co-Applicants'){
                component.set("v.status", $A.get("$Label.c.GC_OCA_Landing_Their_Turn"));
                component.set("v.tagline", $A.get("$Label.c.GC_OCA_CA_Land_WaitingTagline"));
                component.set("v.subtagline", $A.get("$Label.c.GC_OCA_CA_Land_WaitingTaglineTwo"));
                component.set("v.icon", "utility:approval");
                component.set("v.buttonLabel", $A.get("$Label.c.GC_ViewDetails"));
                component.set("v.buttonVariant", "brand");
                component.set("v.buttonURL", (isOwner ? ocaPage : additionalOwnerPage));
            }
                else if(currentOCA.Status__c == 'In Review'){
                    component.set("v.tagline", $A.get("$Label.c.GC_OCA_CA_Land_InReviewTagline"));
                    component.set("v.status", $A.get("$Label.c.GC_OCALand_WaitingStatus"));
                    component.set("v.icon", "utility:approval");
                    component.set("v.buttonLabel", $A.get("$Label.c.GC_ViewDetails"));
                    component.set("v.buttonVariant", "brand");
                    component.set("v.buttonURL", ocaDetailPage);
                }  
                else if (currentOCA.Status__c == 'Decision'){
                    component.set("v.tagline", $A.get("$Label.c.GC_OCA_CA_Land_Decision_Tagline"));
                    component.set("v.status", $A.get("$Label.c.GC_OCA_CA_Land_Decision_Title"));
                    component.set("v.icon", "utility:success");
                    component.set("v.buttonLabel", $A.get("$Label.c.GC_ViewDetails"));
                    component.set("v.buttonVariant", "brand");
                    component.set("v.buttonURL", ocaDetailPage);
                }
                    else if(currentOCA.Status__c == 'Expired'){
                        component.set("v.tagline", $A.get("$Label.c.GC_OCALand_ExpiredTagline"));
                        component.set("v.status", $A.get("$Label.c.GC_OCAStatus_Expired"));
                        component.set("v.icon", "utility:clear");
                        component.set("v.buttonLabel", $A.get("$Label.c.GC_ViewDetails"));
                        component.set("v.buttonVariant", "neutral");
                        component.set("v.buttonURL", ocaDetailPage);
                    }
            //console.log('owner list = ' + JSON.stringify(component.get("v.coOwners")));
            //console.log('im here');
    },
})