/*<!--
- @author  CAT FI Perficient
- @date    21 JAN 2021
- @group 
-
- @description
- This is used for Summary  Side Bar Menu Controller
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 21 JAN 2021     CAT FI Perficient(Amit Behere)          Initial Creation 
-->*/
public class GC_CA_SummarySideBarMenuController extends GC_CA_DomainLayer {
    
    @AuraEnabled
    public static List < MenuListWrapper > getSummarySideBarMenu() {
        boolean isCatCardEnable;
        List < Account > linkAccount = new List < Account > ();
        try {
            
            List < MenuListWrapper > finalMenuList = new List < MenuListWrapper > ();
            String currentLocale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey;
            isCatCardEnable = GC_CA_LinkCatCardController.showHideCatCardMenu();
            linkAccount = GC_CA_List_CatCardController.executeAccountQuery();
            Integer commercialAccountCount = 0;
            commercialAccountCount = linkAccount.size(); // Checks if the logged in user has catcard linked.
            String countryCode = GC_Utility.getCountryCode(currentLocale);
            TA_Country__c settings = GC_CA_Utility.getCountrySettings(countryCode);
            boolean isCatCreditsIntl =  settings.GC_CP_CatCredits_Intl__c;
            boolean isRewardsVisible;
            if(isCatCreditsIntl){
                isRewardsVisible = GC_CP_LinkCatCreditsController.getRewardsTabVisibility();
                isCatCreditsIntl = GC_CP_LinkCatCreditsController.getCatCreditVisibility();
                //isCatCreditsIntl = GC_CP_LinkCatCreditsController.getCatCreditIntlVisibility();
            }
            MenuListWrapper menu_one = new MenuListWrapper('', 'gc-ca-contractsummary', 'GC_CA_ContractSummary');
            //TA_Country__c.Enable_Account_Summary__c            
            
            if(settings.Enable_Account_Summary__c ){
                finalMenuList.add(menu_one);
            } 
            if (settings.GC_RR_Enable_Rewards_Menu__c && isRewardsVisible) {
                MenuListWrapper menu_three = new MenuListWrapper('', 'gc-RR-Summary', 'GC_RR_RewardsReimaginedSummary');
                finalMenuList.add(menu_three);
            }
            if (isCatCardEnable && (settings.CatCardPromoPageNewView__c || (commercialAccountCount != null && commercialAccountCount > 0))) {// 71180
                    MenuListWrapper menu_two = new MenuListWrapper('RR', 'gc-ca-ccasummarylist', 'GC_CA_CCASummaryList');
                    finalMenuList.add(menu_two);
                // TODO (sean): Revisit this logic 
               /* if (settings.GC_RR_Enable_Rewards_Menu__c) {
                    MenuListWrapper menu_three = new MenuListWrapper('', 'gc-RR-Summary', 'GC_RR_RewardsReimaginedSummary');
                    finalMenuList.add(menu_three);
                }*/
            } 
           
            if (settings.GC_CVA_AccountSummary__c && GC_Utility.isCustomerPortalUser()) {
                MenuListWrapper menu_four = new MenuListWrapper('PR', 'gc-cva-accountsummary', 'GC_CVA_Account_Summary_Main');
                finalMenuList.add(menu_four);
           }
            if (settings.GC_Insurance_Enable__c && GC_Utility.isCustomerPortalUser()) {
               // MenuListWrapper menu_four = new MenuListWrapper('PR', 'gc-insurance', '');
                MenuListWrapper menu_four = new MenuListWrapper('PR', 'gc-insurance', 'GC_Insurance');
                finalMenuList.add(menu_four);
            }
            // Cat Credit Summary menu item visibility
            if(isCatCreditsIntl){
                finalMenuList.add(new MenuListWrapper('CC', 'gc-cp-catcreditssummary', 'GC_CP_CatCreditsSummary'));
            }
            
            return finalMenuList;
        } catch (Exception e) {
            logError(e, 'getSummarySideBarMenus', '');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    //Wrapper Class to Create menu List
    public class MenuListWrapper {
        @AuraEnabled
        public String menuLabel; //menu label name
        @AuraEnabled
        public String pageRedirect; //Page redirect, page name
        @AuraEnabled
        public String menuApiName; //custom Label Api Name
        
        public MenuListWrapper(String menuLabel, String pageRedirect, String menuApiName) {
            this.menuLabel = menuLabel;
            this.pageRedirect = pageRedirect;
            this.menuApiName = menuApiName;
        }
    }
}