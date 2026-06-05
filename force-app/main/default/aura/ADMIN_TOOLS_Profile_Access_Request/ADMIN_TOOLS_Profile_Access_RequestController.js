({
	showModal : function(component,event){
        var actionType = event.getSource().get('v.name');
        var contactRecord;
        var header = 'Elevated Access Request';
        $A.createComponent(
            'c:ADMIN_TOOLS_PAR_Modal', // To open up the pop-up component when the 'New' button is clicked.
            {
                recId:component.get('v.recordId'),
            },
            function(createdComponent,status,errorMessage){
                if(status === 'SUCCESS'){
                    createdComponent.find('overlayLib').showCustomModal({
                        header:header,
                        body:createdComponent,
                        showCloseButton:true // To display the 'X' button to close the pop-up component.
                    });
                }else if(status === 'INCOMPLETE'){
                    //console.log('No response from server or client is offline.');
                }else{
                    //console.log('Component Create Error: ' + errorMessage);
                }
            }
        ); 
    },
    showSMEModal : function(component,event){
        var actionType = event.getSource().get('v.name');
        var contactRecord;
        var header = 'Ask a SME';
        $A.createComponent(
            'c:ADMIN_TOOLS_SME_Modal', // To open up the pop-up component when the 'New' button is clicked.
            {
                recId:component.get('v.recordId'),
                modAction: event.getSource().get('v.name')
            },
            function(createdComponent,status,errorMessage){
                if(status === 'SUCCESS'){
                    createdComponent.find('overlayLib').showCustomModal({
                        header:header,
                        body:createdComponent,
                        showCloseButton:true // To display the 'X' button to close the pop-up component.
                    });
                }else if(status === 'INCOMPLETE'){
                    //console.log('No response from server or client is offline.');
                }else{
                    //console.log('SME Create Error: ' + errorMessage);
                }
            }
        ); 
    },
})