global class CheckWebServiceCallsDummy implements HttpCalloutMock {
    global HttpResponse respond(HttpRequest req) {
        string endPoint = req.getEndpoint();
        string method = req.getMethod();
        HttpResponse res = new HttpResponse();
        res.setBody('Rest Dummy');
        res.setStatusCode(200);
        return res;
    }
}