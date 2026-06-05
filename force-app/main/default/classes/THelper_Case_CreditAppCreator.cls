public class THelper_Case_CreditAppCreator implements TriggerAction.AfterInsert {
//Added starts by Avinash for ALM 2955 9 November
    public static boolean closeCase = false;
    //Added ends by Avinash for ALM 2955 9 November
    @TestVisible
    private static Q.Filter creditToCash = Q.schemaField(Schema.Case.Type) 
        .isEqualTo('Credit to Cash');


        public void AfterInsert( List<SObject> newList) {

            create(
                (List<Case>)newList
        );
        }


    public static void create(List<Case> cases) {
        closeCase = THelper_Case_CreditAppCreator.closeCase;
        List<Case> creditToCashCases = Q.selectFrom(cases)
            .matching(creditToCash);
        
        if (creditToCashCases.isEmpty()) {
            return;
        }

        List<Case> creditAppCasesToCreate = new List<Case>();
        for (Case c : creditToCashCases) {
            System.debug('### Here Now  : '+closeCase);
            //Added starts by Avinash for ALM 2955 9 November
            if(closeCase) {
                creditAppCasesToCreate.add(new Case(
                                     AccountId = c.AccountId,
                            Approved_Credit__c = c.Approved_Credit__c,
                          Business_Division__c = c.Business_Division__c,
                                    Country__c = c.Country__c,
                          CS_Transaction_ID__c = c.CS_Transaction_ID__c,
                               CurrencyISOCode = c.CurrencyISOCode,
                 Customer_Request_Open_Date__c = c.Customer_Request_Open_Date__c,
                                Dealer_Name__c = c.Dealer_Name__c,
                 First_Credit_Decision_Date__c = c.First_Credit_Decision_Date__c,
                     First_Interaction_Date__c = c.First_Interaction_Date__c,
                               FPD_Division__c = c.FPD_Division__c,
                                 FPD_Office__c = c.FPD_Office__c,
                             FPD_Department__c = c.FPD_Department__c,
                                Opportunity__c = c.Opportunity__c,
                         Origination_System__c = c.Origination_System__c,
                                       OwnerId = c.OwnerId,
                                      ParentId = c.ID,
                                  RecordTypeId = c.RecordTypeId,
                 RM_Approval_Level_Required__c = c.RM_Approval_Level_Required__c,
                           RM_Customer_Type__c = c.RM_Customer_Type__c,
                        RM_Requested_Amount__c = c.RM_Requested_Amount__c,
                RM_Total_Potential_Exposure__c = c.RM_Total_Potential_Exposure__c,
                                       Subject = c.Subject,
                         Transaction_Status__c = c.Transaction_Status__c,
                                          Type = 'Credit Application'
            ));//Added ends by Avinash for ALM 2955 9 November
            } else {
                creditAppCasesToCreate.add(new Case(
                                     AccountId = c.AccountId,
                            Approved_Credit__c = c.Approved_Credit__c,
                          Business_Division__c = c.Business_Division__c,
                                    Country__c = c.Country__c,
                          CS_Transaction_ID__c = c.CS_Transaction_ID__c,
                               CurrencyISOCode = c.CurrencyISOCode,
                 Customer_Request_Open_Date__c = c.Customer_Request_Open_Date__c,
                                Dealer_Name__c = c.Dealer_Name__c,
                 First_Credit_Decision_Date__c = c.First_Credit_Decision_Date__c,
                     First_Interaction_Date__c = c.First_Interaction_Date__c,
                               FPD_Division__c = c.FPD_Division__c,
                                 FPD_Office__c = c.FPD_Office__c,
                             FPD_Department__c = c.FPD_Department__c,
                                Opportunity__c = c.Opportunity__c,
                         Origination_System__c = c.Origination_System__c,
                                       OwnerId = c.OwnerId,
                                      ParentId = c.ID,
                                  RecordTypeId = c.RecordTypeId,
                 RM_Approval_Level_Required__c = c.RM_Approval_Level_Required__c,
                           RM_Customer_Type__c = c.RM_Customer_Type__c,
                        RM_Requested_Amount__c = c.RM_Requested_Amount__c,
                RM_Total_Potential_Exposure__c = c.RM_Total_Potential_Exposure__c,
                                       Subject = c.Subject,
                         Transaction_Status__c = c.Transaction_Status__c,
                                          Type = 'Credit Application'
            ));
            }
            
        }

        List<KCP_Activities__c> lstt = new List<KCP_Activities__c>();
        TriggerBase.bypass('Case');
        insert creditAppCasesToCreate;
        TriggerBase.clearBypass('Case');

        //PERFICIENT: To solve error "Cannot modify a closed case. You must re-open the case", the order of creation of KCP Activities was changed before the close case Statement, 
        // Make sure these created cases get KCP activities, as well
        THelper_Case_KcpActivityCreator.create(creditAppCasesToCreate);

        System.debug('### creditAppCasesToCreate '+creditAppCasesToCreate);
        if(closeCase) {
            System.debug('### lstt111 '+[SELECT Id, Actual_Completion__c FROM KCP_Activities__c where case__c=:creditAppCasesToCreate[0].Id]);
            lstt = [SELECT Id, Actual_Completion__c FROM KCP_Activities__c where case__c=:creditAppCasesToCreate[0].Id and KCP_Activity_Name__c = 'Analyst Activity'];
            System.debug('### lstt '+lstt);
            creditAppCasesToCreate[0].status = 'Closed';
            TriggerBase.bypass('Case');
            update creditAppCasesToCreate[0];
            TriggerBase.clearBypass('Case');
        }    

        
    }
}