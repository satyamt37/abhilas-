public with sharing class GP_PDF_Utility {
    public String getAttachment(String response)
    {
        String result = null;
        XMLDom xmlParser = new XMLDom(response);
        XMLDom.Element element = xmlParser.getElementByTagName('documentResponse');
        if(element != null)
        {
            result = element.getValue('pdfRequest');
        }
        return result;
    }
    public String getError(String response)
    {
        String result = null;
        system.debug ('Beore parse ' + response);
        XMLDom xmlParser = new XMLDom(response);
        system.debug ('Beore parse 1');
        XMLDom.Element rootElement = xmlParser.getElementByTagName('documentResponse');
        system.debug ('root element is: ' + rootElement);
        XMLDom.Element errorElement = null;
        if(rootElement != null)
        {
            errorElement = rootElement.getElementByTagName('Error');
            system.debug('Error response: '+errorElement);
        }
        if(errorElement != null)
        {  
            
            String errorCode = errorElement.getValue('ErrorCode');
            String errorDesc = errorElement.getValue('DisplayMessage');
            system.debug('error code = ' + errorCode);
            system.debug('error message = ' + errorDesc);
            
            if(errorCode != null && errorCode.length()>0)
            {
                result = errorCode+'-'+errorDesc;
            }
            else if (errorDesc != null && errorDesc.length()>0)
            {
                result = errorDesc;
            }
            
        }
        
        return result;
    }
    
    // Function to parse multiple pdf docments for VATSchedule and single 
    public Map<String, String> getScheduleAttachment(GC_WebService_VATSchedule.documentResponse docResponse)
    {
        String result = null;
        Map<String, String> resultMap = null;
        GC_WebService_VATSchedule.documentList docList = docResponse.documentList;
        if(docList != null){
            GC_WebService_VATSchedule.document[] documents = docList.document;
            resultMap = new Map<String, String>();
            System.debug('documents ::'+ documents);
            if(documents != null){
                for(GC_WebService_VATSchedule.document doc : documents){
                    resultMap.put(doc.scheduleNumber, doc.schedulePDF);
                }
            }            
        }
        return resultMap;
    }
    
    public String getError(GC_WebService_VATSchedule.documentResponse docResponse){
        String result = null;
        GC_WebService_VATSchedule.status status = docResponse.status;
        if(String.isNotBlank(status.responseSeverity) && !status.responseSeverity.equalsIgnoreCase('SUCCESS')){
            result = status.responseMessage;
        }
        return result;
    }
}