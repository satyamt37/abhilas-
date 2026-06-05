@isTest
global with sharing class GP_CWSDirectoryMock implements WebServiceMock {
        
        private GP_CWSDirectory.modifyUnjoinedAccountResponse_element createModifyResponse(){
            GP_CWSDirectory.modifyUnjoinedAccountResponse_element modifyRespElement = 
                new GP_CWSDirectory.modifyUnjoinedAccountResponse_element();
            modifyRespElement.modifyUnjoinedAccountReturn = new GP_CWSDirectoryLib.Response();
            modifyRespElement.modifyUnjoinedAccountReturn.success = true;
            modifyRespElement.modifyUnjoinedAccountReturn.content ='nice work';
            return modifyRespElement;
        }
        
    
 
          
        
        
        global void doInvoke(Object stub, Object request, Map<String, Object> response, String endpoint, String soapAction, String requestName, String responseNS,String responseName,String responseType) {
            system.debug('Entering CWSDir mock. Request name: ' + requestName);
            if (requestName == 'modifyUnjoinedAccount'){
                response.put('response_x', createModifyResponse());
            }
        }
    }