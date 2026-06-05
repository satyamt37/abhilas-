global class AutomationSendingEMails implements Database.Batchable<object>,DataBase.Stateful {
    
    public List<object> objList = new List<Object>();
    public AutomationSendingEMails(List<Object> objList){
        this.objList = objList;
         system.debug('@@@@ '+ objList);
    }
    global OrgWideEmailAddress owa = [SELECT id, Address, DisplayName from OrgWideEmailAddress WHERE DisplayName = 'noreply@catfinancial.com'];
    
    global EmailTemplate temp = [SELECT Id, HTMLvalue, body, Subject, DeveloperName, IsActive FROM EmailTemplate
                                 WHERE DeveloperName =: 'Dealer_Locator_Service_Notification_Custom_Template' AND IsActive = True];
    global List<Dealer_Locator_Service__mdt> setting  = [SELECT Id, DeveloperName, Language, CcEmailAddress__c, ProfitCenterCode__c, Maximum_Dealers__c, Distance_Unit__c, Country_Code__c,
                                                         maxResults__c,JSSEmailAddress__c, CMFEmailAddress__c, Lease_Services_Email_Address__c,Area_Radius__c, Corporate_accounts__c,RegionalOffice__c  FROM Dealer_Locator_Service__mdt Limit 1];
    
    global List<Asset__c> emailNotSentAsset = new List<Asset__c>();
    global  Iterable<Object> start(Database.BatchableContext BC){
        system.debug('@@@@ '+ objList);
        return objList;
    }
    global void execute(Database.BatchableContext BC, List<object> scope){
        List<Asset__c> updateAssets = new List<Asset__c>();
        List<AutomationServiceWrapper.dealerInformation> lstdealer = new List<AutomationServiceWrapper.dealerInformation>();
        try{
            if(scope.size()>0){
                system.debug('@@@@ '+ scope);
                for(object o: scope){
                    system.debug('@@@@ '+ o);
                    List<AutomationServiceWrapper.dealerInformation> lstD = (List<AutomationServiceWrapper.dealerInformation>) JSON.deserialize(JSON.serialize(o), List<AutomationServiceWrapper.dealerInformation>.class);
                     system.debug('@@@@ '+ lstD);
                    for(AutomationServiceWrapper.dealerInformation dealer: lstD){
                        system.debug('@@@@ '+ setting[0]);
                        try{
                            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();        
                            List<String> toAddresses = new List<String>();
                            if(String.isNotBlank(setting[0].CcEmailAddress__c)){
                                List<String> CcEmailAddress = setting[0].CcEmailAddress__c.split(';');
                                for(String cc: CcEmailAddress){
                                    toAddresses.add(cc);  
                                }
                                
                            }
                            
                            mail.setTemplateID(temp.Id);
                            mail.setSaveAsActivity(true);
                            List<String> lstString = setting[0].ProfitCenterCode__c.split('\\|');
                            list<string> JSS = lstString[0].split(',');
                            List<String> lstRoString = setting[0].RegionalOffice__c.split('\\|');
                            if(JSON.serialize(lstString[0]).contains(dealer.profitCenterCode) && String.isNotBlank(setting[0].JSSEmailAddress__c)){
                                toAddresses.add(setting[0].JSSEmailAddress__c);
                            }
                            if(JSON.serialize(lstString[1]).contains(dealer.profitCenterCode) && String.isNotBlank(setting[0].CMFEmailAddress__c)){
                                toAddresses.add(setting[0].CMFEmailAddress__c);
                            }
                            if(JSON.serialize(lstString[2]).contains(dealer.profitCenterCode) && String.isNotBlank(setting[0].Lease_Services_Email_Address__c)){
                                toAddresses.add(setting[0].Lease_Services_Email_Address__c);
                            }
                            if(JSON.serialize(lstString[3]).contains(dealer.profitCenterCode) && String.isNotBlank(setting[0].Corporate_accounts__c)){
                              toAddresses.add(setting[0].Corporate_accounts__c);
                            }
                            if(JSON.serialize(lstString[4]).contains(dealer.profitCenterCode)){
                                if(JSON.serialize(lstRoString[0]).contains(dealer.regionalOffice)){
                                    toAddresses.add(setting[0].CMFEmailAddress__c);
                                }
                                else if(JSON.serialize(lstRoString[1]).contains(dealer.regionalOffice)){
                                    toAddresses.add(setting[0].Corporate_accounts__c);
                                }
                                else{
                                    toAddresses.add(setting[0].Lease_Services_Email_Address__c);
                                }
                            }
                            
                            mail.setToAddresses(toAddresses);
                            mail.setOrgWideEmailAddressId(owa.Id);
                            mail.setTreatBodiesAsTemplate(true);
                            String body = temp.HTMLvalue;
                            String Location = dealer.siteAddress +' ' + dealer.dealerLocationName +' ' + dealer.sitePostal;
                            if(String.isNotBlank(dealer.dealerName)){
                                body = body.replace('{!Asset__c.DealerName__c}', dealer.dealerName);
                            }
                            body = body.replace('{!Asset__c.Location__c}', Location);
                            body = body.replace('{!Asset__c.Account__c}', dealer.Account);
                            if(String.isNotBlank(dealer.SerialNumber)){
                                body = body.replace('{!Asset__c.SerialNumber__c}', dealer.SerialNumber);
                            }
                            
                            body = body.replace('{!Asset__c.Contract_Term_Date__c}', dealer.Contract_Term_Date);
                            body = body.replace('{!Asset__c.Contract_Number__c}', dealer.Contract_Number);
                            mail.setHtmlBody(body);
                            string subject  = temp.Subject;
                            subject = subject.replace('{!Asset__c.SerialNumber__c}', dealer.SerialNumber);
                            subject = subject.replace('{!Asset__c.Model__c}', dealer.Model);
                            mail.setSubject(subject);
                            Messaging.SendEmailResult[] results =  Messaging.sendEmail(new Messaging.SingleEmailMessage[] {mail},false);
                            Asset__c ass = new Asset__c();
                            ass.Id = dealer.assetId;
                            ass.Send_email_check__c = true;
                            if (results[0].success)
                            {
                                updateAssets.add(ass);
                            }else{
                                emailNotSentAsset.add(ass);
                            }
                        }
                        catch(exception ex){
                            system.debug('errors sending email inner loop: '+ ex.getMessage() +' '+ ex.getStackTraceString());
                        }
                    }  
                }
                if(!updateAssets.isEmpty()){
                    update updateAssets;
                }
            }
        }
        catch(exception ex){
            system.debug('errors sending email outer loop : '+ ex.getMessage() +' '+ ex.getStackTraceString());
        }
    }
    global void finish(Database.BatchableContext BC) {
        
    }
}