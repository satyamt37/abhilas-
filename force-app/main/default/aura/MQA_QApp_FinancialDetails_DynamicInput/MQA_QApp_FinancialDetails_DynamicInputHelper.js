({
  setValuesOfAmountAndPercentageField: function(component, event, helper) {
    var fieldSubType = component.get("v.inputSettings.fieldSubType");
    if (
      !(
        fieldSubType !== undefined &&
        (fieldSubType.includes($A.get("$Label.c.MQA_Amount")) ||
          fieldSubType.includes($A.get("$Label.c.MQA_Percent")))
      )
    ) {
      return;
    }

    var inpValue = component.get("v.inputValue");

    console.log(
      component.get("v.inputSettings.databaseField") + "-inputValue:" + inpValue
    );
    if (inpValue == null) {
      inpValue = component.get("v.inputSettings.defaultValue");
      console.log("in ifinputValue:" + inpValue);
    }

    console.log(
      component.get("v.inputSettings.databaseField") +
        "-" +
        parseFloat(inpValue)
    );
    if (!(parseFloat(inpValue) > -1)) {
      component.set("v.inputValue", "");
      helper.ShowHideLabelsAsPerValue(component, "");
      return;
    }

    if (
      fieldSubType !== undefined &&
      fieldSubType.includes($A.get("$Label.c.MQA_Percent"))
    ) {
      component.set("v.otherValue", inpValue);
      helper.ShowHideLabelsAsPerValue(component, inpValue);
      return;
    }

    component.set(
      "v.otherValue",
      helper.getValueWithCurrencyPrefixed(component, inpValue)
    );
    helper.ShowHideLabelsAsPerValue(component, inpValue);
  },

  getValueWithCurrencyPrefixed: function(component, inpValue) {
    var qCurrency = component.get("v.quoteWrapper.quoteCurrency");
    return qCurrency + " " + inpValue;
  },

  ShowHideLabelsAsPerValue: function(component, inputVal) {
    var controls = component.find("dynamicInput");

    // SKHAN - 5836
    if (controls === undefined || controls == null) {
      return;
    }

    var control;
    if (Array.isArray(controls)) {
      control = controls[controls.length - 1];
    } else {
      control = controls;
    }

    if (inputVal == null || inputVal == "" || inputVal == "undefined") {
      control.set("v.variant", "label-hidden");
    } else {
      control.set("v.variant", "");
    }
  },

  /* MCF UI: princmr - Check if input field has changed, if so then remove label */
  handleItemsChange: function(component, event) {
    var target = event.getSource();
    var inputVal = target.get("v.value");
    var auraID = target.get("v.id");

    // princmr - labels are never shown for search fields so no need to run through logic to show/hide labels
    if (auraID != "enter-search") {
      if (inputVal == null || inputVal == "" || inputVal == "undefined") {
        target.set("v.variant", "label-hidden");
      } else {
        target.set("v.variant", "");
      }
    } else {
      return;
    }
  },

  // SKHAN - 5836
  mapMonths: function(month) {
    switch (month) {
      case "Jan":
      case "1":
        return "January";
        break;
      case "Feb":
      case "2":
        return "February";
        break;
      case "Mar":
      case "3":
        return "March";
        break;
      case "Apr":
      case "4":
        return "April";
        break;
      case "May":
      case "5":
        return "May";
        break;
      case "Jun":
      case "6":
        return "June";
        break;
      case "Jul":
      case "7":
        return "July";
        break;
      case "Aug":
      case "8":
        return "August";
        break;
      case "Sep":
      case "9":
        return "September";
        break;
      case "Oct":
      case "10":
        return "October";
        break;
      case "Nov":
      case "11":
        return "November";
        break;
      case "Dec":
      case "12":
        return "December";
        break;
      default:
        return month;
    }
  },

  // Set the checkboxes when the component is initially loaded based on inputValue
  setCheckboxes: function(component, event, helper) {
    console.log("in setCheckboxes");
    let inputValue = component.get("v.inputValue");
    if (inputValue != null && typeof inputValue == "string") {
      console.log("in setCheckboxes 2:" + inputValue);
      /*
            inputValue = inputValue.toLowerCase();
            // set the checboxes based on input value
            let paySkipCheckboxes = component.find('paySkipCheckboxes');
            for(let idx=0; idx < paySkipCheckboxes.length; idx++){
                let cbxCmp = paySkipCheckboxes[idx];
                let val = cbxCmp.get('v.value');
                val = val.toLowerCase();
                //input hasthe value
                if (inputValue.includes(val)) {                    
                    cbxCmp.set('v.checked', true);
                }
            }
            */
      let months = inputValue.split(",");
      for (let idx = 0; idx < months.length; idx++) {
        months[idx] = helper.mapMonths(months[idx]);
      }

      let cleanValues = months.join(",");
      let skipMonthsPayment = "";
      let paySkipCheckboxes = component.find("paySkipCheckboxes");
      for (let idx = 0; idx < paySkipCheckboxes.length; idx++) {
        let cbxCmp = paySkipCheckboxes[idx];
        let val = cbxCmp.get("v.value");
        //val = val.toLowerCase();
        //input hasthe value
        if (cleanValues.includes(val)) {
          cbxCmp.set("v.checked", true);
          skipMonthsPayment += helper.mapMonths(cbxCmp.get("v.value")) + ",";
        }
      }
      if (skipMonthsPayment.endsWith(",")) {
        skipMonthsPayment = skipMonthsPayment.substring(
          0,
          skipMonthsPayment.length - 1
        );
      }
      console.log("selected checkboxes;" + skipMonthsPayment);
      component.set("v.inputValue", skipMonthsPayment);
    }

    //let inputSettings = component.get("v.inputSettings");
    //console.log('inputSettings: ' + JSON.stringify(inputSettings));
  },

  MoveLabelUpIfHasValue: function(component, event, helper) {
    try {
      //debugger;
      controlArray = component.find("dynamicInput");

      if (!controlArray) return;

      if (Array.isArray(controlArray)) {
        for (var i = 0; i < controlArray.length; i++) {
          var control = controlArray[i];
          if (
            control.get("v.placeholder") !== undefined &&
            control.get("v.readonly") === false
          ) {
            var value = controlArray.get("v.value");
            console.log("value=", value);
            if (!(value === undefined || value === null || value === "")) {
              controlArray.set("v.variant", "");
            }
          }
        }
      } else {
        if (controlArray.get("v.placeholder") !== undefined) {
          var value = controlArray.get("v.value");
          console.log("value=", value);
          if (!(value === undefined || value === null || value === "")) {
            controlArray.set("v.value", value);
            helper.addCurrencyCodeToAmount(component, value);
            controlArray.set("v.variant", "");
          }
        }
      }
    } catch (ex) {
      alert(ex);
    }
  },

  addCurrencyCodeToAmount: function(component, enteredValue) {
    //debugger;
    var qCurrency = component.get("v.quoteWrapper.quoteCurrency");
    var inpValue = component.get("v.inputValue");
    var equip_value = enteredValue;
    console.log("equip_value1 " + equip_value);
    var inpValue = equip_value.replace(",", "");
    var floatVal = parseFloat(inpValue, 10);
    if (isNaN(floatVal) && inpValue !== "") {
      floatVal = 0.0;
      console.log("error " + inpValue);
      var toastEvent = $A.get("e.force:showToast");
      toastEvent.setParams({
        title: $A.get("$Label.c.GP_Error"),
        message: $A.get("$Label.c.MQA_QApp_Please_Enter_Amount"),
        type: "error"
      });
      toastEvent.fire();
    }
    if (inpValue >= 0 && !isNaN(floatVal)) {
      component.set("v.otherValue", qCurrency + " " + floatVal);
      component.set("v.inputValue", inpValue);
    } else {
      // component.set("v.otherValue", qCurrency + " 0.00");
      //component.set("v.otherValue", "");
      // SKHAN - 7509
      //component.set("v.inputValue", "");
    }
  },

  onPercentAndAmountFieldFocus: function(component, event, helper) {
    //debugger;
    if (event.target.value === "0" || event.target.value === 0) {
      event.target.value = "";
      event.getSource().set("v.variant", "label-hidden");
      return;
    }

    // the value may contain currency code and value, so pick value  
    let val = event.target.value;
    let arr = val.split(" ");	

    if (arr.length < 2) return;

    if (arr[1] === "0" || arr[1] === 0) {
      event.target.value = "";
      event.getSource().set("v.variant", "label-hidden");
      return;
    }
  }
});