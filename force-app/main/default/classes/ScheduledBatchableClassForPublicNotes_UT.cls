@istest
public class ScheduledBatchableClassForPublicNotes_UT {
    @istest    
    public static void  testschedule() {
        Test.StartTest();
        ScheduledBatchableClassForPublicNotes sh1 = new ScheduledBatchableClassForPublicNotes();      
        String sch = '0 0 23 * * ?';
        system.schedule('Test check', sch, sh1);
        Test.stopTest();        
    }
}