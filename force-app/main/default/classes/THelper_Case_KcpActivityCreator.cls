public class THelper_Case_KcpActivityCreator implements  TriggerAction.AfterInsert {
 private static final Map<String, Set<String>> relevantCaseTypesByRecordTypeId =
        new Map<String, Set<String>> {
            UtilityCRMService.getRecordTypeBySobjAndDevNameBtn(
                'Case',
                'NABC_Origination'
            ) => new Set<String> {
                'Country Proposals',
                'Policy Exception'
            },
            UtilityCRMService.getRecordTypeBySobjAndDevNameBtn(
                'Case',
                'Origination'
            ) => new Set<String> {
                'Country Proposals',
                'Credit Application',
                'LOC Credit App',
                'Policy Exception',
                'Credit Rehash',
                'Rehash'
            },
            UtilityCRMService.getRecordTypeBySobjAndDevNameBtn(
                'Case',
                'Customer_Services'
            ) => new Set<String> {
                'Country Proposals',
                'Policy Exception'
            }
        };

        public void afterInsert(List<SObject> newList){
            //CasesIds Set is created to pass the process cases to the future method
            Set<ID> CasesIds = new Set<ID>(); 
            //System validation to check context of the transaction 
            if(!System.isFuture() && !System.isBatch() && !Test.isRunningTest()){
              	for (SObject caseItem : newList) {
                	CasesIds.add(caseItem.Id);
            	}
            	futureCreate(CasesIds);  
            }else{                        
            	create((List<Case>)newList);
            }
        }
    
    //PEFICIENT: Method to create KCPActivities in a future transaction 
    //to avoid SQL Queries fired creating KCP Activities
    @future 
    public static void futureCreate(Set<ID> casesIds) {
        system.debug('FUTURE CREATE');
        List<Case> casesWithInfo = [
            SELECT
                ID,
            	RecordTypeId,Origination_System__c,
                Dealer_Name__r.CFCA_Credit_Analyst__c,
                Dealer_Name__r.Dealer_Credit_Analyst__c,
                Subject,
                Type,
                Source_System__c
            FROM Case
            WHERE ID IN :casesIds
        ];

        create(casesWithInfo);
        
    }   
    
    public static void create(List<Case> cases) {
        system.debug('NORMAL CREATE');
        // ASSUMPTION: Each case type has a unique KCP_Activity_Plan__c
        Map<String, List<Plan_Activities__c>> planActivitiesByCaseType =
            getPlanActivitiesByCaseType(cases);
        if (planActivitiesByCaseType.isEmpty()) {
            return;
        }

        List<Case> casesWithInfo = [
            SELECT
                ID,
            	RecordTypeId,Origination_System__c,
                Dealer_Name__r.CFCA_Credit_Analyst__c,
                Dealer_Name__r.Dealer_Credit_Analyst__c,
                Subject,
                Type,
                Source_System__c
            FROM Case
            WHERE ID IN :cases
        ];

        List<KCP_Activities__c> activitiesToCreate = new List<KCP_Activities__c>();
        for (Case c : casesWithInfo) {
            ID activityOwnerId = getActivityOwnerId(c);

            List<Plan_Activities__c> planActivities = planActivitiesByCaseType.get(c.Type);
            for (Plan_Activities__c planActivity : planActivities) {
                activitiesToCreate.add(
                    createActivity(c, planActivity, activityOwnerId)
                );
            }
        }

        if (!activitiesToCreate.isEmpty()) {
            insert activitiesToCreate;
        }
    }

    private static ID getActivityOwnerId(Case c) {
        Set<String> dealerCreditAnalystSubjects = new Set<String> {
            'Dealer Error',
            'Internal Error',
            'Credit App Pended for Analyst Review',
            'Saved for Manual Decision',
            'Decision Not Received'
        };

        if (
            c.Type == 'Credit Application' &&
            c.Source_System__c == 'FinancExpress' &&
            dealerCreditAnalystSubjects.contains(c.Subject) &&
            c.Dealer_Name__r.Dealer_Credit_Analyst__c != null
        ) {
            return c.Dealer_Name__r.Dealer_Credit_Analyst__c;
        }

        if (
            c.Type == 'Credit Application' &&
            c.Source_System__c == 'ADM' &&
            c.Subject == 'Credit App Pended for Analyst Review' &&
            c.Dealer_Name__r.CFCA_Credit_Analyst__c != null
        ) {
            return c.Dealer_Name__r.CFCA_Credit_Analyst__c;
        }

        return UserInfo.getUserId();
    }

    private static Map<String, List<Plan_Activities__c>> getPlanActivitiesByCaseType(
        List<Case> cases
    ) {
        Set<String> caseTypes = new Set<String>();
        for (Case c : cases) {
            caseTypes.add(c.Type);
        }
        
        List<KCP_Activity_Plan__c> plans = [
            SELECT
                k.Case_Type__c,
                (
                    SELECT
                        Activity_Name__c,
                        Activity_Description__c,
                        Activity_Sequence__c,
                        Activity_Type__c,
                        Name
                    FROM Plan_Activities__r
                    ORDER BY Activity_Sequence__c
                )
            FROM KCP_Activity_Plan__c k
            WHERE Case_Type__c IN :caseTypes
        ];

        Map<String, List<Plan_Activities__c>> activitiesByCaseType =
            new Map<String, List<Plan_Activities__c>>();

        for (KCP_Activity_Plan__c plan : plans) {
            activitiesByCaseType.put(plan.Case_Type__c, plan.Plan_Activities__r);
        }

        return activitiesByCaseType;
    }

    private static KCP_Activities__c createActivity(
        Case c,
        Plan_Activities__c planActivity,
        ID activityOwnerId
    ) {
        KCP_Activities__c activityToCreate = new KCP_Activities__c(
            Case__c = c.ID,
            Owner__c = activityOwnerId,
            Activity_Sequence__c = planActivity.Activity_Sequence__c,
            KCP_Activity_Name__c = planActivity.Activity_Name__c,
            Description__c = planActivity.Activity_Description__c
        );

        //ALM 1987: Add Actual Start date time to now for 3 case types and conditions.    
        Set<String> caseTypes = relevantCaseTypesByRecordTypeId.get(c.RecordTypeID);
        if (activityToCreate.KCP_Activity_Name__c == 'Analyst Activity' &&
            caseTypes != null && caseTypes.contains(c.Type)
        ) {
            activityToCreate.Actual_Start__c = System.now();
            // added by Avinash for ALM 2955 Started
            System.debug('### test 1 ');
            if(THelper_Case_CreditAppCreator.closeCase) {
                System.debug('### test 2 ');
                activityToCreate.Actual_Completion__c = System.now();
            }
            //added by Avinash for ALM 2955 End
        }

        //ALM 3426 : Add Actual Start date time to Transaction Coordinator.    
        
        if (activityToCreate.KCP_Activity_Name__c == 'Transaction Coordinator'
         && c.RecordtypeID == UtilityCRMService.getRecordTypeBySobjAndDevNameBtn('Case', 'Origination') 
         && c.Origination_System__c == 'Capitalstream' && c.Type =='CFCA Retail Approval') {
            activityToCreate.Actual_Start__c = System.now();
        }
        //ALM 3426 End : added by Shankar 
        return activityToCreate;
    }
}