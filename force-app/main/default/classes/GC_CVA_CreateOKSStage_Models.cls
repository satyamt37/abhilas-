/*****************************************************************
* Created Date : 08/30/2023 
* Created By : Perficient
* Class Name : GC_CVA_CreateOKSStage_Models
* Version : v1.0
* Description : This class contains models for the data passed between
				CapitalStream and SF in GC_CVA_CreateOKSStage 
      
******************************************************************/

global inherited sharing class GC_CVA_CreateOKSStage_Models {
    global inherited sharing class Request{
		global CVAContractStagingToSFDCWrapper CVAContractStagingToSFDC{get;set;}
	}

	global inherited sharing class CVAContractStagingToSFDCWrapper{
		global List<CVAContractInfoWrapper> CVAContractInfo{get;set;} 
	}

	global inherited sharing class CVAContractInfoWrapper{
		global String sourceId{get;set;}
		global String opportunityId{get;set;}
		global String contractSignedDate{get;set;}
		global String startDate{get;set;}
		global CVAWrapper CVA{get;set;}
		global PartyWrapper Party{get;set;}
	}

	global inherited sharing class CVAWrapper{
		global String machineSerialNumber{get;set;}
		global String machineManufactureYear{get;set;}
		global String machineModelNumber{get;set;}
		global String cvaProductId{get;set;}
		global String cvaTermValue{get;set;}
		global String registryId{get;set;}
        global String cvaLaborRateCode{get;set;}
        global String cvaFilterDiscountCode{get;set;}
        global String cvaFilterDiscountAmount{get;set;} 
		global String cvaNetCost{get;set;}
		global String cvaUnitPrice{get;set;}
		global String cvaTax{get;set;}
		global String cvaDescription{get;set;}
		global String cvaMachineStatusCode{get;set;}
		global String cvaHours{get;set;}
		global String cvaPM{get;set;}
		global String cvaDigital{get;set;}
		global String dealerRegistryId{get;set;}
		global String dealerSupplierNumber{get;set;}
		global String cvaStateSalesTax{get;set;}
		global String cvaCountySalesTax{get;set;}
		global String cvaCitySalesTax{get;set;}
		global String cvaDistrictSalesTax{get;set;}
		global CVABuydown cvaBuydownPrograms {get;set;}
		global String cvaProductGroup {get;set;}

	}

	global inherited sharing class PartyWrapper{
		global String csId{get;set;}
		global String registryId{get;set;}
		global String legalName{get;set;}
		global PartyContacts contacts{get;set;}
		global PartyAddresses partyAddresses{get;set;}
	}

	global inherited sharing class PartyContacts{
		global List<PartyContact> contact{get;set;}
	}

	global inherited sharing class PartyContact{
		global String contactFirstName{get;set;}
		global String contactLastName{get;set;}
		global String contactType{get;set;}
		global String contactTitle{get;set;}
		global String contactPhone{get;set;}
		global String contactMobile{get;set;}
		global String contactEmail{get;set;}
		global String contactMailingStreet{get;set;}
		global String contactMailingCity{get;set;}
		global String contactMailingState{get;set;}
		global String contactMailingCountry{get;set;}
		global String contactMailingZip{get;set;}
		global String contactIsPrimary {get;set;}
	}

	global inherited sharing class PartyAddresses{
		global List<PartyAddress> partyAddress{get;set;}
	}

	global inherited sharing class PartyAddress{
		global String siteUse{get;set;}
		global String addressLine1{get;set;}
		global String addressLine2{get;set;}
		global String city{get;set;}
		global String state{get;set;}
		global String country{get;set;}
		global String postalCode{get;set;}
		global String county{get;set;}
	}

	global inherited sharing class CVABuydown{
		global List<CVABuydownProgram> programs{get;set;}
	}

	global inherited sharing class CVABuydownProgram{
		global String code{get;set;}
		global String amount{get;set;}
		global String businessUnit{get;set;}
	}

	global inherited sharing class Response{
		global ResponseWrapper response{get;set;}
	}

	global inherited sharing class ResponseWrapper{
		global List<StagingResponse> CVAContractStagingToSFDC{get;set;}
	}

	global inherited sharing class StagingResponse{
		global String sourceId{get;set;}
		global Integer code{get;set;}
		global String message {get;set;}
	}
}