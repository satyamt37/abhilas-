/*

Class for AccountTrigger to help with Prepaid Credit functionality.

Created By: (Perficient)
Created Date: 05/12/21

05/19/2021 :- Santoshi Mishra made changes to convert method to a future call.
04/12/2022 :- Santoshi Mishra Adjusted the static flag to support bulk api.
*/

public class AccountTriggerHelper_PrepaidCredit {

    //Initialize Sets and List and Map

    private static Id commRecType = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
        .get('Commercial_Account_Type').getRecordTypeId();
    private static Id virtRecType = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
        .get('Virtual_Account_Type').getRecordTypeId();

    public static Final  String ACCOUNT_ROLLUP = 'AccountExecuteRollup';
    public static Final  String ACCOUNT_TRIGGER = 'AccountTrigger';
    public static Boolean executeRollup = true; //Prevents infinite loop
    public static Set<Id> ACCOUNT_SET_IDS = new Set<Id>();

    /*
    The following methods are triggered in service to the parent/child
	relationship between commercial and virtual accounts.  The commercial
	account contains fields that function as roll-up summaries of amount
	fields on their related virtual accounts.  These methods
	account for the different contexts that create the need for the roll-up
	summaries to get recalculated.
	*/

    public static void UpdateRewardsFieldsOnDelete(List < Account > newAccntList) {
        Set <Id> parentIDSet = New Set < Id > ();
        Set <Id> childIdExcludeSet = New Set < Id > ();

        for (Account accnt: newAccntList) {

            if (accnt.RecordTypeId == virtRecType) {
                parentIDSet.Add(accnt.ParentId);
                childIdExcludeSet.Add(accnt.Id);
            }

        }

        CalculateRewardsFields(parentIDSet, childIdExcludeSet);

    }

    public static void UpdateRewardsFieldsOnCreateOrUndelete(List < Account > newAccntList) {
        Set <Id> parentIDSet = New Set < Id > ();
        for (Account accnt: newAccntList) {

            if (accnt.RecordTypeId == commRecType) {
                parentIDSet.Add(accnt.Id);
            } else if (accnt.RecordTypeId == virtRecType && accnt.ParentId != null) {
                parentIDSet.Add(accnt.ParentId);
            }

        }

        CalculateRewardsFields(parentIDSet,new Set<Id>());

    }


    public static void UpdateRewardsFieldsOnUpdate(Map < Id, Account > oldAccntMap, List < Account > newAccntList) {

        Set <Id> parentIDSet = New Set < Id > ();

        Boolean DO_NOTEXECUTE_LOGIC = UtilityCRMService.isTriggerEnabled(ACCOUNT_ROLLUP);
        
        System.debug('check execute logic always ---'+DO_NOTEXECUTE_LOGIC);

        for (Account accnt: NewAccntList) {

            Account oldAccnt = oldAccntMap.get(accnt.Id);
            System.debug('checking value 111..' + oldAccnt);

            if (accnt.RecordTypeId == commRecType) {

                System.debug('checking value 112..' + oldAccnt.Id+ DO_NOTEXECUTE_LOGIC);

                if ( (accnt.Rewards_Balance__c != oldAccnt.Rewards_Balance__c) || !DO_NOTEXECUTE_LOGIC) {
                    parentIDSet.Add(accnt.Id);
                }

            } else if (accnt.RecordTypeId == virtRecType && accnt.ParentId != null) {

                if ((accnt.Prepaid_Credit_Amount__c != oldAccnt.Prepaid_Credit_Amount__c ||
                    accnt.Amount_Spent__c != oldAccnt.Amount_Spent__c ||
                    accnt.ParentId != oldAccnt.ParentId) || !DO_NOTEXECUTE_LOGIC) {
                    parentIDSet.Add(accnt.ParentId);
                    if (accnt.ParentId != oldAccnt.ParentId) {
                        parentIDSet.Add(oldAccnt.ParentId);
                    }
                }

            }

        }

        System.debug('check parentIdSet---' + parentIDSet);

        if(!parentIdSet.isEmpty()) {
            System.debug('check parentIdSet---' + parentIDSet.size());
            CalculateRewardsFields(parentIDSet,new Set<Id>());
        }

    }

    /*
    The following method is called in the previous methods to recalculate
	and update the roll-up summmary fields on the commercial account.
	*/

    @future
    private static void CalculateRewardsFields(Set<Id> parentIDSet, Set <Id> childIdExcludeSet ) {

        Map <Id, Account> parentMap = New Map < Id, Account > ();
        Set <Id> commAccntsWithChildSet = New Set < Id > ();
        System.debug(' check parent id -'+parentIDSet);
        System.debug(' check childIdExcludeSet id -'+childIdExcludeSet);

        account[] groupedResultList = [SELECT Prepaid_Credit_Amount__c, Amount_Spent__c, ParentId FROM Account 
                                            WHERE ParentId IN: parentIDSet AND Id NOT IN: childIdExcludeSet];

        
        
        AggregateResult[] groupedResults = [SELECT
            ParentId, SUM(Prepaid_Credit_Amount__c) totalAmount,
            SUM(Amount_Spent__c) totalSpent FROM Account WHERE ParentId IN: parentIDSet AND Id NOT IN: childIdExcludeSet GROUP BY ParentId
        ];
        
        List < Account > parentList = [SELECT Id, Rewards_Balance__c,
            Lifetime_Rewards_Earned__c, Lifetime_Rewards_Spent__c FROM Account
            WHERE Id IN: parentIDSet
        ];
        list<Account> resultList = new list<Account>();
        

        System.debug(' check parentList -'+parentList);
        System.debug(' check parentList id -'+parentList);

        if (groupedResults.size() == 0) {

            for (Integer i = 0; i < parentList.size(); i++) {
                parentList[i].Lifetime_Rewards_Earned__c = parentList[i].Rewards_Balance__c;
                parentList[i].Lifetime_Rewards_Spent__c = 0.00;
            }

        } else {

            for (account parentAcct: parentList) {
                decimal totalAmount = 0;
                decimal totalSpent = 0;
                for (account childAcct: groupedResultList){
                    system.debug('amount issued = ' + childAcct.Prepaid_Credit_Amount__c);
                    system.debug('amount spent = ' + childAcct.Amount_Spent__c);
                    if (childAcct.parentId == parentAcct.Id){
                        if (childAcct.Prepaid_Credit_Amount__c != null){
                            totalAmount = totalAmount + childAcct.Prepaid_Credit_Amount__c;
                        }
                        if (childAcct.Amount_Spent__c != null){
                            totalSpent = totalSpent + childAcct.Amount_Spent__c;
                        }                            
                        commAccntsWithChildSet.add(parentAcct.Id);
                    }
                }
                if(parentAcct.Rewards_Balance__c == null){
                    parentAcct.Rewards_Balance__c = 0;
                } else {
                    parentAcct.Lifetime_Rewards_Earned__c = parentAcct.Rewards_Balance__c;
                }
                parentAcct.Lifetime_Rewards_Earned__c = parentAcct.Lifetime_Rewards_Earned__c + totalAmount;
                parentAcct.Lifetime_Rewards_Spent__c =  totalSpent;
                resultList.add(parentAcct);
            }
            //Create map using parentList
            /*
            for (Account parentRec: parentList) {

                parentMap.put(parentRec.Id, parentRec);

            }

            parentList.clear();
            //Loop through aggregate results to update parent fields

            for (AggregateResult aggRes: groupedResults) {

                Account parentRec = New Account();

                parentRec = parentMap.get(String.valueOf(aggRes.get('ParentId')));
				commAccntsWithChildSet.add(String.valueOf(aggRes.get('ParentId')));
                
                if(parentRec.Rewards_Balance__c == null){
                    parentRec.Rewards_Balance__c = 0;
                } else {
                    parentRec.Lifetime_Rewards_Earned__c = parentRec.Rewards_Balance__c;
                }

                if(aggRes.get('totalAmount') != null)
                parentRec.Lifetime_Rewards_Earned__c = parentRec.Lifetime_Rewards_Earned__c +
                    ((Decimal) aggRes.get('totalAmount'));

                if(aggRes.get('totalSpent') != null)
                parentRec.Lifetime_Rewards_Spent__c =
                    ((Decimal) aggRes.get('totalSpent'));

                    System.debug('check Lifetime_Rewards_Earned__c---' + parentRec.Lifetime_Rewards_Earned__c );
                    System.debug('check Lifetime_Rewards_Spent__c---' + parentRec.Lifetime_Rewards_Spent__c );
                parentList.Add(parentRec);

            }*/

        }

        List <Account> commAccntsWithNoVirt = [SELECT Id, Rewards_Balance__c,
            Lifetime_Rewards_Earned__c, Lifetime_Rewards_Spent__c FROM Account
            WHERE Id IN: parentIDSet AND Id NOT IN :commAccntsWithChildSet
        ];
        
        For (Integer i = 0; i < commAccntsWithNoVirt.size(); i++) {
            
            commAccntsWithNoVirt[i].Lifetime_Rewards_Earned__c = commAccntsWithNoVirt[i].Rewards_Balance__c;
            commAccntsWithNoVirt[i].Lifetime_Rewards_Spent__c = 0.00;
            
        }
        
        if (commAccntsWithNoVirt.size() > 0) {
            
        	Update commAccntsWithNoVirt;
            
        }
        
        Update resultList;

    }

}