({
    
    // hints to ensure labels are preloaded
	// $Label.c.GC_CA_AccountSummaryHeader
	// $Label.c.GC_CA_CatCardSummaryHeader
    // $Label.c.GC_CP_CatCredits_SummaryHeader
    doInit : function(component, event, helper) {
         component.set("v.title", $A.get("$Label.c.GC_CA_AccountSummaryHeader"));
        var	parameters = helper.getQueryParameters();
        //console.log('check param--'+JSON.stringify(parameters));
        if(parameters) {
            if(parameters.show) {
                if(parameters.show=="GC_CA_ContractSummary"){
                    component.set("v.title",$A.get("$Label.c.GC_CA_AccountSummaryHeader"));
                }else if(parameters.show=="GC_CA_CCASummaryList"){
                     component.set("v.title", $A.get("$Label.c.GC_CA_CatCardSummaryHeader"));
                   }else if(parameters.show=="GC_RR_RewardsReimaginedSummary"){
                    component.set("v.title", $A.get("$Label.c.GC_RR_RewardsReimagined_SummaryHeader"));      
                }
                else if(parameters.show=="GC_CP_CatCreditsSummary"){
                    component.set("v.title", $A.get("$Label.c.GC_CP_CatCredits_SummaryHeader"));      
                }
            }
        } 
    }
})