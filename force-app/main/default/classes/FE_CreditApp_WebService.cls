/*****************************************************************************************************
 *  Description: Creates Origination Cases from FE integration.
 *  Created By: Shannon Daniels 01/20/2014 
 *  Revision Log:
 *  Date            Modified by     Modification Details
 *  04/01/2014      James Collins   Added if/else block at line 151 which will call the create case method
 *                                  if the Decision is Pended. Also added a second parameter to send to the
 *                                  createCreditCaseFromApp() method to differentiate between Error and Pended
 *                                  Decisions.
 *******************************************************************************************************/
global class FE_CreditApp_WebService{

 
    //Define an object in apex that is exposed in apex web service
    global class FECreditApp {

        webservice String Customer_Name;
        webservice String CCAN; 
        webservice String Role_Type;
        webservice Double Amount_Requested;
        webservice DateTime FE_Credit_App_Created_Date;
        webservice DateTime Credit_App_Requested_Date;
        webservice Date Organizational_Documents_Rcvd_Date;
        webservice String FE_Credit_App_Region;
        webservice String CreditAppNum;
        webservice String Dealer_Name;
        webservice String Dealer_Code;      
        webservice String Division;
        webservice String Finance_Type;
        webservice String Country;
        webservice String GPF_Industry_Type;
        webservice String CurrencyISOCode;
        webservice String Prospect;
        webservice Double Sale_Price;
        webservice String Secretary_of_State;
        webservice Integer Term;
        webservice FECreditDecision vFECreditDecision;
        webservice Credit_Decision_Error vCreditDesicionError;
        webservice List<FECreditAssets> vFECreditAssets;
        webservice String Credit_App_Ext_ID;
    }
    global class FECreditDecision {
        webservice String Conditions;
        webservice String Decision_By;
        webservice Datetime Decision_Date;
        webservice String Credit_Decision;
        webservice String Credit_Decision_Status;
        webservice Boolean FE_Auto_Decision;
        webservice String FE_Role_Type;
        webservice String Finance_Type;
        webservice Double Decision_Amount;
        webservice Double Term;
        webservice Double Down_Payment;
        webservice Boolean Lien_Search_Required;
        webservice String Credit_Decision_Ext_ID;
        webservice String Credit_Tier;
        webservice Boolean RLOC_Flag;
    }
    global class FECreditAssets {
        webservice String Equipment_Type;
        webservice Double GST;
        webservice Double HST;
        webservice Double PST;
        webservice String Manufacturer;
        webservice String Model;
        webservice String Serial_Number;
        webservice String VIN;
        webservice String Year;      
        webservice String Credit_Asset_Ext_ID;
    }

    global class Response_Status {
        webservice String Response_Code;
        webservice String Response_Message;
        webservice String Response_Severity;
    }

    global class Credit_Decision_Error {
        webservice String Error_Code;
        webservice String Error_Message;
    }

    webservice static Response_Status createCreditApp(List<FECreditApp> vFECredit) {
        Response_Status status = new Response_Status();
        Credit_App__c creditapp = new Credit_App__c();
        Credit_Decision__c creditDecision = new Credit_Decision__c();
        Credit_Asset__c creditasset = new Credit_Asset__c();
        Credit_Decision_Error creditDecError = new Credit_Decision_Error();
        String errorMessage;
        String source;
        boolean CMF;
        
        try{
            for(FECreditApp capp : vFECredit){
                FECreditDecision feCreditDec = capp.vFECreditDecision;
                try{
                    
                    if (capp.Dealer_Code != null){
                        Credit_App_Dealer_Codes__c cappDealerCodes = Credit_App_Dealer_Codes__c.getValues(capp.Dealer_Code);
                        system.debug('Dealer codes custom setting: ' + cappDealerCodes.Name);
                        String DealerCodeSubstring = capp.Dealer_Code.substring(0,1);
                        if (cappDealerCodes != null || DealerCodesubString == '97'){
                    
                            status.Response_Code = 'SFDC10002';
                            status.Response_Message = 'Credit App Not Added to Salesforce Because of Excluded Dealer Code ' + capp.Dealer_Code;
                            status.Response_Severity = 'Credit App Not Added';
                            return status;   
                        }
                    }
                } catch (Exception e) {
                        
                    
                        //sendErrorEmail('Dealer Code Check Error Cause: ' + e.getCause() + e.getCause() + '<br/>Error message: ' + e.getMessage() + '<br/>Stack Trace: ' + e.getStackTraceString());
                }
                
                if (capp.Country == 'CS'){
                    source = 'FCC';
                }
                else {
                    source = capp.Country;
                }
                 
                 try{
                    if (capp.CCAN != null) {
                    creditapp.Customer_Name__c = [SELECT Id 
                                                  FROM Account
                                                  WHERE CCAN__c = :capp.CCAN and SOURCE__c = : source Limit 1].Id;
                    
                    CMF = [SELECT Id, SHARING_CMF__c
                                                  FROM Account
                                                  WHERE CCAN__c = :capp.CCAN and SOURCE__c = : source Limit 1].SHARING_CPF__c;
                    system.debug('CMF ' + CMF);
                    }
                    } catch (Exception e) {
                        CMF = false;
                        
                        //sendErrorEmail('Customer Name Lookup Error Cause: ' + e.getCause() + '<br/>Error message: ' + e.getMessage() + '<br/>Stack Trace: ' + e.getStackTraceString());
                    } 
                system.debug('CCAN: '+ capp.CCAN );
                system.debug('Customer Name: '+ creditapp.Customer_Name__c);
                List<Credit_App__C> cappCheck = [Select id, CreatedDate from Credit_App__c where Credit_App_Number__c = : capp.CreditAppNum];
                // creditapp.CCAN__c = capp.CCAN;
                system.debug('Country: '+ capp.Country);
                creditapp.Country__c = capp.Country;
                creditapp.Source_Database__c = capp.Country;
                creditapp.Source_System__c = 'FinancExpress';
                creditapp.Lien_search_Required__c = 'No';
                creditapp.Amount_Requested__c = capp.Amount_Requested;
                system.debug('Amount Requested: '+ capp.Amount_Requested);
                DateTime gmtCreatedDate = DateTime.newInstanceGmt(capp.FE_Credit_App_Created_Date.date(), capp.FE_Credit_App_Created_Date.time());
                system.debug('Credit App Created Date: '+ capp.FE_Credit_App_Created_Date);
                system.debug('Credit App Created Date GMT: '+ gmtCreatedDate);
                creditapp.FE_Credit_App_Created_Date__c = capp.FE_Credit_App_Created_Date;
                if (cappCheck.size() == 0){
                    //only load this date if this is a new credit app and not updating one
                    creditapp.Credit_App_Request_Received__c = capp.Credit_App_Requested_Date;
                }
                //creditapp.FE_Role_Type__c = capp.Role_Type;
                system.debug('Role Type' + capp.Role_Type);
                system.debug('Currency' + capp.CurrencyISOCode);
                creditapp.FE_Credit_App_Region__c = capp.FE_Credit_App_Region;
                if (capp.CurrencyISOCode != null){
                    creditapp.CurrencyIsoCode = capp.CurrencyISOCode;
                    system.debug('Currency' + capp.CurrencyISOCode);
                }
                
                system.debug('App Region: '+ capp.FE_Credit_App_Region );
                creditapp.Credit_App_Number__c = capp.CreditAppNum;
                system.debug('App Number: '+ capp.CreditAppNum );
                system.debug('Dealer Code: '+ capp.Dealer_Code);
                system.debug('Dealer Name: '+ capp.Dealer_Name);
            
                
                capp.Dealer_Code = capp.Dealer_Code.replace('.','');
                system.debug('Dealer Code after replace: '+ capp.Dealer_Code);  
                try{
                    
                    
                    creditapp.Dealer_Name__c = [SELECT Id 
                                                FROM Account
                                                WHERE SOURCE__c = :capp.Country and Dealer_Code_del__c = : capp.Dealer_Code LIMIT 1].Id;
                                       
                    
                } catch (Exception e) {
                    system.debug('Dealer Name lookup: '+ creditapp.Dealer_Name__c);
                    try{
                    creditapp.Dealer_Name__c = [SELECT Id 
                                                FROM Account
                                                WHERE SOURCE__c = 'FCC' and Dealer_Code_del__c = : capp.Dealer_Code LIMIT 1].Id;
                    } catch (Exception ex) {
                        
                        sendErrorEmail('Dealer code error - Dealer code/name/source : ' + capp.Dealer_Code + ' / ' + capp.Dealer_Name + ' / ' + capp.Country + ' cause: ' + ex.getCause() + ex.getCause() + '<br/>Error message: ' + ex.getMessage() + '<br/>Stack Trace: ' + ex.getStackTraceString());
                     
                    }   
                    
                } 
                //system.debug('Dealer Code: '+ capp.Dealer_Code);
                creditapp.Division__c = capp.Division;
                system.debug('Division: '+ capp.Division);
                creditapp.Finance_Type__c = capp.Finance_Type;
                system.debug('Finance Type: '+ capp.Finance_Type);
                creditapp.Industry_Type__c = capp.GPF_Industry_Type;
                system.debug('Industry Type: '+ capp.GPF_Industry_Type);
                creditapp.Source_System__c = 'FinancExpress';
                creditapp.Prospect__c = capp.Customer_Name;
                system.debug('Prospect: '+ capp.Prospect);
                creditapp.Sale_Price__c = capp.Sale_Price;
                system.debug('Sale Price: '+ capp.Sale_Price); 
                system.debug('Sale Price: '+ creditapp.Sale_Price__c);
                creditapp.Secretary_of_State__c = capp.Secretary_of_State;
                system.debug('Sect. of State: '+ capp.Secretary_of_State);
                system.debug('capp.Term' + capp.Term);
                creditapp.Credit_App_Ext_ID__c = capp.CreditAppNum;
                system.debug('Ext Id: '+ capp.Credit_App_Ext_Id);
                upsert creditapp Credit_App_Ext_ID__c;
                
                List<Credit_Asset__c> lstClearCreditAssets = [select Id from Credit_Asset__c where Credit_App__c =: creditapp.id];
                try{
                System.debug('List of credit assets to delete: ' + lstClearCreditAssets);
                if (lstClearCreditAssets.size() > 0){
                    delete lstClearCreditAssets;
                }
                    
                } catch (Exception e) {
                        system.debug('catch on list credit asset to delete: ' + e.getCause() + ' ' + e.getMessage() );
                        sendErrorEmail('Delete Error Cause: ' + e.getCause() + e.getCause() + '<br/>Error message: ' + e.getMessage() + '<br/>Stack Trace: ' + e.getStackTraceString());
                    } 
                    
                try{
                for(FECreditAssets feCreditAsset : capp.vFECreditAssets){
                        try{
                            creditasset = new Credit_Asset__c();
                            creditasset.Credit_App__c = creditapp.Id;
                            System.debug('Credit asset equip type: ' + feCreditAsset.Equipment_Type);
                            creditasset.Equipment_Type__c = feCreditAsset.Equipment_Type;
                            creditasset.GST__c = feCreditAsset.GST;
                            creditasset.HST__c = feCreditAsset.HST;
                            creditasset.Manufacturer__c = feCreditAsset.Manufacturer;
                            creditasset.Model__c = feCreditAsset.Model;
                            creditasset.PST__c = feCreditAsset.PST;
                            if (capp.CurrencyISOCode != null){
                                creditasset.CurrencyIsoCode = capp.CurrencyISOCode;
                            }
                
                            creditasset.Serial_Number__c = feCreditAsset.Serial_Number;
                            System.debug('Credit asset VIN: ' + feCreditAsset.VIN);
                            creditasset.VIN__c = feCreditAsset.VIN;
                            creditasset.Description__c = feCreditAsset.Equipment_Type;
                            creditasset.Year__c = feCreditAsset.Year;
                            creditasset.Credit_Asset_Ext_ID__c = 'FE'  + feCreditAsset.Credit_Asset_Ext_ID + creditapp.Credit_App_Ext_ID__c;
                            System.debug('Credit asset ext id: ' + creditasset.Credit_Asset_Ext_ID__c);
                            upsert creditasset Credit_Asset_Ext_ID__c;
                            System.debug('Credit asset id: ' + creditasset.id);                    
                        } catch(DmlException e) {
                            sendErrorEmail('Credit Asset Error Cause: ' + e.getCause() + e.getCause() + '<br/>Error message: ' + e.getMessage() + '<br/>Stack Trace: ' + e.getStackTraceString());
                            
                        }

                    }
                    } catch (Exception e) {
                       
                    } 
                      
               // creditapp.Credit_App_Request_Received__c = creditapp.CreatedDate;
               // update creditapp;
               //system.debug ()
                //Check to see if the Decision is in error and call the createCase() Method if the FE Role is Dealer
                creditDecError = capp.vCreditDesicionError;
                system.debug('Credit dec error from app: ' + capp.vCreditDesicionError);
                CreditAppTriggerHandler casTrigHandler = new CreditAppTriggerHandler();
                List<Credit_App__c> apps = new List<Credit_App__c>();
                apps.add(creditapp);
                
              try {
                 system.debug('Auto Decision status: '+ feCreditDec.FE_Auto_Decision);
                 system.debug('Decision tag ' + feCreditDec);
                system.debug('Credit Decision ' + feCreditDec.Credit_Decision);

                 if (feCreditDec != null && feCreditDec.Credit_Decision != null && feCreditDec.Credit_Decision != 'Pended for Analyst Review' && feCreditDec.Credit_Decision != 'Recommend to Decline' && feCreditDec.Credit_Decision != 'Recommend to Approve as Submitted' && feCreditDec.Credit_Decision != 'Recommend to approve with conditions')  {
                    creditdecision.Credit_App__c = creditapp.Id;
                    system.debug('App Id: '+ creditapp.Id);
                    creditdecision.Conditions__c = feCreditDec.Conditions;
                    system.debug('Decsions conditions: '+ feCreditDec.Conditions);
                    
                        system.debug('RLOC ' +feCreditDec.RLOC_Flag);
                    
                    if (feCreditDec.RLOC_Flag == null){
                        creditdecision.RLOC_Flag__c = false;
                    } else {
                        creditdecision.RLOC_Flag__c = feCreditDec.RLOC_Flag;
                    }
                    system.debug('Credit Tier ' + feCreditDec.Credit_Tier);
                    creditdecision.Credit_Tier__c = feCreditDec.Credit_Tier;
                    creditdecision.Decision_Date__c = feCreditDec.Decision_Date;
                    creditdecision.Credit_Decision__c = feCreditDec.Credit_Decision;
                    system.debug('Decsion status: '+ feCreditDec.Credit_Decision);
                    system.debug('Auto Decision status: '+ feCreditDec.FE_Auto_Decision);
                    
                    List<Case> caseCounts = [SELECT id, Credit_App__c from Case WHERE Credit_App__c = : creditapp.Id];
                   if (capp.Role_Type == 'CFSC' && caseCounts.size() > 0){
                    creditdecision.FE_Auto_Decision__c = false;
                    }
                    else {
                        creditdecision.FE_Auto_Decision__c = feCreditDec.FE_Auto_Decision;
                    }
                    if (capp.CurrencyISOCode != null){
                                creditdecision.CurrencyIsoCode = capp.CurrencyISOCode;
                    }
                    creditdecision.Finance_Type__c = feCreditDec.Finance_Type;
                    System.debug('Credit decision amount: ' + feCreditDec.Decision_Amount);
                    creditdecision.Decision_Amount__c = feCreditDec.Decision_Amount;
                    creditapp.Credit_Decision_Amount__c = feCreditDec.Decision_Amount;
                    System.debug('Credit decision term: ' + feCreditDec.Term);
                    creditdecision.Term__c = feCreditDec.Term;
                    creditapp.Term__c = feCreditDec.Term;
                    creditdecision.Sales_Price__c = capp.Sale_Price;
                    creditdecision.Credit_Decesion_Ext_ID__c = feCreditDec.Credit_Decision_Ext_ID;
                    System.debug('Credit decision external: ' + feCreditDec.Credit_Decision_Ext_ID);
                    System.debug('Liean Search: ' + feCreditDec.Lien_Search_Required);
                    creditdecision.Lien_search_Required__c = 'No';
                    creditapp.Lien_search_Required__c = 'No';
                    if (feCreditDec.Lien_Search_Required == true && feCreditDec.FE_Auto_Decision == false){
                        creditapp.Lien_search_Required__c = 'Yes';
                        creditdecision.Lien_search_Required__c = 'Yes';
                    } 
                    else {
                        creditapp.Lien_search_Required__c = 'No';
                        creditdecision.Lien_search_Required__c = 'No';
                    }
                    //creditdecision.Lien_search_Required__c = feCreditDec.Lien_Search_Required;
                    creditdecision.Down_Payment_Trade_In__c = feCreditDec.Down_Payment;
                     System.debug('Credit decision by: ' + feCreditDec.Decision_By);
                     List<User> cDecisionUser = new List<User>();
                    if (String.isNotBlank(feCreditDec.Decision_By)){
                        try {
                        cDecisionUser = [SELECT Id 
                        FROM User
                        WHERE CWS_ID__c = :feCreditDec.Decision_By Limit 1];
                        
                        if (cDecisionUser != null){
                            creditdecision.Decision_By__c = cDecisionUser.get(0).Id;
                        }
                        } catch(Exception e) {
                            creditdecision.Decision_By__c = [SELECT Id 
                            FROM User
                            WHERE Name = 'Caterpillar Financial' Limit 1].Id;
                        }
                    }
                    else {
                        //creditdecision.FE_Decision_User__c = 'FE Auto Decision';
                       // creditapp.FE_Decision_By__c = 'FE Auto Decision';
                       creditdecision.Decision_By__c = [SELECT Id 
                            FROM User
                            WHERE Name = 'Caterpillar Financial' Limit 1].Id;
                    }
                    System.debug('Credit decision by app: ' + creditapp.FE_Decision_By__c);
                    
                    update creditapp;
                    insert creditdecision;
              
                   
                   System.debug('Credit decision id: ' + creditdecision.id);
                    
                }
                
                string creditAppRegion = '';
                boolean checkDivision = false;
                List<Credit_App__C> creditAppList = [Select id, CreatedDate,Credit_Region__c,Division__c,Source_System__c from Credit_App__c where id = : creditapp.id];
                if(creditAppList != null && creditAppList.size() > 0){
                     if(creditAppList[0].Credit_Region__c != null){
	                     creditAppRegion = creditAppList[0].Credit_Region__c.tolowercase();
	                     system.debug('***********creditAppRegion: '+creditAppRegion);
                     }
                     system.debug('***********creditAppList[0].Division__c: '+creditAppList[0].Division__c + '****creditAppList[0].Source_System__c: '+creditAppList[0].Source_System__c);
                     if(creditAppList[0].Division__c != null && creditAppList[0].Source_System__c != null){
                         if(creditAppList[0].Division__c.tolowercase() == 'amf' && creditAppList[0].Source_System__c.tolowercase() == 'financexpress')
                            checkDivision = true;
                         system.debug('***********checkDivision: '+checkDivision);
                     }
                }         
                
                //If the Decision is Pended call createCase() method and DO NOT create the credit Decision
            if(creditAppRegion != 'modification' && creditAppRegion != 'refinance' && creditAppRegion != 'transfer and assumption' && creditAppRegion != 'option finance' && !checkDivision){
                if (feCreditDec.Credit_Decision == 'Pended for Analyst Review'){
                    system.debug('Create Pended Case');
                    casTrigHandler.createCreditCaseFromApp(apps, 'Credit App Pended for Analyst Review', capp.Role_Type, CMF);
                }
                
                else if (capp.Role_Type == 'Dealer' && creditDecError != null && (creditDecError.Error_Code != null || creditDecError.Error_Message != null) && creditDecError.Error_Code != '00524'){
                    system.debug('Create Error Case');
                    casTrigHandler.createCreditCaseFromApp(apps, 'Dealer Error', capp.Role_Type, CMF);
                }
                else if (capp.Role_Type == 'CFSC' && creditDecError != null && (creditDecError.Error_Code != null || creditDecError.Error_Message != null) && creditDecError.Error_Code != '00524'){
                    system.debug('Create Internal Case');
                    casTrigHandler.createCreditCaseFromApp(apps, 'Internal Error', capp.Role_Type, CMF);                    
                }
                else if(feCreditDec.Credit_Decision_Ext_ID == null && creditDecError == null){
                    system.debug('Create Manual Decision Case');
                    casTrigHandler.createCreditCaseFromApp(apps, 'Saved for Manual Decision', capp.Role_Type, CMF);
                }
                else if(feCreditDec.Credit_Decision_Ext_ID != null && feCreditDec == null && creditDecError == null){
                    system.debug('Create No Decision Case');
                    casTrigHandler.createCreditCaseFromApp(apps, 'Decision Not Received', capp.Role_Type, CMF);
                }
                }
                } catch (Exception e) {
                    system.debug('catch on case: ' + e.getCause() + ' ' + e.getMessage() );
                }
                       
            }
        }  catch(DmlException e) {
            status.Response_Code = 'SFDC10001';
            status.Response_Message = 'Error Cause: ' + e.getCause() + 'Error message: ' + e.getMessage()  + 'Stack Trace: ' + e.getStackTraceString();
            status.Response_Severity = 'Error';
            return status;
        }
        status.Response_Code = 'SFDC10000';
        status.Response_Message = 'Credit App Successfully Added to Salesforce';
        status.Response_Severity = 'Info';
        return status;       

    }

  
    public static void sendErrorEmail(string stacktrace) {
        // First, reserve email capacity for the current Apex transaction to ensure
        Messaging.reserveSingleEmailCapacity(1);                

        // Now create a new single email message object
        // that will send out a single email to the addresses in the To, CC & BCC list.
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();

        // Strings to hold the email addresses to which you are sending the email.
        
        list<FE_Email_List__c> emailist = FE_Email_List__c.getall().values();
        list<String> toAddresses = new list<String>();
        for (FE_Email_List__c e: emailist)
        {
        	toAddresses.add(e.Email__c);
        } 
        
  

        // Assign the addresses for the To and CC lists to the mail object.
        mail.setToAddresses(toAddresses);
        

        // Specify the address used when the recipients reply to the email. 
        mail.setReplyTo(FE_Email_List__c.getInstance('IS CRM Admin').Email__c);

        // Specify the name used as the display name.
        mail.setSenderDisplayName('Salesforce Support');

        // Specify the subject line for your email address.
        mail.setSubject('FE Web Service Error : ' + case.Id);

        // Set to True if you want to BCC yourself on the email.
        mail.setBccSender(false);

        mail.setHtmlBody('the following exception occured:<p> ' + stacktrace +' </p>');

        // Send the email you have created.
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
    }

}