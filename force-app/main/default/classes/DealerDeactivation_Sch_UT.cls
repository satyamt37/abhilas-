@isTest(seealldata=false)
private class DealerDeactivation_Sch_UT  {

    static testmethod void test1(){
        Test.StartTest();
        CP_Properties__c setting = new CP_Properties__c();
        setting.Name = 'Dealer Logged-In Profile ID';
        setting.value__c = '00eF0000000i6XZIAY';
        insert setting;
            DealerDeactivation_Sch b = new DealerDeactivation_Sch();
            String sch = '0 0 23 * * ?'; 
            system.schedule('Test Check', sch, b); 
        Test.StopTest();
    }
}