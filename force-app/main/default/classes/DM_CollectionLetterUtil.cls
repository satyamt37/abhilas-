public with sharing class DM_CollectionLetterUtil {
    public static String DEFAULT_DATE_FORMAT = 'MM/dd/yyyy';
    private DM_CollectionQueryUtil queryUtil = new DM_CollectionQueryUtil();
    
    public salesforcerequestdocumentSalesforcedmre.Contract getXMLRequest(Contract_Letter__c contractLetter, list<Asset__c> selectedAssetlist, list<Insurance_Coverage__c> selectedinsurancelist , list<Buyout__c> Buyoutlist)
    {
        salesforcerequestdocumentSalesforcedmre.Contract result = null;
        system.debug('the contract letter type is: ' + contractLetter.Letter_Type__c);
        
        result = CommonXMLRequest(contractLetter, selectedAssetlist, selectedinsurancelist , Buyoutlist);
        
        return result;
    }
    
    public salesforcerequestdocumentSalesforcedmre.Contract CommonXMLRequest(Contract_Letter__c contractLetter, list<Asset__c> selectedAssetlist, list<Insurance_Coverage__c> selectedinsurancelist , list<Buyout__c> Buyoutlist)
    {
        salesforcerequestdocumentSalesforcedmre.Contract result = new salesforcerequestdocumentSalesforcedmre.Contract();
        result.ManualFields = new salesforcerequestdocumentSalesforcedmre.ManualFields();
        salesforcerequestdocumentSalesforcedmre.ManualFields manualFields = new salesforcerequestdocumentSalesforcedmre.ManualFields();
        
        //SP
        List<Asset__c> assetsWithAllFields = new List<Asset__c> ();
        
        if(selectedAssetlist.size() > 0){
            String SobjectApiName = 'Asset__c';
            Map<String, Schema.SObjectType> schemaMap = Schema.getGlobalDescribe();
            Map<String, Schema.SObjectField> fieldMap = schemaMap.get(SobjectApiName).getDescribe().fields.getMap();
     
            String commaSepratedFields = '';
            for(String fieldName : fieldMap.keyset()){
                if(commaSepratedFields == null || commaSepratedFields == ''){
                    commaSepratedFields = fieldName;
                }else{
                    commaSepratedFields = commaSepratedFields + ', ' + fieldName;
                }
            }
     
            String query = 'select ' + commaSepratedFields + ' from ' + SobjectApiName + ' WHERE Id IN: selectedAssetlist';
     
            assetsWithAllFields = Database.query(query);
            selectedAssetlist.clear();
            selectedAssetlist.addAll(assetsWithAllFields);
        }
        //SP
        
        try 
        {
            String userId = UserInfo.getUserId();
            User user = [select Name, Phone, Fax ,Title, Extension, Email from User where Id =: userId];
            //SB_Ref_Table__c letterDetails = [select Name, Country_Code__c, Company_Code__c, Letter_Code__c, Letter_Description__c, Class__c, Is_Repo__c
            //                               from SB_Ref_Table__c where Name =: contractLetter.Letter_Type__c limit 1];
            Letter_Reference_Table__mdt letterDetails = [select Letter_Name__c, Country_Code__c, Company_Code__c, Letter_Code__c, Letter_Description__c, Class__c, Is_Repo__c
                                            from Letter_Reference_Table__mdt where  Letter_Name__c=: contractLetter.Letter_Type__c limit 1];
            system.debug ('letter details = ' + letterDetails);
            
            if (letterDetails.Is_Repo__c == true || letterDetails.Class__c == '3'){
                result = queryUtil.populateCollectionLetterWithSelectedAsset(contractLetter, selectedAssetlist);
            }else if (letterDetails.Class__c == '1')
            {
                result = queryUtil.populateCollectionLetterWithSelectedInsurance(contractLetter, selectedinsurancelist);
            }
            else if (letterDetails.Class__c == '2' || letterDetails.Class__c == '4'  )
            {
                result = queryUtil.populateCollectionLetterwithbuyoutAsset(contractLetter, selectedAssetlist , Buyoutlist);
            }
            else{
                result = queryUtil.populateCollectionLetter(contractLetter);
            }
            
            manualFields = queryUtil.PopulateManualFields(contractLetter);
            System.debug('Signature_Date '+ manualFields.Signature_Date);
            manualFields.CompanyCode = letterDetails.Company_Code__c;
            manualFields.CountryCode = letterDetails.Country_Code__c;
            manualfields.LetterCode = letterDetails.Letter_Code__c;
            manualfields.LetterDescription = letterDetails.Letter_Description__c;
            manualfields.RequestId = '' + System.currentTimeMillis();
            manualfields.UserName = User.name;//anzi
            if (User.Extension!= null){
            manualfields.UserExtn = User.Extension.replaceAll('[^0-9]', '');}//anzi
            manualfields.UserEmail = User.Email;//anzi
            if (user.Phone!= null){
                manualfields.UserPhone = user.Phone.replaceAll('[^0-9]', '');}//anzi 
            if (user.Fax!= null){
                manualfields.UserFax = user.Fax.replaceAll('[^0-9]', '');}// cea
            manualfields.UserTitle =  user.Title;//US Oracle
            result.ManualFields = manualfields;
        
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }
        
        return result;  
    }
}