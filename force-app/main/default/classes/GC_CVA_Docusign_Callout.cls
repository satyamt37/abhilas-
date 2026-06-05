public with sharing class GC_CVA_Docusign_Callout {
    public static List <dfsle.Tab> buildtab(list<TabWrapper> tabs){
        List <dfsle.Tab> result = new List <dfsle.Tab>();
        for (TabWrapper tab: tabs){
            switch on tab.type{
                when 'Text'{
                    dfsle.Tab t = new dfsle.textTab().withrequired(tab.required).withDataLabel(tab.name);
                    if (tab.withAnchor != true){
                        dfsle.Tab.Position pos = new dfsle.Tab.Position (1, tab.pageNo, tab.xPos, tab.yPos, tab.width, tab.height);
                        t = t.withPosition(pos);
                    }else{
                        dfsle.Tab.Anchor customAnchor = new dfsle.Tab.Anchor(tab.anchorName);
                        t = t.withAnchor(customAnchor);
                    }
                    if (tab.conditionParent != null){
                        t.withCondition(new dfsle.Tab.Condition(tab.conditionParent, tab.conditionValue));
                    }
                    if (tab.tooltip != null){
                        t.withtooltip(tab.tooltip);
                    }
                    result.add(t);
                }
                when 'Number'{
                    dfsle.Tab t = new dfsle.NumberTab().withrequired(tab.required).withDataLabel(tab.name);
                    if (tab.withAnchor != true){
                        dfsle.Tab.Position pos = new dfsle.Tab.Position (1, tab.pageNo, tab.xPos, tab.yPos, tab.width, tab.height);
                        t = t.withPosition(pos);
                    }else{
                        dfsle.Tab.Anchor customAnchor = new dfsle.Tab.Anchor(tab.anchorName);
                        t = t.withAnchor(customAnchor);
                    }
                    if (tab.conditionParent != null){
                        t.withCondition(new dfsle.Tab.Condition(tab.conditionParent, tab.conditionValue));
                    }
                    if (tab.tooltip != null){
                        t.withtooltip(tab.tooltip);
                    }
                    result.add(t);
                }
                when 'Checkbox'{
                    dfsle.Tab t = new dfsle.CheckboxTab();
                    if(tab.mergeFieldPath != null) {
                        dfsle.Tab.MergeField mField = new dfsle.Tab.MergeField(tab.mergeFieldPath, null, null, true, false);
                        t = new dfsle.CheckboxTab().withMergeField(mField).withrequired(tab.required).withDataLabel(tab.name);
                    } else {
                        t = new dfsle.CheckboxTab().withrequired(tab.required).withDataLabel(tab.name);
                    }
                    if (tab.withAnchor != true){
                        dfsle.Tab.Position pos = new dfsle.Tab.Position (1, tab.pageNo, tab.xPos, tab.yPos, tab.width, tab.height);
                        t = t.withPosition(pos);
                    }else{
                        dfsle.Tab.Anchor customAnchor = new dfsle.Tab.Anchor(tab.anchorName);
                        t = t.withAnchor(customAnchor);
                    }
                    if (tab.conditionParent != null){
                        t.withCondition(new dfsle.Tab.Condition(tab.conditionParent, tab.conditionValue));
                    }
                    if (tab.tooltip != null){
                        t.withtooltip(tab.tooltip);
                    }
                    result.add(t);
                }
                when 'Payment'{
                    if (decimal.valueof(tab.paymentValue) > 0 && ! tab.dealerManagingInvoicing){
                        dfsle.Tab.Anchor customAnchor = new dfsle.Tab.Anchor(tab.anchorName);
                        dfsle.Tab.Position pos = new dfsle.Tab.Position (1, tab.pageNo, tab.xPos, tab.yPos, tab.width, tab.height);
                        dfsle.Tab numTab = new dfsle.NumberTab()
                                                .withrequired(tab.required)
                                                .withValue(tab.paymentValue).withReadOnly(true) 
                                                .withDataLabel('paymentValueTab');
                        if (tab.withAnchor != true){
                            numTab.withPosition(pos);
                        }else{
                            numTab.withAnchor(customAnchor);
                        }
                        if (tab.conditionParent != null){
                            numTab.withCondition(new dfsle.Tab.Condition(tab.conditionParent, tab.conditionValue));
                        }
                        result.add(numTab);                
                        list<string> methods = tab.paymentMethods.split(';');
                        list<dfsle.PaymentTab.LineItem> lineItems = new list<dfsle.PaymentTab.LineItem>();
                        lineItems.add(new dfsle.PaymentTab.LineItem('CVA', null, null, 'paymentValueTab'));
                        dfsle.PaymentTab.payment pay = new dfsle.PaymentTab.Payment(dfsle.UUID.Parse(tab.paymentGateway),null, null, methods, tab.paymentCurrency, lineItems, true, false, null, false);
                        
                        dfsle.Tab t = new dfsle.PaymentTab().withpayment(pay).withrequired(tab.required).withDataLabel(tab.name);
                        if (tab.withAnchor != true){
                            t.withPosition(pos);
                        }else{
                            t.withAnchor(customAnchor);
                        }   
                        if (tab.conditionParent != null){
                            t.withCondition(new dfsle.Tab.Condition(tab.conditionParent, tab.conditionValue));
                        }
                        result.add(t);
                    }
                } 
                When 'Radio'{
                    dfsle.RadioGroupTab t = new dfsle.RadioGroupTab();
                    List<dfsle.RadioGroupTab.Radio> radios = new List<dfsle.RadioGroupTab.Radio>();
                    for (RadioWrapper r: tab.radios){
                        dfsle.RadioGroupTab.Radio rad = new dfsle.RadioGroupTab.Radio(r.order,null,null,new dfsle.Tab.Anchor(r.anchor),r.value,r.selected,false,r.required);
                        radios.add(rad);
                    }
                    t.withRadios(radios).withDataLabel(tab.name).withName(tab.name);
                    if (tab.withAnchor != true){
                        dfsle.Tab.Position pos = new dfsle.Tab.Position (1, tab.pageNo, tab.xPos, tab.yPos, tab.width, tab.height);
                        t.withPosition(pos);
                    }else{
                        dfsle.Tab.Anchor customAnchor = new dfsle.Tab.Anchor(tab.anchorName);
                        t.withAnchor(customAnchor);
                    }
                    if (tab.conditionParent != null){
                        t.withCondition(new dfsle.Tab.Condition(tab.conditionParent, tab.conditionValue));
                    }
                    if (tab.tooltip != null){
                        t.withtooltip(tab.tooltip);
                    }
                    result.add(t);
                }
            }
            
        }        
        return result;
    }
    
    public static string sendEnvelope(Id sObjectId, list<ContactWrapper> contactList, Id documentId, list<dfsle.CustomField> customFieldsList, Docusign_Envelope__mdt envSetting){
        dfsle.Envelope docusignEnv = dfsle.EnvelopeService.getEmptyEnvelope(new dfsle.Entity(sObjectId));
        List<dfsle.Recipient> recipientList = new List<dfsle.Recipient>();
        System.debug('sobject id ' + sObjectId);
        for (ContactWrapper c: contactList){
            System.debug('c.signingGroupId '+c.signingGroupId);
                System.debug('c.signingGroupName '+c.signingGroupName);
            if (c.signingGroupId != null){
                dfsle.signinggroup signingGroup = new dfsle.signinggroup (c.signingGroupId, c.signingGroupName);
                dfsle.Recipient docusignRecipient = new dfsle.Recipient (null , c.type, c.routingOrder, c.routingOrder, new dfsle.Recipient.Role(c.Role,null), null, null, signingGroup, null, null, null,null, null, null, null, null, false, false);
                docusignRecipient.withEmailSettings(new dfsle.Recipient.EmailSettings('en', 'en', c.emailSubject, c.emailBody));
                if (c.customTabs != null && c.customTabs.size()>0){
                    List <dfsle.Tab> tabs = GC_CVA_Docusign_Callout.buildtab(c.customTabs);
                    docusignRecipient.withTabs(tabs);
                }
                recipientList.add(docusignRecipient);
            }else{
                dfsle.Recipient docusignRecipient = new dfsle.Recipient (null , c.type, c.routingOrder, c.routingOrder, new dfsle.Recipient.Role(c.Role,null), c.name, c.email, null, c.mobile, null, null,null, null, null, null, null, false, false);
                if (c.isTFA != null && c.isTFA == true){
                    dfsle.Recipient.Authentication auth = new dfsle.Recipient.Authentication('', false,new list<string>{c.mobile});
                    docusignRecipient.withAuthentication(auth);                    
                }
                docusignRecipient.withEmailSettings(new dfsle.Recipient.EmailSettings('en', 'en', c.emailSubject, c.emailBody));    
                if (c.customTabs != null && c.customTabs.size()>0){
                    List <dfsle.Tab> tabs = GC_CVA_Docusign_Callout.buildtab(c.customTabs);
                    docusignRecipient.withTabs(tabs);
                }
                recipientList.add(docusignRecipient);
            }
            
        }
        // Add a recipient to the envelope
        docusignEnv = docusignEnv.withRecipients(recipientList);
        system.debug('content doc id = ' + documentId);
        Id cvId = [SELECT id from ContentVersion where ContentDocumentId = :documentId WITH USER_MODE LIMIT 1 ].id; // return the converted File and apply var to DocumentService class & getDocuments method
        
        // Create document list -- docs via Salesforce File Id
        List < dfsle.Document> documents = new List < dfsle.Document>();
        if(Test.isRunningTest()){
            string TEMPLATE_INFO = GC_CVA_Utilities.getSetting('Setting','Docusign_Test_Template', null);
            list<string> templateInfo = TEMPLATE_INFO.split(';');
            if (templateInfo.size() == 2){
                dfsle.UUID myTemplateId = dfsle.UUID.parse(templateInfo[0]);
                dfsle.Document myDocument = dfsle.Document.fromTemplate(myTemplateId,templateInfo[1]);
                documents.add(myDocument);
            }
        }else{
            documents = dfsle.DocumentService.getDocuments(ContentVersion.getSObjectType(), new Set<Id> { cvId });
        }
        
        
        //docusignEnv = docusignEnv.withEmail(String.format(system.label.CVA_Contract_Letter_Email_Subject, new list<string>{Opp.Dealer__r.Name}), system.label.CVA_Contract_Letter_Email_Body);
        docusignEnv = docusignEnv.withDocuments(documents);
        if (customFieldsList.size()>0){
            docusignEnv = docusignEnv.withCustomFields(customFieldsList);
        }
        if(envSetting.Notification__c == true){
            dfsle.Notifications notifySigner = new dfsle.Notifications(envSetting.Notification__c, integer.valueof(envSetting.Days_Before_First_Reminder__c), 
                                                                        integer.valueof(envSetting.Days_Between_Reminders__c), 
                                                                        envSetting.Expires__c, 
                                                                        integer.valueof(envSetting.Days_to_Expiration__c), 
                                                                        integer.valueof(envSetting.Days_before_Expiration__c), false);
            docusignEnv = docusignEnv.withNotifications(notifySigner);
        }

        // Send the envelope
        try{
            docusignEnv = dfsle.EnvelopeService.sendEnvelope(
                                                    docusignEnv, // The envelope to send
                                                    true); // True to send the envelope now
            // Docutype filed update
            Opportunity opp = [SELECT Id, Document_Type__c FROM Opportunity WHERE Id = :sObjectId WITH USER_MODE];
            opp.Document_Type__c = 'DocuSign';
            Database.update(opp, false, System.AccessLevel.USER_MODE);
            return 'success';
        }catch (Exception e){
            System.debug('error message '+e.getMessage());
            System.debug('error line no '+e.getLineNumber());
            EventBus.publish (new Docusign_Status__e (Status__c = 'Error', Message__c = e.getMessage(),Record_Id__c = sObjectId));
            return 'error';
            //Schedule_PermissionSet perExec = new Schedule_PermissionSet(sObjectId, UserInfo.getUserId(), 'subtract', 'CVA_Contract_Document','Docusign_Callout');
            //System.enqueueJob(perExec);
        }
        

    }

    public static GC_CVA_Docusign_Callout.ContactWrapper buildRecipient (string name, string email, string phone, string role, string type, integer routingOrder, 
                                                                    string emailsubject, string emailbody, boolean isTFA, string signingGroupName, integer signingGroupId, list<TabWrapper> tabs){
        GC_CVA_Docusign_Callout.ContactWrapper result = new GC_CVA_Docusign_Callout.ContactWrapper();
        if (name!= null && email!= null ){
            result.name = name;
            result.email = email;
        }        
        result.mobile = phone;
        result.role = role;
        result.Type = type;
        result.routingOrder = routingOrder;
        result.emailSubject = emailsubject;
        result.emailBody = emailbody;
        result.isTFA = isTFA;
        result.customTabs = tabs;
        result.signingGroupName = signingGroupName;
        result.signingGroupId =  signingGroupId;
        //result.tabname = tabname;
        
        
        return result;
    }
    public class ResponseWrapper{

    }
    public class ContactWrapper{
        public string name;
        public string email;
        public string mobile;
        public string role;
        public integer routingOrder;
        public integer signingGroupId;
        public string signingGroupName;
        public string type;
        public boolean isTFA;
        public string emailSubject;
        public string emailBody;
        public boolean required;
        public list<TabWrapper> customTabs;
    }

    public class TabWrapper{
        public string name;
        public string type;
        public integer xPos;
        public integer yPos;
        public integer height;
        public integer width;
        public integer pageNo;
        public boolean withAnchor;
        public string anchorName;
        public boolean required;
        public string paymentValue;
        public string paymentMethods;
        public string paymentGateway;
        public string paymentCurrency;
        public string conditionParent;
        public string conditionValue;
        public list<RadioWrapper> radios;
        public string tooltip;
        public string mergeFieldPath;
        @TestVisible
        private boolean dealerManagingInvoicing;
    }

    public class RadioWrapper{
        public integer order;
        public string anchor;
        public string value;
        public boolean selected;
        public boolean required;
    }

    public static String sendEnvelopefromFlow(Id sObjectId, string templateName){
        return sendEnvelopefromFlow(sObjectId, templateName, null);
    }

    public static String sendEnvelopefromFlow(Id sObjectId, string templateName, Id onBehalfOfId){
        system.debug('opp id = ' + sObjectId);
        GC_CVA_Utilities.GC_CVA_UserInfo isDealerInfo = GC_CVA_Utilities.getUserInfo();
        Set<String> dealerCodes = new Set<String>();
        String DealerFullName = UserInfo.getName();
        String dealerEmail = UserInfo.getUserEmail();
        if(onBehalfOfId != null){
            if(onBehalfOfId == UserInfo.getUserId()){
                onBehalfOfId = null;
            } else if(! isDealerInfo.isInternal){
                onBehalfOfId = null;
            } else {
                try{
                    User obh = [
                        SELECT Id, Name, Email, Account.Dealer_Code_del__c 
                        FROM User WHERE Id = :String.escapeSingleQuotes(onBehalfOfId) 
                            AND IsPortalEnabled = true AND AccountId != null AND Account.IsPartner = true 
                            AND Account.Dealer_Code_del__c != null
                        WITH USER_MODE
                    ];
                    Map<String, Set<String>> dealerCodeMap = GC_CVA_DealerCodeGroupController.getDealerCodeMap();
                    String dealerCode = obh.Account.Dealer_Code_del__c;
                    if(! dealerCodeMap.containsKey(dealerCode)){
                        onBehalfOfId = null;
                    } else {
                        onBehalfOfId = obh.Id;
                        dealerCodes = dealerCodeMap.get(dealerCode);
                        dealerCodes.add(dealerCode);
                        DealerFullName = obh.Name;
                        dealerEmail = obh.Email;
                    }
                } catch(Exception e){
                    onBehalfOfId = null;
                }
            }
        }
        Opportunity opp = [SELECT id, account.name, dealer__c, dealer__r.Name, CVA_Contact_First_Name__c, CVA_Contact_Last_Name__c, CVA_Contact_Email__c, CVA_Contact_Mobile__c, CVA_Contact_1_Signor__c,
                                    CVA_Contact_2_First_Name__c, CVA_Contact_2_Last_Name__c, CVA_Contact_2_Email__c, CVA_Contact_2_Phone__c, CVA_Contact_2_Signor__c, CVA_Dealer_Code__c, 
                                    CVA_Contact_3_First_Name__c, CVA_Contact_3_Last_Name__c, CVA_Contact_3_Email__c, CVA_Contact_3_Phone__c, CVA_Contact_3_Signor__c, Renewal_Batch_Status__c,
                                    Total_Purchase_Price__c, Renewal__c, currencyISOCode, CVA_Reference_Number_Auto__c, Customer_Docs__c, Dealer_Managing_Invoicing__c FROM Opportunity WHERE id =: sObjectId  WITH USER_MODE];
        list<Quote> quoteList = [select CVA_Serial_Number__c from Quote where OpportunityId =: sObjectId and CVA_Serial_Number__c != null and CVA_Serial_Number__c != '' WITH USER_MODE];
        list<GC_CVA_Docusign_Callout.ContactWrapper> recipientList = new list<GC_CVA_Docusign_Callout.ContactWrapper>();
        list<dfsle.customField> cfList = new list<dfsle.customField>();
        Docusign_Envelope__mdt env = [select Days_before_Expiration__c, Days_Before_First_Reminder__c, Days_Between_Reminders__c,
                                                Days_to_Expiration__c, Expires__c, Notification__c
                                                from Docusign_Envelope__mdt where DeveloperName=: templateName WITH USER_MODE];
        list<Docusign_Recipient__mdt> envRecipientList = [select Id, MasterLabel, Recipient_Email__c, Recipient_Phone__c, Recipient_Source__c, Role__c, Routing_Order__c, 
                                                            signingGroupId__c, Signing_Group_Name__c, Two_Factor_Authentication__c, Type__c from Docusign_Recipient__mdt
                                                            where Docusign_Envelope__r.DeveloperName =: templateName and active__c = true  WITH USER_MODE ];
        list<Docusign_Custom_Field__mdt> envCustomFieldList = [select MasterLabel, Type__c, Value__c from Docusign_Custom_Field__mdt 
                                                                where Docusign_Envelope__r.DeveloperName =: templateName  WITH USER_MODE];
        list<Docusign_Custom_Tab__mdt> envCustomTab = [select MasterLabel, Anchor_Name__c, Docusign_Recipient__c, Height__c, Page_Number__c, Type__c, Width__c, With_Anchor__c, 
                                                                X_Position__c, Y_Position__c, required__c, Payment_Methods__c, Payment_Gateway__c,
                                                                Condition_Parent__c, Condition_Value__c, radio_buttons__c, Tool_Tip__c, Merge_Field_Path__c
                                                            from Docusign_Custom_Tab__mdt where Docusign_Recipient__r.Docusign_Envelope__r.DeveloperName =: templateName  WITH USER_MODE];
        map<id, list<Docusign_Custom_Tab__mdt>> ctMap = new map<id, list<Docusign_Custom_Tab__mdt>>();
        List<GC_CVA_QuoteModels.Recipient> copiedRecipients = GC_CVA_QuoteUtility.getDocusignRecipients(sObjectId);
        Opportunity oppToUpdate = new Opportunity();
        oppToUpdate.Id = opp.Id;
        GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave();
        for (Docusign_Recipient__mdt r: envRecipientList){
            list<Docusign_Custom_Tab__mdt> cList = new list<Docusign_Custom_Tab__mdt>();
            for (Docusign_Custom_Tab__mdt c: envCustomTab){
                if (c.Docusign_Recipient__c == r.Id){
                    cList.add(c);
                }
            }
            ctMap.put(r.Id, cList);
        }

        /* start building maps for auto-doc packaging */
        Map<String, GC_CVA_Docusign_Document__mdt> contractDocMap = new Map<String, GC_CVA_Docusign_Document__mdt>();
        Map<String, CustomerDoc> customerDocs = new Map<String, CustomerDoc>();
        List<String> customerDocsSorted = new List<String>();
        Map<String, String> recordIdToLetterCodeMap = new Map<String, String>();
        Map<String, Integer> includedTabs = new Map<String, Integer>();
        for(GC_CVA_Docusign_Document__mdt doc : GC_CVA_Docusign_Document__mdt.getAll().values()){
            if(doc.Active__c==true){
                contractDocMap.put(doc.Letter_Code__c, doc);
                recordIdToLetterCodeMap.put(doc.Id, doc.Letter_Code__c);
                if(doc.Required__c==true){
                    customerDocs.put(doc.Letter_Code__c, new CustomerDoc(doc));
                }
            }
        }
        if(opp.Customer_Docs__c!=null){
            for(String custDoc : opp.Customer_Docs__c.split(';')){
                custDoc = custDoc.trim();
                if(String.isNotBlank(custDoc) && contractDocMap.containsKey(custDoc)){
                    customerDocs.put(custDoc, new CustomerDoc(contractDocMap.get(custDoc)));
                }
            }
        }
        customerDocsSorted.add('ALL');
        Integer offset = 0;
        List<CustomerDoc> docs = customerDocs.values();
        docs.sort();
        for(CustomerDoc doc : docs){
            doc.offset = offset;
            customerDocsSorted.add(doc.letterCode);
            customerDocs.put(doc.letterCode, doc);
            offset += doc.pages;
        }
        for(GC_CVA_Docusign_Tab__mdt tab : GC_CVA_Docusign_Tab__mdt.getAll().values()){
            String letterCode;
            if(tab.Always_Included__c){
                letterCode = 'ALL';
            } else {
                letterCode = recordIdToLetterCodeMap.get(tab.GC_CVA_Docusign_Document__c);
            }
            Boolean includeTab = String.isNotBlank(letterCode) && customerDocsSorted.contains(letterCode);
            if(includeTab){
                Integer pageNo;
                if(tab.Page_Number__c!=null){
                    pageNo = Integer.valueOf(tab.Page_Number__c);
                    offset = (customerDocs.get(letterCode)!=null) ? customerDocs.get(letterCode).offset : null;
                    if(offset!=null){
                        pageNo += offset; 
                    }
                }
                includedTabs.put(tab.Docusign_Custom_Tab__c, pageNo);
            }
        }
        /* end building maps for auto-doc packaging */

        list<string> dealerName = new list<string>{opp.dealer__r.Name};
        list<string> referenceNumber = new list<string>{opp.CVA_Reference_Number_Auto__c};
        string subject = String.format(system.label.CVA_Contract_Letter_Email_Subject, dealerName);
        string ccsubject = String.format(system.label.GC_CVA_Contract_Letter_Email_CC_d_Recipeint_Subject, dealerName);
        string body = String.format(system.label.CVA_Contract_Letter_Email_Body, referenceNumber);     
        
       
        system.debug('body 348 = ' + body);
        // if (quoteList.size() > 0){
        //     subject = subject + ' - ' + quoteList[0].CVA_Serial_Number__c;
        // }
        if (opp.Renewal__c && opp.Renewal_Batch_Status__c != null){
            //subject = system.label.CVA_Contract_Letter_Email_Subject_Alt;
            subject = System.Label.CVA_Contract_Letter_Email_Subject_Renewal;
            ccsubject = System.Label.GC_CVA_Contract_Letter_Email_CC_d_Recipeint_Subject_Renewal;
            body = String.format(System.Label.CVA_Contract_Letter_Email_Body_Alt, referenceNumber);
            system.debug('body 357 = ' + body);
            if (quoteList.size() > 0){
                subject = subject + ' - ' + quoteList[0].CVA_Serial_Number__c;
                ccsubject = ccsubject + ' - ' + quoteList[0].CVA_Serial_Number__c;
            }
        } else if (opp.Total_Purchase_Price__c > 0 ){
            //subject = system.label.CVA_Contract_Letter_Email_Subject_Alt;
            body = String.format(System.Label.CVA_Contract_Letter_Email_Body_Alt, referenceNumber);
            system.debug('body 365 = ' + body);
        }
        //condition to check if opp is auto renewal
        if(opp.Renewal__c && opp.Renewal_Batch_Status__c != null){
            List<string> emailContent= getCVAQuoteEmailContent(sObjectId);
            subject = emailContent[0];
            body =emailContent[1];
        }
        try{
            for (Docusign_Recipient__mdt r: envRecipientList){
            if (r.Recipient_Source__c != 'Dealer' || (r.Recipient_Source__c == 'Dealer' && ((isDealerInfo.isDealer || (onBehalfOfId!=null && opp.CVA_Dealer_Code__c != null && dealerCodes.contains(opp.CVA_Dealer_Code__c)))) && opp.dealer__c != null)){
                string recipientName = null;
                string recipientEmail = null; 
                string recipientPhone = null;
                integer signingGroupId = null;
                string signingGroupName = null;
                integer routingOrder = integer.valueof(r.Routing_Order__c);
                string role = r.Role__c;
                string type = r.Type__c;
                boolean twoFA = r.Two_Factor_Authentication__c;
                boolean istab = false;
                string tabname = null;
                boolean required = false;
                if (r.Recipient_Source__c =='Customer')
                {
                    if(opp.CVA_Contact_1_Signor__c == true) {
                        recipientName = opp.CVA_Contact_First_Name__c + ' ' + opp.CVA_Contact_Last_Name__c;
                        recipientEmail = opp.CVA_Contact_Email__c;
                        recipientPhone = opp.CVA_Contact_Mobile__c;
                    } else if(opp.CVA_Contact_2_Signor__c == true) {
                        recipientName = opp.CVA_Contact_2_First_Name__c + ' ' + opp.CVA_Contact_2_Last_Name__c;
                        recipientEmail = opp.CVA_Contact_2_Email__c;
                        recipientPhone = opp.CVA_Contact_2_Phone__c;
                    } else if(opp.CVA_Contact_3_Signor__c == true) {
                        recipientName = opp.CVA_Contact_3_First_Name__c + ' ' + opp.CVA_Contact_3_Last_Name__c;
                        recipientEmail = opp.CVA_Contact_3_Email__c;
                        recipientPhone = opp.CVA_Contact_3_Phone__c;
                    } else {
                        recipientName = opp.CVA_Contact_First_Name__c + ' ' + opp.CVA_Contact_Last_Name__c;
                        recipientEmail = opp.CVA_Contact_Email__c;
                        recipientPhone = opp.CVA_Contact_Mobile__c;
                    }
                }else if (r.Recipient_Source__c =='Static'){
                    recipientName = r.MasterLabel;
                    recipientEmail = r.Recipient_Email__c;
                    recipientPhone = r.Recipient_Phone__c;
                }else if(r.Recipient_Source__c == 'Signing Group'){
                    signingGroupId = integer.valueof(r.signingGroupId__c);
                    signingGroupName = r.Signing_Group_Name__c;
                }else if (r.Recipient_Source__c == 'Dealer'){
                    recipientName = DealerFullName;
                    recipientEmail = dealerEmail;
                }
                list<TabWrapper> tabList = new list<TabWrapper>();
                if (ctMap.get(r.Id)!= null){
                    list<Docusign_Custom_Tab__mdt> ctList =ctMap.get(r.Id);
                    
                    for (Docusign_Custom_Tab__mdt c: ctList){
                        if(String.isBlank(opp.Renewal_Batch_Status__c) && !includedTabs.containsKey(c.Id)){ // tab isn't included in the doc package (only checked if it is not an auto renewal)
                            continue;
                        }
                        if ((opp.Total_Purchase_Price__c == 0 || opp.Dealer_Managing_Invoicing__c == true) && c.MasterLabel.contains('payment')){ // payment form not present for 0-dollar CVAs
                            continue;
                        }
                        Integer pageNo = includedTabs.get(c.Id);
                        if(pageNo==null && c.Page_Number__c!=null){
                            pageNo = Integer.valueOf(c.Page_Number__c);
                        }
                        TabWrapper tab =  new TabWrapper();
                        tab.name = c.MasterLabel;
                        tab.type = c.Type__c;
                        tab.xPos = Integer.valueof(c.X_Position__c);
                        tab.yPos = Integer.valueof(c.Y_Position__c);
                        tab.height = Integer.valueof(c.Height__c);
                        tab.width = Integer.valueof(c.Width__c);
                        tab.pageNo = pageNo;
                        tab.withAnchor = c.With_Anchor__c;
                        tab.anchorName = c.Anchor_Name__c;
                        tab.required = c.required__c;
                        tab.paymentValue = string.valueof(opp.Total_Purchase_Price__c);
                        tab.paymentMethods = c.Payment_Methods__c;
                        tab.paymentGateway = c.Payment_Gateway__c;
                        tab.paymentCurrency = opp.currencyISOCode;
                        tab.conditionParent = c.Condition_Parent__c;
                        tab.conditionValue = c.Condition_Value__c;
                        tab.tooltip = c.Tool_Tip__c;
                        tab.mergeFieldPath = c.Merge_Field_Path__c;
                        tab.dealerManagingInvoicing = opp.Dealer_Managing_Invoicing__c;
                        if(c.Type__c == 'Radio'){
                            tab.radios = new list<RadioWrapper>();
                            list<string> tempList = c.radio_buttons__c.split(';');
                            for (string s: tempList){
                                list<string> valuelist = s.split(',');
                                RadioWrapper radio = new RadioWrapper();
                                radio.order = integer.valueof(valuelist[0]);
                                radio.anchor = valuelist[1];                                
                                radio.value = valuelist[2];
                                if (valuelist[3] == 'true'){
                                    radio.selected = true;
                                }else{
                                    radio.selected = false;
                                }
                                if (valuelist[4] == 'true'){
                                    radio.required = true;
                                }else{
                                    radio.required = false;
                                }
                                tab.radios.add(radio);
                            }
                        }
                        tabList.add(tab);
                    }
                    
                }
                
                //if (r.withTab__c == true){
                //    istab = true;
                //    tabname = r.Tab_Name__c;
                //}
                if(r.Recipient_Source__c == 'Copied Recipients From Opportunity'){
                    if(copiedRecipients!=null && !copiedRecipients.isEmpty()){
                        for(GC_CVA_QuoteModels.Recipient copiedRecipient : copiedRecipients){
                            if(String.isNotBlank(copiedRecipient.name) && String.isNotBlank(copiedRecipient.email)){
                                GC_CVA_Docusign_Callout.ContactWrapper recipient = GC_CVA_Docusign_Callout.buildRecipient(copiedRecipient.name, copiedRecipient.email, null, role, type, routingOrder, 
                                ccsubject,body,twoFA, signingGroupName, signingGroupId, tabList);
                                system.debug('recipient = ' + recipient);
                                recipientList.add(recipient);
                            }
                        }
                    }
                } else {
                    GC_CVA_Docusign_Callout.ContactWrapper recipient = GC_CVA_Docusign_Callout.buildRecipient(recipientName, recipientEmail, recipientPhone, role, type, routingOrder, 
                    subject,body,twoFA, signingGroupName, signingGroupId, tabList);
                    system.debug('recipient = ' + recipient);
                    recipientList.add(recipient);
                }
            }
            
        }
        for (Docusign_Custom_Field__mdt c: envCustomFieldList){
            string type = c.Type__c;
            string cfName = c.MasterLabel;
            string value = c.Value__c;
            dfsle.customField cf = new dfsle.CustomField(type, cfName, value, null, true, false);
            
            cfList.add(cf);
        }
        String docId = GC_CVA_ContractDocumentsController.getDocumentData(sObjectId).ContentDocumentId;
        system.debug ('doc id = ' + docId);
        
            string result = GC_CVA_Docusign_Callout.sendEnvelope(sObjectId,recipientList,docId, cfList, env);
            if (result == 'success'){
                EventBus.publish (new Docusign_Status__e (Status__c = 'Success', Message__c = Label.GC_CVA_Docusign_Success,Record_Id__c = sObjectId));
                if(String.isNotBlank(opp.Renewal_Batch_Status__c)) {
                    oppToUpdate.Renewal_Batch_Status__c = 'Batch Complete';
                    oppToUpdate.Renewal_Integration_Error__c = '';
                    oppToUpdate.StageName = 'Docs in the Field';
                    ssv.doUpdate(oppToUpdate);

                }
            } else if(String.isNotBlank(opp.Renewal_Batch_Status__c)) {
                oppToUpdate.Renewal_Batch_Status__c = 'DocuSign Failed';
                oppToUpdate.Renewal_Integration_Error__c = 'Docusign callout failed';
                ssv.doUpdate(oppToUpdate);

            }

            if(!Test.isRunningTest() && String.isEmpty(opp.Renewal_Batch_Status__c) && onBehalfOfId == null){
                Schedule_PermissionSet perExec = new Schedule_PermissionSet(opp.Id, UserInfo.getUserId(), 'subtract', 'CVA_Contract_Document','Docusign_Callout');
                System.enqueueJob(perExec);
            }
            return result;
        }catch (Exception e){
            if(!Test.isRunningTest() && String.isEmpty(opp.Renewal_Batch_Status__c) && onBehalfOfId == null){
                Schedule_PermissionSet perExec = new Schedule_PermissionSet(opp.Id, UserInfo.getUserId(), 'subtract', 'CVA_Contract_Document','Docusign_Callout');
                System.enqueueJob(perExec);
            }
            System.debug('error message '+e.getMessage());
            System.debug('error line no '+e.getLineNumber());
            EventBus.publish (new Docusign_Status__e (Status__c = 'Error', Message__c = Label.GC_CVA_Docusign_Error,Record_Id__c = sObjectId));
            if(String.isNotEmpty(opp.Renewal_Batch_Status__c)){
                oppToUpdate.Renewal_Batch_Status__c = 'DocuSign Failed';
                oppToUpdate.Renewal_Integration_Error__c = e.getMessage();
                ssv.doUpdate(oppToUpdate);
            }
            return 'error';
        }
        
    }

    private inherited sharing class CustomerDoc implements Comparable{
        public String letterCode{get;set;}
        public Integer pages{get;set;}
        public Integer offset{get;set;}
        public Integer sortOrder{get;set;}

        public CustomerDoc(GC_CVA_Docusign_Document__mdt record){
            this.letterCode = record.Letter_Code__c;
            this.pages = Integer.valueOf(record.Pages__c);
            this.sortOrder = Integer.valueOf(record.Sort__c);
        }
        
        public Integer compareTo(Object compareTo) {
            CustomerDoc compareToDetail = (CustomerDoc)compareTo;
            Integer returnValue = 0;
            if(sortOrder > compareToDetail.sortOrder){
                returnValue = 1;
            } else if(sortOrder < compareToDetail.sortOrder){
                returnValue = -1;
            }
            return returnValue;     
        }
    }
    
    
    public static list<String> getCVAQuoteEmailContent(Id oppId) {
        // Validate input
        if (oppId == null) {
            throw new IllegalArgumentException('Opportunity ID cannot be null.');
        }
        
        // Query CVA_Quote_Offer__c and related records
        CVA_Quote_Offer__c cvaQuote = [
            SELECT CVA_Customer_Cost__c, CVA_Customer_Sales_Tax__c, CVA_Value__c, PM_Description__c, Quote__c, Term__c,
            Quote__r.OpportunityId,
            Quote__r.Opportunity.Account.Name,
           // Quote__r.Opportunity.Account.Email__c,
            Quote__r.Opportunity.Contract_Number__r.Name,
            Quote__r.Opportunity.Model__c,
            Quote__r.Opportunity.Serial_Number__c,
            Quote__r.Opportunity.Remaining_Intervals__c
            FROM CVA_Quote_Offer__c
            WHERE Quote__r.OpportunityId = :oppId with user_mode LIMIT 1 ];
        
        /* Validate fetched data
        if (cvaQuote == null || cvaQuote.Quote__r.Opportunity.Account.Email__c == null) {
            throw new IllegalArgumentException('CVA Quote Offer or related Account Email not found.');
        } */
        
        // Prepare data for email
        String accountName = cvaQuote.Quote__r.Opportunity.Account.Name;
        String model = cvaQuote.Quote__r.Opportunity.Model__c;
        String contractNumber = cvaQuote.Quote__r.Opportunity.Contract_Number__r.Name;
        String serialNumber = cvaQuote.Quote__r.Opportunity.Serial_Number__c;
        Decimal dcvaCost = cvaQuote.CVA_Value__c;
        Decimal dsalesTax = cvaQuote.CVA_Customer_Sales_Tax__c;
        Decimal dtotalAmount = (dcvaCost != null ? dcvaCost : 0)  + (dsalesTax != null ? dsalesTax : 0);
        Decimal remainingIntervals = cvaQuote.Quote__r.Opportunity.Remaining_Intervals__c;
        String cvaCost = String.valueOf(dcvaCost);
        String salesTax = String.valueOf(dsalesTax);
        String totalAmount = String.valueOf(dtotalAmount);
        // Determine closing paragraph
        String closingParagraph;
        if (remainingIntervals > 0) {
            closingParagraph = System.Label.CVA_Contract_Letter_Email_Body_Closing_45_Days;
        } else {
            closingParagraph = System.Label.CVA_Contract_Letter_Email_Body_Closing_Final_Kit;
        }
        
        // Prepare email body using labels and dynamic values
        List<String> emailFields = new List<String>{
                model + '/' + serialNumber,           // Model/Serial Number
                '2 Years/1000 Hours/' + cvaQuote.PM_Description__c,      // Term 
                '$' + String.valueOf(cvaCost.replaceAll('(\\d)(?=(\\d{3})+\\.)', '$1,')),                 // Customer Cost
                '$' + String.valueOf(salesTax.replaceAll('(\\d)(?=(\\d{3})+\\.)', '$1,')),                // Sales Tax
                '$' + String.valueOf(totalAmount.replaceAll('(\\d)(?=(\\d{3})+\\.)', '$1,')),             // Total Amount Due
                closingParagraph                               // Conditional Closing Paragraph
                };
                    
                    String subject = System.Label.CVA_Contract_Letter_Email_Subject_AutoRenew;
        String body = String.format(System.Label.CVA_Contract_Letter_Email_Body_FORMATTED, emailFields);
        list<string> emailContent = new List<string>();
        emailContent.add(subject);
        emailContent.add(body);
        return emailContent;

    }
}