@IsTest(seealldata=false)
public class MergeAccountsBatchSch_UT {
    static testmethod void test1(){
        Test.StartTest();
            MergeAccountsBatchSch obj = new MergeAccountsBatchSch();
            String sch = '0 0 23 * * ?'; 
            system.schedule('Test Check', sch, obj); 
        Test.StopTest();
        system.assertNotEquals(obj,null);
    }
}