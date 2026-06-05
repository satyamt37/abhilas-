@isTest
global with sharing class CP_TaxInfoControllerCallMock implements WebServiceMock{
    global void doInvoke(Object stub, Object request, Map<String, Object> response, String endpoint, String soapAction,
        String requestName, String responseNS, String responseName, String responseType)
    {
        salesforcewebserviceSalesforcerequest.getAccountLetterResponse_element responseElement = 
            new salesforcewebserviceSalesforcerequest.getAccountLetterResponse_element();
        responseElement.DocumentResponse = '<?xml version="1.0" encoding="UTF-8"?><documentResponse docRequestId="1234" sourceSystem="SF"><documentList>'+
            '<Document num="1">'+
              '<docType>P</docType>'+
              '<docName>USAUDLTR</docName>'+
              '<copies>1</copies>'+
              '<printMode>S</printMode>'+
              '<docDescription>Audit Letter - US</docDescription>'+ 
            '</Document>'+
          '</documentList><pdfRequest>JVBERi0xLjQKJeLjz9MKMSAwIG9iajw8L0NvdW50IDEvVHlwZS9QYWdlcy9LaWRzWzIgMCBSXT4</pdfRequest>'+
        '</documentResponse>';
       response.put('response_x', responseElement); 
    }
    
}