({
    doInit : function(component, event, helper) {
        component.set("v.columns", [
            {label: "Date__c", fieldName: 'Date__c', type: 'date', sortable: true},
            {label: "Name", fieldName: 'recordTypeName', type: 'text', sortable: true},
            {label: "User__c", fieldName: 'User__c', type: 'text', sortable: true},
            {label: "Shutdown_Time__c", fieldName: 'Shutdown_Time__c', type: 'date', sortable: true},
            {label: "Shutdown_Options__c", fieldName: 'Shutdown_Options__c', type: 'text', sortable: true},
            {label: "Shutdown_Start_Time__c", fieldName: 'Shutdown_Start_Time__c', type: 'date', sortable: true},
            {label: "Shutdown_Finish_Time__c", fieldName: 'Shutdown_Finish_Time__c', type: 'date', sortable: true},
            {label: "Total_Machines__c", fieldName: 'Total_Machines__c', type: 'number', sortable: true},
            {label: "Failures__c", fieldName: 'Failures__c', type: 'number', sortable: true},
        ]);
        helper.getShutdownInfo(component, event, helper);
    },
    doCancelSchedule: function (component, event, helper) {
        helper.cancelSchedule(component, event, helper); 
    }
})