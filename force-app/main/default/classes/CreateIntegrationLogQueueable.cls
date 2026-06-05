public class CreateIntegrationLogQueueable implements Queueable {
    public String source;
    public String statusMessage;
    public String message;
    public String posTRXId;
    public Boolean isSuccess;
    public String endPoint;
    
    public CreateIntegrationLogQueueable(String source, String statusMessage, String message, String posTRXId, Boolean isSuccess, String endPoint) {
        this.source = source;
        this.statusMessage = statusMessage;
        this.message = message;
        this.posTRXId = posTRXId;
        this.isSuccess = isSuccess;
        this.endPoint = endPoint;
    }
    
    public void execute(QueueableContext context) {
        GC_POS_GenerateIntegrationLogs.generateIntegrationLog(source,'TsysErrorMessage','removeAuth api error', posTRXId, false, 'Void');
    }
}