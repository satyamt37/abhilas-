public interface GC_OCA_IGeocodingProvider {
    GC_OCA_GeocodingResult verifyAddress(String street, String city, String state, String zip);
}