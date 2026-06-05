public with sharing class CINS_XMLParser {
    public CINS_CargoInsuranceFileItem fileItem;    
    
    public CINS_XMLParser(String XMLString) {
        String newXMLString = stripCDATA(XMLString);
        DOM.Document doc=new DOM.Document();
        try{doc.load(newXMLString);
            DOM.XmlNode rootNode=doc.getRootElement();
            parseXML(rootNode);
           }
        catch(exception e)
        {
            system.debug(e.getMessage());
        }
    }
    
    
    private CINS_CargoInsuranceFileItem getFileItem(Dom.XMLNode xmlNode){
        CINS_CargoInsuranceFileItem item;
        try{
            String pdfRequest;
            String docName;
            String docDescription;
            String errorCode;
            String errorDescription;
            String displayMessage;
            List<Dom.XmlNode> childnodes = xmlNode.getChildren();
            for(Dom.XmlNode eachChildNode : childnodes){
                if(eachChildNode != null && eachChildNode.getName() != null){
                        if(eachChildNode.getName().equals('pdfRequest')){
                            pdfRequest = eachChildNode.getText();
                        }
                        if(eachChildNode.getName().equals('documentList')){
                            List<Dom.XmlNode> documentnodesList = eachChildNode.getChildren();
                            for(Dom.XmlNode documentNode : documentnodesList){
                                if(documentNode != null && documentNode.getName() != null){
                                    if(documentNode.getName().equals('Document')){
                                        List<Dom.XmlNode> documentInfoNodes = documentNode.getChildren();
                                        for(Dom.XmlNode documentInfoNode : documentInfoNodes){
                                            if(documentInfoNode != null && documentInfoNode.getName() != null){
                                                if(documentInfoNode.getName() == 'docName')
                                                {
                                                    docName = documentInfoNode.getText();
                                                } 
                                                if(documentInfoNode.getName() == 'docDescription')
                                                {
                                                    docDescription = documentInfoNode.getText();
                                                } 
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        
                        if(eachChildNode.getName().equals('Error')){
                            List<Dom.XmlNode> errornodesList = eachChildNode.getChildren();
                            for(Dom.XmlNode errorInfoNode : errornodesList){
                                if(errorInfoNode != null && errorInfoNode.getName() != null){
                                    if(errorInfoNode.getName() == 'ErrorCode')
                                    {
                                        errorCode = errorInfoNode.getText();
                                    } 
                                    if(errorInfoNode.getName() == 'ErrorDescription')
                                    {
                                        errorDescription = errorInfoNode.getText();
                                    } 
                                    if(errorInfoNode.getName() == 'DisplayMessage')
                                    {
                                        displayMessage = errorInfoNode.getText();
                                    } 
                                }
                                
                            }
                        }
                }
                
            }
            item = new CINS_CargoInsuranceFileItem(pdfRequest,docName,docDescription,errorCode,errorDescription,displayMessage);
        }catch(Exception ex){
            System.debug('Ex = '+ex.getMessage() +' : '+ex.getLineNumber());
        }
        
        return item;
    }
    
    private void parseXML(Dom.XMLNode rootNode){
        try{
            if (rootNode.getNodeType() == DOM.XMLNodeType.ELEMENT) {
                System.debug('rootNode.getName() = '+rootNode.getName());
                if(rootNode.getName().equals('DocumentResponse')){
                    List<Dom.XmlNode> childnodes = rootNode.getChildren();
                    for(Dom.XmlNode eachChildNode : childnodes){
                        System.debug('eachChildNode.getName() = '+eachChildNode.getName());
                        if(eachChildNode.getName() != null){
                            if(eachChildNode.getName().equals('documentResponse')){
                                System.debug('documentResponse getFileItem = ');
                                this.fileItem = getFileItem(eachChildNode);
                            }
                        }
                    }
                }
                for (Dom.XMLNode child: rootNode.getChildElements()) {
                    parseXML(child);
                }
            }
        }
        catch(exception e)
        {
            system.debug(e.getMessage());
        }
    }
    
    private static String stripCDATA(String str) {
        str = str.replace('<![CDATA[', '');
        str = str.replace(']]>', ''); 
        str = str.replace('\r\n\r\n', '');
        str = str.replace('\\s+', ''); 
        str = str.replace('&lt;', '<');  
        str = str.replace('<?xml version="1.0" encoding="UTF-8"?>', '');
        return str;
    }
}