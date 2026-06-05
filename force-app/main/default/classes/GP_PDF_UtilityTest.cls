@isTest
private class GP_PDF_UtilityTest {
  static testMethod void RunTest() {
    GP_PDF_Utility toolkit = new GP_PDF_Utility();
    string response = '<documentResponse>test respose<Error><ErrorCode>test code</ErrorCode><DisplayMessage>Test Error</DisplayMessage></Error></documentResponse>';
    Test.startTest();
    toolkit.getAttachment(response);
    toolkit.getError(response);
    Test.StopTest();
  }
  
}