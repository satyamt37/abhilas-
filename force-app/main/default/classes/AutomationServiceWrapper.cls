public class AutomationServiceWrapper{
	public class PhoneNumbers {
		public String phoneNumber;
		public String phoneNumberType;
		public Integer phoneNumberTypeId;
	}
	public class Services {
		public Integer serviceId;
		public String serviceDesc;
	}
	public String countryCode;
	public String dealerCode;
	public Integer dealerId;
	public Integer dealerLocationId;
	public String dealerLocationName;
	public String dealerName;
	public Double distance;
	public Boolean inCountry;
	public Boolean inTerritory;
	public Boolean isSubDealer;
	public Double latitude;
	public String locationEmail;
	public String locationPhone;
	public String locationWebSite;
	public Double longitude;
	public String parentDealerCode;
	public String siteAddress;
	public Object siteAddress1;
	public String siteCity;
	public String siteCountry;
	public String sitePostal;
	public String siteState;
	public List<Stores> stores;
	public Integer territoryId;
	public String topDealerCode;
	public String type;
	public String ziftId;

	public class Stores {
		public String dealerCode;
		public String legalName;
		public String marketingName;
		public List<PhoneNumbers> phoneNumbers;
		public Integer productDivisionId;
		public String productDivisionType;
		public List<Services> services;
		public String storeHoursFri;
		public String storeHoursMon;
		public String storeHoursSat;
		public String storeHoursSun;
		public String storeHoursThu;
		public String storeHoursTue;
		public String storeHoursWed;
	}

	public class dealerInformation {
        public String countryCode;
        public String AssetId;
        public String dealerCode;
        public Integer dealerId;
        public Integer dealerLocationId;
        public String dealerLocationName;
        public String dealerName;
        public String distance;
        public Boolean inCountry;
        public String locationEmail;
        public String locationPhone;
        public String locationWebSite;
        public String parentDealerCode;
        public String siteAddress;
        public Object siteAddress1;
        public String siteCity;
        public String siteCountry;
        public String sitePostal;
        public String siteState;
        public String profitCenterCode;
        public String Account;
        public String SerialNumber;
        public String Model;
        public String Contract_Term_Date;
        public string Contract_Number;
        public String regionalOffice;
    }
	public static List<AutomationServiceWrapper> parse(String json) {
		return (List<AutomationServiceWrapper>) System.JSON.deserialize(json, List<AutomationServiceWrapper>.class);
	}
}