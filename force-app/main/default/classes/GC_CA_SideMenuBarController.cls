/*<!--
- @author  CAT FI Perficient
- @date    10 DEC 2020
- @group 
-
- @description
- This is used for Side Bar Menu Controller
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 10 DEC 2020     CAT FI Perficient(Amit Behere)          Initial Creation 
-->*/
public with sharing class GC_CA_SideMenuBarController extends GC_CA_DomainLayer {
    public static final String QB = 'QB';
    public static final String GC_CA_Rewards_Label = 'GC_CA_Rewards';
    
    @AuraEnabled
    public static List < MenuListWrapper > getSideBarMenu(String accId) {
        try {
            
            List < MenuListWrapper > finalMenuList = new List < MenuListWrapper > ();
            String locale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey;
            
            List < Account > lstAccount = new List < Account > ();
            if (accId != null) {
                /*String queryFields = ' SIC_Code__c, Account_Ship_To_State_Province__c,Account_AR_State__c, GC_CA_ManagedAccount__c  ';
                QueryEditor queryAccResult = new QueryEditor('Account', 'where Id=\'' + accId + '\'', 'Select ', queryFields);
                lstAccount = (List < Account > ) queryAccResult.ResultSet;*/
                //52645 Added User Mode security
                Id sanitizedAccountId = String.escapeSingleQuotes(accId);
                lstAccount = [SELECT Id, SIC_Code__c, Account_Ship_To_State_Province__c, Account_AR_State__c, GC_CA_ManagedAccount__c  FROM Account WHERE Id =: sanitizedAccountId WITH USER_MODE];
            }
            
            
            // get the settings for the current country
            TA_Country__c settings = GC_CA_Utility.getCountrySettings(GC_Utility.getCountryCode(locale));
            
            // System.debug(settings.GC_CA_PaymentSideBarMenuOptions__c);
            List < GC_CA_PaymentSideBarMenu__mdt > paymentSideMenuList = new List < GC_CA_PaymentSideBarMenu__mdt > ();
            // QueryEditor queryResult = new QueryEditor('GC_CA_PaymentSideBarMenu__mdt', 'ORDER BY Sequence__c ASC');
            // paymentSideMenuList = (List < GC_CA_PaymentSideBarMenu__mdt > ) queryResult.ResultSet;
            paymentSideMenuList = [SELECT Id, API_Name__c, Side_Bar_Label__c, Parent_Page__c, Page_Reference__c, Sequence__c FROM GC_CA_PaymentSideBarMenu__mdt  WITH USER_MODE ORDER BY Sequence__c ASC];
            
            // System.debug('paymentSideMenuList>>' + paymentSideMenuList);
            
            if (!lstAccount.isEmpty()) {
                Boolean isInvoice = lstAccount[0].SIC_Code__c == GC_CA_DomainLayer.IBU || lstAccount[0].SIC_Code__c == GC_CA_DomainLayer.IBC ? true : false;
                Boolean isAccountQB=lstAccount[0].Account_Ship_To_State_Province__c==QB || lstAccount[0].Account_AR_State__c==QB ? true : false;
                Boolean isManagedAccount=lstAccount[0].GC_CA_ManagedAccount__c;
                for (GC_CA_PaymentSideBarMenu__mdt obj: paymentSideMenuList) {
                    if (GC_CA_Utility.isListContains(settings.GC_CA_PaymentSideBarMenuOptions__c, obj.API_Name__c, ';')) {
                        if((isAccountQB || isManagedAccount) && obj.Side_Bar_Label__c==GC_CA_Rewards_Label){
                            continue;
                        }
                        if (isInvoice && obj.Side_Bar_Label__c != GC_CA_DomainLayer.GC_CA_STATEMENTS && obj.Side_Bar_Label__c != GC_CA_DomainLayer.GC_CA_CATCARD_TAXINFO  && (obj.Parent_Page__c == GC_CA_DomainLayer.INVOICE_CARD_SUMMARY || obj.Parent_Page__c == GC_CA_DomainLayer.All)) {
                            
                            // System.debug('obj.Side_Bar_Label__c ' + obj.Side_Bar_Label__c);
                            MenuListWrapper tmpObj = new MenuListWrapper('', obj.Page_Reference__c, obj.Side_Bar_Label__c);
                            
                            finalMenuList.add(tmpObj);
                            
                        } else if (!isInvoice && obj.Side_Bar_Label__c != GC_CA_DomainLayer.GC_CA_INVOICE && (obj.Parent_Page__c == GC_CA_DomainLayer.STATEMENT_CARD_SUMMARY || obj.Parent_Page__c == GC_CA_DomainLayer.All)) {
                            
                            // System.debug('obj.Side_Bar_Label__c ' + obj.Side_Bar_Label__c);
                            MenuListWrapper tmpObj = new MenuListWrapper('', obj.Page_Reference__c, obj.Side_Bar_Label__c);
                            finalMenuList.add(tmpObj);
                            
                        }
                        
                    }
                }
            }
            return finalMenuList;
        } catch (Exception e) {
            // System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'getSideBarMenu', '');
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