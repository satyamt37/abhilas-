/*
* This class will be receiving EOC Report to Salesforce from Cat Used
* Uses APIGEE integration to receive the API
*  Sample API -{"serial_number": "SERIAL","stock_number": "STOCK","report": "BASE64_String_pdf"}
*   
*/

@RestResource(urlMapping='/reports')
global with sharing class CatUsed_CreateEOCReport {
    private static final Blob noAssetsSpecifiedError = Blob.valueOf(
        '{' + '\n' +
        '\t' + '"status": "error",' + '\n' +
        '\t' + '"message": "Invalid request: \'assetStockNumbers\' must have at least one item"' + '\n' +
        '}'
    );
    @HttpPost
    global static void run() {
        RestContext.response.headers.put('Content-Type', 'application/json');
        if (RestContext.request.requestBody.toString() == null) {
            RestContext.response.statusCode = 400;
            RestContext.response.responseBody = noAssetsSpecifiedError;
            return;
        }
        createFileUnderAsset(RestContext.request.requestBody.toString());
        RestContext.response.statusCode = 200;
        RestContext.response.responseBody = Blob.valueOf('File has been Uploaded Sucesfully');
    }	
    private static void createFileUnderAsset(String jsonStr) {        
        try{
            parserJSON obj = (parserJSON) System.JSON.deserialize(jsonStr, parserJSON.class);          
            if(obj.stockNumber != Null && obj.stockNumber != ''){
                List<Asset__c> lstAsset = [Select Id From Asset__c Where Name =:obj.stockNumber];                
                if(lstAsset.size() > 0){                    
                    Id idAsset = lstAsset[0].Id;
                    String name = 'Inspection Report - ' + System.today();
                    saveTheFile(lstAsset[0].Id,name,obj.report);
                }
            } 
        }catch(Exception ex){
            //Exception log
        }                   
    }			      
    public static void saveTheFile(Id parentId, String fileName, String base64Data) { 
        ContentVersion objCV = new ContentVersion();
        objCV.VersionData = EncodingUtil.base64Decode(base64Data);
        objCV.Title = fileName+'.pdf';
        objCV.PathOnClient = filename+'.pdf';        
        insert objCV;                            
        ContentDocumentLink objCDL = new ContentDocumentLink();
        objCDL.ContentDocumentId = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id =: objCV.Id].ContentDocumentId;
        objCDL.LinkedEntityId = parentId;
        objCDL.ShareType = 'V';
        insert objCDL;           
    }    
    global class parserJSON{
        global String serialNumber;	//SERIAL
        global String stockNumber;	//STOCK
        global String report;	//BASE64_String_pdf                
    } 	
}