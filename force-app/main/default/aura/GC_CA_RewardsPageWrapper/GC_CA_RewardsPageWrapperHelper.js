({
    getQueryParameters: function (component, event, helper) {
        var params = {};
        var search = location.search.substring(1);
        arr = search.split('&');
        params = arr;
        return params;
    },
})