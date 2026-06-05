@isTest
private class GC_CA_Web_Fiserv_GenerateJSONTest {

    @isTest
    static void testReplaceWords() {
        GC_CA_Web_Fiserv_GenerateJSON.WebResponse response = new GC_CA_Web_Fiserv_GenerateJSON.WebResponse();
        response.timeVal = '12:00 PM';
        String jsonString = JSON.serialize(response);
        jsonString = jsonString.replace('"timeVal"', '"time"');
        Test.startTest();
        GC_CA_Web_Fiserv_GenerateJSON.WebResponse processedResponse = GC_CA_Web_Fiserv_GenerateJSON.processResponse(jsonString, response);
        Test.stopTest();
        System.assertEquals('12:00 PM', processedResponse.timeVal);
    }
}