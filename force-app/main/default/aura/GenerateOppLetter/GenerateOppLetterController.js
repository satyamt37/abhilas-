//GenerateOppLetterController.js
({
    doInit : function(component, event, helper)
    {
      
        var OppIdValue = component.get('v.recordId');
       // alert(OppIdValue);
        if( OppIdValue!= null){
            var getLetterTypes = component.get('c.getLetterTypes');
            	getLetterTypes.setParams({
		     	 "OppId": OppIdValue
		    });
           	getLetterTypes.setCallback(this, function(actionResult) {
	            var results = actionResult.getReturnValue();
                component.set('v.letterTypes',results.letterTypeList);
                if (results.objType != 'Opportunity'){
                    component.set('v.ObjectType', 'OCA');
                }else{
                    component.set('v.ObjectType', results.objType);
                }
               
	        })
	        $A.enqueueAction(getLetterTypes);
            
            var getLetterList = component.get('c.getLetterList');
            getLetterList.setParams({
		     	 "OppId": OppIdValue
            });    
            getLetterList.setCallback(this, function(actionResult) {
	            var results = actionResult.getReturnValue();
	            component.set('v.letterList',results);
	        })
            $A.enqueueAction(getLetterList);
        }
     component.set('v.quoteColumns', [{label:"Quote Number", fieldName: 'QuoteName', type: 'text', typeAttributes: { label: { fieldName: 'QuoteName' }, target: '_blank' }, sortable: true},]);  
       
     //10/10 Kranthi code starts here
            component.set('v.QLIColumns', [{label:"Line Number", fieldName: 'LIN', type: 'text', typeAttributes: { label: { fieldName: 'LineNumber' }, target: '_blank' }, sortable: true},
			{label:"Terms", fieldName:'Terms', type:'text', sortable: true},
	      	{label:"Hours", fieldName:'Hours', type:'text', sortable: true},
	      	{label:"PrevMainParts", fieldName:'PrevMainParts', type:'text', sortable: true},
	      	{label:"UnitPrice", fieldName:'UnitPrice', type:'text', sortable: true},
            {label:"EPP", fieldName:'EPP', type:'text', sortable: true},                          
      	]);
      //10/10 Kranthi code ends here
        
    },
   selectedLetterTypeChanged : function(component, event, helper) 
    {
      //console.log("i m picklist");
		helper.resetPageData(component);

		var selectedLetterTypeValue = component.get('v.selectedLetterType');
		var OppIdValue = component.get('v.recordId');

		if(selectedLetterTypeValue == null || selectedLetterTypeValue == ''){
			component.set('v.refClass', null);
		}
		else{
			component.set('v.processing', true);

			var getRefClass = component.get('c.getRefClass');
			getRefClass.setParams({"selectedLetterType": selectedLetterTypeValue,"OppId": OppIdValue});
			getRefClass.setCallback(this, function(actionResult) {
				component.set('v.processing', false);
	            var results = actionResult.getReturnValue();
                //console.log("result="+results);
	            if(results.isSuccess){
                    //console.log("result="+results);
	            	component.set('v.refClass', results.refClass);
	           		component.set('v.Quotes',results.QuotesList);
               		//component.set('v.QLIs',results.QLIList);
	            }
	            else{
                    //console.log("in else cond");
	            	helper.showError(results.message);
	            	component.set('v.refClass', null);
	            	component.set('v.selectedLetterType', null);

	            }
	        })
	        $A.enqueueAction(getRefClass);
	    }

	},
   QueryQQlitems : function(component, event, helper) 
	{
		var tableIdentifier = event.getParam("tableIdentifier");
        if( tableIdentifier == 'Quotesl' )//9/10
        {
             component.set("v.SelectedQuotelist", event.getParam("selectedRows"));
              //  alert(event.getParam("selectedRows"));
              // alert (event.getParam("selectedRows").length);//undomkr
            if (event.getParam("selectedRows").length>0){
                //This will take a single Quote and we neeed only one Quote selection, So no issues .
              
               // component.set("v.Qt",event.getParam("row"));			 
            var SelectedQuotes = component.get("v.SelectedQuotelist");
         //alert (SelectedQuotes[0].Qid); undomkr
                
            //query Qlineitems start
             var quoteid = SelectedQuotes[0].Qid;

 		var queryQLIs = component.get('c.queryQLIs');
           
		queryQLIs.setParams({"QuId":quoteid});
		queryQLIs.setCallback(this, function(actionResult) {
            component.set('v.processing', false);
	            var results = actionResult.getReturnValue(); 
		 if(results.isSuccess)
		 {
             
		 component.set('v.QLIs',results.QLIList);
		 } 
            else{component.set('v.QLIs',0)};
		})
        $A.enqueueAction(queryQLIs);}
          }

        //empty qlitable ; }}
             //query Qlineitems end
     else if( tableIdentifier == 'QLIs' )
      {
		 component.set("v.SelectedQLIs" , event.getParam("selectedRows"));
           // var SelectedQLIs = component.get("v.SelectedQLIs");
          
		
	  }
                    
            /***let obj= [];
            for (var i = 0; i < SelectedQuotes.length; i++)
            {
                obj.push({id:SelectedQuotes[i].Qid});
                //alert(test.Quote[i].id);
                //alert (SelectedQuotes[i].Qid);
            }***/
            
		},
    generateLetter : function(component, event, helper) 
    { 
        helper.generateLetter (component, event, helper);
        //helper.loadLetters(component);
        // Added to reload letter after generation
        var OppIdValue = component.get('v.recordId');
        var getLetterList = component.get('c.getLetterList');
            getLetterList.setParams({
		     	 "OppId": OppIdValue
            });    
            getLetterList.setCallback(this, function(actionResult) {
	            var results = actionResult.getReturnValue();
	            component.set('v.letterList',results);
	        })
            $A.enqueueAction(getLetterList);
    },
    
    navigateToOpp : function(component, event, helper) 
    { 
        helper.navigateToOpp (component, event, helper);
    }
})