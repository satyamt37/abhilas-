@RestResource(urlMapping='/catMobile/testGet')
global with sharing class GC_Cat_Cetral_API  {
    @HttpGet
    global static void run() {
        GC_Cat_Cetral_API_Handler.handle(RestContext.request, RestContext.response);
    }
}