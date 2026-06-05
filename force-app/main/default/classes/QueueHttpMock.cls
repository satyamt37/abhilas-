/*
 * Handle multiple calls in a single method. Load the responses to return and then feed them back in order
 */ 
@isTest
global class QueueHttpMock implements HttpCalloutMock {
    
    HttpResponse[] responses = new HttpResponse[0];
    
    public void addResponse(HttpResponse response) {
        responses.add(response);
    }
    
    public HttpResponse respond(HttpRequest request) {
        if(responses[0].getBody() == 'forceExceptionABC123'){
            CalloutException e = (CalloutException)CalloutException.class.newInstance();
            e.setMessage('Unauthorized endpoint, please check Setup->Security->Remote site settings.');
            throw e;
        }
        return responses.remove(0);
    }
}