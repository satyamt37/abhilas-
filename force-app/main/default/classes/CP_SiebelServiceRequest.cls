public class CP_SiebelServiceRequest {
   
  public void contactSR(String name, String email, String phone, String reason, String message, String country, String Account, String cont) {
    String srOwner = getSROwner(country, reason);
    system.debug('BBBBBBBB: ' + country);
   /* if (country == 'Comm Acct'){
        country = 'US';
    } - Commercial account removal - SM
    */
    String srDesc = name + '\n' + phone + '\n' + email + '\n' + message;
    String srAbstr = 'Customer Portal Inquiry: ' + name + ' ' + phone;
    String srOrg = getOrg(country);
    String srArea = reason;     
    String srNum = getSRNum(srDesc);
    
    String contractNumber = cont;
      system.debug('Reason is: ' + reason + ' Account is: ' + Account);
       buildSR1(srAbstr, srArea, null, null, srDesc, srOwner, srNum, srOrg, contractNumber, Account, country);
  }
  public static void buildSR1(String srAbstract, String Area, String subArea, String subArea1, String Description, String Owner, String SRNumber, 
                             String orgID, String contractNumber, String Account, String country) {
    String retStatus = CaseFromPortal.createNewCase(srAbstract, Area, subArea, subArea1, Description, Owner, SRNumber, orgID, contractNumber, Account, country);
 
  }  
  public void addressChangeSR(String[] contracts, String name, String email, String phone, String addressType, String street1, String street2, String city, String state, String zip, String country, String locale) {
    String contractsOrCCANs = getContractsPartOfDescription(contracts);
    String firstContract = contracts[0];
    list<string> ccanLst = new list<string>(getCCANs());
    changeAddress(ccanLst, contractsOrCCANs, firstContract, name, email, phone, addressType, street1, street2, city, state, zip, country, locale);  
    
  }
  
  /* public void addressChangeCA(String[] ccanLst, String name, String email, String phone, String addressType,String street1, String street2, String city, String state, String zip, String country, String locale) {
    changeAddressCA(ccanLst, name, email, phone, addressType, street1, street2, city, state, zip, country, locale);     
  } - Commercial account removal - SM  */

  public void addressChangeByCCANSR(Set<String> ccans, String firstContract, String name, String email, String phone, String addressType, String street1, String street2, String city, String state, String zip, String country, String locale) {
    String contractsOrCCANs = getCCANPartOfDescription(ccans);
    list<string> ccanLst = new list<string>(ccans);
    changeAddress(ccanLst, contractsOrCCANs, firstContract, name, email, phone, addressType, street1, street2, city, state, zip, country, locale);
  }
  
  private void changeAddress(list<String> ccans, String contractsOrCCANs, String firstContract, String name, String email, String phone, String addressType, String street1, String street2, String city, String state, String zip, String country, String locale){
    String srOrg = getOrg(locale);
    String srOwner = getSROwner(locale, '');
    String description = createAddressChangeDescription(name, email, phone, addressType, street1, street2, city, state, zip, country);
    description += contractsOrCCANs;

    String srNum = 'CP-SR12345';//for tests
    if (!Test.isRunningTest()){srNum = getSRNum(description);}
    system.debug('CCAN Number:::' + contractsOrCCANs);
    buildSR1('Customer Portal Address Change: ' + name, 'Account Info Change', 'Address Change', '', description, srOwner, srNum, srOrg, firstContract, ccans[0], country);
  }
  /*
  private void changeAddressCA(list<String> ccans, String name, String email, String phone, String addressType, String street1, String street2, String city, String state, String zip, String country, String locale){
    String srOrg = getOrg(locale);
    String srOwner = getCAOwner(locale);
    String description = createAddressChangeDescription(name, email, phone, addressType, street1, street2, city, state, zip, country);
    description += ccans;

    String srNum = 'CP-SR12345';//for tests
    if (!Test.isRunningTest()){srNum = getSRNum(description);}
    buildSR1('Customer Portal Address Change - Commercial Account: ' + name, 'Account Info Change', 'Address Change', '', description, srOwner, srNum, srOrg, '', ccans[0], country);
  } - commercial account removal - SM */
    
  public String getContractsPartOfDescription(String[] contracts){
    String description = 'Contracts to change: \n';
    system.debug('Contracts to change: ' + contracts);
    for (String contractNumber: contracts) {
        description  = description + contractNumber + '\n';
    }
    return description;
  }
  
  public String getCCANPartOfDescription(Set<String> ccans){
    String description = 'CCANs to change: \n';
    system.debug('CCANs to change: ' + ccans);
    for (String ccan: ccans) {
        description  = description + ccan + '\n';
    }
    return description;
  }
  
  public Set<String> getCCANs(){
   Set<String> ccans = new Set<String>();
         list<Account> accounts = [select CCAN__c from Account  where recordtypeid != :CP_Utility.getCARecordType() limit 10000];
   for (Account account: accounts){
    ccans.add(account.ccan__c);
   }
   return ccans;
  }
  
  public String createAddressChangeDescription(String name, String email, String phone, String addressType, String street1, String street2, String city, String state, String zip, String country){
        String description =addressType + '\n' +
                            street1 + '\n';
        if (street2.length()>0){
            description += street2 + '\n';
        }
        description += city + ' ' + state + ', ' + zip + ' ' + country +'\n' +
                                    '\n'+
                                    name +'\n' +
                                    phone +'\n' +
                                    email +'\n';
        return description;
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
    
    system.debug('customers to change: ' + customerNumbers.size() + ' ' + customerNumbers);
    srDesc += 'Full list of ccans to change: \n';
    for (string customer : customerNumbers){
        srDesc += customer + '\n';
    }   
        
    String srOrg = getOrg(country);
    String srNum = getSRNum(srDesc);
    String srOwner = getSROwner(country, '');
    
    //buildSR(srAbstr, 'Invoice Delivery Option', cDeliveryOption, getSubArea1(country), srDesc, srOwner, srNum, srOrg, '', customerNumbers[0]);
   buildSR1(srAbstr, 'Invoice Delivery Option', cDeliveryOption, getSubArea1(country), srDesc, srOwner, srNum, srOrg, '', customerNumbers[0], country);
  }
   
  public String getSRNum(String description) {
    String nextNum = '';
    Comment__c srNote = new Comment__c();
    srNote.Comment__c = description;
    srNote.Comment_Type__c = 'Customer Portal Note';
    srNote.Source__c = 'Customer Portal';
    Database.SaveResult[] iSR = Database.insert(new Comment__c[]{srNote},false);
    for(Database.SaveResult r:iSR) {
        if (r.isSuccess()) {
            List<Comment__c> lst = [Select Name from Comment__c where Id=:r.getId()];
            for (Comment__c cl : lst) {
                nextNum = cl.Name;
            }
        }
    }
    system.debug('CP-SR' + nextNum);
    return 'CP-SR' + nextNum;
  }
  
  private string getSubArea1(string country){
    string subArea1 = 'US';
     CP_CountrySettings__c settings = CP_CountrySettings__c.getInstance(country);
     if (settings != null){
        subArea1 = settings.SiebelSubArea__c;
     }
     return subArea1;
  }
 
  private String getSROwner(String country, String reason) {
    system.debug('CCCCCCCC: ' + country);
   // boolean commAcct = false;
    String srOwner = 'CBC-CUSTREL';
   /* if(country == 'Comm Account'){
        commAcct = true;
        country = 'US';
    }
    system.debug('DDDDDDDDD: ' + commAcct); */
    CP_CountrySettings__c settings = CP_CountrySettings__c.getInstance(country);   
   /* if(commAcct == true){
        srOwner = settings.CustomerAccount_CUSTREL__c;
    } */
    if(country == 'US' && reason == 'Buyout'){ //  && commAcct == false
        srOwner = settings.Buyout_Queue__c;
    }
    else if(country == 'US' && reason == 'Insurance') //  && commAcct == false
    { //rmeda ALM 1583 01/13/2017 checking if reason is insurance then get srowner(case owner) from custom settings CP_CountrySettings for US Country record only.
           srOwner = settings.Insurance_Queue__c; 
        } //rmeda ALM 1583 changes ends.
    else{
        if (!Test.isRunningTest())
        {
            srOwner = settings.SiebelOwner__c;
        }else{
            srOwner = 'TestingOwner';
        }
    }
    system.debug('222222222222222: ' + srOwner);
    //if (settings != null){
        //srOwner = settings.SiebelOwner__c;
    //}
    return srOwner;
  }
  
  private String getCAOwner(String country) {
    String srOwner = 'CFCA_Customer_Relations';
    CP_CountrySettings__c settings = CP_CountrySettings__c.getInstance(country);
     if (settings != null){
        srOwner = settings.CustomerAccount_CUSTREL__c;
     }
    return srOwner;
  }
  
  
  
  private String getOrg(String country) {
    String orgID = '';
    CP_CountrySettings__c settings = CP_CountrySettings__c.getInstance(country);
     if (settings != null){
        orgID = settings.SiebelOrgId__c;
     }
    return orgID;
  }
  
    private static CP_SiebelRequest.ServiceRequest createServiceRequest(String srAbstract, String Area, String subArea, String subArea1, String Description, String Owner, String SRNumber, 
                             String orgID, String contractNumber, String Account) {
        string Sub_Status = 'Unassigned';
      system.debug('Abstract: ' + srAbstract + ' -- Area: ' + Area + 'SubArea ' + subArea + 'SubArea1: ' + subArea1 +  ' -- Description: ' + Description + ' -- Owner: ' + Owner + ' -- SRNumber: ' + 
                    SRNumber + ' -- orgID: ' + orgID + ' -- contractNumber: ' + contractNumber + ' -- Account: ' + account);

        CP_SiebelRequest.ServiceRequest serviceRequest = new CP_SiebelRequest.ServiceRequest();
        serviceRequest.Abstract_x = srAbstract;
        
        serviceRequest.Source = 'AE';
        serviceRequest.Sub_Area = subArea;
        serviceRequest.Sub_Area1 = subArea1;    
        
        
        serviceRequest.Description = Description;
        serviceRequest.Owner = Owner;
                                 
        CP_SiebelRequest.ServiceRequest_Organization org = new CP_SiebelRequest.ServiceRequest_Organization();
        //org.OrganizationId = orgId;
        org.IsPrimaryMVG = 'Y';
        org.OrganizationBUName = 'Default Organization';
        CP_SiebelRequest.ListOfServiceRequest_Organization orgListClass = new CP_SiebelRequest.ListOfServiceRequest_Organization();
        list<CP_SiebelRequest.ServiceRequest_Organization> orgList = new list<CP_SiebelRequest.ServiceRequest_Organization>();
        orgList.add(org);
        orgListClass.ServiceRequest_Organization = orgList;
        serviceRequest.ListOfServiceRequest_Organization = orgListClass;
                                 
        
        serviceRequest.SRNumber = SRNumber;
        serviceRequest.Sub_Status = Sub_Status;
        serviceRequest.OrderNumber = contractNumber;
        serviceRequest.Account = Account;
        serviceRequest.AccountLocation = Account;
        
        if (Area == 'Buyout'){
            serviceRequest.BuyoutRequestedBy = 'CFSC';
            //serviceRequest.Sub_Area = 'Manual';
            //serviceRequest.Sub_Area1 = 'Retail';
            serviceRequest.Account = null;
            serviceRequest.AccountLocation = null;
        }
        
        serviceRequest.Area = Area;
        serviceRequest.Source = 'US - AccountExpress';
        return serviceRequest;
  }

  private static void unlinkContract(CP_SiebelRequest.ServiceRequest serviceRequest, String contractNumber){
            serviceRequest.OrderNumber = null;
            if (serviceRequest.Area == 'Buyout'){
                serviceRequest.Area = 'Customer Inquiry';
                serviceRequest.BuyoutRequestedBy = null;
                serviceRequest.Sub_Area = null;
                serviceRequest.Sub_Area1 = null;
                serviceRequest.Description += ' Buyout for';
            }
            
            serviceRequest.Description += ' Contract number: ' + contractNumber;
    
  }
  
  @future (callout=true)
  public static void buildSR(String srAbstract, String Area, String subArea, String subArea1, String Description, String Owner, String SRNumber, 
                             String orgID, String contractNumber, String Account) {
        string Sub_Status = 'Unassigned';
      system.debug('Abstract: ' + srAbstract + ' -- Area: ' + Area + 'SubArea ' + subArea + 'SubArea1: ' + subArea1 +  ' -- Description: ' + Description + ' -- Owner: ' + Owner + ' -- SRNumber: ' + 
                    SRNumber + ' -- orgID: ' + orgID + ' -- contractNumber: ' + contractNumber + ' -- Account: ' + account);

        CP_SiebelRequest.ListOfCatFpdCrmServiceRequest request = new CP_SiebelRequest.ListOfCatFpdCrmServiceRequest();       
        CP_SiebelRequest.ServiceRequest serviceRequest = createServiceRequest( srAbstract,  Area,  subArea,  subArea1,  Description,  Owner,  SRNumber, orgID,  contractNumber,  Account);
        
        system.debug('SR Cont/Ordernum ' + serviceRequest.OrderNumber);
        system.debug('SR Area ' + serviceRequest.Area + ' ' + Area);
        system.debug('SR info: ' + serviceRequest);
        system.debug('Requested By ' + serviceRequest.BuyoutRequestedBy);
        system.debug('OrgId ' + serviceRequest.PrimaryOrganizationId);
        CP_SiebelRequest.ServiceRequest[] ServiceRequestArray = new CP_SiebelRequest.ServiceRequest[1];
        ServiceRequestArray[0] = serviceRequest;
        request.ServiceRequest = ServiceRequestArray;
        
        String StatusObject = '';
        CP_Siebel.CAT_spcFPD_spcService_spcRequest_Insert_Output_element response = new CP_Siebel.CAT_spcFPD_spcService_spcRequest_Insert_Output_element();
        response = insertTicket(request, serviceRequest);
      
      if (response.StatusObject != null){
        retryAfterError(request, serviceRequest, response, StatusObject, contractNumber);
      }  
  }
  
    private static CP_Siebel.CAT_spcFPD_spcService_spcRequest_Insert_Output_element insertTicket(CP_SiebelRequest.ListOfCatFpdCrmServiceRequest request,
                                                                                                 CP_SiebelRequest.ServiceRequest serviceRequest){
        CP_Siebel.CAT_spcFPD_spcService_spcRequest_Insert_Output_element response = new CP_Siebel.CAT_spcFPD_spcService_spcRequest_Insert_Output_element();
        CP_Siebel.SiebelServiceRequestWS_SiebelServiceRequestHttpPort service = new CP_Siebel.SiebelServiceRequestWS_SiebelServiceRequestHttpPort();
        service.timeout_x = 60000;
        String StatusObject = '';
        try{response = service.Insert_Ticket(request, StatusObject);}
        catch (Exception e){sendFallbackEmail(serviceRequest, e.getMessage());}
        system.debug('Error: ' + response.StatusObject);
        return response;
    }
  
  private static void retryAfterError(CP_SiebelRequest.ListOfCatFpdCrmServiceRequest request,
                                      CP_SiebelRequest.ServiceRequest serviceRequest,
                                      CP_Siebel.CAT_spcFPD_spcService_spcRequest_Insert_Output_element response,
                                      String StatusObject,
                                      String contractNumber){
        boolean fallback = true;
        string siebelError = response.StatusObject;
        if (siebelError.contains('Order Number') || siebelError.contains('Requested By is a required field') || siebelError.contains('Sub Type 1 is a required field')){
            fallback = false;   //Reset and try again
            system.debug('Contract number not found. Trying again without attempting to link it');
            unlinkContract(serviceRequest, contractNumber);
            response = insertTicket(request, serviceRequest);
        
            if (response.StatusObject != null){
                siebelError = response.StatusObject;
                system.debug('Request still fails.');
                fallback = true;
            }
        }
        
        //Siebel is really dumb sometimes. Without explanation, sometimes it throws random errors for sub-area1. The only workaround is to just hit it several times until it takes
        if (siebelError.contains('bounded')){
            integer i = 2;
            boolean stillError = true;          
            while (i <= 9 && stillError){
                system.debug('Siebel sub area problem. Trying again, attempt: ' + i);
                fallback = false;   //Reset and try again
                stillError = false;             
                response = insertTicket(request, serviceRequest);
                if (response.StatusObject != null){
                    system.debug('Error: ' + response.StatusObject);
                    if (response.StatusObject.contains('bounded')){
                        stillError = true;
                        fallback = true;    
                    }
                }
                i++;
            }
        }
        
        if (fallback){
            sendFallbackEmail(serviceRequest, response.StatusObject);
        }
    }
  
  private static void sendFallbackEmail(CP_SiebelRequest.ServiceRequest serviceRequest, String error){ 
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            String[] toAddresses = CP_Utility.getAdminEmails();
            mail.setToAddresses(toAddresses);
            mail.setSenderDisplayName('Portal Sandbox');
            mail.setSubject('Customer portal: SR Creation Failed - ' + serviceRequest.Area);
            string body = 'The below SR was unable to be auto-created:<br/><br/>' +  
                        'Contract number: ' + serviceRequest.OrderNumber + '<br/>' +
                        'Account: ' + serviceRequest.Account + '<br/>' +
                        'Account location: ' + serviceRequest.AccountLocation + '<br/>' +
                        'Area: ' + serviceRequest.Area + '<br/>' +
                        'Sub Area: ' + serviceRequest.Sub_Area + '<br/>' +
                        'Sub Area1: ' + serviceRequest.Sub_Area1 + '<br/>' +
                        'Buyout Requested By: ' + serviceRequest.BuyoutRequestedBy + '<br/>' +
                        'Abstract: ' + serviceRequest.Abstract_x + '<br/>' +
                        'Description: ' + serviceRequest.Description + '<br/><br/>' +
                        'Error from Siebel: ' + error + '<br/><br/>';
            
            mail.setHtmlBody(body);
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
  } 
}