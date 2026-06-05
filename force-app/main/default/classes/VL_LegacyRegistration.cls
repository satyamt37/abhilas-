public class VL_LegacyRegistration {
    public static Asset__c registerLegacy(asset__c asst, id recordType){
        asst.Current_Start_Mode__c = 'NormalOperation';
        asst.RecordTypeId = recordType;
        
        if(asst.SIM_Number__c.startsWith('L')){
                asst.Module_Type__c = 'PL-LRC';
        }   
        else if (asst.SIM_Number__c.startsWith('C')){
            asst.Module_Type__c = 'PL-China';
        }
        else{
            asst.Module_Type__c = 'PL-TZ';
        }
                        
        //Get the program type
        string progValue = '';
    	VL_CountrySettings__c vlSettings = VL_CountrySettings__c.getInstance(VL_Utility.getCountryCode(asst.SOURCE__c));
    	progValue = vlSettings.Program_Type__c;
        
        //Convert contract type to uppercase
        string Contract_Type;
        if(asst.Contract_Number__r.Contract_Type__c != NULL){
            Contract_Type = asst.Contract_Number__r.Contract_Type__c.toUpperCase();
        }
        
        //If contract desc contains 'RPO' and Program type matches dealer type, set control flag to Dealer
        system.debug('Program type is: ' + asst.Contract_Number__r.Program_Type__c);
        if(asst.Contract_Number__r.Contract_Type__c != null && asst.Contract_Number__r.Program_Type__c !=null
            && Contract_Type.contains('RPO') && asst.Contract_Number__r.Program_Type__c.startsWith(progValue))             
        {  
            asst.Control_Flag__c = 'Dealer';                
        }
        else{
            asst.Control_Flag__c = 'CCFL';
        }
            
        return asst;
    }
}