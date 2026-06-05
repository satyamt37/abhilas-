// $Label.c.GP_Enter_A_Valid_Contract_Number
({
	loadMenuItems : function(component, event, helper) {
        var contractId = component.get("v.recordId");
        var page = component.get("v.pageId");
        if (contractId === "") {
            component.set("v.title", $A.get("$Label.c.Contract_Menu"));
        } else {
            var action = component.get("c.getContractsMenu");
            action.setParams({
                contractId : contractId,
                page : page
            });
            action.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    var menu = response.getReturnValue();

                    if (menu != null) {
                        component.set("v.title", menu.label);

                        var activeSectionFound = false;
                        var menu = (menu.subMenu || []).map(function(section) {
                           
                            if (window.location.pathname.indexOf(section.pageValue) !== -1 && !activeSectionFound) {
                                activeSectionFound = true;
                                section.active = true;
                            } else {
                               
                                section.active = false;
                            }
                            return section;
                        });
                    }
                    component.set("v.menuItems", menu);
                } else if (state === "INCOMPLETE") {
                } else if (state === "ERROR") {
                    var errors = response.getError();
                    if (errors) {
                        if (errors[0] && errors[0].message) {
                            
                        }
                    } else {
                    }
                }
            });
            $A.enqueueAction(action);
        }
	}
})