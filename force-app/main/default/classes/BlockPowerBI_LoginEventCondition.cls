/************************************************************************************
 * Author: Haseeb Ahmed
 * Date: 12/10/2023
 * Summary: Custom Apex Controller for the login event transactions, when the application is of certain type and user is not part of the authorized public group
 * Test: BlockPowerBI_LoginEventCondition_Test
 * @changes
 * -----------------------------------------------------------------------------
 * Date             Developer           Description
 * -----------------------------------------------------------------------------
 * 12/10/2023      Haseeb Ahmed    		Initial Version
 ************************************************************************************/
public with sharing class BlockPowerBI_LoginEventCondition implements TxnSecurity.EventCondition {
    
    public boolean evaluate(SObject event) {
        switch on event{
            when LoginEvent loginEvent {
                return evaluate(loginEvent);
            }
            when null {
                return false;   
            }
            when else{
                return false;
            }
        }
    }
    private boolean evaluate(LoginEvent loginEvent) {
        Set<String> applicationTypes = new Set<String>(System.Label.LoginEvt_Applications.split(','));
        if (applicationTypes.contains(loginEvent.Application)){
            // The policy is triggered when the user is not part of public group
            String authorizedGroupName = System.Label.LoginEvt_Grp_Name;
            List<GroupMember> authorizedGroupMem = [SELECT Id, Group.name, UserOrGroupId FROM GroupMember where Group.developername =: authorizedGroupName AND
                                                    UserorGroupId =: loginEvent.UserId WITH USER_MODE];
            if(authorizedGroupMem.isEmpty()){
                return true;
            }
        }
        return false; 
    }
}