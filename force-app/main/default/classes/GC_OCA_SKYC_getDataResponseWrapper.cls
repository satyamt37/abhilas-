/*
***********************************************************************
Apex Class Name    : GC_OCA_SKYC_getDataResponseWrapper
Created Date       : Oct 06, 2025
@description       : US - 80983
@author            : Niraj Baghele
Modification Log:
Ver   Date         Author                               Modification
1.0   10-6-25      Niraj Baghele                        Initial Version
***********************************************************************
*/
public with sharing class GC_OCA_SKYC_getDataResponseWrapper {
    
    public String transactionId;
    public String applicationId;
    public String isSuccess;
    public cls_reportDetails reportDetails;
    public cls_businessOverview businessOverview;
    public cls_interestedPersons[] interestedPersons;
    public cls_ultimateOwnership ultimateOwnership;
    public cls_flagsToInvestigate[] flagsToInvestigate;
    public cls_entitiesDetail[] entitiesDetail;
    public cls_status status;

    public class cls_reportDetails{
        public String businessNumber;
    }
    
    public class cls_businessOverview{
        public String legalBusinessName;
        public String entityType;
        public String companyNumber;
        public String companyNumberStatus;
        public String businessNumber;
        public String businessNumberStatus;
        public String arbn;
        public String abrAddress;
        public String abrAddressState;
        public String abrAddressPostalCode;
        public String abrAddressEffectiveFrom;
        public String abrAddressEffectiveTo;
        public String website;
        public String email;
        public String previousStateOfNumber;
        public String previousStateOfRegistration;
        public String duns;
        public String dateOfEstablishment;
        public String countryOfEstablishment;
        public String typeOfCompany;
        public String companyClass;
        public String companySubclass;
        public String typeOfNonProfit;
        public String phone;
        public String parentCompany;
        public String lineOfBusiness;
        public String sicCode;
        public String gstStatus;
        public String abnLastUpdated;
        public String nextReviewDate;
        public String dateDeRegistered;
        public String typeOfTrust;
        public String typeOfDistribution;
        public String legalBusinessNameOnAbr;
		public cls_externalServicesInformation[] externalServicesInformation;
    }
    
    public class cls_externalServicesInformation{}
    
    public class cls_interestedPersons{
        public String firstName;
        public String middleName;
        public String lastName;
        public String nameUnstructured;
        public String roles;
        public String ownership;
        public String dob;
		public cls_address address;
        public String country;
        public String signatory;
        public String idVerification;
        public String proofOfAddress;
        public String pepAndSanctions;
        public String statusMediaCheck;
        public cls_locoServices[] locoServices;
        public String pcn;
        public String id;
    }
    
    public class cls_address{
        public String type;
        public cls_line[] line;
        public String unit;
        //public String number; // number is reserved name
        public String street;
        public String neighbourhood;
        public String city;
        public String postalCode;
        public String state;
        public String country;
        public String countryName;
        public String pafId;
        public String startDate;
        public String endDate;
        public String coords;
        public String careOf;
        public String main;
        public String formatted;
        public String unformattedAddress;
        public String poBox;
        public String level;
        public String stairCase;
        public String entrance;
        public String suburb;
        public String cityDistrict;
        public String island;
        public String house;
        public String stateDistrict;
        public String countryRegion;
        public String sourceApi;
        public String sourceRole;
        public String modified;
    }
    
    public class cls_line{}
    
    public class cls_locoServices{}
    
    public class cls_ultimateOwnership{
        public cls_naturalPeople[] naturalPeople;
        public cls_holdingEntities[] holdingEntities;
    }
    
    public class cls_naturalPeople{
        public String firstName;
        public String middleName;
        public String lastName;
        public String nameUnstructured;
        public String dob;
        public cls_address address;
        public String country;
        public String totalPercentage;
        public String boPercentage;
        public String nonBeneficialOwnership;

    }
    
    public class cls_holdingEntities{
        public String name;
        public String entity;
        public cls_address address;
        public String country;
        public String totalPercentage;
        public String boPercentage;
        public String possibleNomineeOwnershipPercentage;
        public String pcn;
        public String id;
        public String abn;
        public String acn;
        public String other;
    }
    
    public class cls_flagsToInvestigate{
        public String colour;
        public String name;
        public String flagDetail;
        public String descriptor;
    }
    
    public class cls_entitiesDetail{
        public String name;
        public cls_sources[] sources;
        public cls_entitiesDetails[] entitiesDetails;
        public cls_ownershipStructure ownershipStructure;
    }
    
    public class cls_sources{
        public String source;
        public String extractDate;
        public String status;
    }
    
    public class cls_entitiesDetails{
        public String legalBusinessName;
        public String entityType;
        public String companyNumber;
        public String companyNumberStatus;
        public String businessNumber;
        public String businessNumberStatus;
        public String arbn;
		public cls_address registeredOffice;
        public String abrAddress;
        public String abrAddressState;
        public String abrAddressPostalCode;
        public String abrAddressEffectiveFrom;
        public String abrAddressEffectiveTo;
        public String website;
        public String email;
        public String previousStateOfNumber;
        public String previousStateOfRegistration;
        public String duns;
        public String dateOfEstablishment;
        public String countryOfEstablishment;
        public String typeOfCompany;
        public String companyClass;
        public String companySubclass;
        public String typeOfNonProfit;
        public String phone;
        public String parentCompany;
        public String lineOfBusiness;
        public String sicCode;
        public String gstStatus;
        public String abnLastUpdated;
        public String nextReviewDate;
        public String dateDeRegistered;
        public String typeOfTrust;
        public String typeOfDistribution;
        public String legalBusinessNameOnAbr;
		public cls_externalServicesInformation[] externalServicesInformation;
    }
    
    public class cls_ownershipStructure{
        public cls_issuedCapital[] issuedCapital;
    }
    
    public class cls_issuedCapital{
        public String documentNumber;
        public String classCode;
        public String classTitle;
        public String sharesIssued;
        public String totalPaidOnShares;
        public String totalAmountDue;
    }
    
    public class cls_status{
        public String statusCode;
        public String message;
        public String severity;

    }

    public static List<GC_OCA_SKYC_getDataResponseWrapper> parse(String json) {
        return (List<GC_OCA_SKYC_getDataResponseWrapper>) System.JSON.deserialize(json, List<GC_OCA_SKYC_getDataResponseWrapper>.class);
    }
}