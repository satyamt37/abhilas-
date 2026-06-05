/**==============================================================================================
* @name: INS_ValidationResultWrapper
* @author: Toluwani Aina-Badejo
* @date: 30th April 2025
* @description: Wrapper class to store detailed validation results for a specific SObject record.
*
* Date  Modified   Modified By            Description of the update
  30 Apr 2025      Toluwani Aina-Badejo   Created
=================================================================================================*/

public with sharing class INS_ValidationResultWrapper {
    
    @AuraEnabled public Id recordId { get; set; }
    @AuraEnabled public List<String> missingRequiredFields { get; set; }
    @AuraEnabled public String missingRequiredFieldsString { get; set; }
    @AuraEnabled public Boolean isValid { get; set; }
    
    /**
* @description Default constructor to initialize the lists.
*/
    public INS_ValidationResultWrapper() {
        this.missingRequiredFields = new List<String>();
    }
    
    /**
* @description  Generates a comma-separated string from the list of missing required fields.
*/  
    public void generateMissingRequiredFieldsString() {
        if (!INS_Utils.isEmpty(missingRequiredFields)) {
            missingRequiredFieldsString = String.join(this.missingRequiredFields, ', ');
        } else {
            missingRequiredFieldsString = '';
        }
    } // End of generateMissingRequiredFieldsString method  
}