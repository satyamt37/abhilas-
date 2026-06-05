({
	        /* MCF UI: princmr - Check if input field has changed, if so then remove label 
            	Edited by Michael B for non-event usage*/
		 itemsChange: function (component) {
            //console.log('In itemsChange');
			var target = component;
			var inputVal = target.get("v.value");
			var auraID = target.get("v.id");
             
			// princmr - labels are never shown for search fields so no need to run through logic to show/hide labels
			if (auraID != "enter-search") {
					if (inputVal == null || inputVal == '' || inputVal == 'undefined') {
							target.set("v.variant", "label-hidden");
					}
					else {
							target.set("v.variant", "");
				}
			}
			else {
					 return;
			}
}
})