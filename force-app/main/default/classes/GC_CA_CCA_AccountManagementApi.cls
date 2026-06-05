/**
 * @description       : Cat Commercial Account Management API endpoints.
 * @author            : Rajesh Meda
 * @date              : Feb 2026
 */
@RestResource(urlMapping='/cca/accounts/*')
global class GC_CA_CCA_AccountManagementApi {
    @HttpGet
    global static void doGet() {
        GC_CA_CCA_AccountManagementApiHandler.handleRequest(RestContext.request, RestContext.response);
    }
    
    @HttpPost
    global static void doPost() {
        GC_CA_CCA_AccountManagementApiHandler.handleRequest(RestContext.request, RestContext.response);
    }
    
    @HttpDelete
    global static void doDelete() {
        GC_CA_CCA_AccountManagementApiHandler.handleRequest(RestContext.request, RestContext.response);
    }
}