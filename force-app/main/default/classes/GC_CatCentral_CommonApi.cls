@RestResource(urlMapping='/configs/*')
global with sharing class GC_CatCentral_CommonApi {
    @HttpGet
    global static void doGet() {
        handleRequest();
    }
    @HttpPatch
    global static void doPatch() {
        handleRequest();
    }

    private static void handleRequest() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        
        try {
            // Validate token
            /*String token = req.headers.get('X-Cat-Authorization');
            if (String.isBlank(token) || !token.startsWith('Bearer ')) {
                setError(res, 401, '401.001', 'Invalid Access Token');
                return;
            }
            
            // Decode token
            GC_MCF_API_Utility.UserContext context;
            try {
                context = GC_MCF_API_Utility.decodeToken(token.substring(7));
            } catch (Exception e) {
                setError(res, 401, '401.001', 'Invalid Access Token');
                return;
            }*/
            
            // Route to handler
            GC_MCF_API_Utility.ApiResponse response = GC_CatCentral_CommonApiRouter.route(req);
            
            res.statusCode = response.statusCode;
            res.responseBody = Blob.valueOf(response.body);
            
        } catch (Exception e) {
            setError(res, 500, '500.001', 'Uncaught server error');
        }
    }
    
    private static void setError(RestResponse res, Integer code, String errorCode, String message) {
        res.statusCode = code;
        res.responseBody = Blob.valueOf(JSON.serialize(new Map<String, String>{
            'code' => errorCode,
            'description' => message
        }));
    }
}