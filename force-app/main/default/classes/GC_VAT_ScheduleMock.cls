/*
 * This is for VAT Schedule 
*/
@isTest
public class GC_VAT_ScheduleMock implements WebServiceMock{
    public static boolean isSuccess = false;
    public GC_WebService_VATSchedule.VATScheduleLetterResponse getLetterTest (){
        GC_WebService_VATSchedule.documentResponse response =new GC_WebService_VATSchedule.documentResponse();
        
        response.documentList = new GC_WebService_VATSchedule.documentList();
        List<GC_WebService_VATSchedule.document> docs = new List<GC_WebService_VATSchedule.document>();
        GC_WebService_VATSchedule.document doc = new GC_WebService_VATSchedule.document();
        doc.scheduleNumber = '1234';
        doc.schedulePDF = 'XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX';
        doc.taxYear ='2021';
        doc.scheduleType = 'pdf';
        docs.add(doc);
        response.documentList.document = docs;
        GC_WebService_VATSchedule.status status = new GC_WebService_VATSchedule.status();
        if(isSuccess){
            status.responseSeverity = 'SUCCESS';
        }else{
            status.responseSeverity = 'FAILURE';
        }
        
        response.status = status;
		GC_WebService_VATSchedule.VATScheduleLetterResponse  response_x = new GC_WebService_VATSchedule.VATScheduleLetterResponse();
        response_x.documentResponse = response;
                
        return response_x;
    }
    
    public void doInvoke(Object stub, Object request, Map<String, Object> response, String endpoint, String soapAction, String requestName, String responseNS,String responseName,String responseType) {
        system.debug('##The Request Name is: ' + requestName);
        response.put('response_x', getLetterTest());        
    }
}