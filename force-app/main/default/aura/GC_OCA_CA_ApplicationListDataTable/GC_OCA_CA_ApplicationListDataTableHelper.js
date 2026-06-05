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
    /*
	* Initialize the pagination, determines the number of pages, resets the current page to the 1
	* and populates the view for the first page
	*/
    paginate: function (component) {
        var pageSize = component.get("v.pageSize");
        var filteredData = component.get("v.filteredData");
        var totalRecords = filteredData != null ? filteredData.length : 0;
        
        this.updatePagination(
            component,
            pageSize,
            totalRecords,
            1,
            Math.ceil(totalRecords / pageSize)
        );
        
        // get size of all the records and then hold into an attribute "totalRecords"
        component.set("v.totalRecords", totalRecords);
        component.set('v.totalPages',  Math.ceil(totalRecords / pageSize));
        // set start as 0
        component.set("v.startPage", 0);
        component.set("v.currentPage", 1);
        
        component.set("v.endPage", pageSize-1);
        var PaginationList = [];
        for(var i = 0; i < pageSize; i++){
            var updatedFilteredData = component.get("v.filteredData");
            var updatedTotalRecords = updatedFilteredData != null ? updatedFilteredData.length : 0;
            
            if(updatedTotalRecords > i) {
                PaginationList.push(component.get("v.filteredData")[i]);
            }
        }
        component.set('v.PaginationList', PaginationList);
    },
     

    /*
	* Updates the pagination buttons, displays current page, and adds additional numbered buttons
	*/
    updatePagination: function (component, pageSize, totalRecords, currentPage, totalPages) {
        var pagination = [];
        var dots = false;
        var endSize = 1
        var midSize = 2
        if (pageSize && totalRecords && currentPage && totalPages) {
            for (var i = 1; i <=  totalPages; i++) {
                if ( currentPage === i) {
                    pagination.push({
                        status: "current",
                        page: i
                    });
                    dots = true;
                } else if (i <= endSize || ( currentPage && i >= ( currentPage - midSize) && i <= ( currentPage + midSize)) || i > ( totalPages - endSize)) {
                    pagination.push({
                        status: "goto-page",
                        page: i
                    });
                    dots = true;
                } else if (dots) {
                    pagination.push({
                        status: "dots",
                        page: "..."
                    });
                    dots = false;
                }
            }
            
            component.set('v.currentPage',  currentPage);
            component.set('v.pageButtons', pagination);
        }
    },
    
    /*
	* Method will be called when use clicks on next button and performs the
	* calculation to show the next set of records
	*/
    next : function(component, event){
        var sObjectList = component.get("v.filteredData");
        var end = component.get("v.endPage");
        var start = component.get("v.startPage");
        var pageSize = component.get("v.pageSize");
        
        this.saveSelection(component);
        var currentPage = component.get("v.currentPage");
        currentPage++;
        component.set("v.currentPage", currentPage);
        
        var Paginationlist = [];
        var counter = 0;
        for(var i = end+1; i < end+pageSize+1; i++){
            if(sObjectList.length > i){
                Paginationlist.push(sObjectList[i]);
            }
            counter ++ ;
        }
        start = start + counter;
        end = end + counter;
        component.set("v.startPage", start);
        component.set("v.endPage", end);
        component.set('v.PaginationList', Paginationlist);
        this.updatePagination(component, pageSize, component.get("v.totalRecords"), currentPage, component.get("v.totalPages"));
        this.updateSelection(component, Paginationlist);
    },
    
    /*
	 * Method will be called when use clicks on previous button and performs the
	 * calculation to show the previous set of records
	 */
	previous : function(component, event){
		var sObjectList = component.get("v.filteredData");
		var end = component.get("v.endPage");
		var start = component.get("v.startPage");
		var pageSize = component.get("v.pageSize");

		this.saveSelection(component);
		var currentPage = component.get("v.currentPage");
		currentPage --;
		component.set("v.currentPage", currentPage);

		var Paginationlist = [];
		var counter = 0;
		for(var i = start-pageSize; i < start; i++){
			if(i > -1){
				Paginationlist.push(sObjectList[i]);
				counter ++;
			}
			else{
				start++;
			}
		}
		start = start - counter;
		end = end - counter;
		component.set("v.startPage", start);
		component.set("v.endPage", end);
		component.set('v.PaginationList', Paginationlist);
		this.updatePagination(component, pageSize, component.get("v.totalRecords"), currentPage, component.get("v.totalPages"));
		this.updateSelection(component, Paginationlist);
	},

	/*
	 * Method will be called when use clicks on a specific numbered button and performs the
	 * calculation to show the correct page of records
	 */
    goToPage: function(component, newPage){
        // update display data
        var sObjectList = component.get("v.filteredData");
        var pageSize = component.get("v.pageSize");
        
        this.saveSelection(component);
        var currentPage = newPage;
        component.set("v.currentPage", currentPage);
        
        var start = (newPage - 1) * pageSize;
        var end = start + pageSize - 1;
        
        var Paginationlist = [];
        for(var i=start; i<=end; i++){
            if(sObjectList.length > i){
                Paginationlist.push(sObjectList[i]);
            }
        }
        component.set("v.startPage",start);
        component.set("v.endPage",end);
        component.set('v.PaginationList', Paginationlist);
        this.updatePagination(component, pageSize, component.get("v.totalRecords"), currentPage, component.get("v.totalPages"));
        this.updateSelection(component, Paginationlist);
    },
    
    /*
	 * Method will be called when sorting the data to keep the user on the current page
	 */
    goToCurrentPage: function(component){
        // update display data
        var sObjectList = component.get("v.filteredData");
        var end = component.get("v.endPage");
        var start = component.get("v.startPage");
        var pageSize = component.get("v.pageSize");
        var Paginationlist = [];
        for(var i=start; i<=end; i++){
            if(sObjectList.length > i){
                Paginationlist.push(sObjectList[i]);
            }
        }
        component.set('v.PaginationList', Paginationlist);
    },
    
    /*
	 * Method will reset the selected rows, this is called on filter, sort and core data update
	 */
    resetSelection: function(component){
        component.set("v.selectedRowsByPage", []);
        component.set("v.selectedKeys", []);
        
        var dTable = component.find("dataTable");
        if(dTable && dTable.get("v.selectedRows") && dTable.get("v.selectedRows").length > 0 && dTable.get("v.selectedRows")[0] != 'undefined') {
            dTable.set("v.selectedRows", []);
        }
    },
    
    /*
	 * Method saves the currently selected rows, call this before switching pages
	 */
    saveSelection: function(component){
        var selectedRowsByPage = component.get("v.selectedRowsByPage");
        var selectedRows = component.find("dataTable").getSelectedRows();
        var currentPage = component.get("v.currentPage");
        var keyField = component.get("v.keyField");
        
        var allSelectedKeys = [];
        var selectedKeys = [];
        
        // update the current page selections
        selectedRowsByPage[currentPage] = selectedRows;
        
        // add all the page selections
        for(var i = 0; i < selectedRowsByPage.length; i++){
            var currArray =  selectedRowsByPage[i];
            if(currArray){
                for(var j = 0; j < currArray.length; j++){
                    allSelectedKeys.push(currArray[j][keyField]);
                    if(i == currentPage){
                        selectedKeys.push(currArray[j][keyField]);
                    }
                }
            }
        }
        component.set("v.selectedRowsByPage", selectedRowsByPage);
        component.set("v.selectedKeys", allSelectedKeys);
    },
    
    /*
	 * Method sets the selected rows for the current page, call this after switching pages
	 */
	updateSelection: function(component, paginationlist){
		var keyField = component.get("v.keyField");
		var selectedKeys = component.get("v.selectedKeys");
		var selectedKeyIds = [];
		var selectedRows = [];

		// get the selected rows for the current page
		for(var i = 0; i < paginationlist.length; i++){
			if(selectedKeys.includes(paginationlist[i][keyField])){
				selectedKeyIds.push("row-"+i);
				selectedRows.push(paginationlist[i]);
			}
		}

		var dTable = component.find("dataTable");
		// first clear the selection
		if(dTable.get("v.selectedRows") && dTable.get("v.selectedRows").length > 0) {
			dTable.set("v.selectedRows", undefined);
		}
		// next set the correct selection
		if(selectedKeyIds.length > 0) {
			dTable.set("v.selectedRows", selectedKeyIds);
		}

		// fire event for selected rows
		this.fireRowsSelected(component, selectedRows);
	},

	fireRowsSelected: function(component, selectedRows){
		var currentSelectedRows = selectedRows != null ? selectedRows : [];
		var rowsSelectedByPage = component.get("v.selectedRowsByPage") != null ? component.get("v.selectedRowsByPage") : [];
		var currentPage = component.get("v.currentPage");

		for(var i = 0; i < rowsSelectedByPage.length; i++){
			// only concatenate selections from pages that are not the current page
			if(i != currentPage && Array.isArray(rowsSelectedByPage[i])){
				currentSelectedRows = currentSelectedRows.concat(rowsSelectedByPage[i]);
			}
		}
		currentSelectedRows = this.removeDuplicates(currentSelectedRows, component.get("v.keyField"));
		
		// fire the event with all the selected rows
		var rowSelectedEvent = component.getEvent("rowSelected");
                
		rowSelectedEvent.setParams({
			"selectedRows": currentSelectedRows,
			"tableIdentifier":component.get("v.tableIdentifier")
            
		});
        
		rowSelectedEvent.fire();
	},

    fireRowsEnroll: function(component, selectedRows){
		var currentSelectedRows = selectedRows != null ? selectedRows : [];
		var rowsSelectedByPage = component.get("v.selectedRowsByPage") != null ? component.get("v.selectedRowsByPage") : [];
		var currentPage = component.get("v.currentPage");


		for(var i = 0; i < rowsSelectedByPage.length; i++){
			// only concatenate selections from pages that are not the current page
			if(i != currentPage && Array.isArray(rowsSelectedByPage[i])){
				currentSelectedRows = currentSelectedRows.concat(rowsSelectedByPage[i]);
			}
		}
		 currentSelectedRows = this.removeDuplicates(currentSelectedRows, component.get("v.keyField"));
		
		// fire the event with all the selected rows
		var rowSelectedEvent1 = component.getEvent("enrollBlocker");
                
		rowSelectedEvent1.setParams({
			"selectedRows": currentSelectedRows,
			"tableIdentifier":component.get("v.tableIdentifier")
            
		});
        
        //show error message if rowselected has contract that is pastdue - JK
        
            var oneDayPastDue = currentSelectedRows.find(x => x.pastDue > 0);
            if(typeof oneDayPastDue === 'undefined' && component.get("v.tableIdentifier") != 'notEnrolled'){
                return;
            }

            var notEnrolled = currentSelectedRows.find(x => x.contract.Direct_Debit__c == false);
            if(oneDayPastDue && notEnrolled){
                
                this.showErrorPastDue($A.get("$Label.c.GC_PastDueContract"));
                rowSelectedEvent1.setParams({
                    "boolValue": true
                    
                }) ;          
            }
		rowSelectedEvent1.fire();
	},

	/*
	 * Sorts the data by the specified column and direction
	 */
    sortData: function (component, fieldName, sortDirection) {
        var data = component.get("v.filteredData");
        var reverse = sortDirection !== 'asc';
        
        data = Object.assign([],
                             data.sort(this.sortBy(fieldName, reverse ? -1 : 1))
                            );
        component.set("v.filteredData", data);
        this.goToCurrentPage(component);
    },
    
    /*
	 * Handles the comparision to do the sort
	 */
    sortBy: function (field, reverse, primer) {
        var key = primer
        ? function(x) { return primer(x[field]) }
        : function(x) { return x[field] };
        
        return function (a, b) {
            var A = key(a);
            var B = key(b);
            if (A == null) return reverse;
            if (B == null) return -reverse;
            return reverse * ((A > B) - (B > A));
        };
    },
    
    /*
	 * Method will be called when the data is filtered,
	 * goes through all fields displayed an looks for the filtered value
	 */
    filterData: function (component, filterVal){
        var additionalSearchColumns = component.get("v.additionalSearchColumns") != null ? component.get("v.additionalSearchColumns") : [];
        var columns = component.get("v.Columns").concat(additionalSearchColumns);
        var data = component.get("v.Data");
        var idField = component.get("v.keyField");
        var filterData = [];
    
        if(filterVal) {
            // loop through each column and check all rows in the object array
            for (var i = 0; i < columns.length; i++) {
                var key = columns[i].fieldName;
                var columnType = columns[i].type;
                
                //if it is a url type, use the lable instead for search
                if(columnType){
                    if(columnType.toUpperCase() == 'URL'){
                        //typeAttributes: { label: { fieldName: 'Name' }
                        var typeAttributes = columns[i].typeAttributes;
                        if(typeAttributes){
                            if(typeAttributes.label){
                                if(typeAttributes.label.fieldName){
                                    key = typeAttributes.label.fieldName
                                }
                            }
                        }
                    }
                }
                
                if (key) {
                    var tempArray = this.findInArray(data, key, filterVal);
                    filterData = filterData.concat(tempArray);
                }
            }
            // remove any duplicates, this may occur if there is a match across multiple fields
            filterData = this.removeDuplicates(filterData, idField);
        }
        else{
            filterData = data;
        }
        component.set("v.filteredData", filterData);
        
        // repaginate the results, also gets the new number of pages
        if(component.get("v.ShowPagination")) {
            this.paginate(component);
        }
        
        // maintain the currently setup sort
        var fieldName = component.get("v.sortedBy");
        var sortDirection = component.get("v.sortedDirection");
        if(fieldName && sortDirection){
            this.sortData(component, fieldName, sortDirection);
        }
    },
    
    /*
	 * Method specifically checks each item in the array for the specified key
	 * and returns all rows that have a match
	 */
    findInArray: function(array, key, value){
        var objs = [];
        for (var i = 0; i < array.length; i++) {
            var compare = array[i][key] + "";
            if (compare.search(new RegExp(value, "i")) != -1) {
                objs.push(array[i]);
            }
        }
        return objs;
    },
    
    /*
	 * Method will remove any duplicate rows in the array of objects
	 */
    removeDuplicates: function(myArr, prop) {
        return myArr.filter((obj, pos, arr) => {
            return arr.map(mapObj => mapObj[prop]).indexOf(obj[prop]) === pos;
        });
    },
    
    setFilteredData: function (component, event, helper) {
        component.set("v.filteredData", component.get("v.Data"));
        //apply sorting
        var sortBy = component.get('v.sortedBy');
        var sortdirection = component.get('v.sortedDirection');
        if(sortBy && sortdirection){
            helper.sortData(component, sortBy, sortdirection);
        }
        
        if(component.get("v.ShowPagination")) {
            helper.paginate(component);
        }
        helper.resetSelection(component);
    },
    
    setSortableColumns: function(component, event, helper) {
        var columns = component.get('v.Columns');
        var sortableColumns = columns.filter( function (item) {
            return (item.sortable);
        });
        
        // DEFECT FIX: "afterRender threw an error in 'lightning:select' [Cannot read property 'removeAttribute' of null]"
        // if you check <aura:if isTrue="{! not(empty(v.sortableColumns)) }"> the above error occurs when resetting sortableColumns
        // fix is to set sortableColumns to null if no values available and check
        // <aura:if isTrue="{! v.sortableColumns }"> before rendering the select list
        component.set('v.sortableColumns', sortableColumns.length > 0 ? sortableColumns : null);
    },
    
    showErrorToast: function(component, event, emailDiffMessage) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            title : 'Error',
            message:emailDiffMessage,
            duration:'10000',
            key: 'info_alt',
            type: 'error',
            mode: 'dismissible'
            //mode: 'sticky'
        });
        toastEvent.fire();
    },

    showErrorPastDue: function(message){
        var resultsToast = $A.get("e.force:showToast");
        resultsToast.setParams({
            "type": "Error",
            "mode": "sticky",
            "title": $A.get("$Label.c.GC_PastDueContractTitle"),
            "message": message
        });
        resultsToast.fire();    
    },


    filterOnDatePeriod: function(component, submittedDatePeriod) {
		var cmpEvent = component.getEvent("childDataChange");
        cmpEvent.setParams({ datePeriod: submittedDatePeriod });
        cmpEvent.fire()
    },

    filterOnDealerLocation: function(component, searchDealerValue) {
		var cmpEvent1 = component.getEvent("childDataChange");
        cmpEvent1.setParams({ dealerLocation: searchDealerValue });
        cmpEvent1.fire()
    },
})