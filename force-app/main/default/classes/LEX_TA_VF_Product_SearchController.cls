public with sharing class LEX_TA_VF_Product_SearchController  {

    @AuraEnabled
    public static List<Product2> getProductsOfSelectedFamily(String searchString, Id merchandiseProgramId) {
        SET<String> productsPresent = new SET<String>();
        List<Product2> productsList;

        List<TA_ProductMerchProgram__c> productMerchPrograms = [SELECT Product__c from TA_ProductMerchProgram__c WHERE Offer__c = :merchandiseProgramId with USER_MODE];
        if (productMerchPrograms != null) {
            for(TA_ProductMerchProgram__c tpm: productMerchPrograms){
                productsPresent.add(tpm.Product__c);
            }
        } 

        if(searchString != null) {
            productsList  = [FIND :searchString IN NAME FIELDS RETURNING Product2 (Id, Name,Family,Description,VMT_Asset_Id__c, Product_Division_Code__c WHERE
            isActive = true AND Family <> null AND Residual_Forty_Eight__c = NULL AND Residual_Sixty__c = NULL
            AND Residual_Thirty_Six__c = NULL AND Residual_Twelve__c = NULL AND Residual_Twenty_Four__c = NULL
            AND ID NOT IN: productsPresent AND VMT_Asset_Id__c <> NULL ORDER By Name) ][0];
        }
        return productsList;
    }

    @AuraEnabled
    public static GC_Utility.DetailedResponse save(List<Product2> selectedProductList, Id merchandiseProgramId) {
        GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
        response.isSuccess = false;

        List<TA_ProductMerchProgram__c> insertProductMerchList = new List<TA_ProductMerchProgram__c>();
        if(selectedProductList !=null && selectedProductList.size()>0){

            for(Product2 product : selectedProductList) {
                TA_ProductMerchProgram__c prdctMerch = new TA_ProductMerchProgram__c();
                prdctMerch.Offer__c = merchandiseProgramId;
                prdctMerch.Product__c = product.Id;
                insertProductMerchList.add(prdctMerch);
            }
        }

        if(!insertProductMerchList.isEmpty()){    //CHECK FOR EMPTY LIST
            Database.insert( insertProductMerchList,AccessLevel.USER_MODE);
            //insert insertProductMerchList;
            response.isSuccess = true;
            return response;
        }
        response.message = Label.LEX_TA_VF_Save_Error;
        return response;
    }
}