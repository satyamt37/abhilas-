public class GC_OCA_GeocodingProviderFactory {
    public static GC_OCA_IGeocodingProvider getProvider() { 
        String provider =  'Census' ; // Label.Default_Geocoder_Provider; 
        if (provider == 'Census') {
            return new GC_OCA_CensusGeocoderProvider(); 
        } 
        return null;
    }
}