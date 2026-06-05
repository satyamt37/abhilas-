public class WebServiceCheckerSchedulable implements Schedulable {
    public void execute(SchedulableContext sc) {
        List<String> lstOfWebServiceFailed = new List<String>();
        List<String> lstOfWebServicePassed = new List<String>();
        CheckWebServiceCalls.checkWebservice();
    }
}