public virtual with sharing class API_POS_AbstractAccountSearch extends API_POS_GenerateJSON{
    
   /* public static Map<String, Object> requestUntyped;
    public static ErrorResponse err;
    // Handle the request and validate required fields
    public static void handle(RestRequest req, RestResponse rsp){
        rsp.headers.put('Content-Type', 'application/json');
        API_POS_Utility.uri = req.requestURI;
        system.debug('**uri**'+API_POS_Utility.uri);
        List<String> lstParams = API_POS_Utility.uri.split('/');
        requestUntyped = API_POS_Utility.deserializeUntyped(req);
        err = new ErrorResponse();
        // validation for all Required fields
        err = API_POS_Utility.generateRequiredErrorResponse(requestUntyped);
        if(err != null){
            rsp.statusCode = 400;
            rsp.responseBody = API_POS_Utility.serializeJson(err);
        }
    }*/
    
}