public with sharing class TA_MQA_SendQuoteEmailHandler {
    public static EmailSendResponse SendEmail(Opportunity opp,TA_Cls_Web_EmailQuote.sendemailWrapper wrapper)
    {
        try{
            system.debug('>>>>>>>>>> inside TA_MQA_SendQuoteEmailHandler.SendEmail => wrapper  = ' + wrapper);
            String subject = GetEmailSubject(opp);
            String userName = UserInfo.getName();
            User activeUser = [Select Email,Phone From User where Username = : UserInfo.getUserName() limit 1];
            String userEmail = activeUser.Email;
            String userPhone ='';
            if(activeUser.Phone != null )
                userPhone= activeUser.Phone;
            
            String body ='';
            Map<String, String> bodyValue =  GetEmailBody(opp,wrapper.quoteLanguage);
            String signature ='';
            if(bodyValue!=null && bodyValue.containsKey('showSignature'))
            {
                String value = bodyValue.get('showSignature');
                if(value == 'true')
                {
                    signature =  '<br/>'+userName +'<br/>'+userPhone;  
                }
            }
            body = 
                bodyValue.get('EmailHeader')
                +'<br/>'+
                bodyValue.get('EmailNote')
                +'<br/>'+
                signature
                +'<br/>'+
                bodyValue.get('AddressInEmail');
            
            // Creating the CSV file
            MQA_QApp_QuoteLetter qlObj = new MQA_QApp_QuoteLetter();
            //String finalstr ='';// qlObj.generatePDF(opp.Id+'',wrapper.quoteLanguage);
            TA_MQA_SendQuoteEmailHandler.EmailSendResponse finalStr;
            if(!Test.isRunningTest())
            {
            	finalStr = qlObj.generatePDF(opp.Id+'',wrapper.quoteLanguage,wrapper.PrimaryEmail);                
            }
			else
            {
                finalStr = new TA_MQA_SendQuoteEmailHandler.EmailSendResponse(false,'');
            }
            system.debug('##### Message #####'+finalStr.message);            
            String attName = 'QuoteLetter.pdf'; 	
            
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage(); 
            Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
            
            efa.setFileName(System.label.TA_Filename+'.pdf');
            email.setSubject( subject ); 
            //Added to add CCAddress Userstory15512
            List<String>  ccAddresses = new List<String>();
            List<String>  bccAddresses = new List<String>();
            bccAddresses.add(userinfo.getUserEmail());
            String portalCountry = GC_Utility.currentUserCountry;
            List<TA_QuoteSetting__c>    quoteSettingList = TA_Cls_GenericUtility.getQuoteSettingsByCountry(portalCountry);
            if(!quoteSettingList.isEmpty()){                
                for(TA_QuoteSetting__c qtstng : quoteSettingList){
                    if(qtstng.database_field__c == 'EmailRecipients'){
                        ccAddresses.addAll(qtstng.Choices__c.split(','));
                    }
                }
            }
			//Add 'From Address' as a CAT domain, this will avoid sending emails from the external email domain
			OrgWideEmailAddress[] owea = [select Id from OrgWideEmailAddress where Address = 'fpdnoreply@cat.com'];
            if ( owea.size() > 0 ) {
                email.setOrgWideEmailAddressId(owea.get(0).Id); //set orgwide
            } 
            email.setReplyTo('fpdnoreply@cat.com'); //set replyto

            String [] toAddresses = new String[] {wrapper.PrimaryEmail};
                if(!String.isEmpty(wrapper.AdditionalEmail1)){
                    toAddresses.add(wrapper.AdditionalEmail1);
                }
            if(!String.isEmpty(wrapper.AdditionalEmail2)){
                toAddresses.add(wrapper.AdditionalEmail2);
            }
            if(!String.isEmpty(wrapper.AdditionalEmail3)){
                toAddresses.add(wrapper.AdditionalEmail3);
            }
            email.setCCAddresses(ccAddresses); //Userstory15512
            email.setBCCAddresses(bccAddresses);
            email.setToAddresses(toAddresses);
            email.setHtmlBody( body );
            system.debug('>>>>>>>>>> inside TA_MQA_SendQuoteEmailHandler.SendEmail => To Addresses = ' + email.getToAddresses());
            if(finalStr.success)
            {
                efa.setBody(EncodingUtil.base64Decode((finalstr.message)));
                email.setFileAttachments(new Messaging.EmailFileAttachment[] {efa});
                Messaging.SendEmailResult [] r = 
                    Messaging.sendEmail(new Messaging.SingleEmailMessage[] {email});   
            }
            else 
            {
                if(finalstr.message ==null || finalstr.message == '')
                    return new EmailSendResponse(false,'PDF Generation Failure' );    
                else 
                    return new EmailSendResponse(false,finalstr.message);
            }
        }
        catch(Exception ex)
        {
            System.debug('>>>>>>>>>> inside TA_MQA_SendQuoteEmailHandler.SendEmail => Exception occurred while sending the email = ' + ex.getMessage());
            return new EmailSendResponse(false,'An exception occurred: ' + ex.getMessage());
        }
        return new EmailSendResponse(true,System.label.TA_MQA_Email_sent_successfully);
    }
    
    public static String GetEmailSubject(Opportunity opp){
        //Cat Financial Quote: <Model Year> <Equipment Model> for <Business Name>
        String subject = System.Label.TA_MQA_Cat_Financial_Quote_Subject;
        try {
            OpportunityLineItem lineItem = [SELECT year__c, Model__c , opportunity.account.name
                                            FROM OpportunityLineItem 
                                            WHERE OpportunityId = :opp.Id LIMIT 1];
            subject = subject.replace('<Model Year>', lineItem.Year__c != null?lineItem.Year__c:'');
            subject = subject.replace('<Equipment Model>', lineItem.Model__c != null ? lineItem.Model__c : '');
            subject = subject.replace('<Business Name>', lineItem.opportunity.account.name != null ? lineItem.opportunity.account.name : '');
            return subject;
        }
        Catch(Exception ex)
        {
            System.debug('>>>>>> error occurred:' + ex.getMessage());
            return ex.getMessage();
        }
    }
    
    
    public static  Map<String, String> GetEmailBody(Opportunity opp,String quoteLanguage){
        Map<String, String> QuoteSettingsMap = new Map<String, String>();
        Set<String> fldList = new Set<String>();
        Boolean showSignature = false;
        Set<String> qtStngsId = new Set<String>();
        Map<String, String> mapDBLabels = new Map<String, String>();
        mapDBLabels.put('EmailHeader','');
        mapDBLabels.put('EmailNote','');
        mapDBLabels.put('AddressInEmail','');
        mapDBLabels.put('showSignature','false');
        Opportunity oppty = [Select Id, Account.Account_Country__c, Account.Customer_contact_Name__c,
                             Account.Phone, Account.Contact_Email__c,Quote_Letter_Language__c,Quote_Recipient__c 
                             From Opportunity Where Id =: opp.Id];
        fldList = mapDBLabels.keyset();
        //US13345 by Udhay.
        String portalCountry = GC_Utility.currentUserCountry;
        List<TA_QuoteSetting__c>    quoteSettingList = TA_Cls_GenericUtility.getQuoteSettingsByCountry(portalCountry);
        if(!quoteSettingList.isEmpty()){                
            for(TA_QuoteSetting__c qtstng : quoteSettingList){
                if(qtstng.database_field__c == 'AddressInEmail'){
                    showSignature = qtstng.Show_Signature_Block__c;
                    mapDBLabels.put('showSignature',showSignature+'');
                }
                if(fldList.contains(qtstng.database_field__c) && qtstng.Show_in_Quote_Letter__c == true && 
                   (qtstng.EMailDescription__c != null && qtstng.EMailDescription__c != '')){
                       if(qtstng.database_field__c == 'EmailHeader' && qtstng.EMailDescription__c.contains('{{Valued_Customer}}') && oppty.Quote_Recipient__c != null){
                           qtstng.EMailDescription__c = qtstng.EMailDescription__c.replace('{{Valued_Customer}}',oppty.Quote_Recipient__c);
                       }else{
                           qtstng.EMailDescription__c = qtstng.EMailDescription__c.replace('{{Valued_Customer}}','Valued Customer'); 
                       }
                       mapDBLabels.put(qtstng.database_field__c,qtstng.EMailDescription__c); 
                       qtStngsId.add(qtstng.id);
                   }           
            }  
            Map<String,String> languagesMap = new Map<String,String>();
            languagesMap.put('en_US','English');
            if(quoteLanguage == null || quoteLanguage == '')
                quoteLanguage  ='en_US';
            TA_LanguageCode__c code = TA_LanguageCode__c.getInstance(quoteLanguage );  
            String lgCode = code.Language__c;
            languagesMap.put(quoteLanguage ,lgCode );         
            for(TA_QuoteTranslation__c  tr:[SELECT EmailTransilation__c,QuoteSetting__c,QuoteSetting__r.Database_Field__c,   Language__c
                                            from TA_QuoteTranslation__c WHERE QuoteSetting__c IN:qtStngsId] ){
                                                for(String s: mapDBLabels.keyset()){                              
                                                    if(languagesMap.get(quoteLanguage) <> null){
                                                        if(s == tr.QuoteSetting__r.Database_Field__c && tr.Language__c == languagesMap.get(quoteLanguage)){
                                                            mapDBLabels.put(s,tr.EmailTransilation__c);  
                                                            
                                                        }  
                                                    }                                   
                                                }
                                            } 
            system.debug('----mapDBLabels2---'+mapDBLabels);
        }
        return mapDBLabels;
    }
    
    
    //WRAPPER CLASS TO HANDLE THE RESPONSE TO MOBILE APPLICATION
    public class EmailSendResponse{
        public EmailSendResponse(Boolean successFlag, String theMessage){
            success=successFlag;
            message=theMessage;
        }
        
      
        public Boolean success;
        public String message;    
    }
    
}