/*<!--
- @author  CAT FI Perficient
- @date    25 feb 2020
- @group 
-
- @description
- This is used for Contracts Promotional component's Apex controller
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 25 feb 2020     CAT FI Perficient(Amol)          Initial Creation 
-->*/
public class GC_CA_ContractPromotionalController extends GC_CA_DomainLayer{
    //To get URL for Contract Promotional 
    //from the meta data type on the basis of login user language
    @AuraEnabled
    public static ContractPromotionalWrapper getContractPromotionalUrl(){
        List<GC_CA_GlobalSettings__mdt> contractsPromoUrlList=new List<GC_CA_GlobalSettings__mdt>();
        Boolean isAccPresent=false;
        try {
            String currentLanguage=GC_Utility.currentUserLanguage;
            if(!String.isBlank(currentLanguage)){
                QueryEditor userActivityQuery = new QueryEditor('GC_CA_GlobalSettings__mdt', 'where Label=\''+currentLanguage+'\'');
                contractsPromoUrlList = (List<GC_CA_GlobalSettings__mdt> ) userActivityQuery.ResultSet;
            }
            if(contractsPromoUrlList.isEmpty()){
                System.debug(' List is Empty');
            }
               
            Integer retailAccountCount=0;
            retailAccountCount=GC_Utility.getRetailAccountCount();
            System.debug('RetailAccountCount: '+retailAccountCount);
            if(retailAccountCount>0){
                isAccPresent=true;
            }
            return new ContractPromotionalWrapper(contractsPromoUrlList,isAccPresent);
            
        } catch(Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            throw new AuraHandledException(e.getMessage());        
        }
    }
    //Wrapper class
    public class ContractPromotionalWrapper{
        @AuraEnabled
        public List<GC_CA_GlobalSettings__mdt> urlLinkData;
        @AuraEnabled
        public Boolean isContractLink;
        
        public ContractPromotionalWrapper( List<GC_CA_GlobalSettings__mdt> urlLinkData,Boolean isContractLink){
            this.urlLinkData=urlLinkData;
            this.isContractLink=isContractLink;
        }
        
    }
}