({
  createMapDataObject: function(component, event, helper) {
   try {
      var data = component.get("v.Data");
      var cols = component.get("v.Columns");
      var records = component.get("v.records");
      for (let i = 0; i < data.length; i++) {
      	var record = [];
        let item = data[i];
        for (let j = 0; j < cols.length; j++) {
          let col = cols[j];
          let isControl = false;
          if ( col.type === "button") {
            isControl = true;
          }
          if (!isControl) {
            record.push({ label: col.label, value: item[col.fieldName] });
          }
        }
        records.push(record);
      }
    } catch (ex) {
      alert(ex);
    }
      //alert(records.length);
    return records;
  }
});