({
  /* ==================== start your code here =================== = */

  updateState: function (component, steps, index, total) {
    this.cleanUpEquipment(component);
    //console.log("updated" + steps + " idx" + index);
    component.set("v.currentStep", steps[index].component);
    component.set("v.currentIndex", index);
    component.set("v.progressStepper", steps);
    component.set("v.totalSteps", total);
    component.set("v.progressPercentage", (index / total) * 100);
      //console.log("currentStep: ", component.get("v.currentStep", steps[index].component));
  },
    
  goToHome: function () {
    var urlEvent = $A.get("e.force:navigateToURL");
    urlEvent.setParams({ url: "/mqa-home" });
    urlEvent.fire();
  },

  showTemplateModal: function (component, event, helper, userType) {
    var oppId = _GCUtility.getURLParamValue("id");
    var template = _GCUtility.getURLParamValue("template");
    var templateId = _GCUtility.getURLParamValue("templateId");
   	component.set("v.template", template);
      if (userType == "Dealer" &&  template !=null){
      this.doSetup(component, oppId, templateId);
    }
    else {
      this.doSetup(component, oppId, null);
    }
  },

  loadTemplateOptions: function (component) {
    var getTemplatesAction = component.get("c.getTemplates");
    getTemplatesAction.setCallback(this, function (response) {
      component.set("v.savingForm", false);
      var state = response.getState();
      if (state === "SUCCESS") {
        var results = response.getReturnValue();
        component.set("v.templateOptions", results);
        component.set("v.showQuoteTemplateModal", true);
      } else {
        var errors = response.getError();
        if (errors) {
          component.find("notifLib").showToast({
            message: errors[0].message,
            variant: "error",
            mode: "dismissable"
          });
        }
      }
    });
    component.set("v.savingForm", true);
    $A.enqueueAction(getTemplatesAction);
  },

  doSetup: function (component, oppId, templateId) {
    try {
      //debugger;
      var accountId = _GCUtility.getURLParamValue("accountId");
      var allSettings = {};
      var steps = [];
      var index = 0;
      var total = 0;

      var getQuoteConfigAction = component.get("c.getQuoteConfig");
      getQuoteConfigAction.setParams({
        oppId: oppId,
        quoteTemplateId: templateId
      });
      getQuoteConfigAction.setCallback(this, function (actionResult) {
        component.set("v.savingForm", false);
        var state = actionResult.getState();
        if (state === "SUCCESS") {
          var results = actionResult.getReturnValue();

          //results.quoteWrapper.account =  component.helper.createAccount();
          results.quoteWrapper.account =  this.createAccount();
          // set the account id on the quote if it's not an existing oppty and we got one from the url params
          if (accountId && !oppId) {
            results.quoteWrapper.account.Id = accountId;
          }

          results.quoteWrapper.utilityComponent = component.find(
            "utilityComponent"
          );
            var template = _GCUtility.getURLParamValue("template");
            if( template == 'use'){
          	results.quoteWrapper.quoteName = ''
            }
            
          //results.quoteWrapper.showToast = component.helper.showErrorToast;
  			results.quoteWrapper.showToast = this.showErrorToast;
  
          // set the other vars
          component.set("v.quoteWrapper", results.quoteWrapper);
          component.set("v.merchandisePrograms", results.quoteWrapper.merchandisePrograms);//ALM3289 SP
          component.set("v.countrySettings", results.countrySettings);
          component.set("v.dealerAccounts", results.dealerList);
          component.set("v.quoteInputSettings", results.quoteInputSettings);
            //console.log("results.quoteInputSettings: ", results.quoteInputSettings);
          component.set("v.quoteResultFinancialProductsconfig", results.quoteResultFinancialProductsconfig);

          component.set("v.quoteResultOutputs", results.quoteResultOutputs);
          component.set(
            "v.quoteResultFinancialProducts",
            results.quoteResultFinancialProducts
          );
          var template = component.get("v.isTemplate");
          var user =  component.get("v.userType");
	      var countryCode = results.countrySettings.Country_Code__c;
          
          component.set("v.dealerAccounts", results.dealerList);

          var formSettings = results.sectionSetting;
          component.set("v.formSettings", formSettings);
          if (formSettings.Quote_Details__c) {
              if(template)
              {
                  steps.push({
                  name: $A.get("$Label.c.MQA_Template_Details"),
                  component: "MQA_QApp_QuoteDetails",
                  completed: false
                  });
              }else
              {
                  steps.push({
                  name: $A.get("$Label.c.MQA_Quote_Detail_Title"),
                  component: "MQA_QApp_QuoteDetails",
                  completed: false
                });
              }
          }
          if (formSettings.Equipment__c) {
            //Add logic for equipment page
            steps.push({
              name: $A.get("$Label.c.MQA_Equipment_Title"),
              component: "MQA_QApp_Equipment",
              completed: false
            });
          }
          if (formSettings.Financial_Details__c) {
            //Add logic for Financial Details page
            steps.push({
              name: $A.get("$Label.c.MQA_Financial_Detail_Title"),
              component: "MQA_QApp_FinancialDetails",
              completed: false
            });
          }
          if (formSettings.Quote_Results__c) {
			if(template)
              {
                  steps.push({
             	  name: $A.get("$Label.c.MQA_Template_Result_Title"),
                  component: "MQA_QApp_QuoteResult",
                  completed: false
                  });
              }else
              {
            steps.push({
              name: $A.get("$Label.c.MQA_Quote_Result_Title"),
              component: "MQA_QApp_QuoteResult",
              completed: false
            });
              }
          }
          total = steps.length - 1;
          this.updateState(component, steps, index, total);

            var template = _GCUtility.getURLParamValue("template");
            //loading existing data into wrapper
            if(template != 'use' && template != 'edit'){
          if (
            component.get("v.quoteWrapper.oppId") ||
            component.get("v.quoteWrapper.quoteTemplateId")
          ) {
            for (var i = 0; i <  3; i++) {
              steps[i].completed = true;
            }
            this.updateState(component, steps,  1, total);
               window.scroll({
              top: 0,
              left: 0,
              behavior: "smooth"
            }); 
            //after loading existing data then calculating 
            this.calculate(component);
          }
            }
        } else {
          var errors = response.getError();
          if (errors) {
            component.find("notifLib").showToast({
              message: errors[0].message,
              variant: "error",
              mode: "dismissable"
            });
          }
        }
      });
      component.set("v.savingForm", true);
      $A.enqueueAction(getQuoteConfigAction);
    } catch (error) {
      //console.error(error);
    }
  },

  cleanUpEquipment: function (component) {
    try {
      var equipmentList = component.get("v.quoteWrapper.products");
      var updateMerchList = false;
      var merchandiseProgramList = component.get("v.quoteWrapper.merchandisePrograms"); //US12740
      var newEquipList = [];
      equipmentList.forEach(function (equipment) {
        // strip temp fields from the object
        newEquipList.push({
          sobjectType: "TA_Products__c",
          family__c: equipment.family__c,
          model__c: equipment.model__c,
          manufacturer__c: equipment.manufacturer__c, //ALM 2337
          Quote_Type__c : equipment.Quote_Type__c,
          productId__c: equipment.productId__c,
          quantity__c: equipment.quantity__c,
          ResidualAmount__c: equipment.ResidualAmount__c,
          salePrice__c: equipment.salePrice__c,
          status__c: equipment.status__c,
          VMT_Application__c: equipment.VMT_Application__c,
          VMT_AssetSerialNumber__c: equipment.VMT_AssetSerialNumber__c,
          VMT_AssetTool__c: equipment.VMT_AssetTool__c,
          VMT_AssetVinNumber__c: equipment.VMT_AssetVinNumber__c,
          VMT_Config__c: equipment.VMT_Config__c,
          VMT_CurrentUsage__c: equipment.VMT_CurrentUsage__c,
          VMT_ResidualAmt_Terms__c: equipment.VMT_ResidualAmt_Terms__c,
          VMT_UsageAmount__c: equipment.VMT_UsageAmount__c,
          year__c: equipment.year__c
        });

        // gather selected FMPs
        if (equipment.selectedFMPs) {
          updateMerchList = true;
          equipment.selectedFMPs.forEach(function (item) {
            if (merchandiseProgramList.indexOf(item) === -1) {
              merchandiseProgramList.push(item);
            }
          });
        }
      });
          if( merchandiseProgramList.length >0)  
        {
            updateMerchList = true;
          	
        }
      component.set("v.quoteWrapper.products", newEquipList);
      if (updateMerchList) {
        component.set(
          "v.quoteWrapper.merchandisePrograms",
          merchandiseProgramList
        );
      }
    } catch (error) {
      //console.error(error);
    }
  },

  calculate: function (component) {
    try {
      var currentIndex = component.get("v.currentIndex");
      var totalSteps = component.get("v.totalSteps");
      var steps = component.get("v.progressStepper");
      //console.log("calculating");
      var action = component.get("c.calculateQuotes");
      action.setParams({
        quoteWrapper: component.get("v.quoteWrapper"),
        quoteInputSettings: component.get("v.quoteInputSettings")
      });

      action.setCallback(this, function (response) {
        component.set("v.savingForm", false);
        var state = response.getState();
        if (state === "SUCCESS") {
          var results = response.getReturnValue();
            
           if (results[0].ErrorMessage__c  === undefined 
               || results[0].ErrorMessage__c  === null) {
                component.set("v.quoteDetailsData", results);
          //console.log("calculated");
          // advance to the next step
          steps[currentIndex].completed = true;
          if (currentIndex < totalSteps) {
            window.scroll({
              top: 0,
              left: 0,
              behavior: "smooth"
            });
            currentIndex = currentIndex + 1;
            this.updateState(component, steps, currentIndex, totalSteps);
          }
            }
            else{
            
                 component.find("notifLib").showToast({
            message: results[0].ErrorMessage__c,
            variant: "error",
            mode: "dismissable"
          });
                
         
            }
        } else {
          component.find("notifLib").showToast({
            message: response.getError()[0].message,
            variant: "error",
            mode: "dismissable"
          });
        }
      });
      component.set("v.savingForm", true);
      $A.enqueueAction(action);
    } catch (error) {
      //console.error(error);
    }
  },

  saveOpportunity: function (component, event, helper,isNew) {
      //console.log("in saveOpportunity");
      //debugger;
    try {
      var wrapper = component.get("v.quoteWrapper");
      var quoteInputSettings = component.get("v.quoteInputSettings");

      var action = component.get("c.saveOpportunity");
      action.setParams({
        wrapper: wrapper,
        quoteInputSettings: quoteInputSettings,
          isNew : isNew
      });
      action.setCallback(this, function (response) {
		//Change by Michael B for #7105
        component.set("v.savingForm", false);
        var state = response.getState();
        if (state === "SUCCESS") {
            //console.log("SUCCESS");
          let msg = (response.getReturnValue().message);
            //console.log("msg: ", msg);
          let oppId = (response.getReturnValue().oppId); //remove "
          let finalQuoteId = (response.getReturnValue().finalQuoteId); //remove "
            //console.log("finalQuoteId: "+finalQuoteId);
            //console.log("oppId: ", oppId)
          if(oppId != null)  
          {
              if(finalQuoteId!=null)
              {
            var newaction = component.get("c.finalizeQuoteQApp");
			newaction.setParams({
			pricingQuoteId : finalQuoteId
			});

			newaction.setCallback(this, function(actionResult) {
			component.set("v.showEmailForm", true);
                var findcomp = component.find('sendquotecmp');
        			findcomp.formURL();
			var state = actionResult.getState();
			if (state === "SUCCESS") {
				var results = actionResult.getReturnValue();
				if(results.isSuccess){
					component.find('notifLib').showToast({
						"message": results.message,
						"variant": "success",
						"mode": "dismissable"
					});
				}
				else{
					component.find('notifLib').showToast({
						"message": results.message,
						"variant": "error",
						"mode": "dismissable"
					});
				}
			}
			else {
				var errors = response.getError();
				if (errors) {
					component.find('notifLib').showToast({
						"message": errors[0].message,
						"variant": "error",
						"mode": "dismissable"
					});
				}
			}
		});
		$A.enqueueAction(newaction);
        }
            component.set("v.oppId", oppId);
            var toastEvent = $A.get("e.force:showToast");
		toastEvent.setParams({
          variant: "success",
          type: "success",
          message: $A.get("$Label.c.MQA_QApp_Quote_Saved"),
          mode: "sticky"
        });
        toastEvent.fire();
          }
            else
            {
               // console.log("state not successful");
            var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
          title: $A.get("$Label.c.GP_Error"),
         message: msg.message,
          type: "error"
        });
        toastEvent.fire();    
            }
          component.set("v.thelink", "/account/" + wrapper.accountId);
          component.set("v.showEmailForm", true);
            var findcomp = component.find('sendquotecmp');
        			findcomp.formURL();
        } else {
            //console.log("different error");
            //console.log("response error: ", response.getError()[0].message);
          component.find("notifLib").showToast({
            message: response.getError()[0].message,
            variant: "error",
            mode: "dismissable"
          });
        }
      });
      component.set("v.savingForm", true);
      $A.enqueueAction(action);
    } catch (error) {
      //console.error(error);
    }
  },

  saveToTemplate: function (component, event, helper) {
    try {
      var wrapper = component.get("v.quoteWrapper");
      var quoteInputSettings = component.get("v.quoteInputSettings");
      var action = component.get("c.saveTemplate");
      action.setParams({
        wrapper: wrapper,
        quoteInputSettings: quoteInputSettings
      });
      action.setCallback(this, function (response) {
        component.set("v.savingForm", false);
        var state = response.getState();
        if (state === "SUCCESS") {
          var results = response.getReturnValue();
          component.find("notifLib").showToast({
            message: $A.get("$Label.c.MQA_QApp_Template_Saved"),
            variant: "success",
            mode: "sticky"
          });
          var urlEvent = $A.get("e.force:navigateToURL");
          urlEvent.setParams({
            url: "/mqa-home"
          });
          urlEvent.fire();
        } else {
          component.find("notifLib").showToast({
            message: response.getError()[0].message,
            variant: "error",
            mode: "dismissable"
          });
        }
      });
      component.set("v.savingForm", true);
      $A.enqueueAction(action);
    } catch (error) {
      //console.error(error);
    }
  },

  showErrorToast: function (component, title, message) {
    var util = component.get("v.quoteWrapper.utilityComponent");
    if (!util) {
      return;
    }

    util.showErrorToast(title, message);
  },

  setupAccountInQuoteWrapper: function (component, title, message) {
    var accountInstance = component.get("v.newAccount");
    var quoteWrapper = component.get("v.quoteWrapper");
    if (!quoteWrapper) quoteWrapper = new { account: accountInstance }();
    component.set("v.quoteWrapper", quoteWrapper);
  },

  createAccount: function (component, event, helper) {
    return {
      sobjectType: "account",
      Id: "",
      Name: "",
      BillingAddress: ""
    };
  },
    
    //Added by Michael for #7105
    validateAddress: function(component, accId,isNew) {
        /*console.log("validateAddress begin");
        console.log("accId: ", accId);
        console.log("component: ", component) */
        var action = component.get('c.getAccountInfo');
        //console.log("action set");
        action.setParams({
            accId: accId
        });
        //console.log("before setCallback");
        action.setCallback(this, function (response) {
            var state = response.getState();            
            if (state === "SUCCESS") {
                var results = response.getReturnValue();    
                var isComplete = (
                        this.validate(results.acc.Name) &&
                        this.validate(results.acc.BillingCountry) &&
                        this.validate(results.acc.BillingStreet) &&
                        this.validate(results.acc.BillingCity) &&
                        this.validate(results.acc.BillingState) &&
                        this.validate(results.acc.BillingPostalCode)
                        );
                
                if(isComplete) {
                  	//console.log("isComplete true, no need for address modal");
						component.set('v.showAddressModal', false);
                    	 /* console.log("about to run saveOpportunity");
                    	console.log("component: ", component);
                    	console.log("event: ", event);
                    	console.log("helper: ", this); */
    					this.saveOpportunity(component, event, this,isNew);
                    } else {
                        //console.log("isComplete false, needs address");
                        var editAddressModalComponent = component.find("editAddressModalComponent");
                    	component.set('v.showAddressModal', true);
						editAddressModalComponent.reInit();
                    }
            } else {                
                component.find('notifLib').showToast({
                    "message": response.getError().reduce((accumulator, currentValue) => accumulator + currentValue.message),
                    "variant": "error",
                    "mode": "dismissable"
            });
            }
        });

        $A.enqueueAction(action);   
    },
    
    validate: function(value){
        return value != null && value != '';
    },

  /* ==================== end your code here =================== = */
});