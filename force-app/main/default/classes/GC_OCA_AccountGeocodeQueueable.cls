/*
***********************************************************************
Apex Class Name    : GC_OCA_AccountGeocodeQueueable
Created Date       : July 2, 2025
@description       : This class implements a Queueable Apex job to geocode accounts in Salesforce. 
@author            : Vishal Chaware
Modification Log:
Ver   Date         Author                               Modification
1.0   07-02-2025   Vishal Chaware                      Initial Version
***********************************************************************
*/
public class GC_OCA_AccountGeocodeQueueable implements Queueable, Database.AllowsCallouts {
    private Id accountId;
    public GC_OCA_AccountGeocodeQueueable(Id accId) {
        // System.debug('Account ID for geocoding: ' + accId);
        this.accountId = accId;
    }
    public void execute(QueueableContext context) {
  		try {
        	Account acc = [SELECT Id, ShippingStreet, ShippingCity, ShippingState, ShippingPostalCode, County__c, County_Code__c 
                           FROM Account WHERE Id =: accountId WITH USER_MODE limit 1];
            Boolean canUpdateAccount = Schema.sObjectType.Account.isUpdateable();
            Map<String, Schema.SObjectField> fields = Account.SObjectType.getDescribe().fields.getMap();
            Boolean canUpdateCounty = fields.get('County__c').getDescribe().isUpdateable();
            Boolean canUpdateCountyCode = fields.get('County_Code__c').getDescribe().isUpdateable();
            // System.debug('Account record retrieved: ' + acc);
            if(acc != null && acc.ShippingState != null && canUpdateAccount && canUpdateCounty && canUpdateCountyCode) {
                GC_OCA_IGeocodingProvider provider = GC_OCA_GeocodingProviderFactory.getProvider();
                GC_OCA_GeocodingResult result = provider.verifyAddress(acc.ShippingStreet, acc.ShippingCity, acc.ShippingState, acc.ShippingPostalCode);
                // System.debug(result);
                if(result != null) {
                    string countyCode = acc.ShippingState + result.countyCode;
                    if(countyCode != acc.County_Code__c) {
                        Account accToUpdate = new Account(
                            id = acc.id,
                            County__c = result.countyName,
                            County_Code__c =  countyCode
                        );
                        update accToUpdate;
                    }
                }
            }
        }
        catch (Exception ex) {
            System.debug('Geocoding failed: ' + ex.getMessage());
        }
    }
}