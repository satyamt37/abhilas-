global with sharing class GC_MenuController {
    
    @AuraEnabled
    public static String getMainMenu(String locale) {
        // PERF 16-Nov-2020 6056 Added condition to check the user is a Commercial Customer user or no.
        String menuType =
            GC_Utility.isCustomerPortalUser() ? 'Customer' :
                GC_Utility.isProspectivePortalUser() ? 'Prospective Customer' :
                    GC_Utility.isCommercialCustomerPortalUser() ? 'Commercial Customer' :
                        GC_Utility.isDealerPortalUser() ? 'Dealer' :
                            GC_Utility.isInternalPortalUser() ? 'Internal' :
                                GC_Utility.isGuestUser() ? 'Guest' : 'Unknown';
        // if we didn't get a locale from the Lightning component, grab it from the current user
        if(String.isBlank(locale)){
            locale = String.isNotBlank(GC_RegistrationUtil.currentUser.Portal_Locale__c) ? GC_RegistrationUtil.currentUser.Portal_Locale__c : GC_RegistrationUtil.currentUser.LocaleSidKey;
        }
       // get the settings for the current country
        TA_Country__c settings = GC_Utility.getCountrySettings(GC_Utility.getCountryCode(locale));

        Main_Menu_Setting__mdt[] menuItemsToShow = new Main_Menu_Setting__mdt[]{};
        Main_Menu_Setting__mdt[] menuItems = [
                SELECT Label, Page_Reference__c, Sort_Order__c,Menu_Type__c
                FROM Main_Menu_Setting__mdt
                WHERE Menu_Type__c = :menuType 
                AND Active__c = true WITH USER_MODE
                ORDER BY Sort_Order__c ASC 
        ];
        System.debug('The menuItems are ' + menuItems);

        // get sub-menu items
        Sub_Menu_Setting__mdt[] subMenuItems = getSubMenu(locale);

        List<MenuItemsWrapper> menuItemsWrapperList = new List<MenuItemsWrapper>();

        //Start: Remove this condition in future , as this is temp requirement for AU US: 73993 Shankar
        List < Account > linkAccount = new List < Account > ();
         Integer LinkedcommercialAccountCount = 0;
        if(settings.Country_Code__c == 'AU'){
            linkAccount = GC_CA_List_CatCardController.executeAccountQuery();
            LinkedcommercialAccountCount = linkAccount.size();
        }
        //END: Remove this condition in future , as this is temp requirement for AU US: 73993
        // PERF 6061 12-Dec-2020 to get the Commercial Account Count for redirection on click the Cat Card menu.
        Integer commercialAccountCount=0;
        commercialAccountCount = GC_Utility.getCommercialAccountCount();
        // PERF 6062 25-feb-2021 to get the Contracts Count for redirection on click the Contracts menu.
        Integer retailAccountCount=0;
        retailAccountCount=GC_Utility.getRetailAccountCount();
        Boolean isCatCreditsIntl = settings.GC_CP_CatCredits_Intl__c;
        System.debug('isCatCreditsIntl is = ' + isCatCreditsIntl);
        Boolean isRewardsVisible;
        if(isCatCreditsIntl){
            isRewardsVisible = GC_CP_LinkCatCreditsController.getRewardsTabVisibility();
            isCatCreditsIntl = GC_CP_LinkCatCreditsController.getCatCreditVisibility();
            //isCatCreditsIntl = GC_CP_LinkCatCreditsController.getCatCreditIntlVisibility();
        }

        
        MenuSettingsByCountry msbc = new MenuSettingsByCountry(locale);
        if (settings.GC_RR_Enable_Rewards_Menu__c && (GC_Utility.isCustomerPortalUser() || GC_Utility.isProspectivePortalUser() || GC_Utility.isCommercialCustomerPortalUser()) && msbc.commercialAccountCount > 0 ) {
            //{SAN} Fire Auto Sharing of the loyalty account if cat card is present. //19593
            // update this field to falls before calling the api user.RR_UserManagement_Batch__c = false;
            Id currUserId = UserInfo.getUserId();
            List<User> currUser = [SELECT Id, RR_UserManagement_Batch__c,RR_UserManagement_Batch_Status__c 
                                        FROM User 
                                            WHERE Id =: currUserId 
                                                WITH User_Mode 
                                                    LIMIT 1];
            
            if(currUser.size() != 0){
                try{
                    currUser[0].RR_UserManagement_Batch_Status__c = 'False';
                    update as user currUser;
                } catch(Exception e){
                    System.debug('Generic Catch Excpetion on RR_UserManagement_Batch_Status__c Update');
                }
            }
            GC_CA_Utility.autoshareloyaltyaccount();
           } 
        // check the settings and only show the menuItems that are enabled. Add them in Sort_Order__c order. 
        for(Main_Menu_Setting__mdt mi : menuItems){
            if(isValidMenuItem(mi.Label, mi.Page_Reference__c, msbc)){
                List<Sub_Menu_Setting__mdt> childSubMenuItems = getSubMenuItemsForMainMenuItem(mi.Id, subMenuItems);
                
                MenuItemsWrapper menuItem = new MenuItemsWrapper();
                menuItem.mainMenuItem = new Item();
                
                menuItem.mainMenuItem.Label = mi.Label;
                menuItem.mainMenuItem.Id = mi.Id;
                menuItem.mainMenuItem.Page_Reference = mi.Page_Reference__c;
                menuItem.mainMenuItem.Sort_Order = mi.Sort_Order__c;
                menuItem.mainMenuItem.displayLabel = getLabelDynamically(mi.Label);
                menuItem.mainMenuItem.menuType = mi.Menu_Type__c;
                
                // If we have sub-menu items, add them to the wrapper 
                if(childSubMenuItems.size() > 0){
                    menuItem.subMenuItems = new List<Item>();
                    
                    for(Sub_Menu_Setting__mdt smi : childSubMenuItems){
                        Item subMenuItem = new Item();
                        subMenuItem.Label = smi.Label;
                        subMenuItem.Id = smi.Id;
                        subMenuItem.Page_Reference = smi.Page_Reference__c;
                        subMenuItem.Sort_Order = smi.Sort_Order__c;
                        subMenuItem.displayLabel = getLabelDynamically(smi.Label);
                        menuItem.subMenuItems.add(subMenuItem);
                    }
                }
                
                menuItemsWrapperList.add(menuItem);
                
            }
        }
        return JSON.serialize(menuItemsWrapperList);
    }

    private static String getLabelDynamically(String labelKey){
        return System.Label.get('',labelKey,UserInfo.getLanguage());
    }
    
    private static List<Sub_Menu_Setting__mdt> getSubMenuItemsForMainMenuItem(String mainMenuLabel, List<Sub_Menu_Setting__mdt> subMenuItems){
        List<Sub_Menu_Setting__mdt> returnSubMenuItems = new List<Sub_Menu_Setting__mdt>();
        for(Sub_Menu_Setting__mdt smi : subMenuItems){
            if(smi.Parent_Tab__c == mainMenuLabel){
                returnSubMenuItems.add(smi);
            }
        }
        return returnSubMenuItems;
    }

    class Item{
        String Label;
        String Id;
        String Page_Reference;
        Decimal Sort_Order;
        String displayLabel;
        String menuType;
    }

    class MenuItemsWrapper{
        Item mainMenuItem;
        List<Item> subMenuItems;
    }
    
    @AuraEnabled
    public static Sub_Menu_Setting__mdt[] getSubMenu (String locale) {
        if(String.isBlank(locale)){
            locale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey;
        }
        MenuSettingsByCountry msbc = new MenuSettingsByCountry(locale);
        return getSubMenu(locale, msbc);
    }
    public static Sub_Menu_Setting__mdt[] getSubMenu(String locale, MenuSettingsByCountry msbc){
        String menuType =
                GC_Utility.isCustomerPortalUser() ? 'Customer' :
                        GC_Utility.isProspectivePortalUser() ? 'Prospective Customer' :
                                GC_Utility.isDealerPortalUser() ? 'Dealer' :
                                        GC_Utility.isInternalPortalUser() ? 'Internal' :
                                                GC_Utility.isGuestUser() ? 'Guest' : 'Unknown';

        // if we didn't get a locale from the Lightning component, grab it from the current user
        if(String.isBlank(locale)){
            locale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey;
        }

        // get the settings for the current country
        TA_Country__c settings = GC_Utility.getCountrySettings(GC_Utility.getCountryCode(locale));

        Sub_Menu_Setting__mdt[] subMenuItems = [
                SELECT Label, Page_Reference__c, Sort_Order__c, Menu_Type__c,Parent_Tab__c
                FROM Sub_Menu_Setting__mdt
                WHERE Menu_Type__c = :menuType WITH USER_MODE
                ORDER BY Sort_Order__c ASC
        ];
        Sub_Menu_Setting__mdt[] validSubMenuItems = new List<Sub_Menu_Setting__mdt>();
          // check the settings and remove the appropriate items if not enabled
        for(Integer i = 0; i < subMenuItems.size(); i++){
            Sub_Menu_Setting__mdt mi = subMenuItems[i];
            // 01/24/2020. Shashi P. Added GC_FAQ_Enabled__c field to SOQL query to enable FAQ menu item in MCF as configurable for country.
            if(!settings.GC_FAQ_Enabled__c && mi.Page_Reference__c.containsIgnoreCase('gc-faq')){
                continue;
            }
            //Shashi P changes ends.
            if(isValidMenuItem(mi.Label, mi.Page_Reference__c, msbc)){
                validSubMenuItems.add(mi);
            }
            
        }
        
        return validSubMenuItems;
    }
    
    /// GC_ContractMenu Code
    private static final String subClass = 'subSelected';
    
    @AuraEnabled
    public static menuField getContractDocMenu(String contractDocId, String page) {
        try{
            system.debug('contract doc id = ' + contractDocId);
            String recId = String.escapeSingleQuotes(contractDocId);
            if (!String.isEmpty(recId) ) {
                String ContractId = [SELECT Contract__c
                                        FROM Contract_Document__c
                                        WHERE Id = :recId
                                        WITH USER_Mode].Contract__c;
                if (!String.isEmpty(ContractId)){
                    return GC_MenuController.getContractsMenu(ContractId, page);
                }
            }
            return null;
        }catch(Exception e){
            String message = label.GC_CA_getContractsMenu_Label;
           throw new AuraHandledException(message);
        }
    }
    
    @AuraEnabled
    public static menuField getContractsMenu(String contractId, String page) {
       try
       {
           Contract_c__c contract = null;
           String recId = String.escapeSingleQuotes(contractId);
           if (!String.isEmpty(recId) ) {
               contract = [
                   SELECT Legal_Status_Code__c,Product_Name__c,Invoice_Format__c, CCAN__c, source__c, Branch__c, Branch_Code__c,
                            Contract_status_code__c, name,Contract_Status__c,Country_Code__c, HOV_Invoices__c, currencyIsoCode, Active_Assets__c, SHARING_CMF__c, SHARING_CPF__c,
                            (SELECT Id FROM Contract_Documents__r WHERE Contract__c =: recId AND isExternal__c = TRUE LIMIT 1)
                   FROM Contract_c__c
                   WHERE Id = : recId 
                   WITH User_Mode];
               TA_Country__c userCountryDetails = GC_Utility.getCountrySettings();
            //System.debug('---------------------------')
               menuField tempMI = getContractsMenuItem(page, userCountryDetails, contractId, contract);
           return tempMI;
           }
           return null;
       }
       catch(Exception ex)
       {
           //System.debug('Exceptions ---- ' + ex);
           String message = label.GC_CA_getContractsMenu_Label; 
           throw new AuraHandledException(message);
       }
   }
    
    

   /*@AuraEnabled
   public static menuField getContractsMenu(String contractId, String page) {
       Contract_c__c contract = null;
       if (!String.isEmpty(contractId) ) {
           contract = [
                   SELECT Legal_Status_Code__c,Product_Name__c,Invoice_Format__c, CCAN__c, source__c, branch__c, Branch_Code__c,
                           Contract_status_code__c, name,Contract_Status__c,Country_Code__c, HOV_Invoices__c, currencyIsoCode, Active_Assets__c
                   FROM Contract_c__c
                   WHERE Id = :contractId];
           TA_Country__c userCountryDetails = GC_Utility.getCountrySettings();
           menuField tempMI = getContractsMenuItem(page, userCountryDetails, contractId, contract);
           return tempMI;
       }
       return null;
   }*/

   private static MenuField getContractsMenuItem(String page, TA_Country__c userCountryDetails, String contractId, Contract_c__c contract) {
       string userlocale = UserInfo.getLocale();

       menuField tempMI = null;

       String menuName = (userlocale != null && !(userlocale.toLowerCase().contains('mx'))) ? System.Label.GP_Lease_Loan_Contracts : System.Label.GP_Contracts;
       tempMI = new MenuField(menuName, '/contract-c', page, null);

       if (contractId != null) {
           tempMI.addSubMenuItem(system.Label.GP_Contract_Summary, '/contract-c/' + contractId, 'contract-c', subClass);

        /*   if (userCountryDetails.GP_WU_Payment__c && !GC_Utility.isDealerPortalUser()) {
               if (contract.Active_Assets__c > 0 || contract.Contract_status_code__c == '21' || contract.Contract_status_code__c == '27') {
                   // Make a payment will be available in menu if the country has on line payments enabled
                   if (userCountryDetails.GC_Make_a_Payment_Enabled__c) {
                       tempMI.addSubMenuItem(system.Label.GP_Make_a_Payment, '/gc-makeapayment?contractId=' + contractId, 'gc-makeapayment', subClass);
                   }
               }
           }*/
         if (userCountryDetails.GC_Make_a_Payment_Enabled__c &&!GC_Utility.isDealerPortalUser()) {
               if(contract.Active_Assets__c> = 0 || contract.Contract_status_code__c == '21' || contract.Contract_status_code__c == '27'){
                   tempMI.addSubMenuItem(system.Label.GP_Make_a_Payment, '/gc-makeapayment?contractId=' + contractId, 'gc-makeapayment', subClass);
               }
           }
           
           if (userCountryDetails.GC_Enable_PaymentOptions__c) {
                   tempMI.addSubMenuItem(system.Label.GC_PaymentOptions, '/gc-paymentoptions?contractId=' + contractId, 'gc-paymentoptions', subClass);
               
           }
           
           if (userCountryDetails.GC_Enable_CustomerStatement__c) {
                   tempMI.addSubMenuItem(system.Label.GC_CustomerStatement, '/gc-customerstatement?contractId=' + contractId, 'gc-customerstatement', subClass);
               
           }
           
           if (userCountryDetails.GC_Enable_StatementOfAccount__c) {
                   tempMI.addSubMenuItem(system.Label.GC_StatementOfAccount, '/gc-statementofaccount?contractId=' + contractId, 'gc-statementofaccount', subClass);
               
           }

           if (userCountryDetails.GC_Enable_Payment_in_Full__c) {
                if(contract.Active_Assets__c < = 0) {
                    tempMI.addSubMenuItem(system.Label.GC_PaidInFull, '/gc-paidinfulldocuments?contractId=' + contractId, 'gc-paidinfulldocuments', subClass);
                }
           }

           if (userCountryDetails.GC_Enable_Clearance_Letter__c) {
                if(contract.Active_Assets__c < = 0) {
                    tempMI.addSubMenuItem(system.Label.GC_ClearanceLetterDocuments  , '/gc-clearanceletter?contractId=' + contractId, 'gc-clearanceletter', subClass);
                }
            }
           
           if (userCountryDetails.GP_OpenItemDetails__c && GP_Utility.isElgibleContractToView(contract) ) {

               //Added by DP
               if (userCountryDetails.GP_ContractView5__c) {
                   tempMI.addSubMenuItem(system.Label.GP_Open_Item_Details, '/gc-openitemdetails?type=offsystem&contractId=' + contractId, 'gc-openitemdetails', subClass);
               }
               else {
                   if (userCountryDetails.GP_is_late_change_group_required__c) {
                       tempMI.addSubMenuItem(system.Label.GP_Open_Item_Details, '/gc-openitemdetails?type=lc&contractId=' + contractId, 'gc-openitemdetails', subClass);
                   }
                   else {
                       tempMI.addSubMenuItem(system.Label.GP_Open_Item_Details, '/gc-openitemdetails?type=default&contractId=' + contractId, 'gc-openitemdetails', subClass);
                   }
               }
           }
             //Start Changes for Structured Finance Customer Payoff
             Boolean isDealer = GC_Utility.isDealerPortalUser();
           if((contract.SHARING_CMF__c == true || contract.SHARING_CPF__c == true) && userCountryDetails.GC_Enable_Structured_Finance_Payoff__c == true){
                set<String> sfBranchCodesPayoff = new Set<String>();
                if (String.isNotBlank(userCountryDetails.GC_Structured_Finance_Branch_Code_Payoff__c)) {
                    sfBranchCodesPayoff.addAll(new List<String>(userCountryDetails.GC_Structured_Finance_Branch_Code_Payoff__c.split(';')));
              }
              Boolean isBranchCodeMatch = 
                (String.isNotBlank(contract.Branch_Code__c) && sfBranchCodesPayoff.contains(contract.Branch_Code__c) && !isDealer) ||
                (String.isNotBlank(contract.Branch__c) && sfBranchCodesPayoff.contains(contract.Branch__c) && !isDealer);

            if (isBranchCodeMatch) {
            tempMI.addSubMenuItem(system.Label.GP_Buyout, '/gc-buyout?contractId=' + contractId,'gc-buyout',subClass);
              /* if (String.isNotBlank(contract.Branch_Code__c) && sfBranchCodesPayoff.contains(contract.Branch_Code__c) && !isDealer) {
                tempMI.addSubMenuItem(system.Label.GP_Buyout, '/gc-buyout?contractId=' + contractId,'gc-buyout',subClass); */
            }
            else {
                   //returns the menu without the  option disables it
               }
            } 
           //End Changes for Structure Finance Customer Payoff
          
         //ALM 2663 - Adding condition to trigger payoff for dealers - SM - 10/2019
          else if ((userCountryDetails.GP_Buyout__c && !isDealer) || (userCountryDetails.GP_Dealer_Buyout__c && isDealer)) {
               set < String > ouset = new Set < String >((userCountryDetails.GP_Financial_Product_Codes__c).split(';'));
               if (ouset.contains(contract.Product_Name__c) && contract.Active_Assets__c > 0) {
                   tempMI.addSubMenuItem(system.Label.GP_Buyout, '/gc-buyout?contractId=' + contractId, 'gc-buyout', subClass);
               }
               else {
                   //returns the menu without the buyout option disables it
               }
           }
           System.debug('+++++ userCountryDetails '+ userCountryDetails);
           System.debug('+++++ userCountryDetails.GP_Amortization__c '+ userCountryDetails.GP_Amortization__c);
            //Start Changes for Structured Finance Customer By Dipeeka
           if((contract.SHARING_CMF__c == true || contract.SHARING_CPF__c) == true && userCountryDetails.GC_Enable_StructuredFinance_Amortization__c == true){
                set<String> sfBranchCodes = new Set<String>();
                if (String.isNotBlank(userCountryDetails.GC_Structured_FinanceBranchCodes_Amort__c)) {
                    sfBranchCodes.addAll(new List<String>(userCountryDetails.GC_Structured_FinanceBranchCodes_Amort__c.split(';')));
              }
              Boolean isBranchCodeMatch = 
                (String.isNotBlank(contract.Branch_Code__c) && sfBranchCodes.contains(contract.Branch_Code__c)) ||
                (String.isNotBlank(contract.Branch__c) && sfBranchCodes.contains(contract.Branch__c));

            if (isBranchCodeMatch) {
            tempMI.addSubMenuItem(system.Label.GP_Amortization, '/gc-amortization?contractId=' + contractId,'gc-amortization',subClass);
              /* if (String.isNotBlank(contract.Branch_Code__c) && sfBranchCodes.contains(contract.Branch_Code__c)) {
                tempMI.addSubMenuItem(system.Label.GP_Amortization, '/gc-amortization?contractId=' + contractId,'gc-amortization',subClass); */
            }
            else {
                   //returns the menu without the  option disables it
               }
            } 
           //End Changes for Structure Finance Customer
           else if (userCountryDetails.GP_Amortization__c) {
               String gpFinProductCodes = userCountryDetails.GP_Financial_Product_Codes_Amortization__c;
               set < String > ouset;
               if (gpFinProductCodes != null) {
                   ouset = new Set < String >(gpFinProductCodes.split(';'));
               }
             //  System.debug('+++++ contract.Active_Assets__c '+  contract.Active_Assets__c );
               if ((ouset != null && ouset.contains(contract.Product_Name__c) && contract.Active_Assets__c > 0) || contract.SOURCE__c == 'BR') {
                   tempMI.addSubMenuItem(system.Label.GP_Amortization, '/gc-amortization?contractId=' + contractId, 'gc-amortization', subClass);
                   
               }
               else {
                   //returns the menu without the  option disables it
               }
           }


           if ((userCountryDetails.GP_Invoice__c && !isDealer) || (userCountryDetails.Enable_Dealer_Invoice__c && isDealer)) {
               //set < String > ouset = new Set < String > ((userCountryDetails.GP_Financial_Product_Codes_Amort__c).split(';'));
               //Added by DP
               if (userCountryDetails.GP_ContractView5__c) {
                   tempMI.addSubMenuItem(system.Label.GP_Invoice, '/gc-invoice?contractId=' + contractId, 'gc-invoice', subClass);
               }
               else {
                   if (userCountryDetails.GP_Invoice__c) {
                       tempMI.addSubMenuItem(system.Label.GP_Invoice, '/gc-invoice?contractId=' + contractId, 'gc-invoice', subClass);
                   }
                   else {
                       //returns the menu without the invoice option disables it
                   }
               }
           }

           if (userCountryDetails.GP_Related_Receipts__c && !GC_Utility.isDealerPortalUser()) {
               //Added by DP
               if (userCountryDetails.GP_ContractView5__c) {
                   tempMI.addSubMenuItem(system.Label.GP_Payment_History, '/gc-payment-history?contractId=' + contractId, 'gc-payment-history', subClass);
               }
               else {
                   if (userCountryDetails.GP_Is_Receipt_date_required__c) {
                       tempMI.addSubMenuItem(system.Label.GP_Payment_History, '/gc-payment-history?contractId=' + contractId, 'gc-payment-history', subClass);
                   }
                   else {
                       tempMI.addSubMenuItem(system.Label.GP_Payment_History, '/gc-payment-history?contractId=' + contractId, 'gc-payment-history', subClass);
                   }
               }
           }

            //Added Portfolio Balance Confirmation - Ron on 81892
            if ((userCountryDetails.GC_CEA_PortfolioBalanceConfirmation__c && !isDealer) || (userCountryDetails.GC_CEA_DealerPortfolioBalance__c && isDealer)) { 
                tempMI.addSubMenuItem(system.Label.GC_PortfolioBalanceConfirmation, '/gc-portfoliobalanceconfirmation?contractId=' + contractId, 'gc-portfoliobalanceconfirmation', subClass);
            }

            //Added by Shankar 5564
            if (userCountryDetails.Enable_VAT_Schedule__c && userCountryDetails.GP_Financial_Product_Codes_VAT__c != null) {
                set < String > countryVATS = new Set < String >((userCountryDetails.GP_Financial_Product_Codes_VAT__c).split(';'));
                
                if (countryVATS.contains(contract.Product_Name__c) && contract.Active_Assets__c > 0 && isValidToVatSchedule(contract)) {
                    if (userCountryDetails.GP_ContractView5__c) {
                        tempMI.addSubMenuItem(system.Label.GC_VAT_Schedule, '/gc-vat-schedule?contractId=' + contractId, 'gc-vat-schedule', subClass);
                    }
                    else {
                        if (userCountryDetails.Enable_VAT_Schedule__c) {
                            tempMI.addSubMenuItem(system.Label.GC_VAT_Schedule, '/gc-vat-schedule?contractId=' + contractId, 'gc-vat-schedule', subClass);
                        }
                        else {
                            //returns the menu without the VAT option disables it
                        }
                    }
                }
                
            }
           if (userCountryDetails.GP_InterestLetter__c ) {
               tempMI.addSubMenuItem(system.Label.Interest_Letter, 'gc-invoiceletter?contractId=' + contractId, 'gc-invoiceletter', subClass);
           }

           // Added by DP
           if (userCountryDetails.Off_Systems_Invoice_Page__c) {
               tempMI.addSubMenuItem(system.Label.GP_Invoices, '/gc-invoice?contractId=' + contractId, 'gc-invoice', subClass);
           }
           //Start Changes for Structured Finance Customer By Dipeeka
           if((contract.SHARING_CMF__c == true || contract.SHARING_CPF__c == true) && userCountryDetails.GC_Enable_Structured_Finance_TaxInfo__c == true){
                set<String> sfBranchCodesTax = new Set<String>();
                if (String.isNotBlank(userCountryDetails.GC_StructuredFinanceBranchCodes_TaxInfo__c)) {
                    sfBranchCodesTax.addAll(new List<String>(userCountryDetails.GC_StructuredFinanceBranchCodes_TaxInfo__c.split(';')));
              }
              Boolean isBranchCodeMatch = 
                (String.isNotBlank(contract.Branch_Code__c) && sfBranchCodesTax.contains(contract.Branch_Code__c)) ||
                (String.isNotBlank(contract.Branch__c) && sfBranchCodesTax.contains(contract.Branch__c));

                if(isBranchCodeMatch) {
                tempMI.addSubMenuItem(system.Label.GP_TaxInformation, '/gc-taxinformation?contractId=' + contractId, 'gc-taxinformation', subClass);
              /* if (String.isNotBlank(contract.Branch_Code__c) && sfBranchCodesTax.contains(contract.Branch_Code__c)) {
                 tempMI.addSubMenuItem(system.Label.GP_TaxInformation, '/gc-taxinformation?contractId=' + contractId, 'gc-taxinformation', subClass); */
            }
            else {
                   //returns the menu without the  option disables it
               }
            } 
           //End Changes for Structure Finance Customer
           //tax information will be available in menu when tax information check box is checked .
           else if (userCountryDetails.GP_TaxInformation__c ) {
               tempMI.addSubMenuItem(system.Label.GP_TaxInformation, '/gc-taxinformation?contractId=' + contractId, 'gc-taxinformation', subClass);
           }
           if (userCountryDetails.GC_Enable_Interest_Certificate__c && !GC_Utility.isDealerPortalUser()) {
               tempMI.addSubMenuItem(system.Label.GC_InterestCertificate, '/gc-interestcertificate?contractId=' + contractId, 'gc-interestcertificate', subClass);
           }
           //Tax Letter tab for Brazil
           if (userCountryDetails.GC_Enable_Brazil_Tax_letter__c && !GC_Utility.isDealerPortalUser()) {
               tempMI.addSubMenuItem(system.Label.GP_Tax_Letter, '/gc-taxletter?contractId=' + contractId, 'gc-taxletter', subClass);

           }
           //Added by Medar for GC_FN_Development.
            //FN E-Signature Documents information will be available in menu when Enable Documents check box is checked .
            if (userCountryDetails.Enable_Documents__c && !GC_Utility.isDealerPortalUser()) {
                tempMI.addSubMenuItem(system.Label.GC_Documents, '/gc-documents?contractId=' + contractId, 'gc-documents', subClass);
            }
            if (userCountryDetails.Enable_DS_Documents__c && !GC_Utility.isDealerPortalUser() && contract.Contract_Documents__r.size() > 0) {
                tempMI.addSubMenuItem(system.Label.GC_Documents, '/contract-document/' + contract.Contract_Documents__r[0].Id, 'gc-ds-documents', subClass);
            }
       } 
       return tempMI;
   }
    private static Boolean isValidMenuItem(String label, String pageReference, MenuSettingsByCountry msbc ){
        Boolean valid = false;
        if (msbc.settings.GC_Disable_Customer_Access__c) {
                // 12871 MCF - Dealer Access Only - Unavailable Page
                // 07/15/2022 - Sean Begna - This pretty much omits everything. i.e. Only logo with link to Home will be shown.
                return false;
            } else if(!msbc.settings.GC_CA_Enable_Cat_Card__c && pageReference.containsIgnoreCase('gc-ca-ccapromotional')){
                return false; //CA 6058
            } else if(!msbc.settings.GC_FAQ_Enabled__c && pageReference.containsIgnoreCase('gc-faq')){
                
                return false; // ALM2928
            } else if(!msbc.settings.GC_Credit_Application_Enabled__c && pageReference.containsIgnoreCase('gc-oca-tab')){
                return false;
            } else if(!msbc.settings.GC_Credit_Application_Enabled__c && pageReference.containsIgnoreCase('apply')){
                return false;
            } else if(!msbc.settings.GC_Credit_Application_Enabled__c && pageReference.containsIgnoreCase('credit-applications')){ //11086
                return false;
            } else if(msbc.settings.GC_CA_Enable_Cat_Card__c && pageReference.containsIgnoreCase('gc-ca-ccapromotional') && msbc.commercialAccountCount > 0){
                return false; //CA 6061 3-Dec-2020 added to check Cat card menu redirection
            } else if(msbc.settings.GC_CA_Enable_Cat_Card__c && pageReference.containsIgnoreCase('gc-ca-list-cca') && msbc.commercialAccountCount==0){
                return false;//CA 6061 3-Dec-2020 added to check Cat card menu redirection
            } else if(!msbc.settings.GC_CA_Enable_Cat_Card__c && pageReference.containsIgnoreCase('gc-ca-list-cca')){
                return false; //CA 6061 3-Dec-2020 added to check Cat card menu redirection
            } else if(msbc.settings.GC_RR_Disable_Help_Menu__c && pageReference.containsIgnoreCase('gc-help')){
                return false;
            } else if(pageReference.containsIgnoreCase('gc-ca-contractpromotional') && msbc.retailAccountCount > 0){
                return false; // 6062 25-feb-2021 added to check contracts menu redirection
            } else if((!msbc.settings.GC_RR_Enable_Rewards_Menu__c || !msbc.isRewardsVisible) && pageReference.containsIgnoreCase('gc-RR-Summary')){
                return false;
            }  // US 84551
              else if(!msbc.settings.GC_CVA_AccountSummary__c && pageReference.containsIgnoreCase('gc-cva-accountsummary?show=GC_CVA_Account_Summary_Main')){
                return false; // Don't show CVA item to non CVA user
            } else if(!msbc.settings.GC_Insurance_Enable__c && pageReference.containsIgnoreCase('gc-insurance')){
                return false;
            } else if(!msbc.isCatCreditsIntl && pageReference.containsIgnoreCase('gc-cp-catcreditssummary?show=GC_CP_CatCreditsSummary')){
                return false;
            } else if(!msbc.settings.Enable_FSC_Insurance__c && pageReference.containsIgnoreCase('ins-pd-data-privacy')) {
                return false;
            } else {
                if(!msbc.settings.GC_CVA_AccountSummary__c && label == 'GC_CVA_Menu'){
                    return false;
                } 
                // Remove this condition in future , as this is temp requirement for AU US: 73993 : Shankar
                else if(msbc.settings.Country_Code__c == 'AU' && label == 'GC_CA_CatCard' && msbc.LinkedcommercialAccountCount <= 0){
                    return false;
                }else {
                    valid = true;
                }
            }
        return valid;
    }
    private static Boolean isValidToVatSchedule(Contract_c__c contract) {
        List<GC_VAT_Schedule_Conditions__mdt> contractStatusMdtList = [SELECT Id, MasterLabel, Country__c, Status__c 
                                                                       FROM GC_VAT_Schedule_Conditions__mdt WITH USER_MODE];
        
        List<String> invoiceFormats = new List<String>();
        List<String> invoiceCountries = new List<String>();
        List<String> contractStatusList = new List<String>();
        List<String> contractStatusCountryList = new List<String>();
        
        for(GC_VAT_Schedule_Conditions__mdt condition: contractStatusMdtList){
            if(condition.MasterLabel.equalsIgnoreCase('InvoiceFormat')){
                if(condition.Status__c != NULL){
                    invoiceFormats.addAll(condition.Status__c.split(','));
                }
                if(condition.Country__c != NULL){
                    invoiceCountries.addAll(condition.Country__c.split(','));
                }
            }
            if(condition.MasterLabel.equalsIgnoreCase('ContractSatus')){
                if(condition.Status__c != NULL){
                    contractStatusList.addAll(condition.Status__c.split(','));
                }
                if(condition.Country__c != NULL){
                    contractStatusCountryList.addAll(condition.Country__c.split(','));
                }
            }
        }
        
        if(contractStatusList.contains(contract.Contract_Status__c) && contractStatusCountryList.contains(contract.Country_Code__c)){
            return false;
        }
        
        if(invoiceFormats.contains(contract.Invoice_Format__c) && invoiceCountries.contains(contract.Country_Code__c)){
             return false;
        }
        return true;
    }
   public class MenuField {
       @AuraEnabled public String label {get;set;}
       @AuraEnabled public String link {get;set;}
       @AuraEnabled public String sClass {get;set;}
       @AuraEnabled public String page {get;set;}
       @AuraEnabled public String pageValue {get;set;}
       @AuraEnabled public List < MenuField > subMenu {get;set;}

       @TestVisible
       MenuField(String newLabel, String newLink, String pv, String classVal) {
           label = newLabel;
           link = newLink;
           pageValue = pv;
           page = newLink;
           if (isSelected(pageValue, newLink)) {
               sClass = classVal;
           }
       }
       public MenuField(String newLabel, String newLink, String pv) {
           label = newLabel;
           link = newLink;
           pageValue = pv;
           page = newLink;
           sClass = 'selected';
       }
       public boolean isSelected(String currentPage, String newPage) {
           if (currentPage == null || newPage == null) {
               return false;
           }
           return currentPage.split('\\?')[0].equals(newPage.split('\\?')[0]);
       }
       public void addSubMenuItem(String newLabel, String newLink, String page, String classVal) {
           if (subMenu == null) {
               subMenu = new List < MenuField >();
           }

           subMenu.add(new MenuField(newLabel, newLink, page, classVal));
       }
   }
   private with sharing class MenuSettingsByCountry{
        private TA_Country__c settings;
        private Integer commercialAccountCount;
        private Integer retailAccountCount;
        private Boolean isCatCreditsIntl;
        private Boolean isRewardsVisible;
        private Integer LinkedcommercialAccountCount;

        MenuSettingsByCountry(String locale){
            // if we didn't get a locale from the Lightning component, grab it from the current user
            if(String.isBlank(locale)){
                locale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey;
            }
            // get the settings for the current country
            this.settings = GC_Utility.getCountrySettings(GC_Utility.getCountryCode(locale));
            //Start: Remove this condition in future , as this is temp requirement for AU US: 73993 Shankar
            List < Account > linkAccount = new List < Account > ();
            this.LinkedcommercialAccountCount = 0;
            if(settings.Country_Code__c == 'AU'){
                linkAccount = GC_CA_List_CatCardController.executeAccountQuery();
                this.LinkedcommercialAccountCount = linkAccount.size();
            }
            //END: Remove this condition in future , as this is temp requirement for AU US: 73993
            // PERF 6061 12-Dec-2020 to get the Commercial Account Count for redirection on click the Cat Card menu.
            this.commercialAccountCount = GC_Utility.getCommercialAccountCount();
            // PERF 6062 25-feb-2021 to get the Contracts Count for redirection on click the Contracts menu.
            this.retailAccountCount=GC_Utility.getRetailAccountCount();
            this.isCatCreditsIntl = settings.GC_CP_CatCredits_Intl__c;
            this.isRewardsVisible = false;
            if(this.isCatCreditsIntl){
                this.isRewardsVisible = GC_CP_LinkCatCreditsController.getRewardsTabVisibility();
                this.isCatCreditsIntl = GC_CP_LinkCatCreditsController.getCatCreditVisibility();
                //isCatCreditsIntl = GC_CP_LinkCatCreditsController.getCatCreditIntlVisibility();
            }
        } 
   }
}