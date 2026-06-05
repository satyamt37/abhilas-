public with sharing class CINS_LWC_GetParticipantInvoice {
    @AuraEnabled(cacheable=false)
    public static CINS_CargoInsuranceFileItem getParticipantInvoiceRelatedRecords(String RecordId,String ContactName,Date MyDate) {
        system.debug('@@@' + ContactName);
        //Fetching data from Participant Invoice related object and parent object
        //List<Participant_Invoice__c> parInv = new List<Participant_Invoice__c>([Select Id,Name,Invoice_Amount__c,Invoice_Number__c,Netting__c,Division_Code__c,Account_Number__c,CISC_Account_Distribution_Code__c,Due_On__c,(Select Id,Policy_Name__c,Policy_Number__c,Invoiced_Amount__c,	Covered_Party_GLS_Code__c from Participant_Invoice_Line_Items_del__r),Invoice_Type__c,Responsible_Party__r.BillingStreet,Responsible_Party__r.Account_AR_Address__c,Responsible_Party__r.Account_AR_City__c,Responsible_Party__r.Account_AR_State__c,Responsible_Party__r.Account_AR_Zip__c,Responsible_Party__r.Account_AR_Country__c,Responsible_Party__r.AccountNumber,Responsible_Party__r.Name from Participant_Invoice__c where Id ='a3w3C000000Pf6TQAS']);
       // Modified by Avinash for UserStory 29249 04-01-24
        List<Participant_Invoice__c> parInv = new List<Participant_Invoice__c>([Select Id,Name,Invoice_Amount__c,Invoice_Number__c,Netting__c,Division_Code__c,Account_Number__c,CISC_Account_Distribution_Code__c,Due_On__c,(Select Id,Policy_Name__c,Policy_Number__c,Covered_Party_Name__c,Covered_Party_Account_Number__c,Policy_Year__c,Invoiced_Amount__c,Covered_Party_GLS_Code__c,Voided__c,Participant_Shipment__r.Shipment_Description_Type__c,Participant_Shipment__r.Shipment_Description__c,Participant_Shipment__r.Risk_Policy__c from Participant_Invoice_Line_Items_del__r where Voided__c = false),Invoice_Type__c,Responsible_Party__r.ShippingStreet,Responsible_Party__r.ShippingCity,Responsible_Party__r.ShippingState,Responsible_Party__r.ShippingPostalCode,Responsible_Party__r.ShippingCountry,Responsible_Party__r.AccountNumber,Responsible_Party__r.Name,Responsible_Party__r.Id from Participant_Invoice__c where Id =:RecordId WITH USER_MODE]);
        List<Participant_Invoice_Line_Item__c> newPILI= new List<Participant_Invoice_Line_Item__c>();
        
        //Fetching data from metadata (CMT)
        List<Cargo_Insurance_CMT__mdt> cmtInvRecord =[Select Id,Label,Category__c,ChronoOrder__c,Content__c,DeveloperName,SubCategory__c from Cargo_Insurance_CMT__mdt where Category__c ='Invoice' ORDER BY ChronoOrder__c Asc];
        
        string accRecordID ='';
        string accFileName ='';
        string covPtyGLSCode ='';
        
        //SOAP envelope namespaces url
        string env ='http://schemas.xmlsoap.org/soap/envelope/';       
        string xsd = 'http://www.w3.org/2001/XMLSchema';
        string xsi = 'http://www.w3.org/2001/XMLSchema-instance';
        
        String accountAddress = '';
        String accNumber = '';
        //Generate Unique Request ID for Cover Note
        Integer len=5;
        String str = string.valueof(Math.abs(Crypto.getRandomLong()));
        String randomNumber = str.substring(0, len);
        String State = 'INV';
        String invoiceCode = State + randomNumber;
        system.debug('Invoice-' + invoiceCode); 
        
        String dueOnDate ;
        String piInvAmount='';
        String invNumber = '';
        Decimal totalInvoicedAmount = 0.0;
        //Decimal InvAmt =0.0;
        Decimal piliInvAmt =0.0; 
        
        //Convert date to string
        String newDate ;
        newDate = MyDate.format();
        system.debug('Date:'+newDate);
        
        //netting flag
        Boolean nettingFlag;
        string netVal ='';
        for(Participant_Invoice__c nettingFlagPI  : parInv){
            nettingFlag =nettingFlagPI.Netting__c;
            system.debug('nettingFlag'+nettingFlag);
            netVal =String.valueOf(nettingFlag);
        }
        
        //Xml body initialization
        DOM.Document invDoc = new DOM.Document();
        dom.XmlNode envEnvelope = invDoc.createRootElement('env:Envelope', null, null);       
        envEnvelope.setNamespace('env',env);
        envEnvelope.setNamespace('xsd',xsd);
        envEnvelope.setNamespace('xsi',xsi);	
        dom.XmlNode envHeader = envEnvelope.addChildElement('env:Header',null, null);
        dom.XmlNode envBody = envEnvelope.addChildElement('env:Body', null, null);
        dom.XmlNode catInvoice = envBody.addChildElement('Invoice', null, null);
        dom.XmlNode letterParent= catInvoice.addChildElement('Letter', null, null);
        dom.XmlNode letDocName= letterParent.addChildElement('DocumentName', null, null).addTextNode('USCARGOINVLTR');
        dom.XmlNode letCtCode= letterParent.addChildElement('CountryCode', null, null).addTextNode('USSF');
        dom.XmlNode letUsrGrp= letterParent.addChildElement('UserGroup', null, null).addTextNode('CFSC');
        dom.XmlNode requestId= letterParent.addChildElement('RequestId', null, null).addTextNode(invoiceCode);
        dom.XmlNode cmtBody= catInvoice.addChildElement('CMT', null, null);
        dom.XmlNode uiBody= catInvoice.addChildElement('UserInput', null, null);
        dom.XmlNode userDate= uiBody.addChildElement('InvoiceDate', null, null).addTextNode(newDate);
        dom.XmlNode userContactName= uiBody.addChildElement('ContactName', null, null).addTextNode(ContactName);
        // dom.XmlNode account= catInvoice.addChildElement('Accounts', null, null);
        dom.XmlNode partInvoice= catInvoice.addChildElement('ParticipantInvoice', null, null);
        dom.XmlNode partInvLineItem; 
        dom.XmlNode partPolicy;     
        dom.XmlNode netFlag= catInvoice.addChildElement('NettingFlag', null, null).addTextNode(netVal) ;
        dom.XmlNode nonNetting= catInvoice.addChildElement('Non-Netting', null, null);
        nonNetting.addChildElement('Remittance', null, null).addTextNode('Please detach and enclose REMITTANCE COPY with payment.');
        nonNetting.addChildElement('ChecksPayable', null, null).addTextNode('Make checks payable to: Caterpillar Insurance Services Corp.');
        dom.XmlNode netting= catInvoice.addChildElement('Netting', null, null);
        
        List<Participant_Invoice__c> allPIList = new List<Participant_Invoice__c>();
        allPIList.addAll(parInv);
        for(Participant_Invoice__c pi  : parInv){ 
            system.debug('PI Number:'+pi.Invoice_Number__c);
            invNumber = pi.Invoice_Number__c;
            //system.debug('Billing Street:'+pi.Responsible_Party__r.BillingStreet);
            //get account Id and Name           
            accRecordID = pi.Responsible_Party__r.Id;
            accFileName = pi.Responsible_Party__r.Name;
            system.debug('Account Record Id'+accRecordID);
            system.debug('Account Record Name'+accFileName); 
            
            //converting date to string
            if(pi.Due_On__c != null){
                dueOnDate = pi.Due_On__c.format();
            }
            else {
                dueOnDate=''; 
            }
            
            system.debug('dueOnDate'+dueOnDate);
            system.debug('Netting Value:'+pi.Netting__c);
            
            //accountAddress = pi.Responsible_Party__r.ShippingStreet + ',' + pi.Responsible_Party__r.ShippingCity  + ',' 
            //+ pi.Responsible_Party__r.ShippingState  + ',' + pi.Responsible_Party__r.ShippingPostalCode  + ',' 
            //+ pi.Responsible_Party__r.ShippingCountry;
            if(string.isNotBlank(pi.Responsible_Party__r.ShippingStreet)){
                //accountAddress = pi.Responsible_Party__r.ShippingStreet  + ',';
                nonNetting.addChildElement('RPAccountStreet', null, null).addTextNode(pi.Responsible_Party__r.ShippingStreet);
                
            }
            if(string.isNotBlank(pi.Responsible_Party__r.ShippingCity)){
                //accountAddress += pi.Responsible_Party__r.ShippingCity  + ',';
                nonNetting.addChildElement('RPAccountCity', null, null).addTextNode(pi.Responsible_Party__r.ShippingCity);
                
            }
            if(string.isNotBlank(pi.Responsible_Party__r.ShippingState)){
                //accountAddress += pi.Responsible_Party__r.ShippingState  + ',';
                nonNetting.addChildElement('RPAccountState', null, null).addTextNode(pi.Responsible_Party__r.ShippingState);
                
            }
            if(string.isNotBlank(pi.Responsible_Party__r.ShippingPostalCode)){
                //accountAddress += pi.Responsible_Party__r.ShippingPostalCode  + ',';
                nonNetting.addChildElement('RPAccountPostalCode', null, null).addTextNode(pi.Responsible_Party__r.ShippingPostalCode);
                
            }
            if(string.isNotBlank(pi.Responsible_Party__r.ShippingCountry)){
                //accountAddress += pi.Responsible_Party__r.ShippingCountry;
                nonNetting.addChildElement('RPAccountCountry', null, null).addTextNode(pi.Responsible_Party__r.ShippingCountry);
                
            }
            
            system.debug('Account  Address :'+pi.Responsible_Party__r.ShippingStreet);
            system.debug('Account  City :'+pi.Responsible_Party__r.ShippingCity);
            system.debug('Account  State :'+pi.Responsible_Party__r.ShippingState);
            system.debug('Account  Zip :'+pi.Responsible_Party__r.ShippingPostalCode);
            system.debug('Account  Country :'+pi.Responsible_Party__r.ShippingCountry);
            system.debug('RPAccountAddress :'+accountAddress);            
            
            //wrapping account reords in xml body            
            nonNetting.addChildElement('RPAccountName', null, null).addTextNode(pi.Responsible_Party__r.Name);
            nonNetting.addChildElement('RPAccountNumber', null, null).addTextNode('AccountNumber: '+pi.Responsible_Party__r.AccountNumber);
            nonNetting.addChildElement('RPInvoiceNumber', null, null).addTextNode('Invoice Number: '+pi.Invoice_Number__c);
            //nonNetting.addChildElement('RPTotalInvoiceAmount', null, null).addTextNode('Total Invoice Amount: '+piInvAmount);
            //nonNetting.addChildElement('RPAccountAddress', null, null).addTextNode(accountAddress);
            
            
            //wrapping participant invoice records in xml body            
            partInvoice.addChildElement('InvoiceNumber', null, null).addTextNode(pi.Invoice_Number__c);
            partInvoice.addChildElement('InvoiceDueDate', null, null).addTextNode(dueOnDate);
            partInvoice.addChildElement('InvoiceType', null, null).addTextNode(pi.Invoice_Type__c);
            partInvoice.addChildElement('AccountNumber', null, null).addTextNode(pi.Account_Number__c);
            partInvoice.addChildElement('DivisionCode', null, null).addTextNode(pi.Division_Code__c);            
           // partInvoice.addChildElement('CiscADCode', null, null).addTextNode(pi.CISC_Account_Distribution_Code__c);          
            // partInvoice.addChildElement('TotalInvoiceAmount', null, null).addTextNode(piInvAmount);
            if(string.isNotBlank(pi.CISC_Account_Distribution_Code__c)){          
                partInvoice.addChildElement('CiscADCode', null, null).addTextNode(pi.CISC_Account_Distribution_Code__c);
            }
            //CMT data wrap in XML body
            for(Cargo_Insurance_CMT__mdt eachMdt : cmtInvRecord){                
                if(eachMdt.SubCategory__c == 'Common'){
                    cmtBody.addChildElement(eachMdt.DeveloperName, null, null).addTextNode(eachMdt.Content__c);
                }                               
            }
            cmtBody.addChildElement('Remittance', null, null).addTextNode('Please detach and enclose REMITTANCE COPY with payment.');
            cmtBody.addChildElement('ChecksPayable', null, null).addTextNode('Make checks payable to: Caterpillar Insurance Services Corp.');
            
            for(Participant_Invoice_Line_Item__c pili : pi.Participant_Invoice_Line_Items_del__r){
                
                //Convert decimal to string
                totalInvoicedAmount += pili.Invoiced_Amount__c;
                
                
                
                system.debug('PartInvLiItem ID'+pili.Id);
                system.debug('Coverd Party'+pili.Covered_Party_GLS_Code__c);
                List<Participant_Invoice_Line_Item__c> piList = pi.Participant_Invoice_Line_Items_del__r;
                //system.debug('pili Size'+piList.size());
                
                if(piList.size() > 0){
                    
                    if(pili.Covered_Party_GLS_Code__c != null && String.isNotBlank(pili.Covered_Party_GLS_Code__c)){
                        //handling GLS value
                        covPtyGLSCode =pili.Covered_Party_GLS_Code__c;
                        system.debug('GLSValue'+covPtyGLSCode);
                    }
                    else
                    {
                        covPtyGLSCode='';
                        system.debug('GLSBlankValue'+covPtyGLSCode);
                    }
                    //Convert decimal to string
                    piliInvAmt = pili.Invoiced_Amount__c;
                    String piliInvdAmount = String.valueOf(piliInvAmt);
                    system.debug('PI Inv Amount='+piliInvdAmount);
                    //wrapping participant invoice line item reords in xml body
                    partInvLineItem= partInvoice.addChildElement('ParticipantInvoiceLine', null, null);
                    partInvLineItem.addChildElement('CoveredPartyName', null, null).addTextNode(pili.Covered_Party_Name__c);
                    partInvLineItem.addChildElement('CoveredPartyAccountNumber', null, null).addTextNode(pili.Covered_Party_Account_Number__c);
                    partInvLineItem.addChildElement('CoveredPartyGLSCode', null, null).addTextNode(covPtyGLSCode);
                    
                    //ParticipantPolicy
                    partPolicy= partInvLineItem.addChildElement('ParticipantPolicy', null, null);
                    partPolicy.addChildElement('PolicyNumber', null, null).addTextNode(pili.Policy_Number__c);
                    partPolicy.addChildElement('PolicyName', null, null).addTextNode(pili.Policy_Name__c);
                    partPolicy.addChildElement('PolicyYear', null, null).addTextNode(pili.Policy_Year__c);                
                    partPolicy.addChildElement('InvoicedAmount', null, null).addTextNode(piliInvdAmount);
                    // Added by Avinash for UserStory 29249 04-01-24
                    if(!String.IsBlank(pili.Participant_Shipment__r.Shipment_Description_Type__c))
                        partPolicy.addChildElement('ShipmentDescriptionType', null, null).addTextNode(pili.Participant_Shipment__r.Shipment_Description_Type__c);
                    if(!String.IsBlank(pili.Participant_Shipment__r.Shipment_Description__c))
                        partPolicy.addChildElement('ShipmentDescription', null, null).addTextNode(pili.Participant_Shipment__r.Shipment_Description__c);
                    if(pili.Participant_Shipment__r.Risk_Policy__c != null)
                        partPolicy.addChildElement('RiskPolicy', null, null).addTextNode(String.valueOf(pili.Participant_Shipment__r.Risk_Policy__c));
                    
                }
                
            }
            piInvAmount = String.valueOf(totalInvoicedAmount);
            nonNetting.addChildElement('RPTotalInvoiceAmount', null, null).addTextNode('Total Invoice Amount: '+piInvAmount);
            partInvoice.addChildElement('TotalInvoiceAmount', null, null).addTextNode(piInvAmount);     
            
            //Netting paylod wrapp to XML body                
            for(Cargo_Insurance_CMT__mdt eachMdt : cmtInvRecord){
                //condition to check netting and cmt checkbox fields
                if(eachMdt.SubCategory__c =='Non-Netting' && eachMdt.DeveloperName !='Remittance' && eachMdt.DeveloperName !='ChecksPayable'){
                    //System.debug('Assured ='+eachMdt.Content__c);
                    nonNetting.addChildElement(eachMdt.DeveloperName, null, null).addTextNode(eachMdt.Content__c);
                }
                else if(eachMdt.SubCategory__c =='Netting')            
                {
                    netting.addChildElement('NettingText', null, null).addTextNode(eachMdt.Content__c);
                }
            }
            accNumber = pi.Responsible_Party__r.AccountNumber;
            nonNetting.addChildElement('ReferenceNumber', null, null).addTextNode('Reference #'+pi.Responsible_Party__r.AccountNumber);
            
        }
        //account id variable
        //accRecordID
        string xmlInvoicestring = invDoc.toXmlString();
        System.debug('xmlstring = '+xmlInvoicestring);
        CINS_GetInvoiceService service = new CINS_GetInvoiceService();
        String apiResponse = service.postInvoice(xmlInvoicestring);
        system.debug('Api Response'+apiResponse);
        CINS_XMLParser myClass = new CINS_XMLParser(apiResponse);
        CINS_CargoInsuranceFileItem item = myClass.fileItem;
        system.debug('Parsed Invoice' +item);
        CINS_LWC_GetParticipantInvoice attachFile = new CINS_LWC_GetParticipantInvoice();   
        string carInsFileId = attachFile.uploadAttachment(accRecordID,item,accFileName,accNumber,invNumber);
        system.debug('Cargo Insurance File ID'+carInsFileId);
        item.cargoInvoiceFileID = carInsFileId; 
        system.debug('Return Value'+item);
        
        //update Participant Invoice object field
        List<Participant_Invoice__c> updatePIList =new List<Participant_Invoice__c>();        
        system.debug('carInsFileId for PartInv Update'+carInsFileId);
        for(Participant_Invoice__c piUpdate: allPIList){
            if(carInsFileId != null && String.isNotBlank(carInsFileId)){
                system.debug('piUpdate'+piUpdate);
                piUpdate.PDF_Generated_On__c = MyDate;
                piUpdate.Cargo_Insurance_File__c = carInsFileId;
                piUpdate.Invoice_Status__c = 'Ready';
                piUpdate.Integration_Status__c = 'PDF Generated';
                updatePIList.add(piUpdate);
                system.debug('updatePIList Add'+updatePIList);
            }
            else
            {
                piUpdate.Invoice_Status__c = 'Pending';
                piUpdate.Integration_Status__c = 'Error';
                updatePIList.add(piUpdate);
            }
        }
        
        update updatePIList;
        system.debug('Update Participant Invoice'+updatePIList);
        
        return item;        
    }
    
    //Upload file into cargo Insurance for Invoice
    public string  uploadAttachment(String accRecordID,CINS_CargoInsuranceFileItem item,string accFileName,string accNumber,string invNumber){
        string cargoInscID = '';
        try{
            
            //Get current year
            ////Date dat = System.today();
            ////Integer yr = dat.year();
            string currentDay =string.valueOf(System.today());
            system.debug('Today'+currentDay);
            
            system.debug('accFileName '+accFileName);
            //cargo insurance file object query
            //List<Cargo_Insurance_File__c> cargoFileList = [Select id,Participant_Account__c,Type__c,Last_Cover_Note__c,Fiscal_Year__c,Name from Cargo_Insurance_File__c where Participant_Account__c=:accRecordID limit 1]; 
            List<Cargo_Insurance_File__c> cargoFileList = [Select id,Participant_Account__c,Type__c,Last_Cover_Note__c,Fiscal_Year__c,Name from Cargo_Insurance_File__c where Participant_Account__c=:accRecordID and Type__c ='Invoices' limit 1]; 
            system.debug('cargoFileList'+cargoFileList);
            Cargo_Insurance_File__c newcargoInsuFile;         
            if(cargoFileList.size() == 0){ 
                newcargoInsuFile =new Cargo_Insurance_File__c();                                 
                //newcargoInsuFile.Last_Cover_Note__c = Datetime.now();                          
                newcargoInsuFile.Participant_Account__c = accRecordID;  
                newcargoInsuFile.Type__c = 'Invoices';                     
                //newcargoInsuFile.Name = String.valueOf(yr) +' '+ 'Invoices' +' '+ '[' +String.valueOf(accFileName)+']';
                newcargoInsuFile.Name = currentDay + ' - ' + accNumber +'  ' + invNumber;
                insert newcargoInsuFile;
                
                
            }else{      
                newcargoInsuFile =  cargoFileList[0];   
                //newcargoInsuFile.Last_Cover_Note__c = Datetime.now();
                //newcargoInsuFile.Name = String.valueOf(yr) +' '+ 'Invoices' +' '+ '[' +String.valueOf(accFileName)+']';
                newcargoInsuFile.Name = currentDay + ' - ' + accNumber + '  ' + invNumber;
                update newcargoInsuFile;
                system.debug('Update'+newcargoInsuFile); 
                
            }      
            
            
            ContentVersion cVersion = new ContentVersion();
            //cVersion.ContentLocation = 'E'; 
            system.debug('ItemPDF 1');
            //cVersion.Title = String.valueOf(yr) +' '+ 'Invoices' +' '+ '[' +String.valueOf(accFileName)+']';
            cVersion.Title = currentDay + ' - ' + accNumber + '  ' + invNumber;
            system.debug('ItemPDF 2');
            system.debug('ItemPDF 3'+item.pdfRequest);
            cVersion.VersionData = EncodingUtil.base64Decode(item.pdfRequest);
            system.debug('ItemPDF 4'+item.pdfRequest);
            cVersion.PathOnClient = currentDay + ' - ' + accNumber + '  ' + invNumber + '.pdf';
            system.debug('4');
            cVersion.IsMajorVersion = true;            
            //cVersion.Origin = 'H';
            Insert cVersion;
            system.debug('5');
            
            Id conDocument = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:cVersion.Id].ContentDocumentId;
            cargoInscID = newcargoInsuFile.Id;
            //Insert ContentDocumentLink
            ContentDocumentLink cDocLink = new ContentDocumentLink();
            cDocLink.ContentDocumentId = conDocument;
            cDocLink.LinkedEntityId = newcargoInsuFile.Id;           
            cDocLink.ShareType = 'I';//V - Viewer permission. C - Collaborator permission. I - Inferred permission.
            cDocLink.Visibility = 'AllUsers';//AllUsers, InternalUsers, SharedUsers
            Insert cDocLink;
            system.debug('Insert');                       
            
            
            
        }catch(Exception ex){
            System.debug('Exception'+ex.getLineNumber());            
        }
        return cargoInscID;
        
    }
    
    @AuraEnabled(cacheable=false)
    public static string getContactNames(String RecordId){
        string contacts ='';
        List<Cargo_Insurance_CMT__mdt> cmtRecord =[Select Id, Label, Category__c, Content__c, DeveloperName, ChronoOrder__c from Cargo_Insurance_CMT__mdt where developerName ='ContactRoles'];
        if(!cmtRecord.isEmpty()){
            List<string> roleList = new List<string>();
            roleList.addAll(cmtRecord[0].Content__c.split(','));
            
            //TODO:Get the resposible party ids based on participant invoice record id 
            List<Participant_Invoice__c> PIs = [Select Id,Responsible_Party__c from Participant_Invoice__c where Id=: RecordId WITH SECURITY_ENFORCED];
            set<Id> responsiblePartyIds = new set<Id>();
            for(Participant_Invoice__c pi: PIs){
                responsiblePartyIds.add(pi.Responsible_Party__c);
            }
            List<Contact> lstContacts = [select Id,Name from Contact WHERE AccountId IN:responsiblePartyIds AND Inactive__c = false AND Role__c IN: roleList WITH SECURITY_ENFORCED ];
            integer i =0;
            for(Contact ctc: lstContacts){
                if(string.isNotBlank(ctc.Name)){
                    if(i < lstContacts.size()-1){
                    	contacts += ctc.Name + ',';
                    } else{
                        contacts += ctc.Name;
                    }
                }
                i++;
            }
        }
        return contacts;
        
    }
}