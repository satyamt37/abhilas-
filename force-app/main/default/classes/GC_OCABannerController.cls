/*<!--
- @author  CAT FI Perficient
- @date    06 APRIL 2022
- @group 
-
- @description
- This class is used for gc_OCA_Banner lwc component
- @log
- =======================================================================================
- Date            Developer                             Description       
- =======================================================================================
- 08 FEB 2022     CAT FI Perficient(Pratyu)             Initial Creation 
-->*/
public class GC_OCABannerController {
    @AuraEnabled
    public static Boolean initialLoad(){
        Integer commercialAccCount = GC_Utility.getCommercialAccountCount();
        return (!(commercialAccCount > 0) && (UserInfo.getLocale() == 'en_US' || UserInfo.getLocale() == 'en_CA' || UserInfo.getLocale() == 'fr_CA'));
    }
}