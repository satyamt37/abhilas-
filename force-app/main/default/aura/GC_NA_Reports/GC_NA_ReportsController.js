({
	init : function(component, event, helper) {
		helper.getDealerRegions(component);
		helper.isDealerUser(component);
	},
	goToReport : function(component, event, helper) {
		var id = event.currentTarget.id;
		var urlEvent = $A.get("e.force:navigateToURL");
		var region = component.get("v.selectedRegion");
		var isDealer = component.get("v.isDealerUser");

		var path = window.location.origin + "/" + window.location.pathname.split('/')[1];
console.log('reports url before removing: '+path);
        if(path.indexOf("/s")>0){
            path = path.substr(0, path.indexOf("/s"));
            console.log('reports url after removing: '+path);
        }
		if(id == "pdf-funding")
			urlEvent.setParams({"url": path + "/rpt_dailyfundingdetail_new?dealerregion=" + region + "&isnondealer=" + !isDealer + "&last7days=false&RenderType=pdf" + '&type=pdf'});
		else if(id == "xls-funding")
			urlEvent.setParams({"url": path + "/rpt_dailyfundingdetail_new?dealerregion=" + region + "&isnondealer=" + !isDealer + "&last7days=false&RenderType=xls" + '&type=xls'});
		else if(id == "pdf-funding-detail")
			urlEvent.setParams({"url": path + "/rpt_dailyfundingsummary_new?dealerregion=" + region + "&isnondealer=" + !isDealer + "&RenderType=pdf" + '&type=pdf'});
		else if(id == "xls-funding-detail")
			urlEvent.setParams({"url": path + "/rpt_dailyfundingsummary_new?dealerregion=" + region + "&isnondealer=" + !isDealer + "&RenderType=xls" + '&type=xls'});
		else if(id == "pdf-not-funded")
			urlEvent.setParams({"url": path + "/rpt_docsgeneratednotfunded_new?dealerregion=" + region + "&isnondealer=" + !isDealer + "&RenderType=pdf" + '&type=pdf'});
		else if(id == "xls-not-funded")
			urlEvent.setParams({"url": path + "/rpt_docsgeneratednotfunded_new?dealerregion=" + region + "&isnondealer=" + !isDealer + "&RenderType=xls" + '&type=xls'});
		else if(id == "pdf-funding-detail7")
			urlEvent.setParams({"url": path + "/rpt_dailyfundingdetail_new?dealerregion=" + region + "&isnondealer=" + !isDealer + "&last7days=true&RenderType=pdf" + '&type=pdf'});
		else if(id == "xls-funding-detail7")
			urlEvent.setParams({"url": path + "/rpt_dailyfundingdetail_new?dealerregion=" + region + "&isnondealer=" + !isDealer + "&last7days=true&RenderType=xls" + '&type=xls'});
		else if(id == "pdf-pending-funding")
			urlEvent.setParams({"url": path + "/rpt_pendingfunding_new?dealerregion=" + region + "&isnondealer=" + !isDealer + "&RenderType=pdf" + '&type=pdf'});
		else if(id == "xls-pending-funding")
			urlEvent.setParams({"url": path + "/rpt_pendingfunding_new?dealerregion=" + region + "&isnondealer=" + !isDealer + "&RenderType=xls" + '&type=xls'});
		else if(id == "pdf-pending-credit")
			urlEvent.setParams({"url": path + "/rpt_creditpending_new?dealerregion=" + region + "&isnondealer=" + !isDealer + "&RenderType=pdf" + '&type=pdf'});
		else if(id == "xls-pending-credit")
			urlEvent.setParams({"url": path + "/rpt_creditpending_new?dealerregion=" + region + "&isnondealer=" + !isDealer + "&RenderType=xls" + '&type=xls'});
		else
			urlEvent.setParams({"url": "#"});
		urlEvent.fire();

	},
    
   	
	goToReport1 : function(component, event, helper) {
		var id = 'pdf-funding';
		var urlEvent = $A.get("e.force:navigateToURL");
		var region = component.get("v.selectedRegion");
		var isDealer = component.get("v.isDealerUser");
		var path = window.location.origin + "/" + window.location.pathname.split('/')[1];
console.log('reports url before removing: '+path);
        if(path.indexOf("/s")>0){
            path = path.substr(0, path.indexOf("/s"));
            console.log('reports url after removing: '+path);
        }
		if(id == "pdf-funding")
			urlEvent.setParams({"url": path + "/rpt_dailyfundingdetail_new?dealerregion=" + region + "&isnondealer=" + !isDealer + "&last7days=false&RenderType=pdf" + '&type=pdf'});
	else
		urlEvent.setParams({"url": "#"});
		urlEvent.fire();

	},
		
	goToReport2 : function(component, event, helper) {
		var id = 'pdf-funding-detail';
		var urlEvent = $A.get("e.force:navigateToURL");
		var region = component.get("v.selectedRegion");
		var isDealer = component.get("v.isDealerUser");

		var path = window.location.origin + "/" + window.location.pathname.split('/')[1];
console.log('reports url before removing: '+path);
        if(path.indexOf("/s")>0){
            path = path.substr(0, path.indexOf("/s"));
            console.log('reports url after removing: '+path);
        }
		if(id == "pdf-funding-detail")
			urlEvent.setParams({"url": path + "/rpt_dailyfundingsummary_new?dealerregion=" + region + "&isnondealer=" + !isDealer + "&RenderType=pdf" + '&type=pdf'});
	else
		urlEvent.setParams({"url": "#"});
		urlEvent.fire();

	},
	
	goToReport3 : function(component, event, helper) {
		var id = 'pdf-not-funded';
		var urlEvent = $A.get("e.force:navigateToURL");
		var region = component.get("v.selectedRegion");
		var isDealer = component.get("v.isDealerUser");

		var path = window.location.origin + "/" + window.location.pathname.split('/')[1];
console.log('reports url before removing: '+path);
        if(path.indexOf("/s")>0){
            path = path.substr(0, path.indexOf("/s"));
            console.log('reports url after removing: '+path);
        }
		if(id == "pdf-not-funded")
			urlEvent.setParams({"url": path + "/rpt_docsgeneratednotfunded_new?dealerregion=" + region + "&isnondealer=" + !isDealer + "&RenderType=pdf" + '&type=pdf'});
	else
		urlEvent.setParams({"url": "#"});
		urlEvent.fire();

	},
	
	goToReport4 : function(component, event, helper) {
		var id = 'pdf-funding-detail7';
		var urlEvent = $A.get("e.force:navigateToURL");
		var region = component.get("v.selectedRegion");
		var isDealer = component.get("v.isDealerUser");

		var path = window.location.origin + "/" + window.location.pathname.split('/')[1];
console.log('reports url before removing: '+path);
        if(path.indexOf("/s")>0){
            path = path.substr(0, path.indexOf("/s"));
            console.log('reports url after removing: '+path);
        }
		if(id == "pdf-funding-detail7")
			urlEvent.setParams({"url": path + "/rpt_dailyfundingdetail_new?dealerregion=" + region + "&isnondealer=" + !isDealer + "&last7days=true&RenderType=pdf" + '&type=pdf'});
	else
		urlEvent.setParams({"url": "#"});
		urlEvent.fire();

	},
	
	goToReport5 : function(component, event, helper) {
		var id = 'pdf-pending-funding';
		var urlEvent = $A.get("e.force:navigateToURL");
		var region = component.get("v.selectedRegion");
		var isDealer = component.get("v.isDealerUser");

		var path = window.location.origin + "/" + window.location.pathname.split('/')[1];
console.log('reports url before removing: '+path);
        if(path.indexOf("/s")>0){
            path = path.substr(0, path.indexOf("/s"));
            console.log('reports url after removing: '+path);
        }
		if(id == "pdf-pending-funding")
			urlEvent.setParams({"url": path + "/rpt_pendingfunding_new?dealerregion=" + region + "&isnondealer=" + !isDealer + "&RenderType=pdf" + '&type=pdf'});
	else
		urlEvent.setParams({"url": "#"});
		urlEvent.fire();

	},
	
	goToReport6 : function(component, event, helper) {
		var id = 'pdf-pending-credit';
		var urlEvent = $A.get("e.force:navigateToURL");
		var region = component.get("v.selectedRegion");
		var isDealer = component.get("v.isDealerUser");

		var path = window.location.origin + "/" + window.location.pathname.split('/')[1];
console.log('reports url before removing: '+path);
        if(path.indexOf("/s")>0){
            path = path.substr(0, path.indexOf("/s"));
            console.log('reports url after removing: '+path);
        }
		if(id == "pdf-pending-credit")
			urlEvent.setParams({"url": path + "/rpt_creditpending_new?dealerregion=" + region + "&isnondealer=" + !isDealer + "&RenderType=pdf" + '&type=pdf'});
	else
		urlEvent.setParams({"url": "#"});
		urlEvent.fire();

	},
    
	regionChange : function(component, event, helper) {
		var selectedRegion = component.find('select').get('v.value');
		component.set("v.selectedRegion", selectedRegion);
	}
})