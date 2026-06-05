/**
 * @author Shankar V catFi (40992)
 * @date 6/29/2024
 * @description This service to to get an update frmo D256 once they have proceesed all the pos transaction details in capturing status
 * when SF will get inbound call to this service, SF batch will trigger and update status from capturing to captured
 */


@RestResource(urlMapping='/catcard/draft256/transferUpdate')
global with sharing class POS_UpdateSFTrxStatusService {
	@HttpPost
    global static void doPost() {
        // RestRequest req = RestContext.request;
        RestResponse rsp = RestContext.response;
        string status = '';
        String jsonStr = RestContext.request.requestBody.toString();
        RequestWrapper reqWrapper = (RequestWrapper) System.JSON.deserialize(jsonStr, RequestWrapper.class);
        status = reqWrapper.status;
        string countryCode = '';
        if(status == 'success'){
            if(reqWrapper.countryCode != null && reqWrapper.countryCode != ''){
                countryCode = reqWrapper.countryCode;
			}
            POS_UpdateTransactionScheduler updateStatusbatchCaptured = new POS_UpdateTransactionScheduler(countryCode); 
            Database.executeBatch(updateStatusbatchCaptured);
        }
        ResponsetWrapper rw = new ResponsetWrapper();
        rw.status = 'SUCCESS';
        rsp.statusCode = 200;
        rsp.responseBody = Blob.valueOf(JSON.serialize(rw,true));
    }
    
    public class RequestWrapper{
        public string processingDate;
        public string status;
        public string countryCode;
    }
    public class ResponsetWrapper{
        public string status;
    }
}