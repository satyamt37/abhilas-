({
	endEditMode : function(component, event, helper) {
		let field = component.get('v.field');
        let val = event.target.value;
        if (val != null) {
            if (val.startsWith(".")) {
            	val = val.substr(1);
            }
            else if (val.endsWith(".")) {
            	val = val.substr(0, val.length-1);
            }
        }
        if (val == null || val.trim() == '') {
            event.target.focus();
            component.find("notifLib").showToast({
              message: $A.get("$Label.c.MQA_ErrorEmptyQFiledvalue"),
              variant: "error",
              mode: "dismissable"
            });
            var parentComponent = component.get("v.parent");                         
        parentComponent.hideSpinner()
            return;
        }
        if (field.type == 'currency') {
            component.set('v.fieldValue', val);
        }
        else {
            component.set('v.fieldValue', val + '%');
        }
        if (field.type == 'currency') {
            component.set('v.fieldValue', val);
        }
        else {
            component.set('v.fieldValue', val + '%');
        }
        component.set('v.fieldEditValue', val);
        component.set("v.editMode", false);
        let card = component.get('v.card');
        
        if (card[field.fieldName] == val) {
            //console.log('No change. Will not recalculate.');
            if (field.type == 'currency') {  
                //component.set('v.fieldEditValue', formatCurrency.format(val));
                component.set('v.fieldValue', this.handleFormat(component,val));
            }
            var parentComponent = component.get("v.parent");                         
            parentComponent.hideSpinner()
            return;
        }
        //card[field.fieldName] = val; 
        card.changedFieldName = field.fieldName;
		card.newValue = val;      
        component.set("v.card", card);
        
        
        let onEdit = component.getEvent("onEdit");
        onEdit.setParams({"taIndex" : component.get("v.taIndex"), "cardIndex": component.get("v.cardIndex") });
        onEdit.fire();
	},
    
    
     handleFormat : function(component,amt ) {
         let userLocale = component.get('v.UserLocale');
            let formatCurrency;
            if(userLocale !=null && userLocale!='')  
                userLocale =userLocale.replace("_", "-");
            try{
                formatCurrency = new Intl.NumberFormat(userLocale);//options2
            }
            catch(e)
            {
                formatCurrency = new Intl.NumberFormat('en-US');//options2	
            }
         
         return formatCurrency.format(amt);
    }
    
    
    
})