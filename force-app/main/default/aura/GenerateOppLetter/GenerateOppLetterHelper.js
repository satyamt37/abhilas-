//GenerateOppLetterHelper.js
({
    resetPageData: function(component){
        component.set('v.OpportunityLetter', {'sobjectType': 'Opportunity_Letter__c'});  

    },
    showError: function(message){
        var resultsToast = $A.get("e.force:showToast");
        resultsToast.setParams({
            "type": "Error",
            "mode": "sticky",
            "title": "",
            "message": message
        });
        resultsToast.fire();    
    },
    	navigateToOpp: function(component, event, helper) {
		var opptId = component.get('v.recordId'); 
		var navEvt = $A.get("e.force:navigateToSObject");
	    navEvt.setParams({
	      "recordId": opptId
        });
            navEvt.fire();		       
	},
    
    generateLetter: function(component, event, helper){
       // alert('this is helper');
        var OppIdValue = component.get('v.recordId');
        var selectedLetterTypeValue = component.get('v.selectedLetterType');
         var Qoid;
         var obj = []  ;
        if(selectedLetterTypeValue == null || selectedLetterTypeValue == ''){
			helper.showError($A.get("$Label.c.Invalid_Letter_Type"));      
		}
       else {
           if (component.get('v.ObjectType') == 'Opportunity'){
                var SelectedQuotes = component.get("v.SelectedQuotelist");
                //10/9
                // if ( SelectedQuotes.length>0){var Qoid = SelectedQuotes[0].Qid; }
                    //10/9
                 Qoid = SelectedQuotes[0].Qid;
                var SelectedQLIs1 = component.get("v.SelectedQLIs");//uncomment
                
               
            
                if (SelectedQLIs1.length == null || SelectedQLIs1.length == '') {
                    helper.showError($A.get("$Label.c.CVA_Select_Quote_Line_Item"));
                    return;
                }   
                else {
                        for (var i = 0; i < SelectedQLIs1.length; i++)
                        {
                            
                            obj.push({Id:SelectedQLIs1[i].QLIID});
                            //obj.push({Id:SelectedQLIs1[i].QLI});
                            
                        }
                }
            }
        var refCalss = component.get('v.refClass');	
       
        var OpportunityLetterValue = component.get('v.OpportunityLetter');
        component.set('v.processing', true);
        var generateOpportunityLetter = component.get('c.generateOpportunityLetter');
			      
      	
           generateOpportunityLetter.setParams({
			      "selectedLetterType": selectedLetterTypeValue,
			      "Oppid": OppIdValue,
                    "QuId": Qoid,
                   "QItemswraper" : JSON.stringify(obj), 
			      //"OpportunityLetter": OpportunityLetterValue,
			      "refClass":refCalss
                   
			    });

				generateOpportunityLetter.setCallback(this, function(actionResult) {
					component.set('v.processing', false);
		            var results = actionResult.getReturnValue();
                    //console.log('results'+results);
                    if(results != null && results != undefined){
		            if(results.isSuccess){
		   				//reset data for a new entry
		            	component.set('v.selectedLetterType', null);
		            	component.set('v.refClass', null);
                        component.set('v.SelectedQuotelist',null);
                        component.set("v.SelectedQLIs",null);
		            	helper.resetPageData(component);

		            }

		            else{
		            	helper.showError(results.message);
		            }
                }
                else{
                    //console.log('results in else'+results);
                }
		        })
            
		        $A.enqueueAction(generateOpportunityLetter); 
        
       }
    }
})