/*
***********************************************************************
Apex Class Name    : GC_OCA_CensusGeocoderProvider
Created Date       : June 27, 2025
@description       : This class implements the GC_OCA_IGeocodingProvider interface to provide geocoding functionality using the US Census Geocoder API. 
                     It verifies addresses and returns geocoding results. The class handles HTTP callouts to the Census Geocoder API and processes the 
                     response to extract county information. It includes wrapper classes for the API response structure.
@author            : Vishal Chaware
@group             : OCA Agile Development
Modification Log:
Ver   Date         Author                               Modification
1.0   06-27-2025   Vishal Chaware                      Initial Version
***********************************************************************
*/
public class GC_OCA_CensusGeocoderProvider implements GC_OCA_IGeocodingProvider {
    private static final String NAMED_CREDENTIAL = 'callout:CensusGeocoder';
    public GC_OCA_GeocodingResult verifyAddress(String street, String city, String state, String zip) { 
        String endpoint = '/geocoder/geographies/address';
        endpoint += '?street=' + EncodingUtil.urlEncode(street, 'UTF-8');
        endpoint += '&city=' + EncodingUtil.urlEncode(city, 'UTF-8');
        endpoint += '&state=' + state;
        endpoint += '&zip=' + zip;
        endpoint += '&benchmark=Public_AR_Current&vintage=Current_Current&format=json';
        HttpRequest req = new HttpRequest();
        req.setEndpoint(NAMED_CREDENTIAL + endpoint);
        req.setMethod('GET');
        req.setTimeout(2000);
        Http http = new Http();
        HttpResponse res = http.send(req);
        if (res.getStatusCode() != 200) {
            throw new CalloutException('Geocoding API error: ' + res.getBody());
        }
        CensusGeocoderResponse parsed = (CensusGeocoderResponse) JSON.deserialize(res.getBody(), CensusGeocoderResponse.class);
        if (parsed.result != null && !parsed.result.addressMatches.isEmpty()) {
            AddressMatch match = parsed.result.addressMatches[0];
            if (match.geographies != null && match.geographies.containsKey('Counties')) {
                List<County> counties = match.geographies.get('Counties');
                if (!counties.isEmpty()) {
                    County county = counties[0];
                    return new GC_OCA_GeocodingResult(county.BASENAME, county.COUNTY);
                }
            }
        }
        return null;
    }
    // Wrapper classes
    public class CensusGeocoderResponse { 
    	public Result result;
    }
    public class Result {
        public List<AddressMatch> addressMatches;
    }
    public class AddressMatch {
        public Map<String, List<County>> geographies;
    }
    public class County {
        public String BASENAME;
        public String COUNTY;
    }
}