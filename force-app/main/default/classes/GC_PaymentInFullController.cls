/*<!--
- @author  Cedric Caldwell
- @date    24 MAY 2023
- @group 
-
- @description
- This class is used for gc_PaymentInFull lwc component
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 24 MAY 2023     Cedric Caldwell                 Initial Creation 
-->*/

public with sharing class GC_PaymentInFullController {
    public String pdfurl {
    get;
    set;
    }
    
    @AuraEnabled(cacheable=true)
    public static String getFormFactor() {
        return UserInfo.getUiThemeDisplayed(); // Returns 'Theme4d' for Desktop, 'Theme4t' for Mobile.
    }

    @AuraEnabled
    static public Contract_c__c getContract(Id contractId) {
        contractId = string.escapeSingleQuotes(contractId);
        Contract_c__c contract;
        try {
            list<sObject> contractAccess = AccessControllUtil.AccessCheck(contractId);
            if(contractAccess.size() == 0){
                    throw new AuraHandledException(System.Label.GC_Insufficient_access);
            }
        contract = GC_Utility.getContract(contractId);
        return contract;
            } catch (Exception e) {
            system.debug('exception is: ' + e + ' Trace: ' + e.getStackTraceString());
            return null;
          }
    }
    @AuraEnabled
    public static string getPathPrefix() {
        String sitePrefix = Site.getPathPrefix();
        return sitePrefix;
    }

    @AuraEnabled
    public static String getPDF(String contractid) {
        contractid = string.escapeSingleQuotes(contractid);
        String returnurl = '';
        try{
        list<Contract_c__c> contractCheck = [select Id from Contract_c__c where Name =:contractid with user_mode];
        if(contractCheck.isEmpty()){
            returnurl = 'No Document Found';
            return returnurl;
        }
        String fileName = 'PaymentInFull.pdf';
            Http h = new http();
            HttpRequest req = new HttpRequest();
            req.setEndpoint('callout:GISDataPower_FPDMiddleware_HOV_ContractInvoices');//kjhb ALM_1814 May 2017 - iib migration
            req.setMethod('POST');
            req.setHeader('Content-Type', 'text/xml;charset=utf-8'); 
            req.setHeader('SOAPAction', '""');
            req.setTimeout(120000);

            GC_PaymentInFullData__mdt data = [SELECT Id, XML_String__c  FROM GC_PaymentInFullData__mdt LIMIT 1];
            string b = data.XML_String__c.replace('[VALUE]', contractid); 

            req.setbody(b);

            HttpResponse res = h.send(req);

            /* Expected response
            <S:Envelope xmlns:S="https://url.avanan.click/v2/___http://schemas.xmlsoap.org/soap/envelope/">___.YXAzOnBlcmZpY2llbnQtaW5jOmE6bzo5NTgyMzk2ZjAyYTIyNDViZTRlZjY0YTRmNTcwY2I4NTo2Ojc5OWQ6NjEwMGY2ZGI4NWVmOWZjZjJhMjg2ZTM1N2NlYWNlZTE5NjAwMDRkZTc1YWQwY2YwZWU0YmVlNGM3YzkyY2RmYjp0OlQ6Tg;
                <S:Body>
                    <ns2:DocDNAExtractResponse xmlns:ns2="https://url.avanan.click/v2/___http://hq-srames-lt.lason.com/DocDNAWS/">___.YXAzOnBlcmZpY2llbnQtaW5jOmE6bzo5NTgyMzk2ZjAyYTIyNDViZTRlZjY0YTRmNTcwY2I4NTo2OjgwYzQ6OTdlZDM1YjFiZWUwY2I2MGE1MGZkNWFhNTNlMDY1YmQ5M2UyMmQ1MWE2ODU5NGVlNDQ0YzAwNGViY2IxZDQ4NDp0OlQ6Tg;
                        <Result>
                            <ResponseXML>
                                <RESPONSE>
                                    <DOCS_FOUND>1</DOCS_FOUND>
                                    <DOCS_EXTRACTED>1</DOCS_EXTRACTED>
                                </RESPONSE>
                            </ResponseXML>
                            <StatusXML>
                                <STATUS>SUCCESS</STATUS>
                            </StatusXML>
                            <Documents>
                                <IndexDetails/>
                                <FileAttachmentList>
                                    <FileName>5eb0e483-2488-4455-bdb2-d9fc75fa7a1d-000001.pdf</FileName>
                                    <Attachment>JVBERi0xLjQKJeLjz9MKMiAw</Attachment>
                                </FileAttachmentList>
                            </Documents>
                        </Result>
                    </ns2:DocDNAExtractResponse>
                </S:Body>
            </S:Envelope> */

            if( res.getStatusCode() == 200 ) {
                Dom.Document doc = res.getBodyDocument();
                Dom.XmlNode envelope = doc.getRootElement();

                // get blob of pdf from response
                Dom.XmlNode fileAttachment = findFileAttachment(envelope);
                String docURL = '';

                if (fileAttachment != null) {
                    String pdfData = fileAttachment.getText();
                    Blob pdfBlob = EncodingUtil.base64Decode(pdfData);
                    Document pdfDoc = new Document();
                    if (pdfBlob != null) {
                        pdfDoc.Name = 'PaymentInFull.pdf';
                        pdfDoc.FolderId = UserInfo.getUserId();
                        pdfDoc.Body = pdfBlob;
                        //insert pdfDoc;
                        //Using SYSTEM MODE to inser the documents since profiles dont have insert access on Document object and we are pulling the docs using USER_MODE
                        Database.insert(pdfDoc,System.AccessLevel.SYSTEM_MODE);
                        docURL = '/servlet/servlet.FileDownload?file=' + pdfDoc.Id;
                    }
                    
                    if (pdfDoc.Body != null){
                        docURL =  '/servlet/servlet.FileDownload?file=' + pdfDoc.id +'&type=invoice_pdf';
                    }
                
                    Id networkid = [SELECT Id, Name, UrlPathPrefix FROM Network WHERE Name = 'MyCatFinancial' LIMIT 1].Id;
                    String communityurl = Network.getLoginUrl(networkid).removeEnd('/GC_Login');
                    docURL = communityurl + docURL;
                    returnurl = docURL;
                }
                // Change for US 48609 Starts
                else {
                returnurl = 'No Document Found';
            }
                // Change for US 48609 Ends
            } else {
                returnurl = 'No Document Found';
            }
    
        } catch(Exception e) {
            returnurl = e.getMessage();
        }
        return returnurl;
    }

    // Method to find the file attachment node in the XML response
    private static Dom.XmlNode findFileAttachment(Dom.XmlNode envelope) {
        try {
            Dom.XmlNode rootNode =  envelope;
            // List of keys to find the desired node, the last key is the name of the node we are looking for.
            // the order of the keys is the path to the desired node
            List<String> keys = new List<String>{ 'Body', 'DocDNAExtractResponse', 'Result', 'Documents', 'FileAttachmentList', 'Attachment','PDFData' };

            // Call the recursive method to find the desired node
            Dom.XmlNode attachmentNode = findNodeByKeys(rootNode, keys, 0);
 
            if (attachmentNode != null) {
                return attachmentNode;
            } else {
                 System.debug('Attachment Node not found.');
            }
        } catch (Exception e) {
            System.debug('Exception --->'+ e.getMessage());
        }
       
        return null;
    }

    // method tath finds a node in an XML tree recieving the keys to find the desired node
    private static Dom.XmlNode findNodeByKeys(Dom.XmlNode node, List<String> keys, Integer index) {
        // If the index is equal to the length of the keys, it means we have found the desired node
        if (index == keys.size()) {
            return node;
        }
 
        // iterate over the child nodes of the current node
        for (Dom.XmlNode child : node.getChildElements()) {
           // if the name of the child node is equal to the current key
            if (child.getName() == keys[index]) {
              // recursively call the method with the child node and the next key
                Dom.XmlNode result = findNodeByKeys(child, keys, index + 1);
                 // if the result is not null, it means we have found the desired node
                if (result != null) {
                    return result;
                }
            }
        }
        // If the desired node was not found, return null
        return null;
    }
}