public class LEX_HourlyMonitorController {

    @AuraEnabled
    public static String checkRunning() {
        HourlyMonitorController hourlyMonitorController = new HourlyMonitorController();
        hourlyMonitorController.checkRunning();
        return hourlyMonitorController.status;
    }
}