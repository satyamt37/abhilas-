/*
*********************************************************
Apex Class Name    : GC_OCA_GenericChoice
Created Date       : May 27, 2025
@description       : Used for Choice Collections in Paper App and other flows
@author            : Karl Houseknecht
Modification Log:
Ver   Date         Author                               Modification
1.0   05-27-2025   Karl Houseknecht                     Initial Version
*********************************************************
*/
public class GC_OCA_GenericChoice {
	@AuraEnabled
    public string label;
    
    @AuraEnabled
    public string value;
    
    public GC_OCA_GenericChoice(string label, string value){
        this.label = label;
        this.value = value;
    }
}