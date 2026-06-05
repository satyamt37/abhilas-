/*
***********************************************************************
Apex Class Name    : GC_OCA_SHOPServices
Created Date       : August 8, 2025
@description       : Task - 77900
                     Use Postman to test - /services/apexrest/onlineCredit/onlineCreditApplications
@author            : Vishal Chaware
Modification Log:
Ver   Date         Author                               Modification
1.0   08-18-2025   Vishal Chaware                      Initial Version
1.1   08-18-2025   Karl Houseknecht                    createOca method
2.0   04-09-2026   Karl Houseknecht                    Performance optimizations 
***********************************************************************
*/
@RestResource(urlMapping='/onlineCredit/onlineCreditApplications') 
global with sharing class GC_OCA_SHOPServices {
    
    global class CreateOcaRequestBody {
        global OrderHeader orderHeader;
        global CustomerDetails customerDetails;
        global OrderAttributes orderAttributes;
        global List<Configurations> configurations;
        global BillingAddress billingAddress;
        global List<Incentive> incentives;
    }
    
    global class OrderHeader {
        global String orderId;
        global String dealerCode;
        global String dealerName;
        global String dealerLocationId;
        global String orderPlacedTime;
        global String currencyCode;
    }
    
    global class CustomerDetails {
        global String firstName;
        global String lastName;
        global String cwsId;
        global String catrecId;
        global String ccId;
        global String country;
        global String language;
        global String email;
    }
    
    global class OrderAttributes {
        global String campaignName;
        global String formName;
        global String businessUnit;
        global Decimal estimatedTotalAmount;
        global Decimal estimatedMonthlyAmount;
        global Decimal estimatedApr;
        global Integer estimatedTerm;
        global Decimal customerDownPayment;
        global Decimal customerFinanceApr;
        global Integer customerFinanceTerm;
        global String equipmentCondition;
        global String industry;
        global String locale;
        global List<Attribute> extendedAttributes;
    }
    
    global class Configurations {
        global String partNumber;
        global String name;
        global Decimal price;
        global List<Attachment> attachments;
    }
    
    global class BillingAddress {
        global String lastName;
        global String firstName;
        global String companyName;
        global Address address;
    }
    
    global class Address {
        global String state;
        global String email;
        global String phone;
        global String country;
        global String city;
        global String line1;
        global String line2;
        global String line3;
        global String zipCode;
    }
    
    global class Attribute {
        global String name;
        global String value;
    }

    global class Incentive {
        global String name;
        global Decimal value;
    }
    
    global class Attachment {
        global String partNumber;
        global String name;
        global Decimal price;
    }
    
    global class CreateOcaResponse {
        global String ocaId;
        global String status;
        global String code;
        global String description;
    }
    
    /*
    *********************************************************
    @Method Name    : createOCA
    @author         : Karl Houseknecht
    @description    : Creates Account, Contact, User, Opportunity, Quote and OCA records
    @param          : request: JSON representing the CreateOcaRequestBody
    @return         : CreateOcaResponse - containing the created OCA Id, status, or error codes and description.
    ********************************************************
    */
    @HttpPost
    global static CreateOcaResponse createOca() { 
        CreateOcaResponse response = new CreateOcaResponse();
        
        //perform all below operations as a unit.  Commit on success. Rollback on error.
        Savepoint trans = Database.setSavepoint();

        try{
            string request = RestContext.request.requestBody.toString();
            CreateOcaRequestBody body = (GC_OCA_SHOPServices.CreateOcaRequestBody)JSON.deserializeStrict(request,GC_OCA_SHOPServices.CreateOcaRequestBody.class);
        	GC_OCA_SHOPServicesUserHelper.CreateSHOPUserResponse userResponse = GC_OCA_SHOPServicesUserHelper.createSHOPUser(body);
            Opportunity opp = GC_OCA_SHOPServicesOrderHelper.createOrder(body, userResponse);
            Id quoteId = GC_OCA_SHOPServicesQuoteHelper.createQuote(body, opp.id, userResponse);
            response.ocaId = GC_OCA_SHOPServicesOCAHelper.createOCA(userResponse, opp);
            response.status = 'Primary Application';
        }
        catch(Exception ex){
            //TODO: error logging
            Database.rollback(trans);
            response.code = '500';
            response.description = ex.getMessage() + ' : ' + ex.getStackTraceString();
            return response;
        }
        
        return response;
        
    }
    
}