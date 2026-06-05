public class GC_OCA_GeocodingResult {
    public String countyName { get; set; }
    public String countyCode { get; set; }

    public GC_OCA_GeocodingResult(String countyName, String countyCode) {
        this.countyName = countyName;
        this.countyCode = countyCode;
    }
}