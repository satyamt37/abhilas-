/*****************************************************************
* Created Date : Oct 21, 2014 
* Created By : Infosys Limited
* Class Name : TA_Cls_GenericUtility
* Version : v1.0
* Description : This class provides the common functions to get the
*               user details.        
******************************************************************/

public inherited sharing class TA_Cls_GenericUtility{

    /************************************************************
    * Name             : getUserRole
    * Description      : static utility method.
    *                    Returns the role of the logged in user 
    *                    values are dealeruser,DealerAdmin & InternalUser
    * Input Parameters : NA
    * Return           : string
    ************************************************************/   
    public static String getUserRole(){ 
    String userRole;
    boolean isdealerAdmin = false;
 
    if(CP_Utility.isDealerPortalUser()){
     //Check if it is a Dealer Admin or normal Dealer User         
     //For Dealer Admin check the permission set in the user
      Id pst1,pst2=null;
     List<PermissionSet> prmsnSet1 = [SELECT Id,Name from PermissionSet WHERE Name = 'Dealer_Financial_Admin_Permissions' LIMIT 1]; 
     if(!prmsnSet1.isEmpty())
      pst1 = prmsnSet1[0].id;
     List<PermissionSet> prmsnSet2 = [SELECT Id,Name from PermissionSet WHERE Name = 'Dealer_Admin_Permissions' LIMIT 1]; 
     if(!prmsnSet2.isEmpty())
      pst2 = prmsnSet2[0].id;
     
     List<PermissionSetAssignment> lstcurrentUserPerSet = [SELECT PermissionSetId,AssigneeId FROM PermissionSetAssignment
                                                          WHERE AssigneeId = :Userinfo.getUserId()];
     for (PermissionSetAssignment psa: lstcurrentUserPerSet){
      if(psa.PermissionSetId.equals(pst1)|| psa.PermissionSetId.equals(pst2)){
        isdealerAdmin= true;
      }     
     }
       
     if(isdealerAdmin)
      userRole = 'DealerAdmin';
     else
      userRole = 'DealerUser';    
     }
     else if(isCATInternalUser()){
       //This would be the CAT internal salesforce user.
       userRole= 'CATInternalUser';
     }     
     return userRole;
    }
     
    /************************************************************
    * Name             : isCATInternalUser
    * Description      : static utility method.
    *                    Returns the true if the logged in user is 
    *                    an internal user.
    * Input Parameters : NA
    * Return           : Boolean
    ************************************************************/     
     public static boolean isCATInternalUser(){
      if(!CP_Utility.isCustomerPortalUser() && !CP_Utility.isDealerPortalUser()){
       return true;
      }
      else{
       return false;
      }
     }
     
    /************************************************************
    * Name             : getCountry
    * Description      : static utility method.
    *                    Returns the country name associated with  
    *                    the user locale in salesforce.
    * Input Parameters : String
    * Return           : String
    ************************************************************/
     public static String getCountry(String locale){
      String country = 'US';
      if(locale.contains('_')){
        List<String> parts = locale.split('_');
        if (parts.size()>1)
         country = parts[1];
      }
      else{
       if(locale == 'ja') // handle japanese locale
           country = 'JP';
       else
           country = locale;
      }      
      system.debug('---------'+country);
      return [SELECT Name from TA_Country__c WHERE country_code__c =: country].Name;
    }
    
    /************************************************************
    * Name             : getCountryCode
    * Description      : static utility method.
    *                    Returns the country code associated with  
    *                    the user locale in salesforce.
    * Input Parameters : String
    * Return           : String
    ************************************************************/
    public static String getCountryCode(String locale){
      String country = 'US';
      if(locale.contains('_')){
        List<String> parts = locale.split('_');
        if (parts.size()>1)
         country = parts[1];
      }
      else{
       if(locale == 'ja') // handle japanese locale
           country = 'JP';
       else
           country = locale;
      }      
      return country;
    }
    
   /************************************************************
     * Name             : getGeoRegionCountries
     * Description      : static utility method.
     *                    Returns the different countries corresponding 
     *                    to the user's geo region.
     * Input Parameters : String
     * Return           : String
     ************************************************************/

    /* public static String getGeoRegionCountries(String locale){
       String country = 'US';
       String geoRegn = 'North America';
       String avalblCntry ;
       if(locale.contains('_')){
         List<String> parts = locale.split('_');
         if (parts.size()>1)
          country = parts[1];
       }
       else{
        if(locale == 'ja') // handle japanese locale
            country = 'JP';
        else
            country = locale;
       
       } 
      List<TA_Country__c> lstCntry =  [SELECT Name,country_code__c,Geo_Region__c from TA_Country__c 
                                        WHERE Geo_Region__c <> null];   
      if(!lstCntry.isEmpty()){
       //GET GEO REGION FOR THE COUNTRY OF THE USER   
       for(TA_Country__c cn:lstCntry){
        if(cn.country_code__c.equalsIgnoreCase(country)){
          geoRegn = cn.Geo_Region__c;
          break;
        }   
       }  
       //GET COUNTRY CODES FOR THE GEO REGION
       for(TA_Country__c cn:lstCntry){
        if(cn.Geo_Region__c.equalsIgnoreCase(geoRegn)){
         if(avalblCntry == null)
          avalblCntry = cn.Country_Code__c; 
         else
         avalblCntry += ','+cn.Country_Code__c;   
        }  
       }
      }  
      
      if(avalblCntry == null){
         avalblCntry = country; 
      }
      
      return avalblCntry;                                                   
     } */

    /************************************************************
     * Name             : getUserLanguage
     * Description      : static utility method.
     *                    Returns the logged in user's language.
     * Input Parameters : String
     * Return           : String
     ************************************************************/
    /*  public static String getUserLanguage(){
       string language = Userinfo.getLanguage().toLowerCase();
        if (language == 'en_us'){
          return 'en';
        }
        return Userinfo.getLanguage().toLowerCase();
      }*/
    
    /************************************************************
    * Name             : getCountryId
    * Description      : static utility method.
    *                    Returns the country id for the country 
    *                    code passed as a parameter.
    * Input Parameters : String
    * Return           : Id
    ************************************************************/
    public static id getCountryId(String countryCode){ 
     String country='';  
     if(countryCode.contains('_')){
            List<String> parts = countryCode.split('_');
            if (parts.size()>1)
             country = parts[1];
          }
          else{
           country = countryCode;
          }    
        List<TA_Country__c> countryList = [select id, name from TA_Country__c where country_code__c = : country];
        return countryList[0].id;
     } 
   
    
    /************************************************************
    * Name             : getLanguageName
    * Description      : static utility method.
    *                    Returns the language name of the language 
    *                    code passed as a parameter.
    * Input Parameters : String
    * Return           : String
    ************************************************************/
    public static String getLanguageName(String langcode){
         return TA_LanguageCode__c.getInstance(langcode).language__c;   
    }
    
    /************************************************************
    * Name             : getDealerParentAccount
    * Description      : static utility method.
    *                    Returns the parent dealer account id 
    *                    for the logged in dealer/portal user.
    * Input Parameters : NA
    * Return           : Id
    ************************************************************/    
    public static id getDealerParentAccount(){      
      //Get dealer parent account
      Account userDealer = [select Id,Contact.Account.Id,Contact.Account.ParentId from User where id = :UserInfo.getUserId()].Contact.Account;      
      System.debug('userDealer/////////////////////////:'+userDealer.ParentId);
      if(true){ 
          return userDealer.id;
      }else{
          return userDealer.ParentId;
      }  
    }
    
    /************************************************************
    * Name             : getDealerAccount
    * Description      : static utility method.
    *                    Returns the dealer account id 
    *                    for the logged in dealer/portal user.
    * Input Parameters : NA
    * Return           : Id
    ************************************************************/    
    public static id getDealerAccount(){      
      //Get dealer parent account
      Account userDealer = [select Contact.Account.Id from User where id = :UserInfo.getUserId()].Contact.Account; 
      return userDealer.id;  
    }
    
    
    /************************************************************
    * Name             : getAllDealersIds
    * Description      : static utility method.
    *                    Returns all the related child dealer account Ids 
    *                    for the parent account id passed as a parameter.
    * Input Parameters : String
    * Return           : SET<String>
    ************************************************************/
    public static SET<String> getAllDealersIds(String prntId){
       SET<String> dlrsId = new SET<String>();
       dlrsId.add(prntId);
       List<Account> dlrsList =  [SELECT Id from Account WHERE ParentId = : prntId]; 
       System.debug(prntId+'dlrsList@@' +dlrsList );    
       if(!dlrsList.isEmpty()){
         for(Account acc : dlrsList){
          dlrsId.add(acc.Id);
         }
         dlrsId.add(prntId);
       }
      return dlrsId; 
    }
    /************************************************************
    * Name             : getAllDealerLinkwithMaster
    * Description      : static utility method.
    *                    Returns all the related child & parent dealer account Ids 
    *                    for the parent account id passed as a parameter.
    * Input Parameters : String
    * Return           : SET<String>
    ************************************************************/
    public static SET<String> getAllDealerLinkwithMaster(String prntId){
       SET<String> dlrsId = new SET<String>();
       dlrsId.add(prntId);
       List<Account> dlrsList =  [SELECT Id from Account WHERE ParentId = : prntId];  // Adding all child to that account
       if(!dlrsList.isEmpty()){
         for(Account acc : dlrsList){
          dlrsId.add(acc.Id);
         }
       }
       String masterDealer=  [SELECT ParentId  from Account WHERE id = : prntId limit 1].parentID; //Finding parent to that account
        if(masterDealer != null)
       {
             //Adding master Dealer into the list
            dlrsId.add(masterDealer);
            List<Account> dlrsubList =  [SELECT Id,ParentId from Account WHERE ParentId = : masterDealer]; // Adding all dealer for that master account 
            if(!dlrsubList.isEmpty()){
            for(Account acc : dlrsubList){
              system.debug('Friends account  ------>'+acc);
              dlrsId.add(acc.Id);
            }
           }
       }
      return dlrsId; 
    }
   
    /************************************************************
    * Name             : getQuoteSettingsByCountry
    * Description      : static utility method.
    *                    Returns the quote settings of the country
    *                    code passed as a parameter.
    * Input Parameters : String
    * Return           : List<TA_QuoteSetting__c>
    ************************************************************/ 
    public static List<TA_QuoteSetting__c> getQuoteSettingsByCountry(String cntry){  
        TA_Cls_GenericUtility.UtilClassRecord privateObj = new TA_Cls_GenericUtility.UtilClassRecord();
         List<TA_QuoteSetting__c> qtSettings = privateObj.getQS(cntry);
       return qtSettings; 
    }
    
    /************************************************************
    * Name             : getCountryDetails
    * Description      : static utility method.
    *                    Returns the country details of the country
    *                    code passed as a parameter.
    * Input Parameters : String
    * Return           : Sobject : TA_Country__c
    ************************************************************/
    public static TA_Country__c getCountryDetails(String cntry){       
     List<TA_Country__c> cntryDtls = [SELECT Available_Partnership_Levels__c,Country_Code__c,Country_Terms_Conditions__c,
                                      Geo_Region__c,Show_Payment_Bars_on_Quote_Letter__c FROM TA_Country__c WHERE 
                                      Country_Code__c= :cntry LIMIT 1];
     if(!cntryDtls.isEmpty())
       return cntryDtls[0];
     else
       return null;   
    }    
    
    /************************************************************
    * Name             : getRatesByPrecision
    * Description      : static utility method.
    *                    Returns as is value of decimals to the precision specified
                         without any rounding off and strips any trailing zeroes.         
    * Input Parameters : String, Integer
    * Return           : String
    ************************************************************/
      public static String getRatesByPrecision(String rt,Integer prcsn){
        String intgrlVal;
        String decimalVal;  
        if(rt.contains('.')){         
         intgrlVal = rt.split('\\.')[0];
         decimalVal = rt.split('\\.')[1];
         if(decimalVal.length() < prcsn)
            return Decimal.valueof(intgrlVal+'.'+decimalVal.substring(0,decimalVal.length())).stripTrailingZeros().toPlainString();
         else
             return Decimal.valueof(intgrlVal+'.'+decimalVal.substring(0,prcsn)).stripTrailingZeros().toPlainString(); 
        }
        else{
          intgrlVal = rt;
          return intgrlVal;
        }
      } 
    
    /************************************************************
    * Name             : getRTypesBySobjName
    * Description      : static utility method.
    *                    Returns rtype map by sobject name         
    * Input Parameters : String
    * Return           : Map<String,String>
    ************************************************************/
    public static Map<String,String> getRTypesBySobjName(String sobj){
      Map<String,String> mpRType = new Map<String,String>();  
      for(RecordType r : [SELECT Id,DeveloperName from RecordType WHERE sobjecttype=: sobj]){
        mpRType.put(r.DeveloperName, r.Id);
      }

    return mpRType;         
    }   
    
    /************************************************************
    * Name             : getRTypeIdAccounts
    * Description      : static utility method.
    *                    Returns rtype map for accounts         
    * Input Parameters : NA
    * Return           : Map<String,String>
    ************************************************************/
    public static Map<string,String> getRTypeIdAccounts(){ 
      Map<String,String> mapRTypes = new Map<String,String>();
      for(TA_Sobject__c rtypes : TA_Sobject__c.getAll().values()){
       if(rtypes.Sobject_Field__c == 'RecordTypeId' && rtypes.Sobject__c == 'Account')
        mapRTypes.put(rtypes.Name,rtypes.Value__c); 
      }      
      return mapRTypes;
    }  
     
    /************************************************************
    * Name             : UpdateContact
    * Description      :           
    * Input Parameters : NA
    * Return           : void
    ************************************************************/
    
      @future
    public static void UpdateContact(Map<id, id> newusr , Set<id> UserSet){
        
        Map<Id, User> newusrMap = new Map<Id, User>([select id,isactive,ContactId ,Firstname,Lastname,email,LanguageLocaleKey,Mobile_Country_Code__c,phone, MobilePhone  from user where id in :UserSet]);
         List<Contact> contactsToUpdate = new List<Contact>{};
      
           List<Contact> contactList  = [select id,Mobile_Country_Code__c, name,Email,FirstName, LastName , phone, Portal_Locale__c, Contact_Type__c, MobilePhone ,Reason_for_No_Mobile_Number__c 
            from contact where id =:newusr.keySet()];
              for(Contact cont : contactList )
              {
                  if(newusr.containsKey(cont.id)){
                      cont.Firstname = newusrMap.get(newusr.get(cont.id)).Firstname;
                      cont.Lastname = newusrMap.get(newusr.get(cont.id)).Lastname;
                      cont.email = newusrMap.get(newusr.get(cont.id)).email;
                      cont.Portal_Locale__c = newusrMap.get(newusr.get(cont.id)).LanguageLocaleKey;
                      cont.phone = newusrMap.get(newusr.get(cont.id)).phone;
                      
                      if(newusrMap.get(newusr.get(cont.id)).MobilePhone != null) { 
                          /* Added by DP for country code mapping MCF*/
                          if(newusrMap.get(newusr.get(cont.id)).Mobile_Country_Code__c != null){
                              cont.Mobile_Country_Code__c = newusrMap.get(newusr.get(cont.id)).Mobile_Country_Code__c; 
                          }
                          cont.MobilePhone  = newusrMap.get(newusr.get(cont.id)).MobilePhone; 
                      }
                      else {
                          cont.Reason_for_No_Mobile_Number__c = 'Refused to provide.';
                      }
                      
                      contactsToUpdate.add(cont);
                  }
              }
              system.debug(contactsToUpdate);              
              update contactsToUpdate;
          
       
    }
    
    //Added by DP
    public static String getUsertype(){
       
        String usertype = '';
        Map<Id,PermissionSet> persetMap = new Map<Id,PermissionSet>();
        for(PermissionSet vPer: [SELECT Id,Name from PermissionSet WHERE Name = 'Dealer_Financial_Admin_Permissions'  or Name = 'Dealer_Financial_Quote_Standard_Portal_User_Permission']){
            persetMap.put(vPer.id,vPer);
        }
        
         
        List<PermissionSetAssignment> lstcurrentUserPerSet = [SELECT PermissionSetId,AssigneeId FROM PermissionSetAssignment
                                                          WHERE AssigneeId = :Userinfo.getUserId() and permissionsetId IN: persetMap.Keyset()];
        if(lstcurrentUserPerSet != null && lstcurrentUserPerSet.size()==0){
             usertype = '';
        }
        else if(lstcurrentUserPerSet != null && lstcurrentUserPerSet.size()==2){
             usertype = 'AdminUser';
        }
        else{
            for (PermissionSetAssignment psa: lstcurrentUserPerSet){
                if(persetMap.containsKey(psa.PermissionSetId)){
                    if(persetMap.get(psa.PermissionSetId).Name == 'Dealer_Financial_Admin_Permissions'){
                        usertype = 'AdminUser';
                    }
                    else if(persetMap.get(psa.PermissionSetId).Name == 'Dealer_Financial_Quote_Standard_Portal_User_Permission'){
                        usertype = 'StandardUser';
                    }
                }     
            }
        }
      
        return usertype; 
    }
    
     /************************************************************
* Name             : addSubsidiesTagstoXML
* Description      : static utility method.
*                    Adds Subsidies tags to xml for querying values from super trump.
* Input Parameters : XmlStreamWriter
* Return           : void
************************************************************/
    
    public static void addSubsidiesTagstoXML(XmlStreamWriter xmlW,TA_Products__c eq,TA_Cls_Web_calculateQuote.Request rqDtls,Integer j,TA_MerchandiseProgram__c merchandisePrg) {
        xmlW.writeStartElement(null, 'Subsidy', null); //START A SUBSIDY FOR A MERCHPRGRM OF AN ASSET
        xmlW.writeAttribute(null, null, 'index', String.valueOf(j));
        xmlW.writeStartElement(null, 'AssociationIndex', null);
        xmlW.writeCharacters('0');
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'CQSSubsidyData', null); //START CQS SUBSIDY DATA
        xmlW.writeStartElement(null, 'ProgramName', null);
        if (j == 0) {
            xmlW.writeCharacters('Dealer Subsidy');
        } else if (j == 1) {
            xmlW.writeCharacters(merchandisePrg.name);
        }
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'ManufMax', null);
        xmlW.writeCharacters('0');
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'DealerMax', null);
        xmlW.writeCharacters('0');
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'CFSCMax', null);
        xmlW.writeCharacters('0');
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'Other1Max', null);
        xmlW.writeCharacters('0');
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'ManufAmt', null);
        xmlW.writeCharacters('0');
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'DealerAmt', null);
        if (j == 0) {
            xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.dealerDiscount)));
        } else {
            xmlW.writeCharacters('0');
        }
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'CFSCAmt', null);
        System.debug('currMerchandisingvalue test: ' + rqDtls.currMerchandisingvalue);
        if (j == 1 && rqDtls.currMerchandisingvalue != null) {
            xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.currMerchandisingvalue)));
        } else {
            xmlW.writeCharacters('0');
        }
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'Other1Amt', null);
        xmlW.writeCharacters('0');
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'Adjustable', null);
        xmlW.writeCharacters('true');
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'ManufPct', null);
        xmlW.writeCharacters('0');
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'DealerPct', null);
        if (j == 0) {
            Decimal assetPrice = eq.salePrice__c * eq.quantity__c;
            xmlW.writeCharacters(String.valueOf((Decimal.valueOf(rqDtls.dealerDiscount.remove('%'))) / assetPrice));
        } else {
            xmlW.writeCharacters('0');
        }
        xmlW.writeEndElement();
        if (String.isBlank(rqDtls.downPayment)) {
            xmlW.writeStartElement(null, 'CFSCPct', null);
            if (j == 1 && rqDtls.currMerchandisingvalue != null) {
                Decimal assetPrice = eq.salePrice__c * eq.quantity__c;
                xmlW.writeCharacters(String.valueOf((Decimal.valueOf(rqDtls.currMerchandisingvalue.remove('%'))) / assetPrice));
            } else {
                xmlW.writeCharacters('0');
            }
            xmlW.writeEndElement();
        }
        xmlW.writeStartElement(null, 'Other1Pct', null);
        xmlW.writeCharacters('0');
        xmlW.writeEndElement();
        xmlW.writeEndElement(); //End of CQSSubsidyData
        xmlW.writeEndElement(); //End of Subsidy
    }
    

    
    public static void addGenericTagstoXML(XmlStreamWriter xmlW) {
        
        //START : GENERIC TAGS REQUIRED FOR CALCULATION
        xmlW.writeStartElement(null, 'EnableAsset', null);
        xmlW.writeAttribute(null, null, 'asset', 'all');
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'Calculate', null);
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'CqsData', null); //START CQS DATA
        xmlW.writeStartElement(null, 'BasePayment', null);
        xmlW.writeAttribute(null, null, 'query', 'true');
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'WeeklyEquiv', null);
        xmlW.writeAttribute(null, null, 'query', 'true');
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'HourlyEquiv', null);
        xmlW.writeAttribute(null, null, 'query', 'true');
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'MiddleEastFlatRate', null);
        xmlW.writeAttribute(null, null, 'query', 'true');
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'MiddleEastFlatCustomerRate', null);
        xmlW.writeAttribute(null, null, 'query', 'true');
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'MiddleEastReducingRate', null);
        xmlW.writeAttribute(null, null, 'query', 'true');
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'AnnualFlatRate', null);
        xmlW.writeAttribute(null, null, 'query', 'true');
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'TotalInterestRate', null);
        xmlW.writeAttribute(null, null, 'query', 'true');
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'TotalInterestPaid', null);
        xmlW.writeAttribute(null, null, 'query', 'true');
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'CISOverPayment', null);
        xmlW.writeAttribute(null, null, 'query', 'true');
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'BlendedCustomerRate', null);
        xmlW.writeAttribute(null, null, 'query', 'true');
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'FENumPmts', null);
        xmlW.writeAttribute(null, null, 'query', 'true');
        xmlW.writeEndElement();
        xmlW.writeEndElement(); //END CQS DATA
        
        xmlW.writeStartElement(null, 'TermInMonths', null);
        xmlW.writeAttribute(null, null, 'query', 'true');
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'Fees', null); //START FEES
        xmlW.writeStartElement(null, 'Fee', null); //START FEE INDEX
        xmlW.writeAttribute(null, null, 'index', '*');
        xmlW.writeStartElement(null, 'Description', null);
        xmlW.writeAttribute(null, null, 'query', 'true');
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'Amount', null);
        xmlW.writeAttribute(null, null, 'query', 'true');
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'FeeDate', null);
        xmlW.writeAttribute(null, null, 'query', 'true');
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'IsAnExpense', null);
        xmlW.writeAttribute(null, null, 'query', 'true');
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'IsLesseeObligation', null);
        xmlW.writeAttribute(null, null, 'query', 'true');
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'KeptAsAPercent', null);
        xmlW.writeAttribute(null, null, 'query', 'true');
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'PercentOfTotalCost', null); 
        xmlW.writeAttribute(null, null, 'query', 'true');
        xmlW.writeEndElement();
        xmlW.writeEndElement(); //END FEE INDEX
        xmlW.writeEndElement(); //END FEES
        
        xmlW.writeStartElement(null, 'Yields', null); //START YIELDS
        xmlW.writeAttribute(null, null, 'index', '*');
        xmlW.writeStartElement(null, 'Yield', null); //START YIELD
        xmlW.writeAttribute(null, null, 'Name', 'UK APR');
        xmlW.writeStartElement(null, 'NPT', null);
        xmlW.writeAttribute(null, null, 'query', 'true');
        xmlW.writeEndElement();
        xmlW.writeEndElement(); //END YIELD
        xmlW.writeEndElement(); //END YIELDS
        
        xmlW.writeStartElement(null, 'Results', null); //START YIELDS
        xmlW.writeStartElement(null, 'FullTermRateAllIn', null);
        xmlW.writeAttribute(null, null, 'query', 'true');
        xmlW.writeEndElement();
        xmlW.writeEndElement(); //END YIELDS
        
        xmlW.writeStartElement(null, 'Subsidies', null); //START SUBSIDIES
        xmlW.writeStartElement(null, 'Subsidy', null); //START SUBSIDY
        xmlW.writeAttribute(null, null, 'index', '*');
        xmlW.writeStartElement(null, 'AssociationIndex', null);
        xmlW.writeAttribute(null, null, 'query', 'true');
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'CQSSubsidyData', null);
        xmlW.writeAttribute(null, null, 'query', 'true');
        xmlW.writeEndElement();
        
        xmlW.writeEndElement(); //END SUBSIDY
        xmlW.writeEndElement(); //END SUBSIDIES
        
        xmlW.writeStartElement(null, 'TransactionState', null);
        xmlW.writeAttribute(null, null, 'query', 'true');
        xmlW.writeEndElement();
        xmlW.writeStartElement(null, 'Rents', null);
        xmlW.writeAttribute(null, null, 'query', 'true');
        xmlW.writeEndElement();
        //END : GENERIC TAGS REQUIRED FOR CALCULATION
    }
    
    
     public static XmlStreamWriter startTag(XmlStreamWriter xmlw)
    {
        //XmlStreamWriter xmlW = new XmlStreamWriter();
        xmlW.writeStartDocument('utf-8', '1.0'); //PARENT XML TAG
        xmlW.writeStartElement(null, 'SUPERTRUMP', null); //PARENT SUPERTRUMP TAG
        xmlW.writeAttribute(null, null, 'behavior', 'web');
        xmlW.writeStartElement(null, 'TRANSACTION', null); //START A TRANSACTION,CAN CONTAIN MULTIPLE TRANSACTION STATES
        return xmlW;
    }
    
    public static XmlStreamWriter endTag(XmlStreamWriter xmlw)
    {
        xmlW.writeEndElement(); //CLOSE TRANSACTION
        xmlW.writeStartElement(null, 'AppData', null); // Check DLL/SuperTrump Server Version
        xmlW.writeStartElement(null,'Version',null);
        xmlW.writeAttribute(null,null,'query','true');
        xmlW.writeEndElement();     //Close Version
        xmlW.writeStartElement(null,'BuildNumber',null);
        xmlW.writeAttribute(null,null,'query','true');
        xmlW.writeEndElement();     //Close BuildNumber
        xmlW.writeStartElement(null,'FullVersionNumber',null);
        xmlW.writeAttribute(null,null,'query','true');
        xmlW.writeEndElement();     //Close FullVersionNumber
        xmlW.writeEndElement();     //Close AppData End Check DLL/SuperTrump Server Version
        xmlW.writeEndElement(); //CLOSE SUPERTRUMP
        xmlW.writeEndDocument(); //CLOSE XML DOCUMENT
        return xmlW;
    }
     
   public static List<String> getPaymentTiming(TA_Cls_Web_calculateQuote.Request rqDtls){
        List<String> paymentTimingLst = new List<String>();
        if (!String.isBlank(rqDtls.paymentTiming)) {
            paymentTimingLst.add(rqDtls.paymentTiming);
        } else {
            paymentTimingLst.add('Arrears');
        }
        return paymentTimingLst; 
    }
   
    public static TA_MerchandisePrograms__c getOptMP(List<TA_MerchandisePrograms__c> merPrg,String model,String partnership)
    {
        TA_MerchandisePrograms__c tm;
        Map<String , TA_MerchandisePrograms__c> varPct = new Map<String,TA_MerchandisePrograms__c>();
        Map<String , TA_MerchandisePrograms__c> varAmt = new Map<String,TA_MerchandisePrograms__c>();
        for (TA_MerchandisePrograms__c merchPrgrm : merPrg) {
            if (merchPrgrm.productId__c == model && merchPrgrm.interest_rate__c.contains(partnership)) {
                if(merchPrgrm.variancePercent__c.contains('%'))
                {
                    varPct.put(((merchPrgrm.variancePercent__c).remove('%')),merchPrgrm);
                }
                else{
                    varAmt.put((merchPrgrm.variancePercent__c),merchPrgrm);  
                }
            }
        }
        
        if(varAmt.keySet().size() == 0 && varPct.keySet().size() == 0) //if no FMP
        {
            return tm;
        }
        if(varAmt.keySet().size() == varPct.keySet().size()) //1st FMP in % & 2nd FMP in Amt
        {
            return merPrg[0];
        }
        if(varAmt.keySet().size() > varPct.keySet().size()) //1st FMP in % & 2nd FMP in Amt
        {
            List<String> aList = new List<String>();
            aList.addAll(varAmt.keySet());
            aList.sort();
            String getList = aList.get(0);
            return varAmt.get(getList);
        }
        else
        {
            List<String> aList = new List<String>();
            aList.addAll(varPct.keySet());
            aList.sort();
            String getList = aList.get(0);
            return varPct.get(getList);
        }
    }
    
    
     public static String calcDownPayment(TA_Cls_Web_calculateQuote.Request rq, Decimal astCst,Decimal totalPrice) {
        Decimal prcnt = (astCst / totalPrice);
        Decimal baseDownPymnt = 0;
        if (String.isBlank(rq.downPayment)) {
            baseDownPymnt = 0;
        } else if (String.valueOf(rq.downPayment).contains('%')) {
            baseDownPymnt = Decimal.valueOf(rq.downPayment.remove('%')) / 100 * astCst;
        } else {
            baseDownPymnt = Decimal.valueOf(rq.downPayment) * prcnt;
        }
        
        if (!String.isBlank(rq.tax1)) {
            if (String.valueOf(rq.tax1).contains('%')) {
                baseDownPymnt += Decimal.valueOf(rq.tax1.remove('%')) / 100 * astCst;
            } else {
                baseDownPymnt += Decimal.valueOf(rq.tax1);
            }
        }
        
        if (!String.isBlank(rq.tax2)) {
            if (String.valueOf(rq.tax2).contains('%')) {
                baseDownPymnt += Decimal.valueOf(rq.tax2.remove('%')) / 100 * astCst;
            } else {
                baseDownPymnt += Decimal.valueOf(rq.tax2);
            }
        }
        
        if (!String.isBlank(rq.tax3)) {
            if (String.valueOf(rq.tax3).contains('%')) {
                baseDownPymnt += Decimal.valueOf(rq.tax3.remove('%')) / 100 * astCst;
            } else {
                baseDownPymnt += Decimal.valueOf(rq.tax3);
            }
        }
        
        return String.valueOf(Integer.valueOf(baseDownPymnt));
    }
    
    
  	 public static String customDateFormat(String term,String StartDate)
        {
            String[] myStr = StartDate.split('-');
            Integer day, mon, year;
            year = Integer.valueOf(myStr[0]);
            mon = Integer.valueOf(myStr[1]);
            day = Integer.valueOf(myStr[2]);
            Date d = Date.newInstance(year, mon, day);
            DateTime newDate = d.addMonths(Integer.valueOf(term)); // add month based on term US 18136 
            String s = newDate.formatGMT('yyyy-MM-dd');
            return s + '';
        }  
    
     
     public static String convertTwoDecimalPt(String amt) {
        String decimalAmt = '';
        if (String.isBlank(amt) || amt == '0') {
            decimalAmt = '0';
        } else {
            decimalAmt = String.valueOf(Decimal.valueOf(amt).setScale(2));
        }
        return decimalAmt;
    }
    
 
    public static String convertToHundred(String pymnt) {
        Decimal payRoundoff = 0;
        Integer Origen_int = (Integer) Decimal.valueOf(pymnt).round(System.RoundingMode.HALF_EVEN);
        if (Math.mod(Origen_int, 100) > 0) {
            payRoundoff = Origen_int + (100 - Math.mod(Origen_int, 100));
        } else {
            payRoundoff = Origen_int;
        }
        return payRoundoff + '';
    }

    private without sharing class UtilClassRecord
    {
        private UtilClassRecord(){}
        private  List<TA_QuoteSetting__c> getQS(String cntry)
        {
            return  [SELECT Id,Available_Payment_Time_Frame__c,BOR_Field_Type__c,BOR_Default_Value__c,
                                  Choices__c,Country_Field__c,Country_Field__r.Country_Code__c,Database_Field__c,
                                  Default_Payment_Time_Frame__c,Default_Value__c,English_Field_Name__c,Field_Type__c,
                                  Override__c,Partnership_Level__c,Rate__c,Show_in_Quote_Letter__c,Term__c,RecordType.Name,
                                  Variance_Calculation__c,Visible_to_Dealer__c,EmailDescription__c,New_Terms_Condition__c,Visible_To_Employee__c,
                                           Dealer_Account__c,Show_Signature_Block__c,No_of_Decimals__c
                                  FROM TA_QuoteSetting__c WHERE Country_Field__r.Country_Code__c= : cntry];
            
        }
    }
    
    public static Account currentUserAccount {
        get {
            if (currentUserAccount == null){
                if(GC_Utility.currentUser.AccountId != null) {
                    currentUserAccount = [
                        SELECT Id, Name, RecordTypeId, CCAN__c
                        FROM Account
                        WHERE Id = :GC_Utility.currentUser.AccountId WITH USER_MODE
                    ];
                }
                else{
                    currentUserAccount = new Account();
                }
            }
            return currentUserAccount;
        }
        private set;
    }
    
    public static String getDealerImage() {
        try {
            String usrId = userinfo.getUserId();
            User user = [
                SELECT firstname, lastname, email,UserRoleId,LanguageLocaleKey,MobilePhone,FPD_Division__c,
                Phone,LocaleSidKey,CurrencyISOCode,ContactId, Country__c
                from User
                where Id = :usrId WITH USER_MODE
                LIMIT 1
            ];
            if (user != null) {
                Contact contact = [
                    select AccountId, Account.Name,Account.Dealer_Code_del__c,
                    Account.Logo_URL__c
                    from Contact
                    where Id = :user.ContactId WITH USER_MODE 
                    LIMIT 1
                ];
                
                String tmp = null;
                if (contact.Account.Logo_URL__c <> null) {
                    tmp = contact.Account.Logo_URL__c.split('=')[1];
                    Document d = [SELECT Body from Document where Id = :tmp WITH SYSTEM_MODE];
                    return EncodingUtil.base64Encode(d.body);
                }
            }
            return null;
        } catch(Exception e) {
            String message = e.getMessage();
            return null;
        }
    }
 }