@IsTest public with sharing class GC_AuditTrailMonitor_SchTest {
    
    @IsTest
    static void testSchedule() {
        Test.startTest();
        GC_AuditTrailMonitor_Sch sh1 = new GC_AuditTrailMonitor_Sch();
        String sch = '0 0 23 * * ?';
        system.schedule('Test status Check',sch,sh1);
        Test.stopTest();
    }

}