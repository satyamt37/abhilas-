public class GP_SiebelServiceRequest {
    
    public void contactSR_GCCA(Case sr, String selectedInqType, String country, String acct, String cont) {
        String srOwner = '';
        String subType;
        TA_Country__c settings = GC_CA_Utility.getCountrySettings(country);
        
        if(selectedInqType == GC_Utility.RETAIL_INQTYPE){  // based on the picklist
            if(sr.Subject.equalsIgnoreCase(System.Label.GP_PayofforDisposedContract)){
                srOwner = settings.GP_Payoff_or_Disposed_Contract_Queue__c;
            } else if(sr.Subject.equalsIgnoreCase(System.Label.GP_Insurance)){
                srOwner = settings.GP_Insurance_Queue__c;
            } else{
                srOwner = settings.GP_Customer_Relations_Queue__c;
            }
            
        } else if(selectedInqType == GC_Utility.CATCARD_INQTYPE){
            srOwner = settings.GC_CA_CustRelationsQueue__c;

        } else if(selectedInqType == GC_Utility.CVA_INQTYPE){
            if(sr.Subject.equalsIgnoreCase(System.Label.GC_CVA_Quotes_Inquiry_Subject)){
                srOwner = settings.GC_CVA_Quotes_Queue__c;
                subType = System.Label.GC_CVA_Quotes_SubType;
            } else if(sr.Subject.equalsIgnoreCase(System.Label.GC_CVA_Fulfillment_Inquiry_Subject)){
                srOwner = settings.GC_CVA_Fulfillment_Queue__c;
                subType = System.Label.GC_CVA_Fulfillment_SubType;
            }            
        } else if(selectedInqType == GC_Utility.CATVANTAGE_INQTYPE){
            srOwner = settings.Cat_Vantage_Rewards_Case_Owner__c;
        }
        else {
            // hopefully we never come here
            srOwner = settings.GP_Customer_Relations_Queue__c;
        }
        
        String srDesc = sr.SuppliedName + '\n' + sr.SuppliedPhone + '\n' + sr.SuppliedEmail + '\n' + sr.Description;
        String srAbstr = 'Customer Portal Inquiry: ' + sr.SuppliedName + ' ' + sr.SuppliedPhone;
        if(selectedInqType == GC_Utility.CVA_INQTYPE){
            // srDesc = sr.Description;
            srAbstr = System.Label.GC_CVA_Inquiry_Subject;
        }
        String contractNumber = cont;
        
        buildSR1(srAbstr, GP_Utility.getCaseType(sr.Subject), subType, null, srDesc, srOwner, contractNumber, acct, country);
    }

    public void contactSR(String name, String email, String phone, String reason, String message, String country, String Account, String cont) {
        //String srOwner = GP_Utility.getCustomerRelationsQueue(country);
        String srOwner;
        TA_Country__c cnty = getCustomerRelationsQueue(country);
        if(cnty.GP_Payoff_or_Disposed_Contract_Queue__c != '' && reason.equalsIgnoreCase(system.Label.GP_PayofforDisposedContract))
        {
            srOwner = cnty.GP_Payoff_or_Disposed_Contract_Queue__c;
        }else if(cnty.GP_Insurance_Queue__c != '' && reason.equalsIgnoreCase(system.Label.GP_Insurance)){
            srOwner = cnty.GP_Insurance_Queue__c;
        }else if(cnty.GP_Insurance_Queue__c != '' && reason.equalsIgnoreCase(system.Label.GP_Insurance)){
            srOwner = cnty.GP_Insurance_Queue__c;
        }
        else {
            srOwner = cnty.GP_Customer_Relations_Queue__c;
        }
        
        String srDesc = name + '\n' + phone + '\n' + email + '\n' + message;
        String srAbstr = 'Customer Portal Inquiry: ' + name + ' ' + phone;
        String srArea = reason;     
        
        String contractNumber = cont;
        
        buildSR1(srAbstr,GP_Utility.getCaseType(srArea) , null, null, srDesc, srOwner, contractNumber, Account, country);
    }
    
    public static void buildSR1(String srAbstract, String Area, String subArea, String subArea1, String Description, String Owner, String contractNumber, String Account, String country) {
        String retStatus = GP_CaseFromPortal.createNewCase(srAbstract, Area, subArea, subArea1, Description, Owner, contractNumber, Account, country);
    }
    
    public static void buildSR1ForAccount(String srAbstract, String Area, String subArea, String subArea1, String Description, String Owner, String accountId, String Account, String country) {
        String retStatus = GP_CaseFromPortal.createNewCaseForAccount(accountId, srAbstract, Area, subArea, subArea1, Description, Owner, Account, country);
            //(String selectedAccountId, String srAbstract, String Area, String subArea, String subArea1, String Description, String Owner, String contractNumber, String CCAN, String country) {
    }
    public void addressChangeSR(String[] contracts, String name, String email, String phone, String addressType, String street1, String street2, String city, String state, String zip, String country, String locale) {
        String contractsOrCCANs = getContractsPartOfDescription(contracts);
        String firstContract = contracts[0];
        list<string> ccanLst = new list<string>(getCCANs());
        changeAddress(ccanLst, contractsOrCCANs, firstContract, name, email, phone, addressType, street1, street2, city, state, zip, country, locale);  
        
    }
    
    public void addressChangeSR(String AccountID, String name, List<String> accountName, String email, String phone, String addressType, String street1, String street2, String city, String state, String zip, String country, String locale) {
        list<string> ccanLst = new list<string>(getCCANs());
        changeAddress(ccanLst, name, AccountID, accountName, email, phone, addressType, street1, street2, city, state, zip, country, locale);  
        
    }
    
    public void addressChangeByCCANSR(Set<String> ccans, String firstContract, String name, String email, String phone, String addressType, String street1, String street2, String city, String state, String zip, String country, String locale) {
        String contractsOrCCANs = getCCANPartOfDescription(ccans);
        list<string> ccanLst = new list<string>(ccans);
        changeAddress(ccanLst, contractsOrCCANs, firstContract, name, email, phone, addressType, street1, street2, city, state, zip, country, locale);
    }
    
    private void changeAddress(list<String> ccans, String contractsOrCCANs, String firstContract, String name, String email, String phone, String addressType, String street1, String street2, String city, String state, String zip, String country, String locale){
        String srOwner = getCustomerRelationsQueue(country).GP_Customer_Relations_Queue__c;
        String description = createAddressChangeDescription(name, email, phone, addressType, street1, street2, city, state, zip, country);
        description += contractsOrCCANs;
        
        String srNum = 'CP-SR12345';//for tests
         String srAbstract = 'Customer Portal Address Change';
        if(name != NULL && name != ''){
            srAbstract =': '+name;
        }
        buildSR1(srAbstract, 'Account Info Change', 'Address Change', '', description, srOwner, firstContract, ccans[0], country);
    }
    // Change Address for accounts
    private void changeAddress(list<String> ccans, String name, String accountId, List<String> accountNames, String email, String phone, String addressType, String street1, String street2, String city, String state, String zip, String country, String locale){
        TA_Country__c cntry = getCustomerRelationsQueue(country);
        String srOwner = cntry.GC_CA_AddressChangeQueue__c; // GP_Utility.getCustomerRelationsQueue(country); Commented to add CFCA_Customer_Relations queue as owner
        String description = createAddressChangeDescription(name, email, phone, addressType, street1, street2, city, state, zip, country);
        description += 'Accounts to change: \n';
        for(String accName : accountNames){
            description += accName +',\n';
        }
        String srNum = 'CP-SR12345';//for tests
        String ccansStr = '';
        if(ccans != NULL && !ccans.isEmpty()){
            ccansStr =  ccans[0];
        }
         /*Code change starts for US 28182(Not to append name in subject when it is null)*/
        String srAbstract = 'Customer Portal Address Change';
        if(name != NULL && name != ''){
            srAbstract =': '+name;
        }
        buildSR1ForAccount(srAbstract, 'Account Info Change', 'Address Change', '', description, srOwner, accountId, ccansStr, country);
        /*Code change ends for US 28182*/
        //buildSR1ForAccount(srAbstract, Area, subArea, subArea1, Description, Owner, contractNumber, Account, country);
         //(, 'Account Info Change', 'Address Change', '', description, srOwner, accountId, country);
         /*Commented for US 28182 
        buildSR1ForAccount('Customer Portal Address Change: ' + name, 'Account Info Change', 'Address Change', '', description, srOwner, accountId, ccansStr, country);*/
    }
    
    public String getContractsPartOfDescription(String[] contracts){
        String description = 'Contracts to change: \n';
        for (String contractNumber: contracts) {
            description  = description + contractNumber + '\n';
        }
        return description;
    }
    
    public String getCCANPartOfDescription(Set<String> ccans){
        String description = 'CCANs to change: \n';
        for (String ccan: ccans) {
            description  = description + ccan + '\n';
        }
        return description;
    }
    
    public Set<String> getCCANs(){
        Set<String> ccans = new Set<String>();
        list<Account> accounts = [select CCAN__c from Account  where recordtypeid != :GP_Utility.getCARecordType() limit 10000];
        for (Account account: accounts){
            ccans.add(account.ccan__c);
        }
        return ccans;
    }
    
    public void invoiceDeliverySR(list<string> customerNumbers, String cContract, String cDeliveryOption, String cDeliveryEmail, String country) {
        String srAbstr = 'Customer Number ' + customerNumbers[0] + ' changed invoice delivery options';
        String srDesc = '';
        if (cDeliveryOption == 'Email')
            srDesc = srAbstr + ' to invDeliveryFlag="Email" and email address "' + cDeliveryEmail + '"';
        else if (cDeliveryOption == 'Both'){
            srDesc = srAbstr + ' to invDeliveryFlag="Both" and email address "' + cDeliveryEmail + '"';
        }
        else{
            srDesc = srAbstr + ' to invDeliveryFlag="Paper" \n';
        }
        
        srDesc += 'Full list of ccans to change: \n';
        for (string customer : customerNumbers){
            srDesc += customer + '\n';
        }   
        
        String srOwner = GP_Utility.getCustomerRelationsQueue(country);
        
        //buildSR(srAbstr, 'Invoice Delivery Option', cDeliveryOption, getSubArea1(country), srDesc, srOwner, srNum, srOrg, '', customerNumbers[0]);
        buildSR1(srAbstr, 'Invoice Delivery Option', cDeliveryOption, getSubArea1(country), srDesc, srOwner, '', customerNumbers[0], country);
        
    }
    
    private string getSubArea1(string country){
        string subArea1 = 'US';
        CP_CountrySettings__c settings = CP_CountrySettings__c.getInstance(country);
        if (settings != null){
            subArea1 = settings.SiebelSubArea__c;
        }
        return subArea1;
    }
    
    public String createAddressChangeDescription(String name, String email, String phone, String addressType, String street1, String street2, String city, String state, String zip, String country){
        String description =addressType + '\n' +
            street1 + '\n';
        if (street2.length()>0){
            description += street2 + '\n';
        }
        description += city + ', ' + state + ', ' + zip + ' ' + country +'\n'+'\n';
         /*Null check on name, phone, email US 28182*/
        if (name != null && !name.equalsIgnoreCase(null) && String.isNotEmpty(name)){
            description += name +'\n'  ;
        }
        if (phone != null && String.isNotEmpty(phone)){
            description += phone +'\n' ;
        }
        if (email != null && String.isNotEmpty(email)){
            description += email +'\n' ;
        }
        return description;
    }
    
    private static TA_Country__c getCustomerRelationsQueue(String countryCode) {
        return [SELECT GP_Customer_Relations_Queue__c, GP_Insurance_Queue__c, GP_Payoff_or_Disposed_Contract_Queue__c,GC_CA_CustRelationsQueue__c, GC_CA_AddressChangeQueue__c FROM TA_Country__c WHERE Country_Code__c = : countryCode WITH USER_MODE limit 1];
    }
}