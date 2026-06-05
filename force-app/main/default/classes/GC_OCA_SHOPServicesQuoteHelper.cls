/*
*********************************************************
Apex Class Name    : GC_OCA_SHOPServicesQuoteHelper
Created Date       : August 18, 2025
@description       : Creates a SuperTrump Quote record for the SHOP-OCA integration
@author            : Karl Houseknecht
Modification Log:
Ver   Date         Author                   Modification
1.0   08-18-2025   Karl Houseknecht         Initial Version
2.0   04-09-2026   Karl Houseknecht         Performance optimizations - reduced query count
*********************************************************
*/

public with sharing class GC_OCA_SHOPServicesQuoteHelper {

    public static Id createQuote(GC_OCA_SHOPServices.CreateOcaRequestBody request, Id opportunityId, GC_OCA_SHOPServicesUserHelper.CreateSHOPUserResponse userResponse){
        Id result;

        try{
            IST__SuperTRUMP_Pricing_Quote__c stq = new IST__SuperTRUMP_Pricing_Quote__c();
            stq.IST__Description__c = 'NameValue';
            stq.IST__FinanceType__c = 'Installment Sales Contract';
            stq.ownerid = userResponse.user.id;

            if (request != null && request.orderAttributes != null && request.orderAttributes.estimatedTerm != null) {
                stq.IST__Term__c = request.orderAttributes.estimatedTerm;
            }

            stq.Opportunity__c = opportunityId;

            Database.SaveResult insertResult = Database.insert(stq, true, AccessLevel.SYSTEM_MODE);
            result = insertResult.getId();  
        }
        catch(Exception ex){
            //TODO: log exception
            throw new GC_Exception('Error creating Quote.', ex);
        }

        return result;
    }
    
}