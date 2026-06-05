public with sharing class GC_CPC_MasterOrder_TriggerHandlerCtrl {
    public static void setParentScreeningStatus(set<Id> setParentId){
        list<cpc_Order_Temp__c> lstCPCParentUpdate = new list<cpc_Order_Temp__c>();
        list<cpc_Order_Temp__c> lstCPCOrders = [select Id,Screening_Status__c,(select Id,Screening_Status__c from Cat_Prepaid_Credit_Order_items__r) from cpc_Order_Temp__c where Id IN:setParentId];
        for(cpc_Order_Temp__c CPC: lstCPCOrders){
            cpc_Order_Temp__c CPCParentUpdate = new cpc_Order_Temp__c();
            CPCParentUpdate.Id = CPC.Id;
            integer i = 0;
            string screeningStatus = '';
            for(cpc_Order_Temp__c CPCChild: CPC.Cat_Prepaid_Credit_Order_items__r){
                if(i == 0){
                    screeningStatus = CPCChild.Screening_Status__c;
                    CPCParentUpdate.Screening_Status__c = CPCChild.Screening_Status__c;
                }
                if(screeningStatus != CPCChild.Screening_Status__c){
                    CPCParentUpdate.Screening_Status__c = '';
                    break;
                }
                i++;
            }
            if(CPCParentUpdate.Screening_Status__c != CPC.Screening_Status__c){
                lstCPCParentUpdate.add(CPCParentUpdate);
            }
            
        }
        if(!lstCPCParentUpdate.isEmpty() && Schema.SObjectType.cpc_Order_Temp__c.isUpdateable()){
            SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.UPDATABLE, lstCPCParentUpdate);
            update securityDecision.getRecords();
            System.debug('Before Security Strip');
            System.debug(lstCPCParentUpdate);
            System.debug('After Security Strip');
            System.debug(securityDecision.getRecords());
        }
    }
}