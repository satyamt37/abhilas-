(
    {doInit : function(component, event, helper) {
        //set insurance columns
        component.set('v.insuranceColumns', [
            {label:"Insurance Name", fieldName: 'insuranceUrl', type: 'url', typeAttributes: { label: { fieldName: 'insuranceName' }, target: '_blank' }, sortable: true},	      	
            {label:"Coverage Type", fieldName:'coverageType', type:'text', sortable: true, cellAttributes: { alignment: 'left' }},
            {label:"Policy Number", fieldName:'policyNumber', type:'text', sortable: true, cellAttributes: { alignment: 'left' }},
            {label:"Insurance Company", fieldName:'insuranceCompany', type:'text', sortable: true, cellAttributes: { alignment: 'left' }},
            {label:"Expiration Date", fieldName:'expirationDate', type:'date', sortable: true, cellAttributes: { alignment: 'left' }}
        ]);
        
        //set asset columns
        component.set('v.assetColumns', [
            {label:"Asset Number", fieldName: 'assetUrl', type: 'url', typeAttributes: { label: { fieldName: 'assetNumber' }, target: '_blank' }, sortable: true},	      	
            {label:"Asset Type", fieldName:'assetType', type:'text', sortable: true, cellAttributes: { alignment: 'left' }},
            {label:"Serial Number", fieldName:'serialNumber', type:'text', sortable: true, cellAttributes: { alignment: 'left' }},
            {label:"Asset Model", fieldName:'assetModel', type:'text', sortable: true, cellAttributes: { alignment: 'left' }},
            {label:"Disposition date", fieldName:'dispositiondate', type:'date', sortable: true, cellAttributes: { alignment: 'left' }},
            {label:"Inventory date", fieldName:'inventorydate', type:'date', sortable: true, cellAttributes: { alignment: 'left' }}
        ]);
        
        var contractIdValue = component.get('v.recordId');
        if(contractIdValue != null){
            //get letter types
            var getLetterTypes = component.get('c.getLetterTypes');
            getLetterTypes.setParams({
                "contractId": contractIdValue
            });
            getLetterTypes.setCallback(this, function(actionResult) {
                var results = actionResult.getReturnValue();
                component.set('v.letterTypes',results);
            })
            $A.enqueueAction(getLetterTypes);
            
            helper.loadLetters(component);
        }
    },
     navigateToContract : function(component, event, helper) {
         var contractId = component.get('v.recordId');
         var navEvt = $A.get("e.force:navigateToSObject");
         navEvt.setParams({
             "recordId": contractId      
         });
         navEvt.fire();		       
     },
     selectedLetterTypeChanged : function(component, event, helper) {
         
         helper.resetPageData(component);
         
         var selectedLetterTypeValue = component.get('v.selectedLetterType');
         var contractIdValue = component.get('v.recordId');
         
         if(selectedLetterTypeValue == null || selectedLetterTypeValue == ''){
             component.set('v.refClass', null);
         }
         else{
             //check if contract letter type == 'us direct pay authorization - pdf form', display customer name field //Chetts1
             if(selectedLetterTypeValue == $A.get("$Label.c.US_Direct_Pay_Authorization_PDF_Form")){
                 component.set('v.showCustomerName',true);
             }//end if
             else{
                 component.set('v.showCustomerName',false);
             }
             
             component.set('v.processing', true);
             var getRefClass = component.get('c.getRefClass');
             getRefClass.setParams({
                 "selectedLetterType": selectedLetterTypeValue,
                 "contractId": contractIdValue		      
             });
             getRefClass.setCallback(this, function(actionResult) {
                 component.set('v.processing', false);
                 var results = actionResult.getReturnValue();
                 if(results.isSuccess){
                     component.set('v.refClass', results.refClass);
                     helper.setBuyoutColumns(component, results.refClass);
                     component.set('v.buyoutList', results.buyouts);
                     component.set('v.insuranceList', results.insuranceList);
                     component.set('v.activeAssetsList', results.activeAssetsList); 
                     component.set('v.inactiveAssetsList', results.inactiveAssetsList); 	            	
                 }
                 else{
                     helper.showError(results.message);
                     component.set('v.refClass', null);
                     component.set('v.selectedLetterType', null);
                 }
             })
             $A.enqueueAction(getRefClass);
         }
     },
     handleRowSelection: function(component, event, helper) {
         var tableIdentifier = event.getParam("tableIdentifier");
         if(tableIdentifier == 'buyout'){
             component.set("v.selectedBuyoutList", event.getParam("selectedRows"));
         }
         else if(tableIdentifier == 'activeAssets'){
             component.set("v.selectedAtiveAssetsList", event.getParam("selectedRows"));
         }	
             else if(tableIdentifier == 'inactiveAssets'){
                 component.set("v.selectedInactiveAssetsList", event.getParam("selectedRows"));
             }
                 else if(tableIdentifier == 'insurance'){
                     component.set("v.selectedInsuranceList", event.getParam("selectedRows"));
                 }	
     },
     generateLetter: function(component, event, helper) {
         var selectedLetterTypeValue = component.get('v.selectedLetterType');
         if(selectedLetterTypeValue == null || selectedLetterTypeValue == ''){
             helper.showError($A.get("$Label.c.Invalid_Letter_Type"));
         }
         else{
             //get selected assets, buyouts and insurance
             var selectedActiveAssets = component.get("v.selectedAtiveAssetsList");
             var selectedInactiveAssets = component.get("v.selectedInactiveAssetsList");		
             var selectedBuyoutList = component.get("v.selectedBuyoutList");	
             var selectedInsuranceList = component.get("v.selectedInsuranceList");	
             var refCalss = component.get("v.refClass");	
             
             //validate if buyouts are selected
             if((refCalss.Class__c == '2' || refCalss.Class__c == '4') && (selectedBuyoutList == null || selectedBuyoutList.length == 0))
             {
                 helper.showError($A.get("$Label.c.Buyout_Error"));
                 return;
             }
             //validate if insurance is selected
             if((refCalss.Class__c == '3' || refCalss.Class__c == '5') && (selectedInsuranceList == null || selectedInsuranceList.length == 0))
             {
                 helper.showError($A.get("$Label.c.Insurance_Error"));
                 return;
             }
             
             component.set('v.processing', true);
             var contractIdValue = component.get('v.recordId');
             
             
             var generateContractLetter = component.get('c.generateContractLetter');
             generateContractLetter.setParams({
                 "selectedLetterType": selectedLetterTypeValue,
                 "contractId": contractIdValue,
                 "selectedBuyoutListJSON": JSON.stringify(selectedBuyoutList),
                 "selectedInsuranceListJSON": JSON.stringify(selectedInsuranceList),
                 "selectedAtiveAssetsListJSON": JSON.stringify(selectedActiveAssets),
                 "selectedInactiveAssetsListJSON": JSON.stringify(selectedInactiveAssets),
                 "refClass":refCalss,
                 "warningPresened":component.get('v.warningPresened'),
                 "customerName": component.get('v.customerName')    // ALM 2533 *** chetts1
             });
             
             
             generateContractLetter.setCallback(this, function(actionResult) {
                 component.set('v.processing', false);
                 var results = actionResult.getReturnValue();
                 if(results.isSuccess){
                     //show warning message
                     if(results.message != null && results.message != ''){
                         component.set('v.warningPresened', true);
                         helper.showWarning(results.message);
                     }
                     else{
                         //reset data for a new entry
                         component.set('v.selectedLetterType', null);
                         component.set('v.refClass', null);
                         helper.resetPageData(component);
                         
                         //refresh Account letters list
                         helper.loadLetters(component);
                     }
                 }
                 else{
                     helper.showError(results.message);
                 }
             })
             $A.enqueueAction(generateContractLetter);  
             
         }        
     }
    })