({
	doInit: function (component, event, helper) {
     	helper.refreshNav(component, event, helper);
	},

	onClick: function (component, event, helper) {
        // prevent default behavior of anchor tag
        if (event && typeof event.preventDefault === 'function') {
            event.preventDefault();
        }
        if (event && typeof event.stopPropagation === 'function') {
            event.stopPropagation();
        }
        
        console.log('Menu item clicked');
        console.log('event current target ' + event.currentTarget);
		var pageLink = event.currentTarget && event.currentTarget.getAttribute
                       ? event.currentTarget.getAttribute("data-menu-item-link")
                       : null;
        console.log(event.currentTarget.getAttribute("data-menu-item-link")); 
        console.log('Navigating to: ' + pageLink);
        helper.closeMenuHelper(component, event, helper);
        if(pageLink){
            var urlEvent = $A.get("e.force:navigateToURL");
                    urlEvent.setParams({"url": pageLink});
                    urlEvent.fire();
                   
        }
        helper.refreshNav(component, event, helper);
		
	},
    // MCF UI: princmr - for logo link in header
    gotoHome : function (component, event, helper) {
 		helper.closeMenuHelper(component, event, helper);
        
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
          "url": "/"
        });
        urlEvent.fire();
        
        helper.refreshNav(component, event, helper);
	},
            
    closeMenu : function (component, event, helper) {  
        helper.closeMenuHelper(component, event, helper);
    }
})