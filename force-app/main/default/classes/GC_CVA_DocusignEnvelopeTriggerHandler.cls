public with sharing class GC_CVA_DocusignEnvelopeTriggerHandler {
    public static void handleInserts(List<GC_CVA_DocusignEnvelope__e> records) {
        for(GC_CVA_DocusignEnvelope__e record : records){
            GC_CVA_DocusignEnvelopeTriggerHandler.DocusignEnvelopeQueue job =
                new GC_CVA_DocusignEnvelopeTriggerHandler.DocusignEnvelopeQueue(
                    record.OpportunityId__c, record.OnBehalfOf__c, record.AccountId__c, record.SellingDealer__c
                )
            ;
            if(!Test.isRunningTest() || GC_CVA_DocusignEnvelopeTriggerHandleTest.runQueue){
                System.enqueueJob(job);
            }
        }
    }

    private with sharing class DocusignEnvelopeQueue implements Queueable{
        public Id sOppId;
        public Id sUserId;
        public Id sAcctId;
        public Id sDealerId;
        public String aftermarketRecTypeDevName = GC_CVA_Utilities.getSetting('Record Type', 'Opportunity', null);

        public DocusignEnvelopeQueue (Id sid, id uid, Id aid, id did){
            this.sOppId = sid;
            this.sUserId = uid;
            this.sAcctId = aid;
            this.sDealerId = did;
        }

        public void execute(QueueableContext context) {
            try{
                User contextUser = [
                    SELECT Id, Account.Dealer_Code_del__c
                    FROM User
                    WHERE Id = :String.escapeSingleQuotes(this.sUserId)
                    AND IsActive = true AND IsPartner = true AND IsPortalEnabled = true
                    WITH USER_MODE
                ];
                Map<String, Set<String>> dealerCodeMap = GC_CVA_DealerCodeGroupController.getDealerCodeMap();
                String dealerCode = contextUser.Account.Dealer_Code_del__c;
                if(dealerCode == null || ! dealerCodeMap.containsKey(dealerCode)){
                    throw new AuraHandledException('invalid user');
                }
                Set<String> dealerCodes = new Set<String>{dealerCode};
                dealerCodes.addAll(dealerCodeMap.get(dealerCode));
                Opportunity opp = [
                    SELECT Id
                    FROM Opportunity
                    WHERE Id = :String.escapeSingleQuotes(this.sOppId) 
                    AND RecordType.DeveloperName = :String.escapeSingleQuotes(this.aftermarketRecTypeDevName)
                    AND AccountId = :String.escapeSingleQuotes(this.sAcctId)
                    AND Dealer__c = :String.escapeSingleQuotes(this.sDealerId)
                    AND CVA_Dealer_Code__c IN :dealerCodes
                    AND Docusign_Envelope_Complete__c = null
                    AND Quote_Expiration_Date__c > TODAY
                    WITH USER_MODE
                ];
                Schedule_PermissionSet PermQueue = new Schedule_PermissionSet(opp.Id,UserInfo.getUserId(), 'add', 'CVA_Contract_Document','Docusign_Callout', contextUser.Id);
                if(Test.isRunningTest()){
                    GC_CVA_DocusignEnvelopeTriggerHandleTest.testQueue = PermQueue;
                } else {
                    System.enqueueJob(PermQueue);
                }
            } catch(Exception e){
                throw new AuraHandledException(e.getMessage());
            }
        }
    }
}