public with sharing class CINS_LWC_GetAccountForCoverNotes {
    @AuraEnabled(Cacheable=false)
    public static CINS_CargoInsuranceFileItem getAccountRelatedRecords(String RecordId, String ContactInfo, String CargoDesc, Date myDate) {
        
        // TOM Account Query for provided id
        Account account = [
            SELECT Id, Name, Billing_Division_Code__c, Billing_Facility_Code__c, Additional_Facility_Code__c, AccountNumber, ShippingAddress, Billing_Frequency__c
            FROM Account 
            WHERE Id = :RecordId 
            WITH USER_MODE]; 

        // TOM Master Policy Query for current year
        Master_Policy__c masterPolicy = [
            SELECT Id, Year__c, Carrier_Master_Policy__c,Transit_Limit_per_Conveyance__c, Port_Accumulation__c, Barge_Limit__c, Earthquake_Limit__c,
                Per_conveyance_vessel_Age_25yrs__c, Per_conveyance_for_on_deck__c, Electrification_Products__c, Effective_Date__c, Expiration_Date__c
            FROM Master_Policy__c 
            WHERE Year__c = :DateTime.now().format('yyyy')
            WITH USER_MODE];

        // TOM Participant Policy Structure Query for current year -- includes Coverages and Shipments
        List<Participant_Policy__c> ppList = [
            SELECT Id, Name, Covered_Party__c, Policy_Year__c, Policy_Number__c,
                (SELECT Id, Participant_Policy__c, Coverage_Description__c, Coverage_Rate__c,
                    (SELECT Id, Deposit_Premium__c, Insured_Value__c, Invoice_Type__c FROM Participant_Shipments__r WHERE Invoice_Type__c = 'Deposit Premium' or Invoice_Type__c = 'Reported Premium')
                 FROM Participant_Policy_Coverages__r )
            FROM Participant_Policy__c
            WHERE Covered_Party__c = :account.Id AND Policy_Year__c = :DateTime.now().format('yyyy')
            WITH USER_MODE];

        // TOM Terms Query for current year
        Terms__c terms = [
            SELECT Id, Account__c, Name, SD_Franchise__c, Franchise_Bill_of_Lading_excess_of_5M__c, Franchise_Bill_of_Lading_up_to_5M__c,
                SD_Iraq_Claims_for_Theft__c, Parts_Franchise__c, PRL_Per_Locomotive__c, PRL_Bill_of_Lading__c, PRL_Aggregate_per_occurrence__c,
                PRSC_Per_Locomotive__c, PRSC_Bill_of_Lading__c, PRSC_Aggregate_per_occurrence__c, Solar_Per_Occurrence__c,
                Solar_Pacorini_Forwarding_Spa__c, EWLB_Per_Occurrence__c, EWLB_Peril_of_Fire__c, EWLB_Total_Loss__c,
                EWoLB_Per_Occurrence__c, EWoLB_Peril_of_Fire__c, EWoLB_Total_Loss__c, Year__c
            FROM Terms__c 
            WHERE Account__c = :account.Id AND Year__c = :DateTime.now().format('yyyy')
            WITH USER_MODE
            LIMIT 1];
        
        //Fetching  metadata records
        List<Cargo_Insurance_CMT__mdt> cmtRecord =[
            SELECT Id, Label, Category__c, Content__c, DeveloperName, ChronoOrder__c 
            FROM Cargo_Insurance_CMT__mdt 
            WHERE Category__c ='Cover Note' 
            ORDER BY ChronoOrder__c Asc];
        
        //SOAP envelope 
        String env ='http://schemas.xmlsoap.org/soap/envelope/';
        //string enc='http://schemas.xmlsoap.org/soap/encoding/';
        String result = '';
        String xsd = 'http://www.w3.org/2001/XMLSchema' ;
        String xsi = 'http://www.w3.org/2001/XMLSchema-instance';
        //Convert date to string
        String newDate = myDate.format();
        String accFileName = account.Name;
		String requestIdValue = RecordId + '-CoverNote-' + System.currentTimeMillis();
        
        
        //XML body node creation
        DOM.Document doc = new DOM.Document();
        DOM.XmlNode envEnvelope = doc.createRootElement('env:Envelope', null, null);
        envEnvelope.setNamespace('env',env);
        envEnvelope.setNamespace('xsd',xsd);
        envEnvelope.setNamespace('xsi',xsi);	
        DOM.XmlNode envHeader = envEnvelope.addChildElement('env:Header',null, null);
        DOM.XmlNode envBody = envEnvelope.addChildElement('env:Body', null, null);
        DOM.XmlNode coverNote = envBody.addChildElement('CoverNote', null, null);
        DOM.XmlNode letterParent = coverNote.addChildElement('Letter', null, null);
        DOM.XmlNode letDocName = letterParent.addChildElement('DocumentName', null, null).addTextNode('USCARGOLTR');
        DOM.XmlNode letCtCode = letterParent.addChildElement('CountryCode', null, null).addTextNode('USSF');
        DOM.XmlNode letUsrGrp = letterParent.addChildElement('UserGroup', null, null).addTextNode('CFSC');
		DOM.XmlNode requestId = letterParent.addChildElement('RequestId', null, null).addTextNode(requestIdValue);        
        DOM.XmlNode uiBody = coverNote.addChildElement('UserInput', null, null);        
        DOM.XmlNode userContactInfo = uiBody.addChildElement('ContactInformation', null, null).addTextNode(ContactInfo);
        DOM.XmlNode userCarDesc = uiBody.addChildElement('CargoDescription', null, null).addTextNode(CargoDesc);
        DOM.XmlNode userDate = uiBody.addChildElement('Date', null, null).addTextNode(newDate);      
        DOM.XmlNode cmtBody = coverNote.addChildElement('CMT', null, null);
        
        List<Participant_Policy_Coverages__c> allPPCList = new List<Participant_Policy_Coverages__c>();

        // TOM - Account Node
        DOM.XmlNode accBody = coverNote.addChildElement('Account', null, null);
        accBody.addChildElement('Participant', null, null).addTextNode(account.Name == null ? '' : account.Name);
        accBody.addChildElement('DivisionCode', null, null).addTextNode(account.Billing_Division_Code__c == null ? '' : String.valueOf(account.Billing_Division_Code__c));
        accBody.addChildElement('BillingFrequency', null, null).addTextNode(account.Billing_Frequency__c == null ? '' : String.valueOf( account.Billing_Frequency__c));
        accBody.addChildElement('ShippingStreet', null, null).addTextNode(account.ShippingAddress.getStreet() == null ? '' : account.ShippingAddress.getStreet().toString());
        accBody.addChildElement('ShippingCity', null, null).addTextNode(account.ShippingAddress.getCity() == null ? '' : account.ShippingAddress.getCity().toString());
        accBody.addChildElement('ShippingState', null, null).addTextNode(account.ShippingAddress.getState() == null ? '' : account.ShippingAddress.getState().toString());
        accBody.addChildElement('ShippingPostalCode', null, null).addTextNode(account.ShippingAddress.getPostalCode() == null ? '' : account.ShippingAddress.getPostalCode().toString());
        accBody.addChildElement('AccountNumber', null, null).addTextNode(account.AccountNumber == null ? '' : String.valueOf(account.AccountNumber));

        // TOM - Master Policy Node
        DOM.XmlNode masterPoliciesNode = accBody.addChildElement('MasterPolicy', null, null);
        masterPoliciesNode.addChildElement('CarrierMasterPolicy', null, null).addTextNode(masterPolicy.Carrier_Master_Policy__c == null ? '' : String.valueOf(masterPolicy.Carrier_Master_Policy__c));
        masterPoliciesNode.addChildElement('TransitLimitPerConveyance', null, null).addTextNode(masterPolicy.Transit_Limit_per_Conveyance__c == null ? '' : String.valueOf(masterPolicy.Transit_Limit_per_Conveyance__c));
        masterPoliciesNode.addChildElement('PortAccumulation', null, null).addTextNode(masterPolicy.Port_Accumulation__c == null ? '' : String.valueOf(masterPolicy.Port_Accumulation__c));
        masterPoliciesNode.addChildElement('BargeLimit', null, null).addTextNode(masterPolicy.Barge_Limit__c == null ? '' : String.valueOf(masterPolicy.Barge_Limit__c));
        masterPoliciesNode.addChildElement('EarthquakeLimit', null, null).addTextNode(masterPolicy.Earthquake_Limit__c == null ? '' : String.valueOf(masterPolicy.Earthquake_Limit__c));
        masterPoliciesNode.addChildElement('PerConveyanceVesselAge25Yrs', null, null).addTextNode(masterPolicy.Per_conveyance_vessel_Age_25yrs__c == null ? '' : String.valueOf(masterPolicy.Per_conveyance_vessel_Age_25yrs__c));
        masterPoliciesNode.addChildElement('PerConveyanceForOnDeck', null, null).addTextNode(masterPolicy.Per_conveyance_for_on_deck__c == null ? '' : String.valueOf(masterPolicy.Per_conveyance_for_on_deck__c));
        masterPoliciesNode.addChildElement('ElectrificationProducts', null, null).addTextNode(masterPolicy.Electrification_Products__c == null ? '' : String.valueOf(masterPolicy.Electrification_Products__c));
        masterPoliciesNode.addChildElement('EffectiveDate', null, null).addTextNode(masterPolicy.Effective_Date__c == null ? '' : String.valueOf(masterPolicy.Effective_Date__c));
        masterPoliciesNode.addChildElement('ExpirationDate', null, null).addTextNode(masterPolicy.Expiration_Date__c == null ? '' : String.valueOf(masterPolicy.Expiration_Date__c));

        // TOM - Participant Policy Nodes and Sub Coverages and Shipments
        for (Participant_Policy__c p : ppList) {
            DOM.XmlNode body = accBody.addChildElement('ParticipantPolicy', null, null);
            body.addChildElement('PolicyNumber', null, null).addTextNode(p.Policy_Number__c);
            
            for (Participant_Policy_Coverages__c ppc : p.Participant_Policy_Coverages__r) {
                DOM.XmlNode body1 = body.addChildElement('ParticipantPolicyCoverage', null, null);    
                body1.addChildElement('CoverageDescription', null, null).addTextNode(ppc.Coverage_Description__c);
                body1.addChildElement('CoverageRate', null, null).addTextNode(ppc.Coverage_Rate__c == null ? '' : String.valueOf(ppc.Coverage_Rate__c));
                
                for (Participant_Shipment__c s : ppc.Participant_Shipments__r) {
                    DOM.XmlNode shipNode = body1.addChildElement('ParticipantShipment', null, null);
                    if (s.Invoice_Type__c == 'Reported Premium'){
                        shipNode.addChildElement('DepositPremium', null, null)
                            .addTextNode('0.00');
                        shipNode.addChildElement('InsuredValue', null, null)
                            .addTextNode('0.00');
                    } else if (s.Invoice_Type__c == 'Deposit Premium'){
                        shipNode.addChildElement('DepositPremium', null, null)
                            .addTextNode(s.Deposit_Premium__c == null ? '0.00' : String.valueOf(s.Deposit_Premium__c));
                        shipNode.addChildElement('InsuredValue', null, null)
                            .addTextNode(s.Insured_Value__c == null ? '0.00' : String.valueOf(s.Insured_Value__c));
                    }
                    shipNode.addChildElement('InvoiceType', null, null)
                            .addTextNode(s.Invoice_Type__c == null ? '' : String.valueOf(s.Invoice_Type__c));
                }
            }
        }
        // TOM - Terms Node
        DOM.XmlNode termsBody = accBody.addChildElement('Terms', null, null);
        termsBody.addChildElement('SD_Franchise', null, null).addTextNode(terms.SD_Franchise__c == null ? '' : String.valueOf(terms.SD_Franchise__c));
        termsBody.addChildElement('Franchise_Bill_of_Lading_excess_of_5M', null, null).addTextNode(terms.Franchise_Bill_of_Lading_excess_of_5M__c == null ? '' : String.valueOf(terms.Franchise_Bill_of_Lading_excess_of_5M__c));
        termsBody.addChildElement('Franchise_Bill_of_Lading_up_to_5M', null, null).addTextNode(terms.Franchise_Bill_of_Lading_up_to_5M__c == null ? '' : String.valueOf(terms.Franchise_Bill_of_Lading_up_to_5M__c));
        termsBody.addChildElement('SD_Iraq_Claims_for_Theft', null, null).addTextNode(terms.SD_Iraq_Claims_for_Theft__c == null ? '' : String.valueOf(terms.SD_Iraq_Claims_for_Theft__c));
        termsBody.addChildElement('Parts_Franchise', null, null).addTextNode(terms.Parts_Franchise__c == null ? '' : String.valueOf(terms.Parts_Franchise__c));
        termsBody.addChildElement('PRL_Per_Locomotive', null, null).addTextNode(terms.PRL_Per_Locomotive__c == null ? '' : String.valueOf(terms.PRL_Per_Locomotive__c));
        termsBody.addChildElement('PRL_Bill_of_Lading', null, null).addTextNode(terms.PRL_Bill_of_Lading__c == null ? '' : String.valueOf(terms.PRL_Bill_of_Lading__c));
        termsBody.addChildElement('PRL_Aggregate_per_occurrence', null, null).addTextNode(terms.PRL_Aggregate_per_occurrence__c == null ? '' : String.valueOf(terms.PRL_Aggregate_per_occurrence__c));
        termsBody.addChildElement('PRSC_Per_Locomotive', null, null).addTextNode(terms.PRSC_Per_Locomotive__c == null ? '' : String.valueOf(terms.PRSC_Per_Locomotive__c));
        termsBody.addChildElement('PRSC_Bill_of_Lading', null, null).addTextNode(terms.PRSC_Bill_of_Lading__c == null ? '' : String.valueOf(terms.PRSC_Bill_of_Lading__c));
        termsBody.addChildElement('PRSC_Aggregate_per_occurrence', null, null).addTextNode(terms.PRSC_Aggregate_per_occurrence__c == null ? '' : String.valueOf(terms.PRSC_Aggregate_per_occurrence__c));
        termsBody.addChildElement('Solar_Per_Occurrence', null, null).addTextNode(terms.Solar_Per_Occurrence__c == null ? '' : String.valueOf(terms.Solar_Per_Occurrence__c));
        termsBody.addChildElement('Solar_Pacorini_Forwarding_Spa', null, null).addTextNode(terms.Solar_Pacorini_Forwarding_Spa__c == null ? '' : String.valueOf(terms.Solar_Pacorini_Forwarding_Spa__c));
        termsBody.addChildElement('EWLB_Per_Occurrence', null, null).addTextNode(terms.EWLB_Per_Occurrence__c == null ? '' : String.valueOf(terms.EWLB_Per_Occurrence__c));
        termsBody.addChildElement('EWLB_Peril_of_Fire', null, null).addTextNode(terms.EWLB_Peril_of_Fire__c == null ? '' : String.valueOf(terms.EWLB_Peril_of_Fire__c)); 
        termsBody.addChildElement('EWLB_Total_Loss', null, null).addTextNode(terms.EWLB_Total_Loss__c == null ? '' : String.valueOf(terms.EWLB_Total_Loss__c));
        termsBody.addChildElement('EWoLB_Per_Occurrence', null, null).addTextNode(terms.EWoLB_Per_Occurrence__c == null ? '' : String.valueOf(terms.EWoLB_Per_Occurrence__c));
        termsBody.addChildElement('EWoLB_Peril_of_Fire', null, null).addTextNode(terms.EWoLB_Peril_of_Fire__c == null ? '' : String.valueOf(terms.EWoLB_Peril_of_Fire__c));
        termsBody.addChildElement('EWoLB_Total_Loss', null, null).addTextNode(terms.EWoLB_Total_Loss__c == null ? '' : String.valueOf(terms.EWoLB_Total_Loss__c));
            
        //CMT paylod to XML body
        for (Cargo_Insurance_CMT__mdt eachMdt : cmtRecord){
            if (eachMdt.DeveloperName == 'Insuring_Terms'){
                //Insuring Terms:
                cmtBody.addChildElement(eachMdt.DeveloperName, null, null).addTextNode('Insuring Terms: ' + eachMdt.Content__c);
            }
            else {
                cmtBody.addChildElement(eachMdt.DeveloperName, null, null).addTextNode(eachMdt.Content__c);
            }
            
        }
        
        string xmlstring = doc.toXmlString();
        System.debug('xmlstring = ' + xmlstring);
        CINS_GetCoverNoteService service = new CINS_GetCoverNoteService();
        String apiResponse = service.doPost(xmlstring);
        CINS_XMLParser myClass = new CINS_XMLParser(apiResponse);
        system.debug('apiResponse' + apiResponse);
        CINS_CargoInsuranceFileItem item = myClass.fileItem;        
        CINS_LWC_GetAccountForCoverNotes attachFile = new CINS_LWC_GetAccountForCoverNotes();
        string carInsFileId = attachFile.saveAttachment(RecordId, item, accFileName);
        system.debug('Cargo Insurance File ID' + carInsFileId);
        item.cargoFileID = carInsFileId;    
        system.debug('Return Value' + item);
        
        //update Participant Policy Coverage field
        List<Participant_Policy_Coverages__c> updatePPCList =new List<Participant_Policy_Coverages__c>();
        if (carInsFileId != null && String.isNotBlank(carInsFileId)){
            system.debug('carInsFileId for PPC Update' + carInsFileId);
        for (Participant_Policy__c pp : ppList){
            for (Participant_Policy_Coverages__c ppc : pp.Participant_Policy_Coverages__r){
                ppc.Cover_Note_Created__c = true;
                updatePPCList.add(ppc);
            }
        }
        update updatePPCList;
        }
       
        return item;
        
    }
    //Upload file into account
    public string saveAttachment(String RecordId, CINS_CargoInsuranceFileItem item, String accFileName){
        string cargoInscID = '';
        try {
            //Get current year
            Date dat = System.today();
            Integer yr = dat.year();
            
            system.debug('accFileName '+ accFileName);
            //cargo insurance file object query
            List<Cargo_Insurance_File__c> cargoFileList = [
                SELECT id, Participant_Account__c, Type__c, Last_Cover_Note__c, Fiscal_Year__c, Name 
                FROM Cargo_Insurance_File__c 
                WHERE Participant_Account__c =: RecordId AND Type__c = 'Cover Notes' 
                LIMIT 1]; 

            Cargo_Insurance_File__c newcargoInsuFile;         
            if (cargoFileList.size() == 0){ 
             newcargoInsuFile = new Cargo_Insurance_File__c();                                 
             newcargoInsuFile.Last_Cover_Note__c = Datetime.now();                          
             newcargoInsuFile.Participant_Account__c = RecordId;  
             newcargoInsuFile.Type__c = 'Cover Notes';                     
             newcargoInsuFile.Name = String.valueOf(yr) + ' ' + 'Cover Note' + ' ' + '[' + String.valueOf(accFileName) + ']';
             insert newcargoInsuFile;
                 
            } else {      
                newcargoInsuFile =  cargoFileList[0];   
                newcargoInsuFile.Last_Cover_Note__c = Datetime.now();
                newcargoInsuFile.Name = String.valueOf(yr) + ' ' + 'Cover Note' + ' ' + '[' + String.valueOf(accFileName) + ']';
                update newcargoInsuFile;
            }      
           
            ContentVersion cVersion = new ContentVersion();
            cVersion.Title = String.valueOf(yr) + ' ' + 'Cover Note' + ' ' + '[' + String.valueOf(accFileName)+']';
            cVersion.VersionData = EncodingUtil.base64Decode(item.pdfRequest);
            cVersion.PathOnClient =  String.valueOf(yr) + ' ' + 'Cover Note' + ' ' + '[' + String.valueOf(accFileName)+ ']' + '.pdf';
            cVersion.IsMajorVersion = true;
            insert cVersion;
            
            Id conDocument = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:cVersion.Id].ContentDocumentId;
            cargoInscID = newcargoInsuFile.Id;
            ContentDocumentLink cDocLink = new ContentDocumentLink();
            cDocLink.ContentDocumentId = conDocument;
            cDocLink.LinkedEntityId = newcargoInsuFile.Id;
            cDocLink.ShareType = 'I'; //V - Viewer permission. C - Collaborator permission. I - Inferred permission.
            cDocLink.Visibility = 'AllUsers'; //AllUsers, InternalUsers, SharedUsers
            insert cDocLink;                   
         
        } catch(Exception ex) {
            System.debug('Exception' + ex.getLineNumber());            
        }
        return cargoInscID;
    }
    
    @AuraEnabled(cacheable=false)
    public static string getContactNames(String RecordId){
        system.debug('@@@@ ' + RecordId);
        string contacts ='';
        List<Cargo_Insurance_CMT__mdt> cmtRecord =[SELECT Id, Label, Category__c, Content__c, DeveloperName, ChronoOrder__c FROM Cargo_Insurance_CMT__mdt WHERE developerName ='ContactRoles'];
        if (!cmtRecord.isEmpty()){
            List<string> roleList = new List<string>();
            roleList.addAll(cmtRecord[0].Content__c.split(','));
            
            List<Contact> lstContacts = [
                SELECT Id, Name from Contact 
                WHERE AccountId =:RecordId AND Inactive__c = false AND Role__c 
                IN: roleList 
                WITH USER_MODE];
            integer i = 0;
            for (Contact ctc: lstContacts){
                if (string.isNotBlank(ctc.Name)){
                    if (i < lstContacts.size()-1){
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