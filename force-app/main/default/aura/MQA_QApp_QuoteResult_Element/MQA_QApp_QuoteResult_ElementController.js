({
    init : function(component, event, helper) {
        let field = component.get('v.field');
        let card = component.get('v.card');
        let currencyCode = component.get('v.currencyCode');
        
        
        component.set('v.fieldEditValue', card[field.fieldName]);
        if (field.type == 'currency') {
            let amt = card[field.fieldName];
            
            component.set('v.fieldValue', helper.handleFormat(component,amt));
            /*let userLocale = component.get('v.UserLocale');
            let formatCurrency;
            if(userLocale !=null && userLocale!='')  
                userLocale =userLocale.replace("_", "-");
            // const options2 = { style: 'currency', currency: currencyCode };
            try{
                formatCurrency = new Intl.NumberFormat(userLocale);//options2
            }
            catch(e)
            {
                formatCurrency = new Intl.NumberFormat('en-US');//options2	
            }*/
            
        }
        else {
            component.set('v.fieldValue', card[field.fieldName] + '%');
            /*
            if (field.editable) {
                component.set('v.fieldValue', card[field.fieldName] + '%');
            }
            else {
                console.log('setting value');
                component.set('v.fieldValue', card[field.fieldName]);
            }
            */
        }
    },
    
    handleClick : function(component, event, helper) {
        //console.log(event.target);
        //console.log('clicked');
        component.set("v.editMode", true);
        component.set("v.prevVal", component.get('v.fieldEditValue'));
        window.setTimeout(
            $A.getCallback(function() {
                //console.log('before focus');
                document.getElementById('edit-text-input-id-1').focus();
                //console.log('done focus');
            }), 100
        );
        /*
        console.log(JSON.stringify(document.getElementsByClassName('editmode')[0]));
        console.log('before focus');
        document.getElementById('edit-text-input-id-1').focus();
        console.log('done focus');
        */
    },
    
    handleKeyUp : function(component, event, helper) {
        
        //console.log('keyup:'+ component.get('v.prevVal'));
        //component.set("v.editMode", true);
        var isEnterKey = event.keyCode === 13;
        if (isEnterKey) {
            var parentComponent = component.get("v.parent");                         
            parentComponent.showSpinner()
            if (event.target.value != '') {
                let field = component.get('v.field');
                if (field.type == 'currency') {
                    if (! /^-?[0-9]+$/gm.test(event.target.value)) {
                        event.target.value = component.get("v.prevVal");
                        return;
                    }
                }
                else {
                    if(event.target.value.includes('%')){
                        event.target.value = event.target.value.replace ('%','');
                    }
                    if (! /^(100|([0-9]{0,2}(\.[0-9]{0,2})?))$/gm.test(event.target.value)) {
                        event.target.value = component.get("v.prevVal");
                        return;
                    }
                }
            }
            component.set("v.prevVal", event.target.value);
            
            helper.endEditMode(component, event, helper);
            //var parentComponent = component.get("v.parent");                         
            //parentComponent.hideSpinner()
        }
    },
    
    handleBlur : function(component, event, helper) {
      //  alert('handleBlur called');
        var parentComponent = component.get("v.parent");                         
        parentComponent.showSpinner()
        
        if (event.target.value != '') {
            let field = component.get('v.field');
            if (field.type == 'currency') {
                if (! /^-?[0-9]+$/gm.test(event.target.value)) {
                    event.target.value = component.get("v.prevVal");
                    return;
                }
            }
            else {
                if(event.target.value.includes('%')){
                    event.target.value = event.target.value.replace ('%','');
                }
                if (! /^(100|([0-9]{0,2}(\.[0-9]{0,2})?))$/gm.test(event.target.value)) {
                    event.target.value = component.get("v.prevVal");
                    return;
                }
            }
        }
        component.set("v.prevVal", event.target.value);
        
        helper.endEditMode(component, event, helper);
        //var parentComponent = component.get("v.parent");                         
        //parentComponent.hideSpinner()
        //alert('handleBlur end');
    }
})