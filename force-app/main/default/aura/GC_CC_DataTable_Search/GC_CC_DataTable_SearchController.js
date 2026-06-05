({
	SearchText : function(component, event, helper) {
        var isEnterKey = event.keyCode === 13;
        var queryTerm = component.find('enter-search').get('v.value');

        if (isEnterKey || queryTerm == '') {
            var CurrentQuery = component.getEvent("CurrentQuery");
            CurrentQuery.setParams({"CurrentQuery":queryTerm});
            CurrentQuery.fire();

            var CurrentPage = component.getEvent("CurrentPage");
            CurrentPage.setParams({"CurrentPage":1});
            CurrentPage.fire();
            
            var UpdateData = component.getEvent("UpdateData");
            UpdateData.fire();
        }
	}
})