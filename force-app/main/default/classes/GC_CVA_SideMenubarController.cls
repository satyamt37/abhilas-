public class GC_CVA_SideMenubarController extends GC_CA_DomainLayer {
    
    @AuraEnabled
    public static List < MenuListWrapper > getcvasidemenu() {
        //boolean isCatCardEnable;
       // List < Account > linkAccount = new List < Account > ();
        try {
            
            List < MenuListWrapper > finalMenuList = new List < MenuListWrapper > ();
            String currentLocale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey;
            //isCatCardEnable = GC_CA_LinkCatCardController.showHideCatCardMenu();
            //linkAccount = GC_CA_List_CatCardController.executeAccountQuery();
           // Integer commercialAccountCount = 0;
            //commercialAccountCount = linkAccount.size(); // Checks if the logged in user has catcard linked.
            String countryCode = GC_Utility.getCountryCode(currentLocale);
            TA_Country__c settings = GC_CA_Utility.getCountrySettings(countryCode);
            
            if (settings.Enable_CVA_View_Button__c) {
                MenuListWrapper menu_one = new MenuListWrapper('', 'gc-cva-summary', 'gc-cva-summary');
                finalMenuList.add(menu_one);
            }

            if (settings.Enable_CVA_Fulfillments_Button__c) {
                MenuListWrapper menu_two = new MenuListWrapper('', 'gc-cva-fulfillment', 'gc-cva-fulfillment');
                finalMenuList.add(menu_two);
            }

            if (settings.Enable_CVA_Machine_Button__c) {
                MenuListWrapper menu_three = new MenuListWrapper('', 'gc-cva-machine-information', 'gc-cva-machine-information');
                finalMenuList.add(menu_three);
            }

            if (settings.Enable_CVA_Contacts_Button__c) {
                MenuListWrapper menu_four = new MenuListWrapper('', 'gc-cva-manage-contacts', 'gc-cva-manage-contacts');
                finalMenuList.add(menu_four);
            }
            //Added for US 71005 & 71006
            //Code Starts Here
            
			if (settings.Enable_CVA_Payment_Due_Button__c) {
                MenuListWrapper menu_five = new MenuListWrapper('', 'gc-cva-payment-due', 'gc-cva-payment-due');
                finalMenuList.add(menu_five);
            }
			if (settings.Enable_CVA_Payment_History_Button__c) {
                MenuListWrapper menu_six = new MenuListWrapper('', 'gc-cva-payment-history', 'gc-cva-payment-history');
                finalMenuList.add(menu_six);
            }
			
            return finalMenuList;
        } catch (Exception e) {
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