@isTest
global with sharing class GP_HOVMock implements WebServiceMock {
    
    private GP_HOV_Service.DOCDNAExtractResponse_element createHOVResponse(){
        GP_HOV_Service.DOCDNAExtractResponse_element HOVRespElement = 
            new GP_HOV_Service.DOCDNAExtractResponse_element();
        HOVRespElement.Result = new GP_HOV.Results();
        HOVRespElement.Result.DocumentListAsFile = new GP_HOV.FileAttachment();
        
        
        HOVRespElement.Result.Documents = new list<GP_HOV.DocumentType>();
        GP_HOV.DocumentType docType = new GP_HOV.DocumentType();
        doctype.FileAttachmentList = new list<GP_HOV.FileAttachment>();
        GP_HOV.FileAttachment fileAttach = new GP_HOV.FileAttachment();
        fileAttach.Attachment = new GP_HOV.AttachmentType();
        fileAttach.Attachment.Include = new GP_HOV_Include.Include();
        docType.IndexDetails = new GP_HOV.IndexDetailsType();
        docType.IndexDetails.DOCUMENT = new GP_HOV.DOCUMENT();
        
         
        HOVRespElement.Result.DocumentList = new GP_HOV.DocumentListType(); 
        HOVRespElement.Result.DocumentList.MASSEXTRACT = new GP_HOV.MASSEXTRACT();
        HOVRespElement.Result.DocumentList.MASSEXTRACT.DOCUMENT = new list<GP_HOV.DOCUMENT>();
        GP_HOV.DOCUMENT doc = new GP_HOV.DOCUMENT();
        doc.FIELD = new list<GP_HOV.FieldType>();
        doc.FIELD.add(createField('CA_GIN', 'value'));
        doc.FIELD.add(createField('CA_GNM', 'value'));
        doc.FIELD.add(createField('CA_GDT', '1/1/2000'));
        doc.FIELD.add(createField('CA_GAMT', '1.00'));
        HOVRespElement.Result.DocumentList.MASSEXTRACT.DOCUMENT.add(doc);
        return HOVRespElement;
        }
    private GP_HOV.FieldType createField(string name, string value){
        GP_HOV.FieldType field = new GP_HOV.FieldType();
        field.Name = name;
        field.VALUE = value;
        return field;
    }
    
    global void doInvoke(Object stub, Object request, Map<String, Object> response, String endpoint, String soapAction, String requestName, String responseNS,String responseName,String responseType) {
            system.debug('Entering HOV mock. Request name: ' + requestName);
            if (requestName == 'DOCDNAExtract'){
                response.put('response_x', createHOVResponse());
            }
        }
      
}