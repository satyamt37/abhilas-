@IsTest
public class LEX_HourlyMonitorControllerTest {

    @IsTest
    public static Void TestHourlyMonitor() {
        System.assertNotEquals(null, LEX_HourlyMonitorController.checkRunning());
    }
}