/**
 * @description       : Insurance Letter Model Class
 * @author            : Udhay
 * @last modified on  : 03-28-2024
 * @history           : US 34010
 * Profile            : FPD Dealer & Customer Profile
 **/

public with sharing class GC_INS_RequestLetterModel{

    public String transactionId;
    public Routing routing;
    public Letter letter;
    public Account account;
    public List<Assets> assets;
    public List<LossHistory> losses;
    
     public class Routing {
        public String sfdcInstance;
        public String ebsInstance;
        public String dwhInstance;
     }
    
     public class Letter {
        public String userFirstName;
        public String userLastName;
        public String userPhoneNumber;
        public String userEmail;
        public String sourceDatabase;
        public String letterDescription;
        public String letterCode;
        public String countryCode;
        public String companyCode;
    }
    
    public class Account {
        public ArAddress arAddress;
        public ShipAddress shipAddress;
        public Request request;
        public String name;
    }

    public class ArAddress {
        public String zip;
        public String street;
        public String state;
        public String country;
        public String city;
    }

    public class ShipAddress {
        public String zip;
        public String street;
        public String state;
        public String country;
        public String city;
    }
    public class Request {
        public String accountID;
        public String policyHolderName; 
        public Decimal amountofLosses;
        public Decimal annualRentalCost;
        public Boolean antiTheftDevices;
        public Boolean backhoes;
        public Boolean forestry;
        public Boolean borrowedEquipCoverage;
        public Boolean compactConstruction;
        public Boolean currentCICPolicy;
        public Boolean dealerMaintenanceCSA;
        public String dealerName;
        public Boolean demo;
        public String equipmentExperienceYears;
        public Boolean excavators;
        public String fireLossPrevention;
        public String futureLossPrevention;
        public String jobsiteRadius;
        public String jobsites;
        public Boolean loanEquiptoOthers;
        public Boolean logging;
        public String machinesRentedAnnually;
        public String maintainedBy;
        public String miscToolsCoverage;
        public Boolean changetoToolsClothCoverage;
        public Boolean mulchProcessing;
        public Boolean extinguisher;
        public Boolean automaticFireSupressionDevice;
        public Boolean noFireSupressionDevice;
        public String requestName;
        public String nonconstructionOperations;
        public Boolean offRoadtrucks;
        public String operationsDesc;
        public Boolean operatorTraining;
        public Boolean other;
        public String otherMaintenancedBy;
        public String otherRentedEquipment;
        public Boolean pavingEquipment;
        public String policyNumber;
        public String primaryOperations;
        public Decimal rentedAverageValue;
        public Decimal rentedHighestValue;
        //Added new insurance letter
        public Decimal desiredLimitValue;
        public String deductibleValue;
        public Decimal perOccurenceLimitValue;
        public Decimal perEmployeeLimitValue;
        public Decimal perDeductLimitValue;
        public String requestedTerm;
        public Boolean safetyDirectorForeman;
        public Boolean smalltoolsgenerators;
        public Boolean sustainedDamage;
        public String theftPreventionDesc;
        public String toolsDeductibleRequested;
        public String toolsLimitDeductible;
        public Boolean trackTypeTractors;
        public String yearofRecentloss;
        public String yearsinBusiness;
        public String businessStartYear;
        public String suppressionDeviceType;
        public Boolean noneListed;
        public String businessType;
        public String doingBusinessAs;
        public String SubmittedBy;
        public String termsCondition;
        public boolean acknowledgement;
        public String signature;
        public String signedDate;
        public String policyEffectiveTermDate;
        public String policyExpirationDate;
        public String siteForeman;
        
        /*** For Docusign  **/
        public String borrowedEquipmentDeductable;
        public Decimal borrowedEquipmentPremium;
        public Decimal borrowedEquipmentDesiredLimit;
        public Decimal employeeToolsDeductible;
        public Decimal perOccurrenceToolsLimit;
        public Decimal employeeToolsPremium;
        public Decimal perEmployeeToolsLimit;
        public Decimal insurancePremiumTotal;
        public Decimal insurancePremiumAmountTotalAssets;
        public Decimal insuredValueTotalAssets;

    }

    public class Assets {
        public String year;
        public String insuranceDeductible;
        public String insuranceEquipDesc;
        public Decimal insuredValue;
        public Boolean logging;
        public String lossPayeeCity;
        public String lossPayeeCountry;
        public String lossPayeeName;
        public String lossPayeeState;
        public String lossPayeeStreetAddr;
        public String lossPayeeZip;
        public String make;
        public String model;
        public Boolean outstandingLoan;
        public String serialNumber;
        public String stateLocation;
        public String equipmentExperienceYears;
        public String antiTheftDevices;
        public String theftPreventionDescription;
        public Boolean automaticFireSuppressionDevice;
        public Boolean extinguisher;
        public Boolean noFireSuppressionDevice;
        public String fireLossPrevention;
        public String nonconstructionOperations;
        public String dealerMaintenanceCSAs;
        public String maintainedBy;
        public String otherMaintainedBy;
        public String operatorTraining;
        
        public Decimal insurancePremiumAmount; //For docusign


    }
     public class LossHistory {
        public String informationonlosses;
        public String dateofLoss;
        public Decimal amountofLoss;
        public String equipmentInvolved;
        public String causeofLoss;
        public String futureLossPrevention;
        public String sustainedDamage;
      }
 
     public class ReqLetterResponse {
        public string transactionId;
        public string docName;
        public string docDescription;
        public string pdfRequest;
        public status status;
    }
    public class Status {
        public string statusCode;
        public string message;
        public string severity;
    }
}