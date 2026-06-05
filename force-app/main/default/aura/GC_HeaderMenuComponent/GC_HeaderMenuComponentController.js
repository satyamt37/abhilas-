({
	doInit: function (component, event, helper) {
     	helper.refreshNav(component, event, helper);
	},
    onfocus: function (component, event, helper) {
           
        component.set("v.moreClass","slds-dropdown_xx-small");
        component.set("v.isExpand",true);
	},
    onblur: function (component, event, helper) {
      
        component.set("v.moreClass","");
	},
    select: function (component, event, helper) {
        // call on click function
        component.set("v.moreClass","slds-dropdown_xx-small");
        //var pageLink = event.currentTarget.getAttribute("data-menu-item-link");
        var pageLink = event.getSource().get("v.value");


        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({"url": pageLink});
        urlEvent.fire();
	},
    
	onClick: function (component, event, helper) {
        component.set("v.moreClass","slds-dropdown_xx-small");
		var pageLink = event.currentTarget.getAttribute("data-menu-item-link");
		var urlEvent = $A.get("e.force:navigateToURL");
		urlEvent.setParams({"url": pageLink});
		urlEvent.fire();
        
		helper.refreshNav(component, event, helper);
	},
    
    // MCF UI: princmr - for logo link in header
    gotoHome : function (component, event, helper) {        
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
          "url": "/"
        });
        urlEvent.fire();
        
        helper.refreshNav(component, event, helper);
	},
    
    // MCF UI: princmr - handle "More" dropdown styling
    onMore : function (component, event, helper) {          
        // princmr - remove active styling from logo
      
        var cmpTarget = component.find("activeClass");
        $A.util.removeClass(cmpTarget, "active");
        $A.util.removeClass(cmpTarget, "active");
        component.set("v.moreClass","slds-dropdown_xx-small");
        if( component.get("v.isExpand") == false){
        	 component.set("v.moreClass","slds-dropdown_xx-small");
            component.set("v.isExpand",true);
        }else{
            component.set("v.moreClass","");
            component.set("v.isExpand",false);
        }
       
        var button =  component.find("activeSubMenuButton");
        $A.util.toggleClass(button,'slds-dropdown_xx-small');
       // princmr - remove active styling for each main menu li element
        var cmpMainMenus = component.find("mainMenu");
        cmpMainMenus.forEach(mainMenu => {
            $A.util.removeClass(mainMenu.getElement(), 'active');  
        });
            
        // princmr - remove active styling for each main menu a element
        var cmpMainMenuLinks = component.find("mainMenuLink");  
        cmpMainMenuLinks.forEach(mainMenuLink => {
            $A.util.removeClass(mainMenuLink.getElement(), 'active');  
        });

        // princmr - add active styling to "More" dropdown li element
        var cmpTargetSubMenu = component.find("activeSubMenu");
        $A.util.addClass(cmpTargetSubMenu, "active");
    }
            
})