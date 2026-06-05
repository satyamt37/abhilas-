/***************************
 * Test Class for BlockPowerBI_LoginEventCondition
 * Author: Haseeb
 ***************************/
@isTest
public class BlockPowerBI_LoginEventCondition_Test {
    static testMethod void testLoginEvent(){
        LoginEvent lE = new LoginEvent(Application='Microsoft Power Query');
        BlockPowerBI_LoginEventCondition loginEventCondition = new BlockPowerBI_LoginEventCondition();
        Test.startTest();
        SObject loginEvt = lE;
        loginEventCondition.evaluate(loginEvt);
        SObject nullObj;
        loginEventCondition.evaluate(nullObj);
        Test.stopTest();
    }
}