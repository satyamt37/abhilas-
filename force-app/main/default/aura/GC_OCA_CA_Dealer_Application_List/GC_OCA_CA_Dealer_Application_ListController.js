({
    init: function (component, event, helper) {
        helper.getApplicationsData(component, event, helper, null);
        helper.SetDataTableColumns(component, event, helper);
        helper.setRunningUserValue(component, event, helper);
        helper.SetDataTableSearchColumns(component, event, helper);
        helper.SetDealer(component, event, helper);
    },
    handleRowAction : function(component, event, helper) {
        
        // Check if ViewOCA link is clicked and if yes initiate PrintDealerPDF
          
        //	helper.PrintDealerPDF(component, event, helper);
        var action = event.getParam("action").name;
        var viewName=event.getParam("action").value;
        var row = event.getParam("row");
       // console.log('row1' +JSON.stringify(row));
     //   console.log('---------------------'+JSON.stringify(viewName));
      //Adding this as part of story #56454 changes
       if (action === "viewAcceptance") {   
            var row = event.getParam("row");
         //  console.log('row2' +JSON.stringify(row));
            helper.openVFPage(component, row); 
        }
        //End of #56454 changes 
        else if(action == "viewRecord") {
            var row = event.getParam("row");
            //console.log('row1' +JSON.stringify(row));
            //helper.PrintDealerPDF(component, event, row);
             component.set("v.rowData",row);
           	 helper.openModel(component, event, helper);
            //helper.setOCAInstanceValue(component, event, helper,row);
            
        }
        
       // Adding these changes as part of story #62492 Krishna Sanka
        else if (action === "viewLicense") {
            helper.viewLicense(component, row);
        }
         //End of Changes #62492
        // US#41536 start - new modal for co-applicant data
        else if(action =="viewCoapps"){
             //component.set("v.rowData",row);
             helper.setCoApplicantData(component, row);
             helper.setCoAppDataTableColumns(component, event, helper);
           	 helper.openCoAppModal(component, event, helper);
        }
         // US#41536 end
         else if(action =="resend_email"){
            helper.resendCoApplicantEmail(component, row);

        }
    },
    
   // Modal popup Code start  by Rohit
    closeModel: function(component, event, helper) {
        // Set isModalOpen attribute to false  
        component.set("v.isModalOpen", false);
    },

    // US#41536 start
    closeCoAppModel: function(component, event, helper) { 
        component.set("v.isCoAppModalOpen", false);
    },
    // US#41536 end
    
    submitDetails: function(component, event, helper) {
        // Set isModalOpen attribute to false
        //Add your code to call apex method or do some processing
        component.set("v.isModalOpen", false);
       var rowData=  component.get("v.rowData");
        //console.log("rowData=========>"+rowData); 
        var btnValue = event.getSource().get("v.value");
        helper.setOCAInstanceValue(component, event, helper,rowData);
    },
    // Modal popup Code end  by Rohit
    // Adding these changes as part of story #62492 Krishna Sanka
    closeLicenseModal: function(component, event, helper) {
    component.set("v.isLicenseModalOpen", false);
	},
    
        openLicenseInNewTab: function(component, event, helper) {
        var url = component.get("v.licenseUrl");
        if (url) {
            window.open(url, "_blank");
        }
    },
    
    handleChildDataChange: function(component, event, helper) {
        var datePeriod = event.getParam("datePeriod");
        // Added as part of UserStory#88191
        var dealerCode  = event.getParam("dealerLocation");
        helper.getApplicationsData(component, event, helper, datePeriod,dealerCode);
    },  
})