({
    
    init: function(component, event, helper) {
      var template = _GCUtility.getURLParamValue("template");
      if( (template == "edit" || template == "create"))
      {
          component.set('v.template', true);
      }
        /*console.log('quoteWrapper: ' + JSON.stringify(component.get("v.quoteWrapper")));
        console.log('quoteInputSettings: ' + JSON.stringify(component.get("v.quoteInputSettings")));
        console.log('quoteDetailsData: ' + JSON.stringify(component.get("v.quoteDetailsData")));
        console.log('quoteResultOutputs: ' + JSON.stringify(component.get("v.quoteResultOutputs")));
        console.log('quoteResultFinancialProducts: ' + JSON.stringify(component.get("v.quoteResultFinancialProducts")));
        console.log('quoteResultFinancialProductsconfig: ' + JSON.stringify(component.get("v.quoteResultFinancialProductsconfig")));
        console.log('quotesTable: ' + JSON.stringify(component.get("v.tablesArray"))); */
        
        let quoteInputSettings = component.get("v.quoteInputSettings");
        let quoteWrapper = component.get("v.quoteWrapper");
        let downPayment = '';
        let quoteResultFinancialProducts = component.get("v.quoteResultFinancialProducts");
        let quoteResultFinancialProductsconfig = component.get("v.quoteResultFinancialProductsconfig");
       
          if (quoteInputSettings.CSFunction !=null && quoteInputSettings.CSFunction.visibleToUser !=null &&
              quoteInputSettings.CSFunction.visibleToUser == true) {

                 component.set('v.isfinalquoteconfig', 'Yes');
         }
        else{            
                 component.set('v.isfinalquoteconfig', 'No');

        }

        if (quoteInputSettings.DownPayment.fieldSubType == $A.get("$Label.c.MQA_Percent")) {
            downPayment = quoteWrapper.downPayment + '%';
            component.set('v.isDownPaymentPerc', true);
        }
        else {
            downPayment =  quoteWrapper.downPayment;
            component.set('v.isDownPaymentPerc', false);
        }
        component.set('v.downPayment', downPayment);        
  },
    
    utilityLoaded: function(component, event, helper) {
        component.set('v.tableIsLoading', true);

        var action = component.get("c.getUserInfo");
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var results = response.getReturnValue();
                component.set("v.isDealerUser", results.isDealer);
                component.set("v.isInternalUser", !results.isDealer);
                component.set("v.UserLocale", results.userLocale);
                
                component.set('v.templateDetails', {
                    startDate: results.startDate,
                    expirationDate: results.expDate
                });
                
                helper.decrementSetupCountdown(component, event, helper);
            } else {
                //console.log('GetUserError');
                component.find('notifLib').showToast({
                    "message": response.getError().reduce((accumulator, currentValue) => accumulator + currentValue.message),
                    "variant": "error",
                    "mode": "dismissable"
                });
            }
        });

        $A.enqueueAction(action);
    },

    chartJSLoaded: function (component, event, helper) {
        helper.decrementSetupCountdown(component, event, helper);
    },

    timeFrameChanged: function(component, event, helper){
        var tablesArray = component.get('v.tablesArray');
        var tableIdentifier = event.getSource().get('v.name').split('AA')[0];
        var newValue = event.getParam('value');
        
        tablesArray.forEach(function (table) {
          if (table.databaseField != tableIdentifier) return;
    
          table.paymentTimeFrame = newValue;
          table.filteredData = table.data.filter(function (d) {
              /*
              if (d.quotePymntTimeFrame__c == table.paymentTimeFrame) {
                  d.QuotePayment = Math.round(Math.random() * 100000) /100.00;
                  console.log('Filtering data: ' + JSON.stringify(d));
              }
              */
            return d.quotePymntTimeFrame__c == table.paymentTimeFrame;
          });
        });
        component.set('v.tablesArray', tablesArray);
        
    },

    quoteRowSelected: function(component, event, handler){
        var selectedRows = event.getParam('selectedRows');
        var tableIdentifier = event.getParam('tableIdentifier');
        var tablesArray = component.get('v.tablesArray');

        var allSelectedQuoteRows = [];

        var selectedTerms = [];
        for(var i = 0; i < selectedRows.length; i++){
            selectedTerms.push(selectedRows[i].term);
        }

        for(i = 0; i < tablesArray.length; i++){
            var table = tablesArray[i];
            for(var j = 0; j < table.filteredData.length; j++){
                var row = table.filteredData[j];
                if(table.databaseField == tableIdentifier) {
                    row.isSelected = selectedTerms.includes(row.term);
                }
                if(row.isSelected){
                    allSelectedQuoteRows.push(row);
                }
            }
        }

        component.set('v.selectedQuoteRows', allSelectedQuoteRows);
    },

    quoteRowsEdited: function(component, event, helper){
        component.set('v.editedRows', []);
        var editedRows = event.getParam('draftValues');
        var tablesArray = component.get('v.tablesArray');
        //console.log("editedRows: ", editedRows);
        //console.log("tablesArray: ", tablesArray);
        for(var i = 0; i < tablesArray.length; i++){
            var table = tablesArray[i];
            if(table.databaseField == editedRows[0].tableIdentifier){
                component.set('v.editedTableIndex', i);
                component.set('v.editedRows', editedRows);
                helper.beginRecalculation(component, event, helper);
            }
        }
    },
	
    //Changes made by Michael Bradshaw for #5851
    previousSection: function(component, event, helper){
        var previousSection = component.getEvent("previousSection");
        previousSection.fire();},
    
    saveQuoteClicked: function(component, event, helper){
        
        //var selectedQuotes = component.get("v.selectedQuoteRows");
        let selectedQuotes = [];
        let selCheckboxes = helper.getControlsById(component, 'cbSelect');
        
        let tablesArray = component.get("v.tablesArray");
        for (let idx = 0; idx < selCheckboxes.length; idx++) {
            let selValue = selCheckboxes[idx].get('v.value');            
        	let isChecked = selCheckboxes[idx].get('v.checked');
            
            if (isChecked) {
                let arr = selValue.split(':');
                let taIndex = parseInt(arr[0]);
                let cardIndex = parseInt(arr[1]);
				selectedQuotes.push(tablesArray[taIndex].filteredData[cardIndex]);
                //console.log("Tables array is: ", tablesArray[taIndex].filteredData[cardIndex]);
				//selectedQuotes.push(tablesArray[taIndex].finalQuote__c);
                //selectedQuotes.push(tablesArray[taIndex].filteredData[cardIndex]);
            }
        }
        component.set("v.selectedQuoteRows", selectedQuotes);
        
        
        if(selectedQuotes.length == 0){
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
            title: $A.get("$Label.c.GP_Error"),
            message: $A.get("$Label.c.MQA_ErrorSelectQuote"),
            type: "error"
            });
            toastEvent.fire();
         } else {
            component.set('v.openTCDialog', true);
         }
    },
        
    modalCanceled: function(component, event, helper) {
        component.set('v.openTCDialog', false);
        // Changed by Michael Bradshaw for #5851
        component.set('v.openCancelDialog', false);
    },

    modalConfirmed: function(component, event, helper) {
        try{
        component.set('v.openTCDialog', false);

        var selectedQuotes = component.get('v.selectedQuoteRows');

        var remappedQuotes = [];
        selectedQuotes.forEach(function(quote){
            remappedQuotes.push(quote.originalData);
        });

        var getQuoteSelections = component.getEvent('getQuoteSelections');
        getQuoteSelections.setParams({
            selectedRows: remappedQuotes
        });
        getQuoteSelections.fire();

        // Changed by Michael Bradshaw for #7195
        //var nextSection = component.getEvent("nextSection");
        //nextSection.fire();
        helper.handleNext(component, event, helper);
        }catch(ex){
            //console.error(ex);
        } 
    },
    
    // Added by Michael Bradshaw for #5851
    cancelButtonClicked: function(component, event, helper) {
        component.set('v.openCancelDialog', true);
    },

    cancelSection: function(component, event, helper) {
        // Changed by Michael Bradshaw for #5851
        component.set('v.openCancelDialog', false);
        var cancelSection = component.getEvent("cancelSection");
        cancelSection.fire();
    },
    
    onSelectCheckboxChange: function(component, event, helper) {
        let cb = event.getSource();
        let val = cb.get('v.value');
        let isChecked = cb.get('v.checked');
        
        // if Select is unchecked, dont allow to uncheck, if Final Quote is checked.
        if (!isChecked) {
            let fqCheckboxes = helper.getControlsById(component, 'cbFinalQuote');
            for (let idx = 0; idx < fqCheckboxes.length; idx++) {
                let fqValue = fqCheckboxes[idx].get('v.value');
                if (fqValue == val && fqCheckboxes[idx].get('v.checked')) {
                	cb.set('v.checked', true);
                }
            }
        }
    },
    
    onFinalQuoteCheckboxChange: function(component, event, helper) {        
        let cb = event.getSource();
        let val = cb.get('v.value');
        let isChecked = cb.get('v.checked');
        let fidx;
        // if Final Quote is checked, make sure Select checkbox is checked too.
        if (isChecked) {
            let selCheckboxes = helper.getControlsById(component, 'cbSelect');
            for (let idx = 0; idx < selCheckboxes.length; idx++) {
                let selValue = selCheckboxes[idx].get('v.value');
                if (selValue == val) {
                	selCheckboxes[idx].set('v.checked', true);
                    fidx = idx;
                }
            }
            
            let arr = val.split(':');
            let taIndex = parseInt(arr[0]);
            
            // uncheck any other Final Quote checkbox, as only one Final Quote check box should be selected.
            let fqCheckboxes = helper.getControlsById(component, 'cbFinalQuote');
            for (let idx = 0; idx < fqCheckboxes.length; idx++) {
                let fqValue = fqCheckboxes[idx].get('v.value');
                if (fqValue != val && fqCheckboxes[idx].get('v.checked')) {
                    /*
                    let arr = fqValue.split(':');
                	let taIndexCurr = parseInt(arr[0]);
                    
                    // within same table, onnly one Final Quote needs to be checked.
                    if (taIndexCurr == taIndex) {
                		fqCheckboxes[idx].set('v.checked', false);
                    }
                    */
                    fqCheckboxes[idx].set('v.checked', false);
                }
            }
            
            //Change by Michael B for #7105, set or unset finalquote bool
            var tablesArray = component.get('v.tablesArray');
			for(i = 0; i < tablesArray.length; i++){
            var table = tablesArray[i];
                for(var j = 0; j < table.filteredData.length; j++){
                var row = table.filteredData[j];
                if(j==fidx)    
                    row.originalData.finalQuote__c = 'Final';
                else 
                    row.originalData.finalQuote__c = 'No';
        	}
            }
            component.set("v.quoteWrapper.finalQuote", true);
        } else {
            
            let fqCheckboxes = helper.getControlsById(component, 'cbFinalQuote');
            for (let idx = 0; idx < fqCheckboxes.length; idx++) {
                let fqValue = fqCheckboxes[idx].get('v.value');
                if (fqValue != val && fqCheckboxes[idx].get('v.checked')) {
                    

                    fqCheckboxes[idx].set('v.checked', false);
                }
            }
            
             //Change by Michael B for #7105, set or unset finalquote bool
            var tablesArray = component.get('v.tablesArray');
			for(i = 0; i < tablesArray.length; i++){
            var table = tablesArray[i];
                for(var j = 0; j < table.filteredData.length; j++){
                var row = table.filteredData[j];
                row.originalData.finalQuote__c = 'No';
        	}
            }
            
            
            component.set("v.quoteWrapper.finalQuote", false);
        }
    },
    showSpinner: function(component, event, helper) {  
        // load Image
       //alert('Loading start');
         component.set('v.showSpinnerImage', true);
    },
     hideSpinner: function(component, event, helper) {  
        // load Image
       //alert('Loading end');
         component.set('v.showSpinnerImage', false);
    },
    
    cardEdited: function(component, event, helper) {  
        component.set('v.showSpinnerImage', true);
        // load Image
        //alert('Loading start');
         component.set('v.showSpinnerImage', true);
        //console.log('On Edited');
        let taIndex = event.getParam("taIndex");
        let cardIndex = event.getParam("cardIndex");
        let tablesArray = component.get("v.tablesArray"); 
        component.set('v.editedRows', [tablesArray[taIndex].filteredData[cardIndex]]);
        /* console.log("taIndex: ", taIndex);
        console.log("cardIndex: ", cardIndex);
        console.log("tablesArray: ", tablesArray); */
        console.log('value:' +JSON.stringify(tablesArray[taIndex].filteredData[cardIndex]));
        component.set('v.editedRows[0].index', cardIndex);
        //console.log("second value: ", component.get('v.editedRows'));
        component.set('v.editedTableIndex', taIndex);
        helper.beginRecalculation(component, event, helper);
         //component.set('v.showSpinnerImage', false);
        //alert('Loading end');
         // close Image
    },
     showTemplateModal: function(component, event, helper){
        component.set('v.showTemplateModal', true);
    },
    
    saveTemplateConfirmed: function(component, event, helper){
        //var selectedQuotes = component.get("v.selectedQuoteRows");
        let selectedQuotes = [];
        let selCheckboxes = helper.getControlsById(component, 'cbSelect');
        
        let tablesArray = component.get("v.tablesArray");
        for (let idx = 0; idx < selCheckboxes.length; idx++) {
            let selValue = selCheckboxes[idx].get('v.value');            
        	let isChecked = selCheckboxes[idx].get('v.checked');
            
            if (isChecked) {
                let arr = selValue.split(':');
                let taIndex = parseInt(arr[0]);
                let cardIndex = parseInt(arr[1]);
				selectedQuotes.push(tablesArray[taIndex].filteredData[cardIndex]);
                //console.log("Tables array is: ", tablesArray[taIndex].filteredData[cardIndex]);
				//selectedQuotes.push(tablesArray[taIndex].finalQuote__c);
                //selectedQuotes.push(tablesArray[taIndex].filteredData[cardIndex]);
            }
        }
        component.set("v.selectedQuoteRows", selectedQuotes);
        helper.saveTemplate(component, event, helper);
        
        /*
        var templateDetails = component.get('v.templateDetails');

        if(templateDetails.name == null) {
            component.find('templateNameInput').showHelpMessageIfInvalid();
        } else {
            helper.saveTemplate(component, event, helper);
        }*/
    },

    saveTemplateCanceled: function(component, event, helper){
        component.set('v.showTemplateModal', false);
    },
    handleregulatedValueChangeEvent: function(component, event, helper) {
        alert('handleregulatedValueChangeEvent evnt QuoteResult');
        var valueFromChild = event.getParam("message");
        alert(valueFromChild)
        component.set("v.regulatedValue", valueFromChild);
    }

})