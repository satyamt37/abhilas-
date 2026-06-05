({
    
    
    
    /*
* Initialize the pagination, determines the number of pages, resets the current page to the 1
* and populates the view for the first page
*/
    paginate: function (component) {
        var pageSize = component.get("v.pageSize");
        var filteredData = component.get("v.filteredData");
        var totalRecords = filteredData != null ? filteredData.length : 0;
        
        console.log('pageSize###'+ pageSize);
        console.log('filteredData###'+ filteredData);
        console.log('totalRecords###'+ totalRecords);
        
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
        console.log('PaginationList####', PaginationList);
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
            console.log('currentPage###'+ currentPage);
            console.log('pagination###'+ JSON.stringify(pagination));
            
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
        
        //this.saveSelection(component);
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
        
        console.log('sObjectList##'+ sObjectList);
        console.log('start##'+ start);
        console.log('end##'+ end);
        console.log('pageSize##'+ pageSize);
        
        //this.saveSelection(component);
        var currentPage = component.get("v.currentPage");
        currentPage --;
        component.set("v.currentPage", currentPage);
        
        console.log('currentPage##'+ currentPage);
        
        var Paginationlist = [];
        var counter = 0;
        console.log('Prev Start##'+ start-pageSize);
        console.log('Prev End#'+ start+pageSize-1);
        //for(var i = start-pageSize; i < start+pageSize-1 ; i++){ 
        for(var i = start-pageSize; i < end-pageSize+1 ; i++){
            if(i > -1){
                console.log('counter###'+ counter);
                Paginationlist.push(sObjectList[i]);
                counter ++;
            }
            else{
                console.log('in Side Start###'+ start);
                start++;
            }
        }
        start = start - counter;
        end = end - counter;
        if(start < 0){
            start = 0;   
        }
        component.set("v.startPage", start);
        component.set("v.endPage", end);
        console.log('start2##'+ start);
        console.log('end2##'+ end);
        component.set('v.PaginationList', Paginationlist);
        console.log('Paginationlist##'+ Paginationlist);
        console.log(' Paginationlist##'+ JSON.stringify(Paginationlist));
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
        
        console.log('sObjectList##'+ sObjectList);
        console.log('pageSize##'+ pageSize);
        
        //this.saveSelection(component);
        var currentPage = newPage;
        component.set("v.currentPage", currentPage);
        
        console.log('currentPage##'+ currentPage);
        
        var start = (newPage - 1) * pageSize;
        var end = start + pageSize - 1;
        
        console.log('start##'+ start);
        console.log('end##'+ end);
        
        var Paginationlist = [];
        for(var i=start; i<=end; i++){
            if(sObjectList.length > i){
                Paginationlist.push(sObjectList[i]);
            }
        }
        component.set("v.startPage",start);
        component.set("v.endPage",end);
        component.set('v.PaginationList', Paginationlist);
        console.log('goTo Paginationlist##'+ Paginationlist);
        
        console.log('goTo Paginationlist##'+ JSON.stringify(Paginationlist));
        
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
    
    showError: function(message){
        var resultsToast = $A.get("e.force:showToast");
        resultsToast.setParams({
            "type": "Error",
            "mode": "sticky",
            "title": $A.get("$Label.c.GC_Update_Contract_Info"),
            "message": message
        });
        resultsToast.fire();    
    },
    showSuccess: function(message){
        var resultsToast = $A.get("e.force:showToast");
        resultsToast.setParams({
            "type": "Success",
            "mode": "dismissible",
            "title": $A.get("$Label.c.GC_Update_Contract_Info"),
            "duration": "5000",
            "message": message
        });
        resultsToast.fire();    
    },
    
    getTooltipForContractBalance : function (component, event, helper) {
        console.log('###tooltip###');
        var action = component.get("c.getTooltip");
        action.setCallback(this, function(response){
            var tooltip = response.getReturnValue();
            console.log('tooltip###'+ tooltip);
            component.set("v.tooltipText", tooltip);
        });
        $A.enqueueAction(action);
     },
    
    
})