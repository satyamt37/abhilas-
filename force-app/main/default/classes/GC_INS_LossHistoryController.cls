public with sharing class GC_INS_LossHistoryController {
    
    public static void createLossHistory(GC_INS_RequestModels.INSRequestDetail requestDetail, Id accountId, Id requestId) {
        try {
            GC_INS_Utility.validateIds validIds = new GC_INS_Utility.validateIds(requestId, null, accountId, null);
            List<Loss__c> lossList = new List<Loss__c>();
            List<Loss__c> deleteList = new List<Loss__c>();
            if (requestDetail != null && requestDetail.lossHistoryDetails != null) {
                GC_INS_RequestModels.INSLossHistoryDetails lossHistoryData = (GC_INS_RequestModels.INSLossHistoryDetails) JSON.deserialize(requestDetail.lossHistoryDetails, GC_INS_RequestModels.INSLossHistoryDetails.class);
                if (lossHistoryData != null && lossHistoryData.hasLoss == true && lossHistoryData.lossRecords != null) {
                        for(GC_INS_RequestModels.INSLossHistory lossHist: lossHistoryData.lossRecords) {
                            Loss__c loss = new Loss__c();
                            loss.GC_INS_Amount_of_Loss__c = lossHist.LossofAmount;
                            loss.GC_INS_Information_on_losses__c = lossHist.CauseofLossSummary;
                            loss.GC_INS_Future_Loss_Prevention__c = lossHist.FutureLossPrevention;
                            loss.GC_INS_Equipment_Involved__c = lossHist.LossEquipment;
                            loss.GC_INS_Cause_of_Loss__c = lossHist.CauseofLoss;
                            loss.GC_INS_Date_of_Loss__c = Date.valueOf(lossHist.LossofDate);
                            //loss.GC_INS_Sustained_Damage__c = 'Yes';
                            loss.Request_Number__c = validIds.reqId;
                            loss.Account__c = validIds.accId;
                            if (!lossHist.Id.contains('new_')) {
                                loss.Id = lossHist.Id;
                            }
                            lossList.add(loss);
                        }

                    if (lossHistoryData.deletedRecords != null && lossHistoryData.deletedRecords.size() > 0) {
                        deleteList = [
                            SELECT Id from Loss__c WHERE Id IN :lossHistoryData.deletedRecords 
                            AND Request_Number__c = :validIds.reqId WITH USER_MODE
                        ];
                    }
                }
            }
            if ((Schema.sObjectType.Loss__c.isUpdateable() || Schema.sObjectType.Loss__c.isCreateable()) || lossList.size() > 0 ){
                Database.upsert(lossList, System.AccessLevel.USER_MODE);
            }
            if (Schema.sObjectType.Loss__c.isDeletable() &&!deleteList.isEmpty()) {
                Database.delete(deleteList, System.AccessLevel.USER_MODE);
            }
        } catch(Exception ex) {
            System.debug(ex.getMessage());
            throw new GC_INS_Utility.GC_INS_Exception(ex.getMessage());
        }
    }

    public static GC_INS_RequestModels.INSLossHistoryDetails getLossHistoryDetails(Id requestId){
        GC_INS_RequestModels.INSLossHistoryDetails lossHistoryDetails = new GC_INS_RequestModels.INSLossHistoryDetails();
        try {
            GC_INS_Utility.validateIds validIds = new GC_INS_Utility.validateIds(requestId, null, null, null);
            List<GC_INS_RequestModels.INSLossHistory> lossRecords = new List<GC_INS_RequestModels.INSLossHistory>();
            for (Loss__c l : [
                SELECT
                    Id, Request_Number__c, GC_INS_Amount_of_Loss__c, GC_INS_Cause_of_Loss__c, GC_INS_Date_of_Loss__c,
                    GC_INS_Equipment_Involved__c, GC_INS_Future_Loss_Prevention__c, GC_INS_Information_on_losses__c,
                    GC_INS_Sustained_Damage__c
                FROM Loss__c
                WHERE Request_Number__c = :validIds.reqId
                WITH USER_MODE order by CreatedDate
            ]) {
                GC_INS_RequestModels.INSLossHistory loss = new GC_INS_RequestModels.INSLossHistory();
                
                loss.Id = l.Id;
                loss.CauseofLoss = l.GC_INS_Cause_of_Loss__c;
                loss.CauseofLossSummary = l.GC_INS_Information_on_losses__c;
                loss.FutureLossPrevention = l.GC_INS_Future_Loss_Prevention__c;
                loss.LossEquipment = l.GC_INS_Equipment_Involved__c;
                loss.LossofDate = String.valueOf(l.GC_INS_Date_of_Loss__c);
                loss.LossofAmount = l.GC_INS_Amount_of_Loss__c;
                loss.showcauseoflosssummary =  l.GC_INS_Cause_of_Loss__c == 'Other' ? true : false;
                lossRecords.add(loss);
            }

            lossHistoryDetails.hasLoss = lossRecords.size() > 0 ? true : false;
            lossHistoryDetails.lossRecords = lossRecords;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }

        return lossHistoryDetails;
    }
}