@isTest
public class GC_GlobalGatewayControllerTest {

    @testSetup
    static void setupTestData() {
        GC_TestUtil.createTetsGPCountrySettings();
    }

    @isTest
    static void testCountryList() {
        String countryName = 'Name';
        String countryCode = 'NA';
        String countryLang = 'lang1;lang2';
        String countryRegion = 'Region';
        String countryNative = 'Native';
        
        // Test that the GlobalGateway controller returns a list of countries
        Map <String, List<GC_GlobalGatewayController.Country>> regionList = GC_GlobalGatewayController.getCountryList();
        System.assert(!regionList.isEmpty());
        
        // Test that the initializer sets all country properties correctly
        GC_GlobalGatewayController.Country testCountry = new GC_GlobalGatewayController.Country(countryName, countryLang, countryNative, countryCode);
        System.assert(testCountry.countryName.equals(countryName));
        System.assert(testCountry.NativeCountryName.equals(countryNative));
        System.assert(testCountry.languages.size() == 2);
        
        // Test that the controller is retreiving countries
        List<GC_GlobalGatewayController.Country> country = regionList.get(countryRegion);
        GC_GlobalGatewayController.Country singleCountry = country[0];
        System.assert(String.isNotEmpty(singleCountry.countryName));
    }
}