public with sharing class TA_Cls_Web_QuoteSettingDetails { 
  // Call the new URL /services/data/v33.0/actions/custom/apex/TA_Cls_Web_QuoteSettingDetails
         
   //WRAPPER CLASS TO HANDLE THE REQUEST FROM MOBILE  
  
   public inherited sharing class Request{      
      public String countryCode;    
      public String language;
    } 
       
   //WRAPPER CLASS TO HANDLE THE RESPONSE
    public inherited sharing class TA_QuoteSettingResult{
      public boolean success;
      public String message;
      public List<TA_FinancialProduct__c> financialProduct;
      public List<TA_FinancialProduct__c> quoteInput;
      public List<TA_FinancialProduct__c> quoteResult;
      public List<TA_Term> ratePerTerm;
      public List<Account> DealerList;
    }
    
    //WRAPPER CLASS TO HANDLE THE RESPONSE
    public inherited sharing class TA_Term{    
        public decimal term;
        public decimal rate;
    }
    
    public static List<TA_QuoteSettingResult> getQuoteSettingDetails(List<Request> req){     
     Request usrRequest = req[0];
     List<TA_QuoteSettingResult> res = new List<TA_QuoteSettingResult>();
     TA_QuoteSettingResult response = new TA_QuoteSettingResult();        
     try{
        //Get the Country Id from TA_Country table
        id countryId = TA_Cls_GenericUtility.getCountryId(usrRequest.countryCode);
        
        //Get the language name from the language code.
        String lang = TA_Cls_GenericUtility.getLanguageName(usrRequest.language);            
  
        SettingDetailClass settingclass = new SettingDetailClass();
        //Fetch the financial Product details from TA_QuoteSetting 
        List<TA_FinancialProduct__c> fpList = new List<TA_FinancialProduct__c>();
        fpList = settingclass.getFinancialProducts(countryId,lang); 
        
        //Fetch the quoteInput details from TA_QuoteSetting 
        List<TA_FinancialProduct__c> qiList = new List<TA_FinancialProduct__c>();
        qiList = settingclass.getQuoteInputs(countryId,lang);         
      
    
        //Fetch the Quote Results details from TA_QuoteSetting 
        List<TA_FinancialProduct__c> qrList = new List<TA_FinancialProduct__c>();
        qrList = settingclass.getQuoteResults(countryId,lang); 
        System.debug('****quote Result List:'+qrList);
  
      
        //Fetch the term and Rate for the user country
        List<TA_Term> termRateList = new List<TA_Term>();
        termRateList = settingclass.getTermRate(countryId,lang);
         Map<String,String> mpAccRtypes =TA_Cls_GenericUtility.getRTypeIdAccounts();
         
        List<String> accRecordtypesIds = new List<string>();
       // Boolean chkCSFnction = checkCSFunctionAvailable(countryId );
        if(settingclass.checkCSFunctionAvailable(countryId)){
            accRecordtypesIds.add(mpAccRtypes.get('Unison Dealer Account Type'));
        }
        else{
            accRecordtypesIds.add(mpAccRtypes.get('Unison Dealer Account Type'));
            accRecordtypesIds.add(mpAccRtypes.get('Master Dealer Account'));
            accRecordtypesIds.add(mpAccRtypes.get('Dealer Account Type'));
        }
        //Added by DP
        List<AccountTeamMember> lstAccountTeams = [SELECT AccountId,TeamMemberRole,UserId FROM AccountTeamMember WHERE UserId =:userinfo.getuserid() WITH USER_MODE];
        set<id> accIds = new Set<id>();
        for(AccountTeamMember  acctMem: lstAccountTeams){
            accIds.add(acctMem.AccountId);
        }
        System.debug ('accIds@@@' +accIds); 
       
        List<Account> accountList = [SELECT id,name FROM account WHERE id IN :accIds AND Account_Country__c = :usrRequest.countryCode AND recordTypeId IN :accRecordtypesIds WITH USER_MODE];
       
        System.debug ('accountList@@@' +accountList ); 
        response.success = true;
        response.message = 'success';
        response.financialProduct = fpList;
        response.quoteInput = qiList;
        response.quoteResult = qrList;
        response.ratePerTerm = termRateList;
        response.DealerList = accountList ;
        if(fpList.isEmpty()){
          response.success = false; 
          response.message = 'Your country has not been setup to use the Cat Financial Quote system.Please contact your local TM or administrator to be setup'; 
        }
        }
        catch(Exception e){
            response.success =false;
            response.message = e.getMessage();
            System.debug('Exception: quote setting: ' + e.getStackTraceString());
        }
        System.debug('***response sucess:'+response);
        res.add(response);
        return res;
    }
    
        
    public inherited sharing class SettingDetailClass{
      public List<TA_FinancialProduct__c> getFinancialProducts(id countryId, String lang){
      
      List<TA_FinancialProduct__c> finProductList = new List<TA_FinancialProduct__c>();      
      List<id> idList = new List<id>();
      
      for (TA_QuoteSetting__c qsFinancialProduct : [SELECT id, database_field__c,english_field_name__c,BOR_Field_Type__c,
                                                    BOR_Default_Value__c,choices__c,default_payment_time_frame__c,
                                                    Available_payment_time_frame__c,variance_calculation__c,visible_to_dealer__c, 
                                                    Visible_to_employee__c,Show_in_Quote_Letter__c,override__c
                                                    FROM TA_QuoteSetting__c WHERE country_field__c = :countryId AND 
                                                    RecordType.DeveloperName = 'TA_RT_Financial_Product_Record_Type' WITH USER_MODE]){
      
        TA_FinancialProduct__c financialPrd = new TA_FinancialProduct__c();
        financialPrd.databaseField__c = qsFinancialProduct.database_field__c;
        financialPrd.fieldLabel__c = qsFinancialProduct.english_field_name__c ;
        financialPrd.defaultPayTime__c = qsFinancialProduct.default_payment_time_frame__c ;
        financialPrd.availablePayTime__c = qsFinancialProduct.available_payment_time_frame__c;
        financialPrd.varianceCal__c = qsFinancialProduct.variance_calculation__c;
        financialPrd.borType__c = qsFinancialProduct.BOR_Field_Type__c;
        financialPrd.bordefaultValue__c = qsFinancialProduct.BOR_Default_Value__c;
        financialPrd.choices__c = qsFinancialProduct.choices__c ;
        financialPrd.dealerOverride__c = qsFinancialProduct.override__c ;
        financialPrd.visibleToDealer__c = qsFinancialProduct.visible_to_dealer__c;
        financialPrd.visibleToEmployee__c =qsFinancialProduct.visible_to_employee__c ;
        financialPrd.showInLetter__c =qsFinancialProduct.Show_in_Quote_Letter__c ;
        financialPrd.id__c = qsFinancialProduct.id;
        
        finProductList.add(financialPrd);
        idList.add(qsFinancialProduct.id);        
      } 
      
      //Get the Quote Settings TRanslated English field Name
      List<TA_QuoteTranslation__c> finQuoteTranslationList = [SELECT quoteSetting__c, English_Field_Name__c, 
                                                              Translated_Value__c,Translated_Choices__c FROM TA_QuoteTranslation__c WHERE 
                                                              language__c = :lang AND quoteSetting__c = :idList WITH USER_MODE];
      
      List<TA_FinancialProduct__c> finalFinPrdList = new List<TA_FinancialProduct__c>();
      for(Integer i =0 ; i< finProductList.size();i++){
          for(TA_QuoteTranslation__c FinQuoteTranslation : finQuoteTranslationList ){
            if(FinQuoteTranslation.quoteSetting__c == finProductList[i].id__c){
              finProductList[i].fieldLabel__c = FinQuoteTranslation.Translated_Value__c;
              finProductList[i].choices__c = FinQuoteTranslation.Translated_Choices__c;
            }
          }
        finalFinPrdList.add(finProductList[i]);  
      }           
      return finalFinPrdList ;
    }
    
    public List<TA_FinancialProduct__c> getQuoteInputs(id countryId, String lang){
        
        List<TA_FinancialProduct__c> quoteInputList = new List<TA_FinancialProduct__c>();      
        List<id> idList = new List<id>();        
            
        for (TA_QuoteSetting__c qsQuoteInput : [SELECT id, database_field__c,english_field_name__c,Field_Type__c,Default_Value__c,
                                                choices__c,visible_to_dealer__c, visible_to_employee__c,Show_in_Quote_Letter__c,TA_Allowed_Languages__c ,
                                                Override__c FROM TA_QuoteSetting__c WHERE Country_field__c = :countryId AND 
                                                RecordType.DeveloperName = 'TA_RT_Quote_Input_Record_Type' WITH USER_MODE
                                                ORDER BY Sequence_Number__C ASC]){
        
          TA_FinancialProduct__c quoteInput = new TA_FinancialProduct__c();
          quoteInput.databaseField__c =  qsQuoteInput.database_field__c;
          quoteInput.fieldLabel__c = qsQuoteInput.english_field_name__c ;        
          quoteInput.fieldType__c = qsQuoteInput.Field_Type__c;
          quoteInput.defaultValue__c = qsQuoteInput.Default_Value__c;
          quoteInput.choices__c = qsQuoteInput.choices__c ;
          quoteInput.dealerOverride__c = qsQuoteInput.override__c ;
          quoteInput.visibleToDealer__c = qsQuoteInput.visible_to_dealer__c;
          quoteInput.visibleToEmployee__c =qsQuoteInput.visible_to_employee__c ;
          quoteInput.showInLetter__c =qsQuoteInput.Show_in_Quote_Letter__c ;
          quoteInput.id__c = qsQuoteInput.id;
          if(quoteInput.databaseField__c == 'AllowableLanguage')
            quoteInput.defaultValue__c =  qsQuoteInput.TA_Allowed_Languages__c +';';
          
          quoteInputList.add(quoteInput);
          idList.add(qsQuoteInput.id);        
        } 
        List<TA_QuoteTranslation__c> quoteInTranslationList = [SELECT quoteSetting__c, English_Field_Name__c, 
                                                                Translated_Value__c,Translated_Choices__c FROM TA_QuoteTranslation__c WHERE 
                                                                language__c = :lang AND quoteSetting__c = :idList WITH USER_MODE];
        List<TA_FinancialProduct__c> finalQuoteInList = new List<TA_FinancialProduct__c>();
        for(Integer i =0 ; i< quoteInputList.size();i++){
            for(TA_QuoteTranslation__c quoteInTranslation : quoteInTranslationList ){
             if(quoteInTranslation.quoteSetting__c == quoteInputList[i].id__c){
                 quoteInputList[i].fieldLabel__c = quoteInTranslation.Translated_Value__c;
                 if(quoteInTranslation.Translated_Choices__c != null)
                     quoteInputList[i].choices__c = quoteInTranslation.Translated_Choices__c;
                }  
           }
           finalQuoteInList.add(quoteInputList[i]); 
         } 
         
         //check if the logged in user is a dealer user
         if(CP_Utility.isDealerPortalUser()){
         
         System.debug('***dealer user quote settings');
         List<TA_FinancialProduct__c> dealerQuoteList = new List<TA_FinancialProduct__c>(); 
         List<id> quoteIdList = new List<id>();
         //Get the Parent dealer account
         id dealerParentId = TA_Cls_GenericUtility.getDealerParentAccount();
         //Get the list of Quote setting details for the dealer
         for (TA_QuoteSetting__c qsdealerQuoteInput : [SELECT id, visible_to_employee__c, database_field__c,english_field_name__c,Field_Type__c, 
                                                       Default_Value__c,choices__c,visible_to_dealer__c, Show_in_Quote_Letter__c,
                                                       override__c FROM TA_QuoteSetting__c WHERE Country_field__c = :countryId AND 
                                                       RecordType.DeveloperName = 'TA_RT_Dealer_Quote_Settings_Record_Type' AND 
                                                       Dealer_Account__c = :dealerParentId WITH USER_MODE]){
            
          System.debug('****dealerquotsettings databaseField__c:'+qsdealerQuoteInput.database_field__c );
          System.debug('****dealerquotsettings value :'+qsdealerQuoteInput.Default_Value__c);
         
            TA_FinancialProduct__c dealerQuoteInput = new TA_FinancialProduct__c();
            dealerQuoteInput.databaseField__c = qsdealerQuoteInput.database_field__c; 
            dealerQuoteInput.fieldLabel__c = qsdealerQuoteInput.english_field_name__c;        
            dealerQuoteInput.fieldType__c = qsdealerQuoteInput.Field_Type__c;
            dealerQuoteInput.defaultValue__c = qsdealerQuoteInput.Default_Value__c;
            dealerQuoteInput.choices__c = qsdealerQuoteInput.choices__c;
            dealerQuoteInput.dealerOverride__c = qsdealerQuoteInput.override__c ;
            dealerQuoteInput.visibleToDealer__c = qsdealerQuoteInput.visible_to_dealer__c;
            dealerQuoteInput.visibleToEmployee__c =qsdealerQuoteInput.visible_to_employee__c;
            dealerQuoteInput.showInLetter__c =qsdealerQuoteInput.Show_in_Quote_Letter__c ;
            dealerQuoteInput.id__c = qsdealerQuoteInput.id;
        
            dealerQuoteList.add(dealerQuoteInput);
            quoteIdList.add(dealerQuoteInput.id); 
         }
         
         
         List<TA_QuoteTranslation__c> dealerquoteInTranslationList = [SELECT quoteSetting__c, English_Field_Name__c, 
                                                                      Translated_Value__c,Translated_Choices__c FROM TA_QuoteTranslation__c
                                                                      WHERE language__c =: lang AND quoteSetting__c = :quoteIdList WITH USER_MODE];
         List<TA_FinancialProduct__c> dealerQuoteInList = new List<TA_FinancialProduct__c>();
         for(Integer i =0 ; i< dealerQuoteList.size();i++){
            for(TA_QuoteTranslation__c dealerquoteInTranslation : dealerquoteInTranslationList ){
             if(dealerquoteInTranslation.quoteSetting__c == dealerQuoteList[i].id__c){
                 dealerQuoteList[i].fieldLabel__c = dealerquoteInTranslation.Translated_Value__c;
                 if(dealerquoteInTranslation.Translated_Choices__c != null)
                     dealerQuoteList[i].choices__c = dealerquoteInTranslation.Translated_Choices__c;
                }  
           }
           //dealerQuoteInList.add(quoteInputList[i]); 
           dealerQuoteInList.add(dealerQuoteList[i]); 
         } 
         System.debug('***finalquotesize:'+finalQuoteInList.size());
         for(integer j=0; j<finalQuoteInList.size();j++){
             for(TA_FinancialProduct__c dealerQuote : dealerQuoteInList){
                if(dealerQuote.databaseField__c == finalQuoteInList[j].databaseField__c){
                    
                    finalQuoteInList[j] = dealerQuote;
                    System.debug('***loop databaseField__c:'+finalQuoteInList[j].databaseField__c);
                    System.debug('***visible to dealer:'+finalQuoteInList[j].visibleToDealer__c);
                   
                }
             }             
         }
         finalQuoteInList.addAll(dealerQuoteInList);
       
         } 
            
    return finalQuoteInList;
    }
    
    
    public List<TA_FinancialProduct__c> getQuoteResults(id countryId, String lang){
        
        List<TA_FinancialProduct__c> quoteResultList = new List<TA_FinancialProduct__c>();      
        List<id> idList = new List<id>();
        
        for (TA_QuoteSetting__c qsQuoteResult : [SELECT id,database_field__c,english_field_name__c,Field_Type__c,Default_Value__c,
                                                choices__c,visible_to_dealer__c, visible_to_employee__c,Show_in_Quote_Letter__c,
                                                override__c,Override_Functionality__c,Modifier__c FROM TA_QuoteSetting__c WHERE country_field__c = :countryId AND 
                                                RecordType.DeveloperName = 'TA_RT_Quote_Result_Record_Type' WITH USER_MODE]){
        
          TA_FinancialProduct__c quoteResult = new TA_FinancialProduct__c();
          quoteResult.databaseField__c = qsQuoteResult.database_field__c;
          quoteResult.fieldLabel__c = qsQuoteResult.english_field_name__c ;        
          quoteResult.fieldType__c = qsQuoteResult.Field_Type__c;
          if(qsQuoteResult.Modifier__c !='')
                quoteResult.defaultValue__c = qsQuoteResult.Modifier__c;
          else
                quoteResult.defaultValue__c = qsQuoteResult.Default_Value__c;
          quoteResult.choices__c = qsQuoteResult.choices__c ;
          quoteResult.dealerOverride__c = qsQuoteResult.override__c ;
          quoteResult.visibleToDealer__c = qsQuoteResult.visible_to_dealer__c;
          quoteResult.visibleToEmployee__c =qsQuoteResult.visible_to_employee__c ;
          quoteResult.showInLetter__c =qsQuoteResult.Show_in_Quote_Letter__c ;
          quoteResult.Override_Functionality__c = qsQuoteResult.Override_Functionality__c;
          quoteResult.id__c = qsQuoteResult.id;
          
          quoteResultList.add(quoteResult);
          idList.add(qsQuoteResult.id);        
        } 
        
     List<TA_QuoteTranslation__c> quoteResTranslationList = [SELECT quoteSetting__c, English_Field_Name__c, 
                                                              Translated_Value__c,Translated_Choices__c FROM TA_QuoteTranslation__c WHERE 
                                                              language__c = :lang AND quoteSetting__c = :idList WITH USER_MODE];
        List<TA_FinancialProduct__c> finalQuoteResList = new List<TA_FinancialProduct__c>();
        for(Integer i =0 ; i< quoteResultList.size();i++){
          for(TA_QuoteTranslation__c quoteResTranslation : quoteResTranslationList ){
            if(quoteResTranslation.quoteSetting__c == quoteResultList[i].id__c){
               quoteResultList[i].fieldLabel__c = quoteResTranslation.Translated_Value__c;
               if(quoteResTranslation.Translated_Choices__c != null)
                   quoteResultList[i].choices__c = quoteResTranslation.Translated_Choices__c;
             }           
          }
         finalQuoteResList.add(quoteResultList[i]); 
        }   
      return finalQuoteResList;
    }
    
    
   public List<TA_Term> getTermRate(id countryId, String lang){   
      List<TA_Term> termList = new List<TA_Term>();
      for(TA_QuoteSetting__c termRateSetting : [SELECT term__c, rate__c FROM TA_QuoteSetting__c WHERE 
                                                country_field__c = :countryId AND 
                                                RecordType.DeveloperName = 'TA_RT_Term_Rate_Record_Type' WITH USER_MODE]){
        TA_Term termRate = new TA_Term ();
        termRate.term= termRateSetting.term__c;
        termRate.rate = termRateSetting.rate__c;     
        termList.add(termRate);                                          
      }
      return termList;
   }
   
   public List<TA_QuoteTranslation__c> getQuoteTranslations(String ln,List<String> qtSettingIds){
      return [SELECT quoteSetting__c, English_Field_Name__c,Translated_Value__c FROM TA_QuoteTranslation__c 
        WHERE language__c = :ln AND quoteSetting__c = :qtSettingIds WITH USER_MODE];
   }
   
    public Boolean checkCSFunctionAvailable(id countryId){
        Boolean isAvailable = false;
        List<TA_QuoteSetting__c> quoteSettinglist = [SELECT id,database_field__c,english_field_name__c,
                                                Field_Type__c,Default_Value__c,choices__c,visible_to_dealer__c, visible_to_employee__c,Show_in_Quote_Letter__c,
                                                override__c,Override_Functionality__c FROM TA_QuoteSetting__c WHERE country_field__c = :countryId AND 
                                                RecordType.DeveloperName = 'TA_RT_Quote_Input_Record_Type' AND
                                                database_field__c = 'CS Function' WITH USER_MODE];
        if(!quoteSettinglist.isEmpty()){
            isAvailable = true;
        }
        return  isAvailable;
    }
   
 } 
    
}