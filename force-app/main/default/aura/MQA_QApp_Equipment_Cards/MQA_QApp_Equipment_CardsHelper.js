({
	updateEquipmentPrice:function(component,event, helper){
        let index = parseInt(event.target.getAttribute('data-index'));
        let equipList = component.get("v.equipmentList");
        equipList[index].salePrice__c = event.target.value;
        component.set("v.equipmentList",equipList);
	},
    
	switchToViewMode:function(component,event, helper){
        //debugger;
        let index = parseInt(event.target.getAttribute('data-index'));
        let labelControl = document.getElementById('label_equipment_salePrice_' + index);
        let inputControl = document.getElementById('equipment_salePrice_' + index);
        let displayControl = document.getElementById('display_equipment_salePrice_' + index);    
        labelControl.style.display='none';
        inputControl.style.display='none';
        displayControl.style.display='inline';
    },

	switchToEditMode:function(component,event, helper,index){
       //debugger;
        let labelControl = document.getElementById('label_equipment_salePrice_' + index);
        let inputControl = document.getElementById('equipment_salePrice_' + index);
        let displayControl = document.getElementById('display_equipment_salePrice_' + index);    
        labelControl.style.display='';
        inputControl.style.display='';
        displayControl.style.display='none';
        inputControl.focus();
    },

	handleUpdateEquipmentPrice:function(component,event, helper){
        helper.updateEquipmentPrice(component,event, helper);
        helper.switchToViewMode(component,event, helper);
    },
})