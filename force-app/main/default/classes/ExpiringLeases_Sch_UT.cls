@isTest(seealldata=false)
private class ExpiringLeases_Sch_UT {
 static testmethod void test1(){
        Test.StartTest();
            ExpiringLeases_Sch b = new ExpiringLeases_Sch();
            String sch = '0 0 23 * * ?'; 
            system.schedule('Test Check', sch, b); 
        Test.StopTest();
    }
}