public with sharing class TA_MQA_DealerLogoController {
    @AuraEnabled public static String getDealerLogo() {
        //fetching document
        return TA_Cls_GenericUtility.getDealerImage();
    }
}