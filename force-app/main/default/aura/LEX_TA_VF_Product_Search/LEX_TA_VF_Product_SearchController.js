/*
 * $Label.c.LEX_TA_VF_Product_Model
 * $Label.c.Product_Family
 * $Label.c.LEX_TA_VF_Product_Description
 * $Label.c.LEX_TA_VF_Product_Division
 */

({
    doInit : function(component, event, helper) {
        component.set("v.columns", [
            {label: $A.get("$Label.c.LEX_TA_VF_Product_Model"), fieldName: 'Name', type: 'text', sortable: true},
            {label: $A.get("$Label.c.Product_Family"), fieldName: 'Family', type: 'text', sortable: true},
            {label: $A.get("$Label.c.LEX_TA_VF_Product_Description"), fieldName: 'Description', type: 'text', sortable: true},
            {label: $A.get("$Label.c.LEX_TA_VF_Product_Division"), fieldName: 'Product_Division_Code__c', type: 'text', sortable: true},
            {label: $A.get("$Label.c.LEX_TA_VF_VMT_Asset_ID"), fieldName: 'VMT_Asset_Id__c', type: 'text', sortable: true},
        ]);
    },
    search: function (component, event, helper) {
        helper.getProductsList(component, event, helper);
    },
    doSave: function (component, event, helper) {
        helper.saveProducts(component, event, helper);
    },
    rowSelected: function (component, event, helper) {
        var rows = event.getParam("selectedRows");
        component.set("v.selectedProducts", rows);
    },
})