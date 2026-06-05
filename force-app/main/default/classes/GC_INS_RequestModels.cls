public with sharing class GC_INS_RequestModels {
  public static final Map<String, String> innerClasses = new Map<String, String>{
    'requestDetail' => 'GC_INS_RequestModels.INSRequestDetail', // reference lists by just the inner class
    'accountInfo' => 'GC_INS_RequestModels.INSRequestAccount',
    'contactDetails' => 'GC_INS_RequestModels.INSRequestContact',
    'shipToAddress' => 'GC_INS_RequestModels.INSRequestAddress', // one entry per usage for this inner class
    'billingAddress' => 'GC_INS_RequestModels.INSRequestAddress', // one entry per usage for this inner class
    'equipment' => 'GC_INS_RequestModels.INSEquipment',
    'policyDetails' => 'GC_INS_RequestModels.INSPolicyDetails',
    'additionalCoverage' => 'GC_INS_RequestModels.INSAdditionalCoverage'
  };
     

  public inherited sharing class INSRequest {
    @AuraEnabled
    public Id id { get; set; } // Request Id
    @AuraEnabled
    public Boolean customerRequest { get; set; }
    @AuraEnabled
    public Boolean isSubmitRequest { get; set; }
    @AuraEnabled
    public INSRequestDetail requestDetail { get; set; } // Request level details
    @AuraEnabled
    public List<Map<String, INSEquipment>> equipment { get; set; } // equipments
    @AuraEnabled
    public INSPolicyDetails policyDetails { get; set; } // policy details
    @AuraEnabled
    public INSAdditionalCoverage additionalCoverage { get; set; } // additional coverage request
    //US 50145 SP
      @AuraEnabled
    public Boolean showOptionalCoverage { get; set; } 

    public INSRequest() {
      this.requestDetail = new INSRequestDetail();
      this.equipment = new List<Map<String, INSEquipment>>();
      this.policyDetails = new INSPolicyDetails();
      this.isSubmitRequest = false;
    }
  }
    
    public inherited sharing class INSRequestDetail { // Request-level detail
        @AuraEnabled
        public Id dealerId { get; set; }
        @AuraEnabled
        public String dealerName { get; set; }
        @AuraEnabled
        public String primaryOperations { get; set; }
        @AuraEnabled
        public String industryDescription { get; set; }
        @AuraEnabled
        public Integer yearsInBusiness { get; set; }
        @AuraEnabled
        public String businessStartYr { get; set; }
        @AuraEnabled
        public String requestSubmittedBy { get; set; }
        @AuraEnabled
        public String jobSites { get; set; }
        @AuraEnabled
        public String jobSiteRadius { get; set; }
        @AuraEnabled
        public Boolean demo { get; set; }
        @AuraEnabled
        public Boolean mulch { get; set; }
        @AuraEnabled
        public Boolean forestry { get; set; }
        @AuraEnabled
        public Boolean noneListed { get; set; }
        @AuraEnabled
        public String sustainedDamage { get; set; }
        @AuraEnabled
        public String safetyDirectorForeman { get; set; }
        @AuraEnabled
        public String siteForeman { get; set; } 
        @AuraEnabled
        public String lendequipment { get; set; }
        @AuraEnabled
        public String borrowedEquipmentCoverage { get; set; }
        @AuraEnabled
        public String machRentAnnually { get; set; }
        @AuraEnabled
        public String rentedDeductible1 { get; set; }
        @AuraEnabled
        public List<String> rentedEquipTypes { get; set; }
        @AuraEnabled
        public String otherRentedEquip { get; set; }
        @AuraEnabled
        public Decimal rentedAvgVal { get; set; }
        @AuraEnabled
        public Decimal rentedHighVal { get; set; }
        @AuraEnabled
        public Decimal rentedPerOccurence { get; set; }
        @AuraEnabled
        public Decimal rentedPerEmployee { get; set; }
        @AuraEnabled
        public Decimal rentedDeductiblelimit { get; set; }
        @AuraEnabled
        public Decimal rentedDesiredVal { get; set; }
        @AuraEnabled
        public Decimal annualRentCost { get; set; }
        @AuraEnabled
        public String miscToolsCoverage { get; set; }
        @AuraEnabled
        public String toolsLimitDeduct { get; set; }
        @AuraEnabled
        public String requestedDeduct { get; set; }
        @AuraEnabled
        public Date requestedPolicyDate { get; set; }
        @AuraEnabled
        public String lossYear { get; set; }
        @AuraEnabled
        public Decimal lossAmount { get; set; }
        @AuraEnabled
        public String lossPrevention { get; set; }
        @AuraEnabled
        public Boolean agreementAcceptance { get; set; }
        @AuraEnabled
        public String agreementSignature { get; set; }
        @AuraEnabled
        public String signatureDate { get; set; }
        @AuraEnabled
        public String agreementBody { get; set; }
        @AuraEnabled
        public Boolean partialDataSaved { get; set; }
        @AuraEnabled
        public INSRequestAccount accountInfo { get; set; } //Insurance Prospect account details
        @AuraEnabled
        public INSRequestContact contactDetails { get; set; } //customer contact
        @AuraEnabled
        public String lossHistoryDetails { get; set; }  

        public INSRequestDetail() {
            this.accountInfo = new INSRequestAccount();
            this.contactDetails = new INSRequestContact();
        }

    public INSRequestDetail(Request__c req) {
      this();
      system.debug('########req#######'+req);
      this.dealerId = req.Dealer_Name__c;
      this.dealerName = req.Dealer_Name__r.Name;
      this.primaryOperations = req.Primary_Operations__c;
      this.industryDescription = req.Operations_Description__c;
      this.yearsInBusiness = Integer.valueOf(req.Yrs_in_Business__c);
      this.businessStartYr = req.Business_Start_Year__c;

      String accName = (req.Account__c != null) ? req.Account__r.Name : '';
      String accType = (req.Account__c != null)
        ? req.Account__r.Business_Type__c
        : '';
      String accDBA = (req.Account__c != null)
        ? req.Account__r.Cust_DBA__c
        : '';
      this.accountInfo = new INSRequestAccount(
        req.Account__c,
        accName,
        accType,
        accDBA
      );

      borrowedEquipmentCoverage = req.gc_INS_Borrowed_Equipment_Coverage__c;
      machRentAnnually = req.Machines_Rented_Annually__c;
      rentedDeductible1 = req.Deductible__c;
      if (req.Small_toolsgenerators__c) {
        rentedEquipTypes.add('small tools');
      }
      if (req.Compact_Construction__c) {
        rentedEquipTypes.add('compact');
      }
      if (req.Backhoes__c) {
        rentedEquipTypes.add('backhoes');
      }
      if (req.Excavators__c) {
        rentedEquipTypes.add('excavators');
      }
      if (req.Forestry__c) {
        rentedEquipTypes.add('bforestry');
      }
      if (req.TrackType_Tractors__c) {
        rentedEquipTypes.add('track type');
      }
      if (req.OffRoad_Truck__c) {
        rentedEquipTypes.add('off road');
      }
      if (req.Paving_Equipment__c) {
        rentedEquipTypes.add('paving');
      }
      if (req.Other__c) {
        rentedEquipTypes.add('other');
      }
      otherRentedEquip = req.Other_Rented_Equipment__c;
      rentedAvgVal = req.Rented_Average_Value__c;
      rentedHighVal = req.Rented_Highest_Value__c;
      rentedPerOccurence = req.Per_Occurence_Limit__c;
      rentedPerEmployee = req.Per_Employee_Limit__c;
      rentedDeductiblelimit = req.Employee_Tools_Deductible__c;
      rentedDesiredVal = req.Desired_Limit__c;
      annualRentCost = req.Annual_Rental_Cost__c;
      miscToolsCoverage = req.gc_INS_Miscellaneous_Tools_Coverage__c;
      toolsLimitDeduct = req.Tools_LimitDeductible__c;
      requestedDeduct = req.Tools_Deductible_Requested__c;
      requestedPolicyDate = req.Requested_Term_Effective_Date__c;
      this.lossYear = req.Year_of_Recent_loss__c;
      this.lossAmount = req.Amount_of_Losses__c;
      this.lossPrevention = req.Future_Loss_Prevention__c;

      this.contactDetails = new INSRequestContact();

      this.accountInfo.shipToAddress = new INSRequestAddress(
        req.Account__r.Account_Ship_To_Address1__c,
        req.Account__r.Account_Ship_To_City__c,
        req.Account__r.Account_Ship_To_State_Province__c,
        req.Account__r.Account_Ship_To_Zip_Postal_Code__c,
        req.Account__r.Account_Ship_To_Country__c
      );
      this.accountInfo.billingAddress = new INSRequestAddress(
        req.Account__r.Account_AR_Address__c,
        req.Account__r.Account_AR_City__c,
        req.Account__r.Account_AR_State__c,
        req.Account__r.Account_AR_Zip__c,
        req.Account__r.Account_AR_Country__c
      );
    }
  }

  public inherited sharing class INSRequestAccount { // Request > Account
    @AuraEnabled
    public Id accountId { get; set; }
    @AuraEnabled
    public String accountName { get; set; }
    @AuraEnabled
    public String policyholderType { get; set; }
    @AuraEnabled
    public String doingBusAs { get; set; }
    @AuraEnabled
    public INSRequestAddress shipToAddress { get; set; }
    @AuraEnabled
    public INSRequestAddress billingAddress { get; set; }

    public INSRequestAccount() {
      this.shipToAddress = new INSRequestAddress();
      this.billingAddress = new INSRequestAddress();
    }

    public INSRequestAccount(
      Id acctId,
      String accName,
      String plcyhldrType,
      String dba
    ) {
      this.accountId = acctId;
      this.accountName = accName;
      this.policyholderType = plcyhldrType;
      this.doingBusAs = dba;
      this.shipToAddress = new INSRequestAddress();
      this.billingAddress = new INSRequestAddress();
    }
  }

  public inherited sharing class INSRequestContact {
    @AuraEnabled
    public Id contactId { get; set; }
    @AuraEnabled
    public String firstName { get; set; }
    @AuraEnabled
    public String lastName { get; set; }
    @AuraEnabled
    public String email { get; set; }
    @AuraEnabled
    public String phone { get; set; }

    public INSRequestContact() {
    }

    public INSRequestContact(
      Id contactId,
      String firstName,
      String lastName,
      String email,
      String phone
    ) {
      this.contactId = contactId;
      this.firstName = firstName;
      this.lastName = lastName;
      this.email = email;
      this.phone = phone;
    }
  }

  public inherited sharing class INSRequestAddress {
    @AuraEnabled
    public String street { get; set; }
    @AuraEnabled
    public String city { get; set; }
    @AuraEnabled
    public String state { get; set; }
    @AuraEnabled
    public String postalCode { get; set; }
    @AuraEnabled
    public String country { get; set; }

    public INSRequestAddress() {
    }

    public INSRequestAddress(
      String street,
      String city,
      String state,
      String postalCode,
      String country
    ) {
      this.street = street;
      this.city = city;
      this.state = state;
      this.postalCode = postalCode;
      this.country = country;
    }
  }

  public inherited sharing class INSEquipment {
    public INSEquipment() {
    }
    @AuraEnabled
    public Id sRecordId;
    @AuraEnabled
    public String year; //2011
    @AuraEnabled
    public String make; //11
    @AuraEnabled
    public String model; //11
    @AuraEnabled
    public String lossPayeeName; //AR
    @AuraEnabled
    public String description; //11
    @AuraEnabled
    public String serialNo; //11
    @AuraEnabled
    public String insuredValue; //11
    @AuraEnabled
    public String deductible; //$5,000
    @AuraEnabled
    public String loggingMachine;
    @AuraEnabled
    public boolean loggingMachineYes;
    @AuraEnabled
    public boolean loggingMachineNo;
    @AuraEnabled
    public String lossPayeeName2; //test
    @AuraEnabled
    public String citySelected; //test
    @AuraEnabled
    public String selectedState; //AZ
    @AuraEnabled
    public String selectedCountry; //US
    @AuraEnabled
    public String zipCode; //12345
    @AuraEnabled
    public String streetAddress; //test
    @AuraEnabled
    public boolean showLossPayeeSec;
    @AuraEnabled
    public boolean showLossPayeeSecYes;
    @AuraEnabled
    public boolean showLossPayeeSecNo;
    @AuraEnabled
    public string cardId;
    @AuraEnabled
    public String  outstandingLoan;
    // fields moved from the request to the equipment
    @AuraEnabled
    public String antitheft;
    @AuraEnabled
    public String equipmentTheft;
    @AuraEnabled
    public List<String> fireSuppression;
    @AuraEnabled
    public String riskOfFire;
    @AuraEnabled
    public String whoMaintains;
    @AuraEnabled
    public String maintennaceMethod;
    @AuraEnabled
    public String operatorTraining;
    @AuraEnabled
    public String constructionOPerations;
    @AuraEnabled
    public String maintenanceOfEquipment;
    @AuraEnabled
    public String yearExperience;
  }

  public inherited sharing class INSPolicyDetails {
    @AuraEnabled
    public String hasInsurance { get; set; }
    @AuraEnabled
    public String policyTerm { get; set; }
    @AuraEnabled
    public String policyNumber { get; set; }
  }

  public inherited sharing class INSAdditionalCoverage {
    @AuraEnabled
    public String borrowedEquipCoverage;
    @AuraEnabled
    public List<String> equipmentTypes;
    @AuraEnabled
    public String otherEquipDescription;
    @AuraEnabled
    public String annualRentals;
    @AuraEnabled
    public String deductible1;
    @AuraEnabled
    public Decimal totalCost;
    @AuraEnabled
    public Decimal averageValue;
    @AuraEnabled
    public Decimal highestValue;
    @AuraEnabled
    public Decimal desiredLimit;
    @AuraEnabled
    public Decimal perOccurenceLimit;
    @AuraEnabled
    public Decimal perEmployeeLimit;
    @AuraEnabled
    public Decimal deductibleLimit;  
    @AuraEnabled
    public String miscToolsCoverage;
    @AuraEnabled
    public String limitAndDeductible;
    @AuraEnabled
    public String maxLimit;
    @AuraEnabled
    public Date requestedPolicyDate;
  }
    
  public class INSLossHistoryDetails {
    @AuraEnabled
    public Boolean hasLoss;
    @AuraEnabled
    public List<INSLossHistory> lossRecords;
    public List<Id> deletedRecords;
  }

  public class INSLossHistory {
    @AuraEnabled
    public String LossofDate;
    @AuraEnabled
    public Decimal LossofAmount;
    @AuraEnabled
    public String LossEquipment;
    @AuraEnabled
    public String CauseofLoss;
    @AuraEnabled
    public String CauseofLossSummary;
    @AuraEnabled
    public String FutureLossPrevention;
    @AuraEnabled
    public String Id; // string because new records pass in a string starting with 'new_'
    @AuraEnabled
    public Boolean showcauseoflosssummary;
    
  }
  
  public class SelectOption {
    public SelectOption(String value, String label) {
      this.value = value;
      this.label = label;
    }

    @AuraEnabled
    public String label { get; set; }
    @AuraEnabled
    public String value { get; set; }
  }
  
  public class EquipmentWrapper {
    public List<EquipmentItem> equipment;
    public Id id;
    public String policyTerm;
    public String policyNumber;
    public String hasCurrentPolicy;
    public List<Id> equipmentToDelete;
  }

  public class RequestWrapper {
    public Id id;
    public String antitheft;
    public String equipmentTheft;
    public List<String> fireSuppression;
    public String riskOfFire;
    public String whoMaintains;
    public String maintennaceMethod;
    public String operatorTraining;
    public String constructionOPerations;
    public String maintenanceOfEquipment;
    public String yearExperience;
    public String sign;
    public String signedDate;
    public String acknowledge;
    public boolean extinguishers;
    public boolean noFireSuppressionDevices;
    public boolean fireSuppressionDevices;
  }
  
  public class EquipmentItem {
    public String year;
    public String make;
    public String model;
    public String lossPayeeName;
    public String description;
    public String serialNo;
    public String insuredValue;
    public String deductible;
    public String loggingMachine;
    public String lossPayeeName2;
    public String citySelected;
    public String selectedState;
    public String selectedCountry;
    public String zipCode;
    public String streetAddress;
    public Boolean showLossPayeeSection;
    public String outstandingLoan;
    public String antitheft;
    public String equipmentTheft;
    public List<String> fireSuppression;
    public String riskOfFire;
    public String whoMaintains;
    public String maintennaceMethod;
    public String operatorTraining;
    public String constructionOPerations;
    public String maintenanceOfEquipment;
    public String yearExperience;
    public String sign;
    public String signedDate;
    public String acknowledge;
    public boolean extinguishers;
    public boolean noFireSuppressionDevices;
    public boolean fireSuppressionDevices;
    public Id sRecordId;
  }

  public class InsuranceDetails {
    public Id id;
    public String jobSites;
    public String jobSiteRadius;
    public Boolean demo;
    public Boolean mulch;
    public Boolean forestry;
    public Boolean noneListed;
    public String sustainedDamage;
    public String borrowedEquipmentCoverage;
    public String safetyDirectorForeman;
    public String siteForeman;

    public Boolean borrowedEquipCoverage;
    public String primaryOperations;
    public String businessStartYr;
    public String machRentAnnually;
    public List<String> rentedEquipTypes;
    public String otherRentedEquip;
    public String rentedAvgVal;
    public String rentedHighVal;
    public String rentedDesiredVal;
    public String rentedDeductible1;
    public String rentedPerOccurence;
    public String rentedPerEmployee;
    public String rentedDeductiblelimit;
    public String annualRentCost;
    public String miscToolsCoverage;
    public String toolsLimitDeduct;
    public String requestedDeduct;
    public String limitAndDeductible;
    public Date requestedPolicyDate;
  }

  public class RequestHistoryWrapper {
    @AuraEnabled
    public Id id;
    @AuraEnabled
    public String name;
    @AuraEnabled
    public String policyHolderName;
    @AuraEnabled
    public String createdDate;
    @AuraEnabled
    public Decimal astAmt;
    @AuraEnabled
    public String requestStatus;
  }
}