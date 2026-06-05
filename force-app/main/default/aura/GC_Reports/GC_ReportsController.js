({
	init : function(component, event, helper) {
		helper.getDealerRegion(component);
       // helper.getDealerRegions(component);
        helper.isDealerUser(component);
	},
    goToReport : function(component, event, helper) {
        var id = event.currentTarget.id;
        console.log('Id is '+id);
        var urlEvent = $A.get("e.force:navigateToURL");
        var region = component.get("v.selectedRegion");
        //alert(region);
        var isDealer = component.get("v.isDealerUser");

        var path = window.location.origin + "/" + window.location.pathname.split('/')[1];
		//var path = 'https://mycatfinancial.com/';
		console.log('reports url before removing: '+path);
        if(path.indexOf("/s")>0){
            path = path.substr(0, path.indexOf("/s"));
            console.log('reports url after removing: '+path);
        }
        if(id == "pdf-funding")
            urlEvent.setParams({"url": path + "/gp_rpt_dailyfundingdetail_new?dealerregion=" + region + "&isnondealer=" + !isDealer + "&last7days=false&RenderType=pdf" + '&type=pdf'});
        else if(id == "xls-funding")
            urlEvent.setParams({"url": path + "/gp_rpt_dailyfundingdetail_new?dealerregion=" + region + "&isnondealer=" + !isDealer + "&last7days=false&RenderType=xls" +  '&type=xls'});
        else if(id == "pdf-funding-detail")
            urlEvent.setParams({"url": path + "/gp_rpt_dailyfundingsummary_new?dealerregion=" + region + "&isnondealer=" + !isDealer + "&RenderType=pdf" + '&type=pdf'});
        else if(id == "xls-funding-detail")
            urlEvent.setParams({"url": path + "/gp_rpt_dailyfundingsummary_new?dealerregion=" + region + "&isnondealer=" + !isDealer + "&RenderType=xls" + '&type=xls'});
        else if(id == "pdf-funding-detail7")
            urlEvent.setParams({"url": path + "/gp_rpt_dailyfundingdetail_new?dealerregion=" + region + "&isnondealer=" + !isDealer + "&last7days=true&RenderType=pdf" + '&type=pdf'});
        else if(id == "xls-funding-detail7")
            urlEvent.setParams({"url": path + "/gp_rpt_dailyfundingdetail_new?dealerregion=" + region + "&isnondealer=" + !isDealer + "&last7days=true&RenderType=xls" + '&type=xls'});
		else if(id == "pdf-funding-detail8")
            urlEvent.setParams({"url": path + "/rpt_pendingfunding_new?dealerregion=" +  region + "&isnondealer=" + !isDealer + "&RenderType=pdf" + '&type=pdf'});
        else if(id == "xls-funding-detail8")
            urlEvent.setParams({"url": path + "/rpt_pendingfunding_new?dealerregion=" +  region + "&isnondealer=" + !isDealer + "&RenderType=xls" + '&type=xls'});
        else
        	urlEvent.setParams({"url": "#"});
        urlEvent.fire();
        
    },
    regionChange : function(component, event, helper) {
        var selectedRegion = component.find('select').get('v.value');
        component.set("v.selectedRegion", selectedRegion);
    }
})