/*<!--
- @author  CAT FI Perficient
- @date    08 FEB 2022
- @group 
-
- @description
- This class is used for gc_carousel lwc component
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 08 FEB 2022     CAT FI Perficient(Pratyu)     Initial Creation 
-->*/
public with sharing class GC_CarouselController extends GC_CA_DomainLayer{
    static final String CAT_CARD_CAROUSEL = 'CatCard';
    
    @AuraEnabled
    public static List<GC_Carousel_Setting__mdt> getCarouselSetting(String location){
        try{
            //get current user country
            String country = GC_Utility.getCountry();
            
            //get current user language
            User user = [SELECT LanguageLocaleKey FROM User WHERE Id = :UserInfo.getUserId() WITH USER_MODE];
            
            //get Commercial Account Count to check cat card is linked or not
            Integer commercialAccCount = GC_Utility.getCommercialAccountCount();
            
            List<TA_Country__c> countryList;
            //get value from Display Carousel picklist
            countryList = [SELECT Id, Country_Code__c, Display_Carousel__c FROM TA_Country__c WHERE Country_Code__c =: country WITH USER_MODE];
            
            List<GC_Carousel_Setting__mdt> carouselFinalList = new List<GC_Carousel_Setting__mdt>();
            
            Set<String> configuredLocalSet = new Set<String>();
            if(countryList.isEmpty()){
                return carouselFinalList;
            }
            if(countryList[0].Display_Carousel__c != null){
                String[] carouselNames = (countryList[0].Display_Carousel__c).split(';');
                List<GC_Carousel_Setting__mdt> carouselList;
                carouselList = [SELECT Id,
                                       DeveloperName,
                                       Background_Image__c,
                                       Country__c,
                                       GC_Body__c,
                                       GC_Body_Tooltip__c,
                                       Card_Image__c, Order__c,
                                       Title__c, TextCSS__c,
                                       Button_CSS__c,
                                       Apply_Button__c,
                                       CatCard_Div__c,
                                       CatCard_Image_CSS__c,
                                       CatCard_Position__c,
                                       Learn_More_URL__c,
                                       HR_CSS__c,
                                       Title_Border_Style__c,
                                       Title_Div_CSS__c,
                                       Body_CSS__c,
                                       Text_class__c,
                                       Language__c,
                                       URL_Tab__c
                                    FROM GC_Carousel_Setting__mdt
                                    WHERE Active__c = TRUE AND Location__c = :location
                                    WITH USER_MODE
                                    ORDER BY Order__c ASC]; 

                for (String currentcarousel : carouselNames) {
                    for (GC_Carousel_Setting__mdt currentMtd : carouselList) {
                        if(currentMtd.DeveloperName.contains(currentcarousel)){
                        	configuredLocalSet.add(currentMtd.Language__c); 
                        }
                    }

                    String defaultUserLocal = 'en_US';
                    if(configuredLocalSet.contains(user.LanguageLocaleKey)){
                        defaultUserLocal = user.LanguageLocaleKey;
                    }

                    for (GC_Carousel_Setting__mdt currentMtd : carouselList) {
                        //checking values from Display Carousel picklist with metadata records and comparing language 
                        if((currentMtd.DeveloperName.startsWith(currentcarousel)) && (currentMtd.Language__c == defaultUserLocal)){
                            Boolean countryMatched = false;
                            if(currentMtd.Country__c == null){
                                countryMatched = true;
                            }else{
                                if(currentMtd.Country__c == countryList[0].Country_Code__c){
                                    countryMatched = true;
                                }
                            }

                            if(countryMatched){
                                //checking for cat card 
                                if(commercialAccCount > 0){
                                    if(!currentMtd.DeveloperName.contains(CAT_CARD_CAROUSEL)){
                                        carouselFinalList.add(currentMtd);
                                    }
                                }
                                else{
                                    carouselFinalList.add(currentMtd);
                                }
                            }
                        }
                    }
                }
            }	
            return carouselFinalList;
        } catch(Exception e){
            logError(e,'getCarouselSettingInfo','');
            throw new AuraHandledException(e.getMessage());
        }   
    }
}