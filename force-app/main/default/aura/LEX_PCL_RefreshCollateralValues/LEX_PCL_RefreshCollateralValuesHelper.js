/**
 * @author  dbacher, salesforce.com
 * @date    8/29/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 8/29/18     dbacher
 */
({
	defineColumns : function (component) {
		var contract = component.get("v.contractSimpleRecord");
		var currencyCode = contract.CurrencyIsoCode;

		component.set("v.contractColumns", [
			{label: 'Asset Name', fieldName: 'Name', type: 'text'},
			{label: 'Serial Number', fieldName: 'SerialNumber__c', type: 'text'},
			{label: 'Model', fieldName: 'Model__c', type: 'text'},
			{label: 'Year', fieldName: 'Year__c', type: 'text'},
			{label: 'Net Investment', fieldName: 'Net_Investment__c', type: 'currency', typeAttributes: { currencyCode: currencyCode}},
			{label: 'Collateral Value', fieldName: 'Collateral_Value__c', type: 'number'},
			{label: 'Value Last Updated', fieldName: 'Collateral_Value_Last_Updated__c', type: 'date'},
			{label: 'VMT Last Collateral Evaluation Comments', fieldName: 'Collateral_Evaluation_Comments__c', type: 'text'}
		]);

		component.set("v.autoResultColumns", [
			{label: 'Asset Name', fieldName: 'Name', type: 'text'},
			{label: 'Serial Number', fieldName: 'SerialNumber__c', type: 'text'},
			{label: 'Model', fieldName: 'Model__c', type: 'text'},
			{label: 'Year', fieldName: 'Year__c', type: 'text'},
			{label: 'Collateral Value', fieldName: 'Collateral_Value__c', type: 'number'},
			{label: 'VMT Last Collateral Evaluation Comments', fieldName: 'Collateral_Evaluation_Comments__c', type: 'text'}
		]);

		component.set("v.manualResultColumns", [
			{label: 'Asset Name', fieldName: 'Name', type: 'text'},
			{label: 'Serial Number', fieldName: 'SerialNumber__c', type: 'text'},
			{label: 'Model', fieldName: 'Model__c', type: 'text'},
			{label: 'Year', fieldName: 'Year__c', type: 'text'},
			{label: 'VMT Last Collateral Evaluation Comments', fieldName: 'Collateral_Evaluation_Comments__c', type: 'text'}
		]);
	},

	postToast: function (component, variant, message){
		component.set("v.showMessage", true);
		component.set("v.themeCssClass", "slds-theme_"+variant);
		component.set("v.utilityIcon", "utility:"+variant);
		component.set("v.errorMessage", message);
	},
	//SP ALM3026
    convertArrayOfObjectsToCSV : function(component,helper,objectRecords){
        
        var csvStringResult, counter, keys, columnDivider, lineDivider;
        if (objectRecords == null || !objectRecords.length) {
            helper.toastMsg( 'error', 'No Active assets ');  
            return null;
        }
        columnDivider = ',';
        lineDivider =  '\n';
        var keysLabel = ['Asset Name','Serial Number','Model','Year','Net Investment','Collateral Value','Value Last Updated']; // 'VMT Last Collateral Evaluation Comments'
        keys = ['Name','SerialNumber__c', 'Model__c','Year__c','Net_Investment__c','Collateral_Value__c','Collateral_Value_Last_Updated__c'];//,'Collateral_Evaluation_Comments_c'
        csvStringResult = '';
        csvStringResult += keysLabel.join(columnDivider);
        csvStringResult += lineDivider;
        
        for(var i=0; i < objectRecords.length; i++){   
            counter = 0;
            for(var sTempkey in keys) {
                debugger;
                var skey = keys[sTempkey] ;
                if(counter > 0){ 
                    csvStringResult += columnDivider; 
                }   
                csvStringResult += '"'+ objectRecords[i][skey]+'"'; 
                counter++;
            }
            csvStringResult += lineDivider;
        }
        return csvStringResult;        
    },
    
    toastMsg : function( strType, strMessage ) {  
        
        var showToast = $A.get( "e.force:showToast" );   
        showToast.setParams({   
            message : strMessage,  
            type : strType 
        });   
        showToast.fire();   
        
    }
})