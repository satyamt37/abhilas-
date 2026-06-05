// ({
// 	helperMethod : function() {
		
// 	}
// })

({
    isHomeTabUrl: function () {
        var path = window.location.pathname || "";
        // normalize trailing slash
        while (path.length > 1 && path.endsWith("/")) {
            path = path.substring(0, path.length - 1);
        }
        // ✅ your home tab URL is /mycatfinancial/s/
        return path === "/mycatfinancial/s";
    },

    loadUserRecord: function(component) {
        var userId = $A.get("$SObjectType.CurrentUser.Id");
        component.set("v.userId", userId);
        component.find("userRecordLoader").reloadRecord(true);
    },

    loadReactivateInfo: function(component) {
        var a = component.get("c.getReactivateusrDate");
        a.setCallback(this, function(r) {
            component.set("v.ReactivateAccount", r.getState() === "SUCCESS" && r.getReturnValue() != null);
        });
        $A.enqueueAction(a);
    }
});