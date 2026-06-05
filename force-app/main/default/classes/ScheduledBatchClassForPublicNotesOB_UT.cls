// test class for ScheduledBatchableClassForPublicNotesOB ALM 3451
@istest
public class ScheduledBatchClassForPublicNotesOB_UT {
    @istest    
    public static void  testschedule() {
        Test.StartTest();
        ScheduledBatchableClassForPublicNotesOB sh1 = new ScheduledBatchableClassForPublicNotesOB();      
        String sch = '0 0 23 * * ?';
        System.schedule('Test check', sch, sh1); 
        Test.stopTest();        
    }
}