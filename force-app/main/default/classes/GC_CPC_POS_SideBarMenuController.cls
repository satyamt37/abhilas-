/*<!--
- @author  CAT FI Perficient
- @date    10 DEC 2020
- @group 
-
- @description
- This is used for Point Of Sale (POS) Side Bar Menu Controller
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 01 OCT 2023     CAT FI Perficient (Sean Begna)          Initial Creation 
-->*/
public with sharing class GC_CPC_POS_SideBarMenuController extends GC_CA_DomainLayer {
    
    @AuraEnabled
    public static List<MenuWrapper> getSideBarMenu() {
        try {
            /*
            List<MenuWrapper> menuList = new List<MenuWrapper>();
            QueryEditor queryResult = new QueryEditor('GC_CPC_POS_SideBarMenu__mdt', 'ORDER BY Sequence__c ASC');
            List<GC_CPC_POS_SideBarMenu__mdt> posSideBarMenuList = (List<GC_CPC_POS_SideBarMenu__mdt>)queryResult.ResultSet;
            for (GC_CPC_POS_SideBarMenu__mdt menu : posSideBarMenuList) {
                menuList.add(new MenuWrapper(menu.Label, GC_Utility.getLabelTranslated(menu.Label, UserInfo.getLocale()), menu.Page_Reference__c));
            }
            return menuList;
        } catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'getSideBarMenu', '');
            throw new AuraHandledException(e.getMessage());
        }*/
        // Added by shankar.V 10/21 : techDebt
        list<GC_CPC_POS_SideBarMenu__mdt> posSideBarMenuList = [select Id,Label,PermissionSet_Api__c,Page_Reference__c from GC_CPC_POS_SideBarMenu__mdt WITH user_Mode];
        list<string> setPosPermName = new list<string>();
        for(GC_CPC_POS_SideBarMenu__mdt  sideBarMenuList : posSideBarMenuList){
            setPosPermName.add(sideBarMenuList.PermissionSet_Api__c);
        }
        List<String> permSetName = new List<String>();
        List< PermissionSetAssignment> ps = [SELECT Id,PermissionSet.Name,Assignee.Name from PermissionSetAssignment WHERE AssigneeId = : GC_Utility.currentUser.Id and PermissionSet.Name IN:setPosPermName ];
        for (PermissionSetAssignment p : ps) {
            permSetName.add(p.PermissionSet.name);
        }

        List<MenuWrapper> menuList = new List<MenuWrapper>();
        // commented by shankar.V 10/21 : techDebt
       /* QueryEditor queryResult = new QueryEditor('GC_CPC_POS_SideBarMenu__mdt', 'ORDER BY Sequence__c ASC');
        List<GC_CPC_POS_SideBarMenu__mdt> posSideBarMenuList = (List<GC_CPC_POS_SideBarMenu__mdt>)queryResult.ResultSet;*/

        for (GC_CPC_POS_SideBarMenu__mdt menu : posSideBarMenuList) {

            if(permsetName.contains(menu.PermissionSet_Api__c)){
                menuList.add(new MenuWrapper(menu.Label, GC_Utility.getLabelTranslated(menu.Label, UserInfo.getLocale()), menu.Page_Reference__c));
            }
            
        }
        return menuList;
        } catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'getSideBarMenu', '');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    public class MenuWrapper {
        @AuraEnabled
        public String menuApiName;
        @AuraEnabled
        public String menuLabel;
        @AuraEnabled
        public String pageRedirect;
        
        public MenuWrapper(String menuApiName, String menuLabel, String pageRedirect) {
            this.menuApiName = menuApiName;
            this.menuLabel = menuLabel;
            this.pageRedirect = pageRedirect;
        }
    }
}