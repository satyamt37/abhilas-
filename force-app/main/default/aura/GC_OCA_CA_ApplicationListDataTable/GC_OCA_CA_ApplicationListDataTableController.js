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
	init: function (component, event, helper) {
		helper.setFilteredData(component, event, helper);
		helper.setSortableColumns(component, event, helper);
 	},

	/*
	* Method will be called on init and when the Data is changed
	* we will make a copy to the filteredData, and paginate if pagination is enabled
	*/
	coreDataUpdated: function (component, event, helper) {
		helper.setFilteredData(component, event, helper);
	},

	columnsUpdated: function(component, event, helper) {
		helper.setSortableColumns(component, event, helper);
	},

	/*
	* Method called when the page size on the UI is changed
	*/
	updatePageSize: function (component, event, helper) {
		helper.resetSelection(component);
		var perPage = component.find('pageSizeSelector').get('v.value');
		component.set("v.pageSize", parseInt(perPage));

		if(component.get("v.ShowPagination")) {
			helper.paginate(component);
		}
	},

	/*
	* Method called the text in the search box changes
	*/
	searchData: function (component, event, helper) {
		helper.resetSelection(component);
		helper.filterData(component, component.get("v.searchValue"));
	},

	loadMoreData: function (component, event, helper) {
		// TODO
	},

	/*
	* Method called when the column sort is reset from parent
	*/
	onResetSort: function (component, event, helper) {
		var params = event.getParam('arguments');
		if (params) {
			var newSortField = params.newSortField;
			var newSortOrder = params.newSortOrder;

			helper.resetSelection(component);
			component.set("v.sortedBy", newSortField);
			component.set("v.sortedDirection", newSortOrder);
			helper.sortData(component, newSortField, newSortOrder);
		}
	},

	/*
	* Method called when the columns are sorted
	*/
	updateColumnSorting: function (component, event, helper) {
		helper.resetSelection(component);
		var fieldName = event.getParam('fieldName');
		var sortDirection = event.getParam('sortDirection');
		component.set("v.sortedBy", fieldName);
		component.set("v.sortedDirection", sortDirection);
		helper.sortData(component, fieldName, sortDirection);
	},

	mobileSortChanged: function(component, event, helper) {
		helper.resetSelection(component);
		var fieldName = component.find('dataTableMobileSortMenu').get('v.value');
		component.set("v.sortedBy", fieldName);
		var sortDirection = 'asc';
		component.set("v.sortedDirection", sortDirection);
		helper.sortData(component, fieldName, sortDirection);
	},

	/*
    * Method called a row is selected
    */
	handleRowSelection: function (component, event, helper) {
		var selectedRows = event.getParam("selectedRows");
		helper.fireRowsSelected(component, selectedRows);
		helper.fireRowsEnroll(component, selectedRows);
		
	},

	/*
	* Method called when an action is executed from a row
	*/
	handleRowAction: function (component, event, helper) {
		var rowActionEvent = component.getEvent("rowAction");
		rowActionEvent.setParams({
			"row": event.getParam("row"),
			"action": event.getParam("action"),
			"tableIdentifier":component.get("v.tableIdentifier")
		});
		rowActionEvent.fire();
	},

	handleCellChange: function (component, event, helper) {
        
		var draftValues = event.getParam('draftValues');

		var cellEditActionEvent = component.getEvent("cellEditAction");
		cellEditActionEvent.setParams({
			"draftValue": draftValues[0],
			"tableIdentifier":component.get("v.tableIdentifier")
		});
		cellEditActionEvent.fire();
	},

	/*
	* Method called when the view all link is clicked, navigates to a new URL
	*/
	goToLink: function(component, event, helper) {
		var page = event.getSource().get("v.name");
		var urlEvent = $A.get("e.force:navigateToURL");
		urlEvent.setParams({ "url" : page });
		urlEvent.fire();
	},

	/*
	* Method called when the pagination previous button is clicked
	*/
	goToPrevPage : function(component, event, helper) {
		helper.previous(component, event);
	},

	/*
	* Method called when the pagination next button is clicked
	*/
	goToNextPage : function(component, event, helper) {
		helper.next(component, event);
	},

	/*
	* Method called when the pagination numbered button is clicked
	*/
	goToPage : function(component, event, helper) {
		var page = event.getSource().get("v.name");
		helper.goToPage(component, page);
	},

	onSelectRowItems: function(component, event, helper) {
		var params = event.getParam('arguments');
		if (params) {
			var filterFunction = params.filterFunction;
			var data = component.get('v.Data');
			var keyField = component.get('v.keyField');
			var filteredKeys = [];
			var filteredData = [];
			var filteredRows = data.filter(filterFunction).map(function(item) {
				filteredData.push(item);
				filteredKeys.push(item[keyField]);

				for(var i = 0; i < data.length; i++){
					if(data[i][keyField] == item[keyField]){
						return "row-" + i;
					}
				}
			});

			// get the selected rows for the current page
			var selectedRowIds = [];
			var currentData = component.get("v.filteredData");
			for(var i = 0; i < currentData.length; i++){
				if(filteredKeys.includes(currentData[i][keyField])){
					selectedRowIds.push("row-"+i);
				}
			}

			var dTable = component.find("dataTable");
			
			// first clear the selection
			if(dTable.get("v.selectedRows") && dTable.get("v.selectedRows").length > 0) {
				dTable.set("v.selectedRows", undefined);
			}
			// next set the correct selection
			if(selectedRowIds.length > 0) {
				dTable.set("v.selectedRows", selectedRowIds);
			}

			// fire event for selected rows
			helper.fireRowsSelected(component, filteredData);
		}
	},

	handleSave: function(component, event, helper) {
		var draftValues = event.getParam('draftValues');
		var data = component.get('v.Data');
		var keyField = component.get('v.keyField');
		var validUnique = true;
        var errors = { rows: {}, table: {}};
        var emailDiffMessage = $A.get("$Label.c.GC_OCA_CoApplicantEmail_Diff");
		draftValues.forEach(function(row){
			var rowString = row['{ !v.keyField }'];
			var index = parseInt(rowString.split('-')[1]);
			row.index = index;
			row.dataLine = data[index];
			row.keyFieldValue = row.dataLine[keyField];
            row.tableIdentifier = component.get("v.tableIdentifier");
            
            
            var uniqueFieldName = component.get("v.uniqueFieldApiName");
            if(uniqueFieldName != '' && uniqueFieldName != null){
                var primaryApplicatEmail = component.get("v.primaryApplicantEmail");
                // if(row.dataLine[uniqueFieldName] == primaryApplicatEmail){
                if(row[uniqueFieldName] == primaryApplicatEmail){
                    errors.rows[rowString] = {
                        title : 'Unique value',
                        messages : [emailDiffMessage],
                        fieldNames: [uniqueFieldName] 
                    }
                    validUnique = false;
                }
                for (var i = 0; i < data.length; i++) {
                    if(data[i][uniqueFieldName]){
                        //if(row.dataLine[uniqueFieldName] == data[i][uniqueFieldName]){
                        if(row[uniqueFieldName] == data[i][uniqueFieldName] && row.dataLine[uniqueFieldName] != data[i][uniqueFieldName]){
                            errors.rows[rowString] = {
                                title : 'Unique value.',
                                messages : [emailDiffMessage],
                                fieldNames: [uniqueFieldName] 
                            }
                            validUnique = false;
                        }
                    }
                }
                draftValues.forEach(function(rowNext){
                    var rowStringNext = rowNext['{ !v.keyField }'];
                    if(rowStringNext != rowString && row[uniqueFieldName] == rowNext[uniqueFieldName]){
                        errors.rows[rowString] = {
                            title : 'Unique value',
                            messages : [emailDiffMessage],
                            fieldNames: [uniqueFieldName] 
                        }
                        validUnique = false;
                    }
                });
            }
            
		});
        if(validUnique == false){
            
            errors.table.title = 'Unique value';
            errors.table.messages = [emailDiffMessage];
            component.set('v.errors', errors);            
                
            helper.showErrorToast(component, event, emailDiffMessage);
        }else{
            var rowsEdited = component.getEvent("rowsEdited");
            rowsEdited.setParams({
                draftValues: draftValues
            });
            rowsEdited.fire();
    
            component.find('dataTable').set('v.draftValues',[]);
        }
	},
	resetRows: function (component, event, helper){
		helper.resetSelection(component);
	},
	filterOnSubmittedDatePeriod: function(component, event, helper){
		helper.resetSelection(component);
		helper.filterOnDatePeriod(component, component.get("v.submittedPeriod"));		
	},
	searchDealer: function(component, event, helper){
		helper.resetSelection(component);
		helper.filterOnDealerLocation(component, component.get("v.searchDealerValue"));		
	}
})