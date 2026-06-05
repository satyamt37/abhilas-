({
  init: function(component, event, helper) {
    debugger;
    try {
      var theData = helper.createMapDataObject(component, event, helper);
      component.set("v.records", theData);
    } catch (ex) {
      alert(ex);
    }
  },

  selectRow: function(component, event, helper) {
      try{
    debugger;
    var index = parseInt(event.target.getAttribute("data-recordindex"));
    var record = component.get("v.Data")[index];
    var action = {
      class: "slds-align_absolute-center",
      disabled: false,
      iconPosition: "right",
      label: "Select",
      name: "Select",
      title: "Select",
      value: "Select"
    };
      debugger;
    var rowActionEvent = component.getEvent("rowAction");
    rowActionEvent.setParams({
      row: record,
      action: action,
      tableIdentifier: component.get("v.tableIdentifier")
    });
    rowActionEvent.fire();
      }
      catch(ex){
          alert(ex);
      }
  },
  /*
   * Method called a row is selected
   */
  handleRowSelection: function(component, event, helper) {
    var selectedRows = event.getParam("selectedRows");
    helper.fireRowsSelected(component, selectedRows);
  },

  onSelectRowItems: function(component, event, helper) {
    var params = event.getParam("arguments");
    if (params) {
      var filterFunction = params.filterFunction;
      var data = component.get("v.Data");
      var keyField = component.get("v.keyField");
      var filteredKeys = [];
      var filteredData = [];
      var filteredRows = data.filter(filterFunction).map(function(item) {
        filteredData.push(item);
        filteredKeys.push(item[keyField]);

        for (var i = 0; i < data.length; i++) {
          if (data[i][keyField] == item[keyField]) {
            return "row-" + i;
          }
        }
      });

      // get the selected rows for the current page
      var selectedRowIds = [];
      var currentData = component.get("v.filteredData");
      for (var i = 0; i < currentData.length; i++) {
        if (filteredKeys.includes(currentData[i][keyField])) {
          selectedRowIds.push("row-" + i);
        }
      }

      var dTable = component.find("dataTable");
      // first clear the selection
      if (
        dTable.get("v.selectedRows") &&
        dTable.get("v.selectedRows").length > 0
      ) {
        dTable.set("v.selectedRows", undefined);
      }
      // next set the correct selection
      if (selectedRowIds.length > 0) {
        dTable.set("v.selectedRows", selectedRowIds);
      }

      // fire event for selected rows
      helper.fireRowsSelected(component, filteredData);
    }
  }
});