({
	clearFilterDates : function(component, event, helper) {
		helper.clearFormAndFireFilterResetEvent(component);
	},
	applyFilterDates : function(component, event, helper) {
		helper.validateFormAndFireFilterAppliedEvent(component);
	},
    /* 3547 starts date label */
    onChange: function(component, event, helper) {
        var target = event.getSource();
        var inputVal = target.get("v.value");
        if(inputVal){
            $A.util.addClass(target,'value-added');
        }else{
            if($A.util.hasClass(target,'value-added')){
                $A.util.removeClass(target,'value-added');
            }
        }
    }
})