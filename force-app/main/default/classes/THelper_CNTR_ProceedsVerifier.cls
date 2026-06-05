/*
    Class added during Contract trigger modernization.
    Replaces Old ProceedsVerifier class.
    Logic is unchanged, but is fit into the new framework
    -Thomas McCoy 
*/

/*
 * verifyProceeds()
 * @param: Map<Id, Contract_c__c> oldConMap - the trigger.oldMap to compare
 * @param: List<Contract_c__c> newConList - the trigger.new list to validate/update 
 *
 * Per INC1271397 - replace two process builders that timed out after a certain number of records
 * Process Builder - "Contract Proceeds Review Update" - If any of the fields we're interested in 
 *                  have been updated then set today as the last reviewed date, unless it's a 
 *                  system account that's doing the updating. Then don't set today.
 * Process Builder - "Contract Proceeds Collateral Value Update" - Set the collateral value or the
 *                  net proceeds value based on the net proceeds method on the contract. 
 */
public with sharing class THelper_CNTR_ProceedsVerifier implements TriggerAction.BeforeUpdate {
    public void beforeUpdate(List<Contract_c__c> newList, List<Contract_c__c> oldList) 
    {
        System.debug('Contract Trigger Modernization -- THelper_CNTR_ProceedsVerifier');

        // List for non recursion records to still run for trigger. 
        List<Contract_c__c> nonRecList = new List<Contract_c__c>();

        // Recursion prevention (a little inefficient, but consistent between classes)
        for (Contract_c__c c : newList) {
            if(TriggerBase.idToNumberOfTimesSeenBeforeUpdate.get(c.id) != 1) {
                System.debug('THelper_CNTR_ProceedsVerifier Recursion Record ' + c.id);
            } else {
                nonRecList.add(c);
            }
        }

        if(nonRecList.isEmpty()) return;

        List<Contract_c__c> newContracts = THelper_CNTR_Utilities.ignoreNewCvaContracts(nonRecList);

        Map<ID, Contract_c__c> oldMap = new Map<ID, Contract_c__c>(oldList);
        Map<ID, Contract_c__c> oldContractsById = THelper_CNTR_Utilities.ignoreOldCvaContracts(oldMap);

        verifyProceeds(newContracts, oldContractsById);
    }
    
    @TestVisible
    private static void verifyProceeds(
        List<Contract_c__c> newList,
        Map<ID, Contract_c__c> oldMap
    ) {
        Contract_c__c oldCon;
        Boolean hasNewReviewedDate;
        Id thisUserId = UserInfo.getUserId();
        List<User> systemUsrList = [
            SELECT Id
            FROM User
            WHERE firstName='Caterpillar'
            OR lastName='EIS Account'
            WITH User_mode
        ];

        // https://salesforce.stackexchange.com/a/8911/61994
        Set<Id> systemUsrSet = (new Map<Id, User>(systemUsrList)).keySet(); 
        
        for (Contract_c__c cont : newList) {
            hasNewReviewedDate = false;
            // replace "Proceeds Review Update"
            // if any of these fields have a new value, then set today as the last reviewed
            oldCon = oldMap.get(cont.Id);

            hasNewReviewedDate = oldCon.Loss_Expectation__c != cont.Loss_Expectation__c
                ? TRUE
                : hasNewReviewedDate;
            hasNewReviewedDate = oldCon.Net_Proceeds_Method__c != cont.Net_Proceeds_Method__c
                ? TRUE
                : hasNewReviewedDate;
            hasNewReviewedDate = oldCon.Net_Proceeds_Value__c != cont.Net_Proceeds_Value__c
                ? TRUE
                : hasNewReviewedDate;
            hasNewReviewedDate = oldCon.Collateral_Value__c != cont.Collateral_Value__c
                ? TRUE
                : hasNewReviewedDate;
            hasNewReviewedDate = oldCon.Additional_Collateral__c != cont.Additional_Collateral__c
                ? TRUE
                : hasNewReviewedDate;
            hasNewReviewedDate = oldCon.Total_Net_Proceeds__c != cont.Total_Net_Proceeds__c
                ? TRUE
                : hasNewReviewedDate;
            hasNewReviewedDate = oldCon.Dealer_Risk_Sharing_Percent__c != cont.Dealer_Risk_Sharing_Percent__c
                ? TRUE
                : hasNewReviewedDate;
            hasNewReviewedDate = oldCon.Include_Risk_Sharing__c != cont.Include_Risk_Sharing__c
                ? TRUE
                : hasNewReviewedDate;
            hasNewReviewedDate = oldCon.Comments__c != cont.Comments__c
                ? TRUE
                : hasNewReviewedDate;

            // as long as it's not a system account doing the reviewing setting.
            if (hasNewReviewedDate && !systemUsrSet.contains(thisUserId)) {
                cont.Proceeds_Last_Reviewed_By__c = thisUserId;
                cont.Proceeds_Last_Reviewed_Date__c = System.today();
            }            
            
            // replace "Proceeds Collateral Value Update"
            switch on cont.Net_Proceeds_Method__c {
                when 'NPV or FCF', 'Public Debt Value', 'Other' {
                    cont.Collateral_Value__c = 0;
                    break;
                }
                when 'Collateral Value' {
                    cont.Net_Proceeds_Value__c = 0;
                    break;
                }
                when else {
                    break;
                }
            }
        }
        // trigger.before means no need for explicit update(); We'll update using the trigger.
    }
}