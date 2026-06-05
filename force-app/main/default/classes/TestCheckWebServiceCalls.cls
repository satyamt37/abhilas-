@isTest
public class TestCheckWebServiceCalls {
	@isTest
    static void callMe() {
        CheckWebServiceCallsDummy  rec = new CheckWebServiceCallsDummy();
        Test.setMock(HttpCalloutMock.class, rec);
        CheckWebServiceCalls.checkWebservice();
    }
}