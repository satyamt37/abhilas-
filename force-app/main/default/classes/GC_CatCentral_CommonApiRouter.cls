public with sharing class GC_CatCentral_CommonApiRouter {
    public static GC_MCF_API_Utility.ApiResponse route(RestRequest req) {
        String uri = req.requestURI;
        String method = req.httpMethod;
        // GET /accounts/{accountId} - Account details
        if (method == 'GET' && matches(uri, '.*/accounts$')) {
            GC_MCF_API_Utility.ApiResponse responseBody = GC_CatCentral_CommonHandler.handleGetAccountList(req);
            return responseBody;
        }
        if (method == 'GET' && matches(uri, '.*/countries/[^/]+/configurations$')) {
            GC_MCF_API_Utility.ApiResponse responseBody = GC_CatCentral_CommonHandler.handleGetCountry(req);
            return responseBody;
        }
        if (method == 'GET' && matches(uri, '.*/users/termsAcceptance$')) {
            GC_MCF_API_Utility.ApiResponse responseBody = GC_CatCentral_CommonHandler.handleGetUserAcceptance(req);
            return responseBody;
        }
        if (method == 'PATCH' && matches(uri, '.*/users/termsAcceptance$')) {
            GC_MCF_API_Utility.ApiResponse responseBody = GC_CatCentral_CommonHandler.handleUpdateUserAcceptance(req);
            return responseBody;
        }
        return new GC_MCF_API_Utility.ApiResponse(404, '404.001', 'Not found');

    }
 
    private static Boolean matches(String uri, String pattern) {
        try {
            System.Pattern p = System.Pattern.compile(pattern);
            System.Matcher m = p.matcher(uri);
            return m.matches();
        } catch (Exception e) {
            return false;
        }
    }

}