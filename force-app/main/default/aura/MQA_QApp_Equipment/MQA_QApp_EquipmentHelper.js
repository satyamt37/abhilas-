({
  loadPicklistValues: function (component, event, helper) {
    //Logic to add year picklist valules:
    var yearList = [];
    var todayDate = new Date();
    var endYear = todayDate.getFullYear() + 2;
    for (i = endYear; i >= 1970; i--) {
      yearList.push(i);
    }
    component.set("v.equipmentYearList", yearList);

    //Logic to add status picklist values:
    var status = [];
    status.push("New");
    status.push("Used");
    component.set("v.equipmentStatusList", status);
  },

  addEquipment: function (component, event, helper, equipment) {
    var equipmentList = component.get("v.equipmentList");
    equipment.totalPrice = parseInt(
      equipment.quantity__c * equipment.salePrice__c
    );
    equipment.key = equipmentList.length;
    equipmentList.push(equipment);
    component.set("v.equipmentList", equipmentList);
    this.merchandiseProcessCall(component, event, helper, equipment);
  },

  editEquipment: function (component, event, helper, equipment) {
    var equipmentList = component.get("v.equipmentList");
    equipment.totalPrice = parseInt(
      equipment.quantity__c * equipment.salePrice__c
    );
    for (var i in equipmentList) {
      if (equipmentList[i].key == equipment.key) {
        equipmentList[i] = equipment;
        break;
      }
    }
    component.set("v.equipmentList", equipmentList);
  },

  keyEquipmentRows: function (component, event, helper, equipmentList) {
    //(DINESH PASAM) Added for Equipment not loading on safari browser.
    if (equipmentList.length == 0) return;

    for (var i in equipmentList) {
      equipmentList[i].key = i;
      equipmentList[i].totalPrice = parseInt(
        equipmentList[i].quantity__c * equipmentList[i].salePrice__c
      );
    }
    component.set("v.equipmentList", equipmentList);
      
      // console.log(' 566  --> '+ JSON.stringify(component.get("v.equipmentList")));
  },

  merchandiseProcessCall: function (component, event, helper, prod) {
      
       //console.log(' 611  --> '+ JSON.stringify(component.get("v.equipmentList")));
    //console.log("Looking for FMP");
    var prods = [];
    prods.push(prod);
    var fmpAction = component.get("c.getMerchandisePrograms");
    fmpAction.setParams({
      equipmentDetails: prods,
      country: component.get("v.userCountryCode"),
      startDate: component.get("v.quoteWrapper.startDate"),
      endDate: component.get("v.quoteWrapper.expirationDate")
    });
    fmpAction.setCallback(this, function (response) {
      component.set("v.savingForm", false);
      var selectedFMPs = [];
      var selectedMerchandiseName='';
      var defaultFMPAdded='N';
      var state = response.getState();
      if (state === "SUCCESS") {
        var result = response.getReturnValue();
        //console.log(JSON.parse(JSON.stringify(result)));
        if (result.success) {
          prod.merchandiseList = {};
		
             //console.log(' 84 selectedFMPs.  -> ' + JSON.stringify(selectedFMPs));
            result.FMPDetails.forEach(function (item) {
            prod.merchandiseList[item.id__c] = item;
              //Only for GB Dealers- add default FMP to the selected list
                if(item.isDefault__c =='Y'){
                    defaultFMPAdded ='Y';
                    component.set("v.defaultFMP", 'Y');
                    prod.merchandiseList[item.id__c].selected = true;
                    selectedFMPs.push(prod.merchandiseList[item.id__c]);
	                selectedMerchandiseName == ""
                      ? item.merchandisename__c
                      : ", " + item.merchandisename__c;
               }
          });
          if (result.FMPDetails.length > 0) {
            prod.merchandiseAvailable = true;
          } else {
            prod.merchandiseAvailable = false;
          }
			 //console.log(' defaultFMPAdded ####'+defaultFMPAdded);
          if(defaultFMPAdded == 'N'){
          var merchandiseList = component.get("v.merchandiseProgramList");
              
          console.log(' 107 ###### merchandiseList  '+JSON.parse(JSON.stringify(merchandiseList)));
          //console.log('Save FMP '+JSON.parse(JSON.stringify(merchandiseList)));
         //console.log(' 107 selectedFMPs.  -> ' + JSON.stringify(selectedFMPs));
         var skip = false;
          merchandiseList.forEach(function (merchandise) {
              //console.log('###############'+prod.productId__c);
              // console.log('110 ' + JSON.stringify(prod.merchandiseList[merchandise.gcssProgramCode__c]));
              // console.log('110 ' + merchandise.gcssProgramCode__c);
              //  console.log('110 ' + merchandise.Id__c);
             // console.log('prod.merchandiseList ' + JSON.stringify(prod.merchandiseList));
              // console.log('merchandise.gcssProgramCode__c ' + JSON.stringify(merchandise.gcssProgramCode__c));
            //debugger;
              if(prod.merchandiseList[merchandise.gcssProgramCode__c]){
                  prod.merchandiseList[merchandise.gcssProgramCode__c].selected = true;
                  selectedFMPs.push(prod.merchandiseList[merchandise.gcssProgramCode__c]);
                  selectedMerchandiseName +=
                    selectedMerchandiseName == ""
                      ? merchandise.merchandisename__c
                      : ", " + merchandise.merchandisename__c;
                  skip = true;  
              }
              if(prod.merchandiseList[merchandise.id__c] && !skip){
                  prod.merchandiseList[merchandise.id__c].selected = true;
                  selectedFMPs.push(prod.merchandiseList[merchandise.id__c]);
              }
          	});
          }
            //console.log('prod.selectedFMPs.  -> ' + JSON.stringify(prod.selectedFMPs));
           selectedFMPs =  selectedFMPs.filter((obj1, i, arr) => 
  arr.findIndex(obj2 => (obj2.id__c === obj1.id__c)) === i)
          prod.selectedFMPs = selectedFMPs;
            // console.log(' 122 selectedFMPs.  -> ' + JSON.stringify(selectedFMPs));
          prod.selectedMerchandiseName = selectedMerchandiseName;
          var equipmentList = component.get("v.equipmentList");
          equipmentList[prod.key] = prod;
          component.set("v.equipmentList", equipmentList);
            
       //console.log(' 123  --> '+ JSON.stringify(component.get("v.equipmentList")));
        }
      } else {
        var errors = response.getError();
        var errorMessage = "";
        if (errors) {
          for (var i = 0; i < errors.length; i++) {
            if (errors[i] && errors[i].message) {
              errorMessage += errors[i].message;
            }
          }
        }
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
          title: $A.get("$Label.c.GP_Error"),
          message: errors,
          type: "error"
        });
        toastEvent.fire();
      }
    });
    component.set("v.savingForm", true);
    $A.enqueueAction(fmpAction);
  },

  setQuoteColumns: function (component, event, helper) {
    var actions = this.getRowActions.bind(helper, component);

    component.set("v.columns", [
      {
        label: $A.get("$Label.c.GP_Model"),
        fieldName: "model__c",
        type: "string"
      },
      {
        //ALM 2337
        label: $A.get("$Label.c.TA_Manufacturer"),
        fieldName: "manufacturer__c",
        type: "string"
      },
      {
        label: $A.get("$Label.c.MQA_EquipmentStatus"),
        fieldName: "status__c",
        type: "string"
      },
      {
        label: $A.get("$Label.c.TA_Quantity"),
        fieldName: "quantity__c",
        type: "number"
      },
      {
        label: $A.get("$Label.c.MQA_TotalPrice"),
        fieldName: "totalPrice",
        type: "currency",
        typeAttributes: {
          currencyCode: component.get("v.quoteWrapper.quoteCurrency"),
          currencyDisplayAs: "code"
        }
      },
      {
        label: $A.get("$Label.c.MQA_FMP"),
        fieldName: "selectedMerchandiseName",
        type: "string"
      },
      {
        type: "action",
        typeAttributes: {
          rowActions: actions
        }
      }
    ]);
  },

  getRowActions: function (component, row, doneCallback) {
    var actions = [
      { label: $A.get("$Label.c.GP_Edit"), name: "edit" },
      { label: $A.get("$Label.c.Delete"), name: "delete" }
    ];

    var checkMerchAction = {
      label: $A.get("$Label.c.MQA_CheckMerchandising"),
      name: "merchandise"
    };
    var editMerchAction = {
      label: $A.get("$Label.c.MQA_RemoveMerchandising"),
      name: "merchandise"
    };
    var residualsAction = {
      label: $A.get("$Label.c.MQA_Residuals"),
      name: "residuals"
    };

    if (row.merchandiseAvailable) {
      if (row.selectedFMPs && row.selectedFMPs.length > 0) {
        actions.push(editMerchAction);
      } else {
        actions.push(checkMerchAction);
      }
    }

    var vmtFunction = component.get("v.vmtFunction");
    if (vmtFunction && vmtFunction.visibleToUser) {
      actions.push(residualsAction);
    }

    doneCallback(actions);
  },

  editActionHandler: function (component, event, row) {
    component.set("v.isEditEquipmentScreen", true);
  },

  closeEditModal: function (component, event, helper) {
    component.set("v.isEditEquipmentScreen", false);
  },

  deleteActionHandler: function (component, event, row) {
    component.set("v.isDeleteEquipmentScreen", true);
  },

  setSelectedMerchandisePrograms: function (component, event, equipmentList) {
    var merchandiseProgramList = [];
    equipmentList.forEach(function (equipment) {
      if (equipment.selectedFMPs) {
        equipment.selectedFMPs.forEach(function (item) {
          if (merchandiseProgramList.indexOf(item) === -1) {
            merchandiseProgramList.push(item);
          }
        });
      }
    });
    component.set("v.merchandiseProgramList", merchandiseProgramList);
  },

  processFinalOutput: function (component, event, equipmentList) {
      
 //debugger;
     // console.log('  270 ######  --> '+ JSON.stringify(equipmentList));
 //console.log('  274 ###### .merchandiseProgramList" --> '+ JSON.stringify(component.get("v.merchandiseProgramList")));
          var merchandiseProgramList = [];
          var newEquipList = [];
          equipmentList.forEach(function (equipment) {
              // strip temp fields from the object
              newEquipList.push({
                  sobjectType: "TA_Products__c",
                  family__c: equipment.family__c,
                  manufacturer__c: equipment.manufacturer__c, //ALM 2337
                  Quote_Type__c: equipment.Quote_Type__c, //US11062
                  model__c: equipment.model__c,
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
                  year__c: equipment.year__c,
                  selectedFMPs : equipment.selectedFMPs,
                  merchandiseList : equipment.merchandiseList,
                    merchandiseAvailable : equipment.merchandiseAvailabl
              });
              
              // gather selected FMPs
              //console.log('equipment.selectedFMPs --> ' + equipment.selectedFMPs);
             // debugger;
              if (equipment.selectedFMPs) {
                  equipment.selectedFMPs.forEach(function (item) {
                      if (merchandiseProgramList.indexOf(item) === -1|| true) {
                          merchandiseProgramList.push(item);
                      }
                  });
              }
          });
         component.set("v.equipmentList", newEquipList);
          component.set("v.merchandiseProgramList", merchandiseProgramList);
         // console.log('  3111 ######  --> '+ JSON.stringify(newEquipList));
     // console.log('  317 ###### .merchandiseProgramList" --> '+ JSON.stringify(component.get("v.merchandiseProgramList")));
   
      
  },

  processOnLoadInput: function (component, event, helper) {
    var equipmentList = component.get("v.equipmentList");
      //console.log("IN PROCESSLOADINPUT");  
       // console.log('321  equipmentList #### component.set("v.merchandiseProgramList" --> '+ JSON.stringify(equipmentList));
    equipmentList.forEach(function (equipment) {
      helper.merchandiseProcessCall(component, event, helper, equipment);
      equipment.totalPrice = equipment.quantity__c * equipment.salePrice__c;
       // console.log("equipment: ", equipment);
        if (equipment.VMT_Application__c && equipment.VMT_CurrentUsage__c && equipment.VMT_UsageAmount__c && !equipment.ResidualAmount__c) {
		//	console.log("has VMT info but no residual");
            var currency = component.get("v.quoteWrapper.quoteCurrency");
           // console.log("currency: ", currency);    
            equipment = helper.callVMT(equipment, currency, component);
           // console.log("editedEquipment: ", equipment);            
        } else if (equipment.VMT_Application__c && equipment.VMT_CurrentUsage__c && equipment.VMT_UsageAmount__c && equipment.ResidualAmount__c) {
           // console.log("Has VMT and residual");
        } else {
           // console.log("doesn't have VMT info");
        }
    });
      component.set("v.equipmentList", equipmentList);
    //  console.log("****equiplist after for loop*****", equipmentList);
      //component.find('MQA_QApp_Equipment_Cards').reInit();    
  },
    
    callVMT: function (equipment, currency, component) {
        //call to get the vmt config and asset tools
        //console.log("just before getResiduals");
        var action = component.get('c.getResiduals');
        //console.log("just after var action");
        // console.log("just before subtract isInitFinished: ", component.get("v.isInitFinished"));
        component.set("v.isInitFinished", component.get("v.isInitFinished") - 1);
        // console.log("just after subtract isInitFinished: ", component.get("v.isInitFinished"));
        //console.log("equipmentProduct: ", this.cleanEquipmentProduct(equipment));
        // console.log("quoteCurrency: ", currency);
			action.setParams({
				//equipmentProduct : helper.cleanEquipmentProduct(component.get("v.equipmentProduct")),
				equipmentProduct : this.cleanEquipmentProduct(equipment),
                quoteCurrency: currency
			});
        	//console.log("after action set params");
			action.setCallback(this, function (actionResult) {
                //console.log("in action");
				component.set("v.savingForm", false);
				var state = actionResult.getState();
				if (state === "SUCCESS") {
                    var results = actionResult.getReturnValue();
                    var equipProduct = equipment;
					if(results.success){
						// concatenate the residual amount
						var residualAmt = '';
						results.quoteRslts.forEach(function(item){
							var concatResult = item.quotePayment__c.toString() + "-" + item.quoteResidualVal__c.toString();
							residualAmt += residualAmt == '' ? concatResult : ','+concatResult;
						});
					//console.log("just before add isInitFinished: ", component.get("v.isInitFinished"));
        			component.set("v.isInitFinished", component.get("v.isInitFinished") + 1);
        			//console.log("just after add isInitFinished: ", component.get("v.isInitFinished"));
						equipProduct.ResidualAmount__c = residualAmt;	
                        return equipProduct;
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
					var errors = actionResult.getError();
					if (errors) {
						component.find('notifLib').showToast({
							"message": errors[0].message,
							"variant": "error",
							"mode": "dismissable"
						});
					}
				}
			});
        	//console.log("just before savingForm");
			component.set("v.savingForm", true);
			$A.enqueueAction(action);
	},
    
    cleanEquipmentProduct: function (equipment) {
       // console.log("in cleanEquipmentProduct");
		var cleanEquipment = {
			sobjectType: "TA_Products__c",
			family__c: equipment.family__c,
            Quote_Type__c: equipment.Quote_Type__c,
			model__c: equipment.model__c,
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
		};

		return cleanEquipment;
	},
    //SP ALM3215
    getMaxEquipmentCount: function (component, event, helper) {
        
        var equipAction = component.get("c.getMaxEquipmentsize");
        
        equipAction.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var maxEquipmentCount = response.getReturnValue();
                component.set("v.maxEquipmentCount",maxEquipmentCount);
                
            }});
        $A.enqueueAction(equipAction);
    }
    //SP ALM3215 End
});