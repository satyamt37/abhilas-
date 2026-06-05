/**
 * @author  dbacher, salesforce.com
 * @date    8/16/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 8/16/18     dbacher
 */
({
	doSearch: function(component, event, helper){
		this.clearData(component);
		var actionSearch = component.get("c.search");
		actionSearch.setParams({
			searchType: component.get("v.searchOption"),
			searchValue: component.get("v.searchValue")
		});
		actionSearch.setCallback(this, function(response) {
			var state = response.getState();

			if (state === "SUCCESS") {
				component.set("v.userSearch", response.getReturnValue().userSearch);
				component.set("v.AEUsers", response.getReturnValue().AEUsers);
				component.set("v.primaryAcct", response.getReturnValue().primaryAcct);
                
               
                component.set('v.primarycommAcct', response.getReturnValue().primarycommAcct); 
				component.set('v.primaryvantageAcct', response.getReturnValue().primaryvantageAcct);
                

				component.set("v.accts", response.getReturnValue().accts);
				component.set("v.commAccts", response.getReturnValue().commAccts);
				component.set("v.vanAccts", response.getReturnValue().vanAccts);
				component.set("v.conts", response.getReturnValue().conts);
				component.set("v.badConts", response.getReturnValue().badConts);
				component.set("v.accessUsers", response.getReturnValue().accessUsers);
				component.set("v.noUsers", response.getReturnValue().noUsers);
				component.set("v.isBadBranch", response.getReturnValue().isBadBranch);
				component.set("v.badBranch", response.getReturnValue().badBranch);
				component.set("v.isLegal", response.getReturnValue().isLegal);
				component.set("v.legalStatus", response.getReturnValue().legalStatus);
				component.set("v.isBlocked", response.getReturnValue().isBlocked);
				component.set("v.searchUserId", response.getReturnValue().searchUserId);

				this.flattenContractRows(component, "v.badConts");
			}
			else{
				component.find('notifLib').showToast({
					"message": response.getError()[0].message,
					"variant": "error",
					"mode": "dismissable"
				});
			}
		});
		$A.enqueueAction(actionSearch);
	},

	clearData: function(component){
		component.set("v.userSearch", []);
		component.set("v.AEUsers", []);
		component.set("v.primaryAcct", []);
        component.set("v.primarycommAcct", []);
		component.set("v.primaryvantageAcct", []);
		component.set("v.accts", []);
		component.set("v.commAccts", []);
		component.set("v.vanAccts", []);
		component.set("v.conts", []);
		component.set("v.badConts", []);
		component.set("v.accessUsers", []);
		component.set("v.noUsers", false);
		component.set("v.isBadBranch", false);
		component.set("v.badBranch", "");
		component.set("v.isLegal", false);
		component.set("v.legalStatus", "");
		component.set("v.isBlocked", false);
		component.set("v.searchUserId", "");
	},

	flattenContractRows: function(component, attributeName){
		var contractData = component.get(attributeName);
		for (var i = 0; i < contractData.length; i++) {
			var row = contractData[i];
			if (row.Account__c) row.Account__c = row.Account__r.CCAN__c;
		}
		component.set(attributeName, contractData);
	},

	generateColumns: function (component, helper) {
		component.set("v.userColumns", [
			{label: $A.get("$Label.c.GP_Name"), fieldName: 'Name', type: 'text', sortable: true},
			{label: $A.get("$Label.c.GP_Email"), fieldName: 'Email', type: 'email', sortable: true},
			{label: $A.get("$Label.c.GP_Username"), fieldName: 'Username', type: 'text', sortable: true},
			{label: $A.get("$Label.c.GP_Last_Login"), fieldName: 'LastLoginDate', type: 'date', sortable: true},
			{label: $A.get("$Label.c.GP_Created"), fieldName: 'CreatedDate', type: 'date', sortable: true}
		]);


		component.set("v.primaryAccountColumns", [
			{label: $A.get("$Label.c.GP_Name"), fieldName: 'Name', type: 'text', sortable: true},
			{label: $A.get("$Label.c.GP_Customer_Num"), fieldName: 'CCAN', type: 'text', sortable: true},
			{label: $A.get("$Label.c.GP_Source"), fieldName: 'Source', type: 'text', sortable: true},
			{label: $A.get("$Label.c.GP_Active_Contracts"), fieldName: 'Cust_Number_of_Contracts', type: 'number', sortable: true},
			{label: $A.get("$Label.c.GP_Inactive_Contracts"), fieldName: 'Inactive_Contracts', type: 'number', sortable: true}
		]);
        component.set("v.primaryAccountColumnsCA", [
			{label: $A.get("$Label.c.GC_CA_Account_Name"), fieldName: 'Name', type: 'text', sortable: true},
			{label: $A.get("$Label.c.GC_CA_CatCarNumber_u"), fieldName: 'CCAN', type: 'text', sortable: true},
            {label: $A.get("$Label.c.GC_CA_Source_User"), fieldName: 'Source', type: 'text', sortable: true},
			{label: $A.get("$Label.c.GC_CA_AccountClassification"), fieldName: 'Account_Classification_TSYS', type: 'text', sortable: true},
			{label: $A.get("$Label.c.GC_CA_ProductType"), fieldName: 'Product_Type_TSYS', type: 'text', sortable: true},
		]);
            var commacctActions = [
			{ label: $A.get("{!$Label.c.GP_Remove}"), name: "delete" }
		];
            component.set("v.othercommacctsColumns", [
			{label: $A.get("$Label.c.GC_CA_Account_Name"), fieldName: 'Name', type: 'text', sortable: true},
			{label: $A.get("$Label.c.GC_CA_CatCarNumber_u"), fieldName: 'CCAN', type: 'text', sortable: true},
            {label: $A.get("$Label.c.GC_CA_Source_User"), fieldName: 'Source', type: 'text', sortable: true},
			{label: $A.get("$Label.c.GC_CA_AccountClassification"), fieldName: 'Account_Classification_TSYS', type: 'text', sortable: true},
			{label: $A.get("$Label.c.GC_CA_ProductType"), fieldName: 'Product_Type_TSYS', type: 'text', sortable: true},
			{type: 'action', typeAttributes: { rowActions: commacctActions }}
		]);

		component.set("v.aeUserColumns", [
			{label: $A.get("$Label.c.GP_Name"), fieldName: 'Name', type: 'text', sortable: true},
			{label: $A.get("$Label.c.GP_CCAN"), fieldName: 'ccan__c', type: 'text', sortable: true},
			{label: $A.get("$Label.c.GP_Database"), fieldName: 'Source__c', type: 'text', sortable: true}
		]);

		var acctActions = [
			{ label: $A.get("{!$Label.c.GP_Remove}"), name: "delete" }
		];
		component.set("v.acctsColumns", [
			{label: $A.get("$Label.c.GP_Name"), fieldName: 'Name', type: 'text', sortable: true},
			{label: $A.get("$Label.c.GP_Customer_Num"), fieldName: 'CCAN', type: 'text', sortable: true},
			{label: $A.get("$Label.c.GP_Source"), fieldName: 'Source', type: 'text', sortable: true},
			{label: $A.get("$Label.c.GP_Active_Contracts"), fieldName: 'Cust_Number_of_Contracts', type: 'number', sortable: true},
			{label: $A.get("$Label.c.GP_Inactive_Contracts"), fieldName: 'Inactive_Contracts', type: 'number', sortable: true},
			{type: 'action', typeAttributes: { rowActions: acctActions }}
		]);

		component.set("v.vntgAcctsColumns", [
			{label: $A.get("$Label.c.GP_Name"), fieldName: 'Name', type: 'text', sortable: true},
			{label: $A.get("$Label.c.GC_RR_vantageRewardsNumber"), fieldName: 'catVantageNumber', type: 'text', sortable: true},
			{label: $A.get("$Label.c.GP_Source"), fieldName: 'Source', type: 'text', sortable: true},
			{label: $A.get("$Label.c.GC_RR_accountStatus"), fieldName: 'Status', type: 'text', sortable: true},
			{label: $A.get("$Label.c.GC_RR_CCID"), fieldName: 'CCID', type: 'text', sortable: true},
			{type: 'action', typeAttributes: { rowActions: acctActions }}
		]);

		component.set("v.badContsColumns", [
			{label: $A.get("$Label.c.GP_Contract_Num"), fieldName: 'Name', type: 'text', sortable: true},
			{label: $A.get("$Label.c.GP_Source"), fieldName: 'SOURCE__c', type: 'text', sortable: true},
			{label: $A.get("$Label.c.GP_Status_Code"), fieldName: 'Contract_Status__c', type: 'text', sortable: true},
			{label: $A.get("$Label.c.GP_Account_Num"), fieldName: 'Account__c', type: 'text', sortable: true}
		]);
	}
})