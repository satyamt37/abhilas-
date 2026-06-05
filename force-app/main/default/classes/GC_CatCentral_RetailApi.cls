/**
 * @description       : Cat Central Retail API endpoints.
 *
 * @author            : rodrigo.tornielli@perficient.com
 * @date              : Feb 2026
 */
@RestResource(urlMapping='/retail/*')
global with sharing class GC_CatCentral_RetailApi {
    
    @HttpGet
    global static void doGet() {
        System.debug('Received GET request for URI: ' + RestContext.request.requestURI);
        GC_CatCentral_RetailApiHandler.handleRequest(RestContext.request, RestContext.response);
    }
    
    @HttpPost
    global static void doPost() {
        GC_CatCentral_RetailApiHandler.handleRequest(RestContext.request, RestContext.response);
    }
    
    @HttpPatch
    global static void doPatch() {
        GC_CatCentral_RetailApiHandler.handleRequest(RestContext.request, RestContext.response);
    }
    
    @HttpDelete
    global static void doDelete() {
        GC_CatCentral_RetailApiHandler.handleRequest(RestContext.request, RestContext.response);
    }
}