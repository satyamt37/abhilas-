/**(LEX_PL_DetailController backup (3/10/2020)
* @author  dbacher, salesforce.com
* @date    9/7/18
* @group   
*
* @description
* Summary:      Conversion of PL_DetailController
* Test Class:   LEX_PL_DetailControllerTest
*
* @changes
* -----------------------------------------------------------------------------
* Date         Developer           Description
* -----------------------------------------------------------------------------
* 9/7/18      dbacher              US541
* 9/14/18     Saravs2              Changed the code line 22 as PL_OAPageURL__c + PL_OARedirectPage__c
* 5/24/19	  fusteeb			   ALM2519 - ReFactor so Authorize functionality can work
* 6/21/19	  fusteeb			   ALM2232 - single-machine solution for passcode
* 8/1/19      Chetts1 			   ALM2625 - Break fix for serial num substring
* 8/9/19      Chetts1			   ALM2634 - BFX - MMT - Serial Number and Auth Token handling
* 8/14/19	  fusteeb			   ALM2563 - Separate Tamper and Start mode buttons 
* 12/10/19    fusteeb			   ALM - User-accessible convert to managed selection button
* 1/20/20	  fusteeb			   ALM2548 - Schedule future commands
* 12/12/20    fusteeb              ALM2991 - Issue Shoulder Tap
*/

public with sharing class LEX_PL_DetailController {
    
    /**
     * Return the current users access level to the PL Visualforce page. This will determine what options they see on the Lightning Detail page
     */
    @AuraEnabled
    public static String getUserVLAccess(){
        return PL_Utility.getUserVLAccess();
    }
    
    /**
     * Update the status of the given asset.
     */
    @AuraEnabled
    public static void updateStatus(Asset__c asset) {
        system.debug('ASSET IS: ' + asset);    
		PL_Utility.updateAssetStatus(null, asset);
	}
    
    /**
     * Retrieve the passcode for the given asset.
     */
    @AuraEnabled
    public static void retrievePasscode(Asset__c asst) {
        system.debug('ASSET IS: ' + asst);  
        PL_Utility.retrievePasscode(null, asst);
    }
    
    /**
     * Issue Wake Up command for the given asset.
     */
    @AuraEnabled
    public static GC_Utility.DetailedResponse issueShoulderTap(Asset__c asst) {
        System.debug('Asset incoming to ST apxc: ' + asst);
        return PL_Utility.issueShoulderTap(null, asst);
    }  

	@AuraEnabled
    public static Map<Id, GC_Utility.DetailedResponse> cancelSchedules(Map<Id, Managed_Asset_Command__c> macsToCancel) {
        return PL_Utility.cancelSchedules(macsToCancel);             
    }
   
    /**
     * Issue a tamper or start command for the given asset, tamper level/start mode, and schedule date.
     */
    @AuraEnabled
    public static GC_Utility.DetailedResponse issueTamperCmd(Asset__c asst, String plTamperLevel, Datetime scheduleDate){
        return PL_Utility.issueTamperCmd(null, asst, plTamperLevel, scheduleDate);    
    }
    
    /**
     * Issue a start command for the given asset, start mode, and schedule date.
     */
    @AuraEnabled
    public static GC_Utility.DetailedResponse issueStartCmd(Asset__c asst, String plStartMode, Datetime scheduleDate){
        return PL_Utility.issueStartCmd(null, asst, plStartMode, scheduleDate);
    }
        
    @AuraEnabled
    public static void selectCheckbox(Asset__c asst){
		//System.debug('asst ID is: ' + asst.Id);       
        List<Asset__c> asstList = [SELECT Id, Convert_to_Managed__c FROM Asset__c WHERE id =: asst.Id WITH SECURITY_ENFORCED LIMIT 1];
        if(asstList == null || asstList.size() < 0 ){
            System.debug('No asset to work on for: ' + asst.Id);
            return;
        }
        Asset__c asstToUpdate = asstList[0];
		//System.debug('Initial value for ' + asst.Id + ' is ' + asst.Convert_to_Managed__c);
        if(asstToUpdate.Convert_to_Managed__c){
            // need to uncheck first
            asstToUpdate.Convert_to_Managed__c = FALSE;
            if(Schema.sObjectType.Asset__c.isUpdateable()) Database.update(asstToUpdate, true, AccessLevel.USER_MODE);
        }
        
        // always check true and save
        asstToUpdate.Convert_to_Managed__c = TRUE;
        if(Schema.sObjectType.Asset__c.isUpdateable()) Database.update(asstToUpdate, true, AccessLevel.USER_MODE);
        return;
    }      
}