/**
 * @author  dbacher, salesforce.com
 * @date    1/17/19
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 1/17/19     dbacher
 */
({
  doInit: function (component, event, helper) {
    //console.log(event);
    component.set("v.subTypeOptions", [
      {
        label: $A.get("$Label.c.MQA_Amount"),
        value: $A.get("$Label.c.MQA_Amount")
      },
      {
        label: $A.get("$Label.c.MQA_Percent"),
        value: $A.get("$Label.c.MQA_Percent")
      }
    ]);

    // SKHAN - 5836
    let inputSettings = component.get("v.inputSettings");
      //console.log("inputSettings: ", inputSettings);
    if (inputSettings.databaseField == "SkipPayment") {
      helper.setCheckboxes(component, event, helper);
    } else {
      helper.setValuesOfAmountAndPercentageField(component, event, helper);
    }
  },

  handleValidation: function (component, event, helper) {
    var formInputs = [];
    var allFormInputs = component.find("dynamicInput");
    if (Array.isArray(allFormInputs)) {
      formInputs = allFormInputs;
    } else {
      formInputs.push(allFormInputs);
    }

    var allValid = true;

    try {
      for (var i = 0; i < formInputs.length; i++) {
        var inputCmp = formInputs[i];
        if (inputCmp.showHelpMessageIfInvalid !== undefined) {
          inputCmp.showHelpMessageIfInvalid();
        }
        allValid = allValid && inputCmp.get("v.validity").valid;
      }
    } catch (error) {
      //console.log("error occured for ");
      //console.log(error);
    }

    return allValid;
  },
  handlePercentageBlur: function (component, event, helper) {
      //console.log('inputValue:'+ component.get("v.inputValue"));
      let val = parseFloat(component.get("v.inputValue"));
      if (!isNaN(val)) {
      	component.set("v.inputValue", val);
      }
  },

  checkLength: function (component, event, helper) {
    helper.handleItemsChange(component, event);

    var maxLength = component.get("v.inputSettings.maxLength");
    var dynamicInput = component.find("dynamicInput");
    var val = dynamicInput.get("v.value");
    if (val.length > maxLength) {
      dynamicInput.set("v.value", val.substring(0, maxLength));
    }
  },
  /********MNB 01/07/2021 ****************/
  removeCurrencyCodeFromAmount: function (component, event, helper) {
      //debugger;
    helper.onPercentAndAmountFieldFocus(component,event,helper);  
    var qCurrency = component.get("v.quoteWrapper.quoteCurrency");
    var inpValue = component.get("v.inputValue");
    var oth_value = event.target.value;
    //console.log("oth_value" + oth_value);
    var valueWithoutCurrency = oth_value.replace(qCurrency, "").trim();
    if (parseFloat(valueWithoutCurrency) >= 0) {
      component.set("v.otherValue", valueWithoutCurrency);
    } else {
      component.set("v.otherValue", "");
    }
  },

    handleOnBlur :function (component, event, helper){
        helper.addCurrencyCodeToAmount(component,event.target.value);
    },
    
  /* MCF UI: princmr - Check if input field has changed, if so then remove label */
  itemsChange: function (component, event, helper) {
    helper.handleItemsChange(component, event);
  },

  timeFrameChanged: function (component, event, helper) {
    var inputIdentifier = event.getSource().get("v.name").split("AA")[0];
    var newValue = event.getParam("value");
    var inputControlArray = [];
    var inputControl = component.find("dynamicInput");

    if (inputControl === undefined) {
      return;
    } else if (inputControl.length !== undefined) {
      inputControlArray = inputControl;
    } else {
      inputControlArray.push(inputControl);
    }

    for (var i = 0; i < inputControlArray.length; i++) {
      var control = inputControlArray[i];
      if (control.get("v.name") === inputIdentifier) {
        //console.log("resetting value of control" + control.get("v.name"));
        control.set("v.value", "");
        control.focus();
        break;
      }
    }
  },

  // SKHAN - 5836
  checkboxChanged: function (component, event, helper) {
    // dont allow to select more than 4 checkboxes.
    let inputCmp = event.getSource();
    let isChecked = inputCmp.get("v.checked");
    if (isChecked) {
      let paySkipCheckboxes = component.find("paySkipCheckboxes");
      let totalChecked = 0;
      //console.log('paySkipCheckboxes: ' + paySkipCheckboxes.length);
      for (let idx = 0; idx < paySkipCheckboxes.length; idx++) {
        let cbxCmp = paySkipCheckboxes[idx];
        //console.log('curr checked: ' + cbxCmp.get('v.checked'));
        if (cbxCmp.get("v.checked")) {
          totalChecked++;
        }
      }
      //console.log('totalChecked: ' + totalChecked);
      if (totalChecked > 4) {
        inputCmp.set("v.checked", false);
      }
    }
    //console.log('Checked: ' + event.getSource().get('v.checked'));

    // set the input value to the selected months
    let paySkipCheckboxes = component.find("paySkipCheckboxes");
    let skipMonthsPayment = "";
    //console.log('paySkipCheckboxes: ' + paySkipCheckboxes.length);
    for (let idx = 0; idx < paySkipCheckboxes.length; idx++) {
      let cbxCmp = paySkipCheckboxes[idx];
      //console.log('curr checked: ' + cbxCmp.get('v.checked'));
      if (cbxCmp.get("v.checked")) {
        //Changed Semi-colon to Comma due to CALCULATE click failing with Semi-colon
        skipMonthsPayment += helper.mapMonths(cbxCmp.get("v.value")) + ",";
        //skipMonthsPayment += cbxCmp.get('v.value') + ',';
      }
    }
    if (skipMonthsPayment.endsWith(",")) {
      skipMonthsPayment = skipMonthsPayment.substring(
        0,
        skipMonthsPayment.length - 1
      );
    }
    //console.log("selected checkboxes;" + skipMonthsPayment);
    component.set("v.inputValue", skipMonthsPayment);
    //component.set('v.inputValue', '1');
  },
    
  onFieldFocus: function (component, event, helper) {
      helper.onPercentAndAmountFieldFocus(component,event,helper);    
  },
    
    
});