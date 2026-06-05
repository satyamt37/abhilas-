@isTest
global class GC_FN_DocumentsControllerMock implements HttpCalloutMock{
	global HTTPResponse respond(HTTPRequest req) {  
        
        System.assertEquals('POST', req.getMethod());
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/xml');
        if(req.getEndpoint() == 'callout:GISDataPower_FPDMiddleware_FN_SearchDocuments'){
            res.setBody('<SearchResponse><DocClass>Contract_EXT</DocClass><Documents><Document><Name>Contract.pdf</Name><ContentSize>123935.0</ContentSize><Owner>p8admin@p3fpd.na.cat.com</Owner><DocumentTitle>Contract.pdf</DocumentTitle><Creator>p8admin</Creator><DateLastModified>Tue May 21 10:52:40 CDT 2019</DateLastModified><DateCreated>Tue May 21 10:52:40 CDT 2019</DateCreated><Id>12345</Id><LastModifier>p8admin</LastModifier><Description>CONTRAT DE CREDIT-BAIL.pdf</Description></Document></Documents><RESPONSE_STATUS><RESPONSE_CODE>FNI-300000</RESPONSE_CODE><RESPONSE_MESSAGE>SUCCESS</RESPONSE_MESSAGE><RESPONSE_SEVERITY>INFO</RESPONSE_SEVERITY></RESPONSE_STATUS></SearchResponse>');
        }        
        else if(req.getEndpoint() == 'callout:GISDataPower_FPDMiddleware_FN_GetDocument'){
            Blob TestAttachmentblob=Blob.valueOf('Unit Test Attachment Body');
            String EncodedTestAttString = EncodingUtil.base64Encode(TestAttachmentblob);
            res.setBody('<GetDocumentResponse><DocumentBytes>'+EncodedTestAttString+'</DocumentBytes><RESPONSE_STATUS><RESPONSE_CODE>FNI-300000</RESPONSE_CODE><RESPONSE_MESSAGE>SUCCESS</RESPONSE_MESSAGE><RESPONSE_SEVERITY>INFO</RESPONSE_SEVERITY></RESPONSE_STATUS></GetDocumentResponse>');
        }
        res.setStatusCode(200);
        return res;
    }  
}