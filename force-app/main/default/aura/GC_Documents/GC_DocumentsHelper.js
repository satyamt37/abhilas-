({
    loadContract : function(component, event, helper) {
        var contractId = component.get("v.recordId");
        var action = component.get("c.getContract");
        action.setParams({
            contractId: contractId
        });
        action.setCallback(this, function(actionResult) {
            var results = actionResult.getReturnValue();
            component.set('v.contract', results);
        });
        $A.enqueueAction(action);
    },
    getUserCountry : function(component, event, helper){
        var action = component.get("c.getCountry");
        action.setCallback(this, function(actionResult) {   
         	var results = actionResult.getReturnValue();
            console.log('Current User Country#########', results);
            component.set('v.userCountry', results);
            var brazilMsg = $A.get("$Label.c.GC_FN_BrazilMessage");
			var pleaseContact = $A.get("$Label.c.GC_FN_Please_Contact");
            if(results != null && results == 'BR'){
                component.set("v.prefixMessage", brazilMsg + ' ' + pleaseContact);
    			component.set("v.linkLabel", $A.get("$Label.c.GC_FN_Customer_Service"));
   				component.set("v.suffixMessage", $A.get("$Label.c.GC_FN_Assistance"));
            } else {
				component.set("v.prefixMessage", $A.get("$Label.c.GC_No_Documents"));
    			component.set("v.linkLabel", $A.get("$Label.c.GC_FN_Customer_Service"));
    			component.set("v.suffixMessage", $A.get("$Label.c.GC_FN_Assistance"));
            }
            
        });
        $A.enqueueAction(action);
    },
    searchDocuments : function(component, event, helper){
        var actionSearch = component.get("c.getDocumentsList");
        var contractId = component.get("v.recordId");
        component.set('v.IsLoading', true);
        component.set('v.DocumentsData','Loading....');
        actionSearch.setParams({
            contractId: contractId
        });
        actionSearch.setCallback(this, function(response) {
            var state = response.getState();
            component.set('v.IsLoading', false);
            if(state === 'SUCCESS'){
                
                var Documents = response.getReturnValue();
                if(Documents != null){
                    //Initialize the table column data.
                    component.set('v.DocumentsData', Documents);
                }
                
            }else if(state === 'ERROR'){
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        
                    }
                } else {
                }
            }
            
        });
        $A.enqueueAction(actionSearch);
    },
    sortData: function (component, event, helper) {
        var sortColumn = event.getSource().get("v.fieldName");
        var documentItems = component.set("v.defaultSortbyColumn", sortColumn);
        component.find("documentsTable").resetSort(component.get('v.defaultSortbyColumn'), "asc");
    },
    fetchDocument: function (component, event, row) {
        //window.open("", "myUniqueWindow"); //please leave it commented for app
        var downloadDocument = component.get("c.downloadDocument");
        downloadDocument.setParams({
            DocId : row.DocId,
            DocName : row.Description,
            contractId : component.get("v.recordId")
        });
        // Set up the callback
        component.set('v.IsLoading', true);
        
        downloadDocument.setCallback(this, function(documentResult) {
            component.set('v.IsLoading', false);
            var state = documentResult.getState();
            if(state == 'SUCCESS'){
                var document = documentResult.getReturnValue();
                try{
                    if(document.isSuccess){
                        // We need to open the document in a new tab using the public URL
                        window.open(document.docPublicUrl, '_self');
                    }
                    else{
                        component.find('notifLib').showToast({
                            "message": $A.get("$Label.c.GC_Document_Not_Loaded"),
                            "variant": "error",
                            "mode": "dismissable"
                        });
                    }
                }catch(err){
                }
                //window.location.assign(document.docPublicUrl, '_blank')
            } 
            
        });
        $A.enqueueAction(downloadDocument);
        
        var sortColumn = event.getSource().get("v.fieldName");
        var documentItems = component.set("v.defaultSortbyColumn", sortColumn);
        component.find("documentsTable").resetSort(component.get('v.defaultSortbyColumn'), "asc");
    },
    
    runDownload : function(component, event, row) { 
        var downloadDocument = component.get("c.rundownloadDocument");
        downloadDocument.setParams({
          DocId : row.DocId,
            DocName : row.Description,
            contractId : component.get("v.recordId")
        });
        downloadDocument.setCallback(this, function(documentResult) {
            var state = documentResult.getState();
            if(state == 'SUCCESS'){
                var doc = documentResult.getReturnValue();
                try{
                    const base64URL = doc;
                    const binary = atob(base64URL.replace(/\s/g, ''));
                    const len = binary.length;
                    const buffer = new ArrayBuffer(len);
                    const view = new Uint8Array(buffer);
                
                    for (let i = 0; i < len; i += 1) {
                        view[i] = binary.charCodeAt(i);
                    }
                
                    // create the blob object with content-type "application/pdf"
                    const blob = new Blob([view], { type: 'application/pdf' });
                    const url = window.URL.createObjectURL(blob);            
                    const a = document.createElement('a');
                    document.body.appendChild(a);
                    a.style = 'display: none';
                    a.href = url  +'#type=pdf'; 
                    a.target = '_blank';
                    a.download = row.Name;

                    window.mobileAndTabletcheck = function() {
                    var check = false;
                    (function(a) {
                    if (/(android|bb\d+|meego).+mobile|avantgo|bada\/|blackberry|blazer|compal|elaine|fennec|hiptop|iemobile|ip(hone|od)|iris|kindle|lge |maemo|midp|mmp|mobile.+firefox|netfront|opera m(ob|in)i|palm( os)?|phone|p(ixi|re)\/|plucker|pocket|psp|series(4|6)0|symbian|treo|up\.(browser|link)|vodafone|wap|windows ce|xda|xiino|android|ipad|playbook|silk/i.test(a) || /1207|6310|6590|3gso|4thp|50[1-6]i|770s|802s|a wa|abac|ac(er|oo|s\-)|ai(ko|rn)|al(av|ca|co)|amoi|an(ex|ny|yw)|aptu|ar(ch|go)|as(te|us)|attw|au(di|\-m|r |s )|avan|be(ck|ll|nq)|bi(lb|rd)|bl(ac|az)|br(e|v)w|bumb|bw\-(n|u)|c55\/|capi|ccwa|cdm\-|cell|chtm|cldc|cmd\-|co(mp|nd)|craw|da(it|ll|ng)|dbte|dc\-s|devi|dica|dmob|do(c|p)o|ds(12|\-d)|el(49|ai)|em(l2|ul)|er(ic|k0)|esl8|ez([4-7]0|os|wa|ze)|fetc|fly(\-|_)|g1 u|g560|gene|gf\-5|g\-mo|go(\.w|od)|gr(ad|un)|haie|hcit|hd\-(m|p|t)|hei\-|hi(pt|ta)|hp( i|ip)|hs\-c|ht(c(\-| |_|a|g|p|s|t)|tp)|hu(aw|tc)|i\-(20|go|ma)|i230|iac( |\-|\/)|ibro|idea|ig01|ikom|im1k|inno|ipaq|iris|ja(t|v)a|jbro|jemu|jigs|kddi|keji|kgt( |\/)|klon|kpt |kwc\-|kyo(c|k)|le(no|xi)|lg( g|\/(k|l|u)|50|54|\-[a-w])|libw|lynx|m1\-w|m3ga|m50\/|ma(te|ui|xo)|mc(01|21|ca)|m\-cr|me(rc|ri)|mi(o8|oa|ts)|mmef|mo(01|02|bi|de|do|t(\-| |o|v)|zz)|mt(50|p1|v )|mwbp|mywa|n10[0-2]|n20[2-3]|n30(0|2)|n50(0|2|5)|n7(0(0|1)|10)|ne((c|m)\-|on|tf|wf|wg|wt)|nok(6|i)|nzph|o2im|op(ti|wv)|oran|owg1|p800|pan(a|d|t)|pdxg|pg(13|\-([1-8]|c))|phil|pire|pl(ay|uc)|pn\-2|po(ck|rt|se)|prox|psio|pt\-g|qa\-a|qc(07|12|21|32|60|\-[2-7]|i\-)|qtek|r380|r600|raks|rim9|ro(ve|zo)|s55\/|sa(ge|ma|mm|ms|ny|va)|sc(01|h\-|oo|p\-)|sdk\/|se(c(\-|0|1)|47|mc|nd|ri)|sgh\-|shar|sie(\-|m)|sk\-0|sl(45|id)|sm(al|ar|b3|it|t5)|so(ft|ny)|sp(01|h\-|v\-|v )|sy(01|mb)|t2(18|50)|t6(00|10|18)|ta(gt|lk)|tcl\-|tdg\-|tel(i|m)|tim\-|t\-mo|to(pl|sh)|ts(70|m\-|m3|m5)|tx\-9|up(\.b|g1|si)|utst|v400|v750|veri|vi(rg|te)|vk(40|5[0-3]|\-v)|vm40|voda|vulc|vx(52|53|60|61|70|80|81|83|85|98)|w3c(\-| )|webc|whit|wi(g |nc|nw)|wmlb|wonu|x700|yas\-|your|zeto|zte\-/i.test(a.substr(0, 4))) check = true
                    })(navigator.userAgent || navigator.vendor || window.opera);
                    return check;
                    }

                    if (mobileAndTabletcheck() === false) {
                                a.click();

                    } else {
                    window.location.assign(url, '_blank')
                    }
                                    
                }catch(err){
                    helper.showError('Error Retriving Document');
                    }
            }else{
                helper.showError('Error Retriving Document');
            }
        }); 
        
                    
        $A.enqueueAction(downloadDocument);
        var sortColumn = event.getSource().get("v.fieldName");
        var documentItems = component.set("v.defaultSortbyColumn", sortColumn);
        component.find("documentsTable").resetSort(component.get('v.defaultSortbyColumn'), "asc");
    },
    showError: function(message){
        var resultsToast = $A.get("e.force:showToast");
        resultsToast.setParams({
            "type": "Error",
            "mode": "sticky",
            "title": 'Error',
            "message": message
        });
        resultsToast.fire();    
    },
})