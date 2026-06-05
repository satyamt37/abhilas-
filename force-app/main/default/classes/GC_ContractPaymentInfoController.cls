/*
<!--
- @author  CAT FI Perficient
- @date    3/18/2022
- @group 
-
- @description
- This Apex class retrieves records in GC_WireInstruction_Mapping__mdt custom metadata
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 3/18/2022     CAT FI Perficient          Initial Creation 

- 05/13/2024    CAT FI Perficient         Payment Options page condition check
-->
*/
public with sharing class GC_ContractPaymentInfoController extends GC_CA_DomainLayer {

    private static final String EN_US = 'en_US';

    @AuraEnabled
    public static List<PaymentInfoWrapper> getPaymentInstructions(String contractId, String pageRef){ // Calling page Name
        try {
            List<PaymentInfoWrapper> finalInstructions = new List<PaymentInfoWrapper>();
            //String locale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey;
            User user = [SELECT LanguageLocaleKey,Portal_Country__c FROM User WHERE Id = :UserInfo.getUserId()];
            list<sObject> accCheck = AccessControllUtil.AccessCheck(contractId);       
            List<Contract_c__c> lstContract = new List<Contract_c__c>();

            if(accCheck.size() > 0){
                String queryFields = 'Product_Name__c, SHARING_CPF__c, SHARING_CMF__c,SOURCE__c, Country_Code__c, Payment_Method__c, Masked_Bank_Account_Number__c, Direct_Debit__c, currencyIsoCode ';
                QueryEditor queryAccResult = new QueryEditor('Contract_c__c', 'where Id=\'' + accCheck[0].Id + '\' WITH USER_MODE', 'Select ', queryFields);
                    lstContract = (List < Contract_c__c > ) queryAccResult.ResultSet;
            }
            System.debug('lstContract: '+lstContract);
            List < GC_WireInstruction_Mapping__mdt > paymentInstructionList = new List < GC_WireInstruction_Mapping__mdt > ();
            QueryEditor queryResult = new QueryEditor('GC_WireInstruction_Mapping__mdt', 'WHERE Parent_Page_Reference__c=\''
                                                    + pageRef + '\''); // where country = logged in user's country and locale = logged in user's and page refrence is whatever passed in the parameter
            paymentInstructionList = (List < GC_WireInstruction_Mapping__mdt > ) queryResult.ResultSet;
            List < GC_WireInstruction_Mapping__mdt > finalPaymentInstructionList = new List < GC_WireInstruction_Mapping__mdt > ();
            for(GC_WireInstruction_Mapping__mdt wireInstruction: paymentInstructionList){
            if (wireInstruction.Parent_Page_Reference__c.equals('Payment Option')) {
                //Change for US 49230 starts
                if(wireInstruction.Contract_Source_DB__c !=null){
                    if(user.LanguageLocaleKey.equalsIgnoreCase(wireInstruction.Language__c) 
                        &&  lstContract[0].Country_Code__c.equalsIgnoreCase(wireInstruction.Country_Name__c) 
                            && lstContract[0].SOURCE__c !=null 
                                && lstContract[0].SOURCE__c.equalsIgnoreCase(wireInstruction.Contract_Source_DB__c) ){
                                    if (wireInstruction.Currecy__c == null){
                                        finalPaymentInstructionList.add(wireInstruction);
                                    } else if (wireInstruction.Currecy__c  == lstContract[0].currencyIsoCode){
                                        finalPaymentInstructionList.add(wireInstruction);
                                    }                             
                                }
                } //Change for US 49230 ends
                else if (user.LanguageLocaleKey.equalsIgnoreCase(wireInstruction.Language__c) && user.Portal_Country__c.equalsIgnoreCase(wireInstruction.Country_Name__c)) {
                  finalPaymentInstructionList.add(wireInstruction);
    }} 
            else if (user.LanguageLocaleKey == wireInstruction.Language__c) {
              finalPaymentInstructionList.add(wireInstruction);
}
            }
            if(finalPaymentInstructionList.isEmpty()){
                for(GC_WireInstruction_Mapping__mdt wireInstrution: paymentInstructionList){
                    if(wireInstrution.Language__c == EN_US){
                        finalPaymentInstructionList.add(wireInstrution);
                    }
                }
            }
            
            System.debug('finalPaymentInstructionList: '+finalPaymentInstructionList);
            
            Map<String,GC_WireInstruction_Mapping__mdt> CMFMap = new Map<String,GC_WireInstruction_Mapping__mdt>();
            Map<String,GC_WireInstruction_Mapping__mdt> CPFMap = new Map<String,GC_WireInstruction_Mapping__mdt>();
            Map<String,GC_WireInstruction_Mapping__mdt> paymentMap = new Map<String,GC_WireInstruction_Mapping__mdt>();
            Map<String,GC_WireInstruction_Mapping__mdt> productMap = new Map<String,GC_WireInstruction_Mapping__mdt>();
            Map<String,GC_WireInstruction_Mapping__mdt> leaseLoanMap = new Map<String,GC_WireInstruction_Mapping__mdt>();
            Map<String,GC_WireInstruction_Mapping__mdt> paymentOptionMap = new Map<String,GC_WireInstruction_Mapping__mdt>();
            Map<String,GC_WireInstruction_Mapping__mdt> genericInstructionsMap = new Map<String,GC_WireInstruction_Mapping__mdt>();
            
            if(!lstContract.isEmpty()){
                    
                for(GC_WireInstruction_Mapping__mdt obj: finalPaymentInstructionList){
                    if(obj.CPF__c && !String.isblank(obj.Payment_Method__c)){
                        CPFMap.put(obj.Payment_Method__c,obj);
                    }else if(obj.CMF__c && !String.isblank(obj.Payment_Method__c)){
                        CMFMap.put(obj.Payment_Method__c,obj);
                    }else if( !String.isblank(obj.Product_Name__c) && pageRef == 'Make a Payment'){
                        productMap.put(obj.Product_Name__c,obj);
                    }else if(obj.Parent_Page_Reference__c == 'Payment Option' && pageRef == 'Payment Option'){
                        paymentOptionMap.put(pageRef,obj);
                    }else if( obj.Contract_Type__c == 'Lease Loan' && pageRef == 'Make a Payment'){
                        leaseLoanMap.put(obj.Contract_Type__c,obj);
                    }else if(!String.isblank(obj.Payment_Method__c)){
                        paymentMap.put(obj.Payment_Method__c,obj);
                    }else{
                        genericInstructionsMap.put(obj.Country_Name__c,obj);
                    }
                }
            
                if(lstContract[0].SHARING_CMF__c == true && !CMFMap.isEmpty()){
                    if(CMFMap.containsKey(lstContract[0].Payment_Method__c)){
                        PaymentInfoWrapper tempObj = new PaymentInfoWrapper(CMFMap.get(lstContract[0].Payment_Method__c));
                        finalInstructions.add(tempObj);
                    }else{
                        PaymentInfoWrapper tempObj = new PaymentInfoWrapper(CMFMap.get('Other'));
                        finalInstructions.add(tempObj);
                    }
                }else if(lstContract[0].SHARING_CPF__c == true && !CPFMap.isEmpty()){
                    if(CPFMap.containsKey(lstContract[0].Payment_Method__c)){
                        PaymentInfoWrapper tempObj = new PaymentInfoWrapper(CPFMap.get(lstContract[0].Payment_Method__c));
                        finalInstructions.add(tempObj);
                    }else {
                        PaymentInfoWrapper tempObj = new PaymentInfoWrapper(CPFMap.get('Other'));
                        finalInstructions.add(tempObj);
                    }
                }else if(!paymentOptionMap.isEmpty() && pageRef == 'Payment Option'){
                    String bankAccountNumber = '';
                    if(lstContract[0].Direct_Debit__c == true){
                     bankAccountNumber = lstContract[0].Masked_Bank_Account_Number__c;
                     }
                    PaymentInfoWrapper tempObj = new PaymentInfoWrapper(paymentOptionMap.get(pageRef),bankAccountNumber);
                    finalInstructions.add(tempObj);                   
                }else if(!leaseLoanMap.isEmpty() && pageRef == 'Make a Payment' ){
                    PaymentInfoWrapper tempObj = new PaymentInfoWrapper(leaseLoanMap.get('Lease Loan'));
                    finalInstructions.add(tempObj);
                }else if(!genericInstructionsMap.isEmpty() && pageRef == 'Make a Payment' ){
                    for(String countryCode: genericInstructionsMap.keyset()){
                        PaymentInfoWrapper tempObj = new PaymentInfoWrapper(genericInstructionsMap.get(countryCode));
                        finalInstructions.add(tempObj);
                    }
                }else if(!genericInstructionsMap.isEmpty() && pageRef == 'Invoice' ){
                    for(String countryCode: genericInstructionsMap.keyset()){
                        PaymentInfoWrapper tempObj = new PaymentInfoWrapper(genericInstructionsMap.get(countryCode));
                        finalInstructions.add(tempObj);
                    }
                }else if(!String.isblank(lstContract[0].Product_Name__c) && pageRef == 'Make a Payment'){
                    if(productMap.containsKey(lstContract[0].Product_Name__c)){
                        PaymentInfoWrapper tempObj = new PaymentInfoWrapper(productMap.get(lstContract[0].Product_Name__c));
                        finalInstructions.add(tempObj);
                    }
                }else if(!String.isblank(lstContract[0].Payment_Method__c) && !paymentMap.isEmpty()){
                    if(paymentMap.containsKey(lstContract[0].Payment_Method__c)){
                        PaymentInfoWrapper tempObj = new PaymentInfoWrapper(paymentMap.get(lstContract[0].Payment_Method__c));
                        finalInstructions.add(tempObj);
                    }
                }
            }
            if(finalInstructions.size() == 0){
                String notAvailable = system.Label.GC_Wire_Not_Available;
                PaymentInfoWrapper tempObj = new PaymentInfoWrapper(notAvailable);
                finalInstructions.add(tempObj);
                return finalInstructions;
            }
            System.debug('finalInstructionsreturned: '+finalInstructions);
            return finalInstructions;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    public class PaymentInfoWrapper {
        @AuraEnabled
        public String wireInstructions;
        @AuraEnabled public String bankAccountNumber;
        public String notAvailable;
        @AuraEnabled public Boolean paymentStatusIndicator = false;
        @AuraEnabled public Boolean directPayIndicator = false;


        public PaymentInfoWrapper(String instructions){
            this.wireInstructions = instructions;
        }

        public PaymentInfoWrapper(GC_WireInstruction_Mapping__mdt obj){
            this.wireInstructions = obj?.Payment_Instructions__c;
            this.paymentStatusIndicator = obj?.Payment_Status_Indicator__c;
            this.directPayIndicator = obj?.Direct_Pay_Indicator__c;
        }

        public PaymentInfoWrapper(GC_WireInstruction_Mapping__mdt obj, String bankAccountNumber){
            this(obj);
            this.bankAccountNumber = bankAccountNumber;
        }

   
    }
}