/*<!--
- @author  CAT FI Perficient
- @date    19 NOV 2020
- @group 
-
- @description
- This is used for CAT Card Promotional component's Apex controller
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 19 NOV 2020     CAT FI Perficient(Amit Behere)          Initial Creation 
-->*/
public with sharing class GC_CA_CatCardPromotionalController extends GC_CA_DomainLayer {
    
    //To get URL for Cat Card Promotional Component(for Revolving Card and Invoicing Card) 
    //from the meta data type on the basis of login user language
    @AuraEnabled
    public static CatCardPromotionalWrapper getCatCardPromotionalUrl(){
        List<GC_CA_GlobalSettings__mdt> gp_ca_globalSettinglst=new List<GC_CA_GlobalSettings__mdt>();
        Boolean isAccPresent=false;
        try {
            String currentLanguage=GC_Utility.currentUserLanguage;
            if(!String.isBlank(currentLanguage)){
                QueryEditor userActivityQuery = new QueryEditor('GC_CA_GlobalSettings__mdt', 'where Label=\''+currentLanguage+'\'');
                gp_ca_globalSettinglst = (List<GC_CA_GlobalSettings__mdt> ) userActivityQuery.ResultSet;
            }
            if(gp_ca_globalSettinglst.isEmpty()){
                System.debug('CAT Card Account Error: List is Empty');
            }
            
            Integer commercialAccountCount=0;
            commercialAccountCount=GC_Utility.getCommercialAccountCount();
            System.debug('commercialAccountCount: '+commercialAccountCount);
            if(commercialAccountCount>0){
                isAccPresent=true;
            }
            return new CatCardPromotionalWrapper(gp_ca_globalSettinglst,isAccPresent);
            
        } catch(Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            throw new AuraHandledException(e.getMessage());        
        }
    }
    //Wrapper class
    public class CatCardPromotionalWrapper{
        @AuraEnabled
        public List<GC_CA_GlobalSettings__mdt> urlLinkData;
        @AuraEnabled
        public Boolean isCatCardLink;
        
        public CatCardPromotionalWrapper( List<GC_CA_GlobalSettings__mdt> urlLinkData,Boolean isCatCardLink){
            this.urlLinkData=urlLinkData;
            this.isCatCardLink=isCatCardLink;
        }
        
    }
    
    @AuraEnabled(cacheable=true)
    public static boolean isGuestUser(){
        
        system.debug('Guest User = ' + gc_utility.isGuestUser() ); 
        return gc_utility.isGuestUser();
        
    }
    /** US:71151 Starts */
    @AuraEnabled
    public static Boolean getCatCardPromoView(){
        Boolean CatCardPromoNewView=false;
        string currentusercountry = GC_Utility.currentUser.Portal_Country__c;
        try{
            TA_Country__c countryList=[Select Id,Name,CatCardPromoPageNewView__c,Country_Code__c from TA_Country__c where Country_Code__c =: currentusercountry with User_Mode] ;
            if(countryList!= null)
            {
                CatCardPromoNewView = countryList.CatCardPromoPageNewView__c;
            }
            return CatCardPromoNewView;
        }
        catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'catcardpromoError','');
            throw e;
        }
        
    }
    
    /** US:71151 Ends */
    
}