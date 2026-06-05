({
	init: function (component, event, helper) {
		var equipment = component.get("v.equipmentProductWithFMP");
		var stackableFMP = [];
		var selectedStackableFMP = [];
		var unstackableFMP = [];
		var selectedUnstackableFMP = [];

		if(equipment.selectedFMPs) {
			equipment.selectedFMPs.forEach(function (item) {
				if (equipment.merchandiseList[item.id__c]) {
					equipment.merchandiseList[item.id__c].selected = true;
				}
			});
		}
		//SP ALM3184 Merchandising showing for incorrect machine status
for (var key in equipment.merchandiseList) {
	if (equipment.merchandiseList[key].Stackable__c && equipment.merchandiseList[key].ProductType__c == equipment.status__c.toUpperCase() ) {
		stackableFMP.push(equipment.merchandiseList[key]);
		if(equipment.merchandiseList[key].selected){
			selectedStackableFMP.push(equipment.merchandiseList[key]);
		}
	}
	else {
		if
		(equipment.merchandiseList[key].ProductType__c == equipment.status__c.toUpperCase()){
		unstackableFMP.push(equipment.merchandiseList[key]);
		if(equipment.merchandiseList[key].selected && equipment.merchandiseList[key].ProductType__c == equipment.status__c.toUpperCase()){
			selectedUnstackableFMP.push(equipment.merchandiseList[key]);
			}//SP ALM3184 changes end.	
		} 		}
	}

		component.set("v.stackablePrograms", stackableFMP);
		component.set("v.selectedStackablePrograms", selectedStackableFMP);
		component.set("v.unstackablePrograms", unstackableFMP);
		component.set("v.selectedUnstackablePrograms", selectedUnstackableFMP);
	},

	getSelectedMerchandise: function (component, event, helper) {
		var equipment = component.get("v.equipmentProductWithFMP");
		equipment.selectedFMPs = [];

		var selectedStackablePrograms = component.get("v.selectedStackablePrograms");
		if(selectedStackablePrograms && selectedStackablePrograms.length > 0){
			equipment.selectedFMPs = equipment.selectedFMPs.concat(selectedStackablePrograms)
		}

		var selectedUnstackablePrograms = component.get("v.selectedUnstackablePrograms");
		if(selectedUnstackablePrograms && selectedUnstackablePrograms.length > 0){
			equipment.selectedFMPs = equipment.selectedFMPs.concat(selectedUnstackablePrograms)
		}

		return equipment;
	},

	handleStackableToggle: function (component, event, helper) {
		var selected = [];
		if(component.get("v.selectedUnstackablePrograms").length > 0){
			component.find('notifLib').showToast({
				"message": $A.get("$Label.c.MQA_FMP_ErrorCombiningPrograms"),
				"variant": "error",
				"mode": "sticky"
			});

			var allStackableInputs = component.find("stackable");
			var stackable = [];
			if(Array.isArray(allStackableInputs)){
				stackable = allStackableInputs;
			}
			else{
				stackable.push(allStackableInputs);
			}

			stackable.forEach(function (item) {
				item.set("v.checked", false);
			});
		}
		else{
			component.get("v.stackablePrograms").forEach(function (item) {
				if(item.selected){
					selected.push(item);
				}
			});
		}
		component.set("v.selectedStackablePrograms", selected);
        //ALM 3289 SP
        component.set("v.wrapper.merchandisePrograms", selected);
        //console.log('wrapper --> ' +JSON.stringify(component.get("v.wrapper")));
        //console.log('merchandisePrograms --> ' +JSON.stringify(component.get("v.wrapper.merchandisePrograms")));
    
       
	},

	handleUnStackableToggle: function (component, event, helper) {
		var selected = [];
		if(component.get("v.selectedStackablePrograms").length > 0){
			component.find('notifLib').showToast({
				"message": $A.get("$Label.c.MQA_FMP_ErrorCombiningPrograms"),
				"variant": "error",
				"mode": "sticky"
			});

			var allUnStackableInputs = component.find("unstackable");
			var unstackable = [];
			if(Array.isArray(allUnStackableInputs)){
				unstackable = allUnStackableInputs;
			}
			else{
				unstackable.push(allUnStackableInputs);
			}

			unstackable.forEach(function (item) {
				item.set("v.checked", false);
			});
		}
		else{
			var currentSelected = event.getSource().get("v.value");
			var isSelected = event.getSource().get("v.checked");
			component.get("v.unstackablePrograms").forEach(function (item) {
				if(isSelected && item.id__c == currentSelected){
					selected.push(item);
				}
			});

			var allUnStackableInputs = component.find("unstackable");
			var unstackable = [];
			if(Array.isArray(allUnStackableInputs)){
				unstackable = allUnStackableInputs;
			}
			else{
				unstackable.push(allUnStackableInputs);
			}

			unstackable.forEach(function (item) {
				if(item.get("v.value") != currentSelected) {
					item.set("v.checked", false);
				}
			});
		}
        //ALM3289
        component.set("v.selectedUnstackablePrograms", selected);
        component.set("v.wrapper.merchandisePrograms", selected);
        //console.log('merchandisePrograms --> ' +JSON.stringify(component.get("v.wrapper")));
        //console.log('merchandisePrograms --> ' +JSON.stringify(component.get("v.wrapper.merchandisePrograms")));
    }
    
})