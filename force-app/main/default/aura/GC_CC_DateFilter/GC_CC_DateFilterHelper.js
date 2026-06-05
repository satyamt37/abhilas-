({
	 clearFormAndFireFilterResetEvent: function(component) {
		//set start and end dates to null
		component.set('v.FilterStartDate', null);
		component.set('v.FilterEndDate', null);

		//fire a date filter reset event
		var startDate = component.getEvent("startDate");
		startDate.setParams({ "startDate": null });
		startDate.fire();
		
		var endDate = component.getEvent("endDate");
		endDate.setParams({ "endDate": null });
		endDate.fire();

		var UpdateData = component.getEvent("UpdateData");
		UpdateData.fire();
         
         //Added By Amit Amol on 11 AUG 2021 START
         var filterStartDate=component.find("FilterStartDate");
         var filterEndDate=component.find("FilterEndDate");
         $A.util.removeClass(filterStartDate,'value-added');
         $A.util.removeClass(filterEndDate,'value-added');
         //Added By Amit Amol on 11 AUG 2021  END
	},
	validateFormAndFireFilterAppliedEvent: function(component) {
		//get start and end dates
		var cstartDate = component.get('v.FilterStartDate');
		var cendDate = component.get('v.FilterEndDate');
		
		var enterDatesMessage = $A.get("$Label.c.GP_Please_enter_both_a_Start_Date_and_an_End_Date");
		var startDateGreaterMessage = $A.get("$Label.c.GP_Start_Date_must_be_less_than_End_Date");

		if(cstartDate === null || cendDate === null){
			//show error message
			var blankStartOrEnddateToast = $A.get("e.force:showToast");
	        blankStartOrEnddateToast.setParams({mode: 'sticky',message: enterDatesMessage, type : 'error'});
	        blankStartOrEnddateToast.fire();
		}
		else{
			//check if end date > start date
			if(Date.parse(cstartDate) > Date.parse(cendDate)){
				var startDateGreatorThanEndDateToast = $A.get("e.force:showToast");
	        	startDateGreatorThanEndDateToast.setParams({mode: 'sticky',message: startDateGreaterMessage, type : 'error'});
	        	startDateGreatorThanEndDateToast.fire();
			}
			//fire a a date filter applied event
			else{
				var startDate = component.getEvent("startDate");
				startDate.setParams({ "startDate": cstartDate });
				startDate.fire();

				var endDate = component.getEvent("endDate");
				endDate.setParams({ "endDate": cendDate });
				endDate.fire();

				var UpdateData = component.getEvent("UpdateData");
				UpdateData.fire();
			}
		}		
	}
})