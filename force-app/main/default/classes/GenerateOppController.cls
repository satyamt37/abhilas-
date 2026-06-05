//OppController class
public with sharing class GenerateOppController {
    
    Private static final String CLASS_NAME ='GenerateOppController';
    
    /* Method returns list of letter type options*/
    @Auraenabled
    public static LetterTypeReturnWrapper getLetterTypes(string OppId){
        LetterTypeReturnWrapper result = new LetterTypeReturnWrapper();
        try{
            Id objId = String.escapeSingleQuotes(OppId);
            list<sobject> oppRec = AccessControllUtil.AccessCheck(objId);
            if (oppRec.size() == 0){
                throw new AuraHandledException('Access denied'); 
            }   
            string objectName = objId.getSObjectType().getDescribe().getName();
            result.objType = objectName;
            /*Opportunity oppType = new Opportunity();
            if (ObjectName == 'Opportunity'){
            oppType = [select id, RecordType.Name from Opportunity where Id =: OppId];
            }else{
            oppType = [select id, Opportunity__c, Opportunity__r.RecordType.Name from Online_Credit_Application__c where id=: OppId];
            }*/
            List<GC_Utility.PicklistOption> CVAletterTypes = new List<GC_Utility.PicklistOption>();
            List<GC_Utility.PicklistOption> OCAletterTypes = new List<GC_Utility.PicklistOption>();
            Schema.DescribeFieldResult fieldResult = Opportunity_Letter__c.Letter_Type__c.getDescribe();
            List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
            for(Schema.PicklistEntry p : ple)
            {
                if (p.getValue().startswith('CVA'))
                {
                    CVAletterTypes.add(new GC_Utility.PicklistOption(p.getValue(), p.getLabel()));
                }else{
                    OCAletterTypes.add(new GC_Utility.PicklistOption(p.getValue(), p.getLabel()));
                }
            }
            if (objectName == 'Opportunity'){
                result.letterTypeList = CVAletterTypes;
            }else{
                result.letterTypeList = OCAletterTypes;
            }
        }catch(exception e){
            throw new AuraHandledException('Error on method getLetterTypes');
        }
        return result;
    }
    
    public class LetterTypeReturnWrapper {
        @Auraenabled public list<GC_Utility.PicklistOption> letterTypeList {get; set;}
        @Auraenabled public string objType {get; set;}
    }
    
    @Auraenabled
    public static List<OppLetterVO> getLetterList(string OppId)
    {
        List<OppLetterVO> result = new List<OppLetterVO>();
        try{
            OppId = String.escapeSingleQuotes(OppId);
            list<sobject> oppRec = AccessControllUtil.AccessCheck(OppId);
            if (oppRec.size() == 0){
                
                throw new AuraHandledException('Access denied'); 
            }   
           
            //Opportunity opp = [select id from Opportunity where id =: OppId];        
            //list<ContentDistribution> contentList = [select Id, DistributionPublicUrl from ContentDistribution 
            //                                         where Id IN: (select ID from ContentDocumentLinks where LinkedEntityId =: opp.id)];
            //System.Debug('Opp Id:' + OppId);
            
            List<ContentDocumentLink> letterList = [select Id, ContentDocumentId, ContentDocument.LatestPublishedVersion.Title,
                                                    ContentDocument.LatestPublishedVersion.Id, ContentDocument.CreatedDate
                                                    from ContentDocumentLink 
                                                    where LinkedEntityId =: oppRec[0].Id WITH USER_MODE
                                                    order by ContentDocument.CreatedDate desc] ; 
            
            map<Id, ContentDistribution> contentMap = new map<Id, ContentDistribution>();
            list<Id> CdIdList = new list<Id>();
            for (ContentDocumentLink cd: letterList){
                cdIdList.add(cd.ContentDocumentId);
            }
            list<ContentDistribution> contentList = [select Id, ContentDocumentId, DistributionPublicUrl from ContentDistribution where ContentDocumentId IN: cdIdList with user_mode];
                            
                 for (ContentDistribution cDis: contentList){
                contentMap.Put(cDis.ContentDocumentId, cDis);
            }
            
            if(!letterList.isEmpty()){
                //string attLink = Admin_Setting__c.getInstance('Att URL').text_value__c;
                for(ContentDocumentLink cl:letterList)
                {
                    if(contentMap.containskey(cl.ContentDocumentId)){
                         System.Debug('Letter List:94 ' + cl);
                    OppLetterVO vo = new OppLetterVO();
                    vo.attId = cl.id;
                        system.debug('content document link'+contentMap.get(cl.ContentDocumentId));
                    vo.link = contentMap.get(cl.ContentDocumentId).DistributionPublicUrl;
                    vo.name = cl.ContentDocument.LatestPublishedVersion.Title;
                    vo.createdDate = cl.ContentDocument.CreatedDate;
                    result.add(vo);
                    }
                }
            }
        }catch(exception e){
System.debug('Exception trace-'+e.getStackTraceString());
         //   system.debug('error stack trace'+e.getstackTrace)
            throw new AuraHandledException('Error on method getLetterTypes');

        }
        return result;
    }
    
    @Auraenabled
    public static RefClassResponseWrapper getRefClass(string selectedLetterType, string OppId ){
        RefClassResponseWrapper response = new RefClassResponseWrapper(); 
        try{
            OppId = String.escapeSingleQuotes(OppId);
            list<sobject> oppRec = AccessControllUtil.AccessCheck(OppId);
            if (oppRec.size() == 0){
                throw new AuraHandledException('Access denied'); 
            }
            response.isSUccess = true;
            System.Debug('Letter =' + selectedLetterType);
            SB_Ref_Table__c refClass = [select Name, Class__c, Letter_Code__c, Country_Code__c, Company_Code__c, 
                                        Letter_Description__c, Manual_Fields__c
                                        from SB_Ref_Table__c 
                                        where Name =: selectedLetterType with user_mode limit 1];
            //response.refClass = refClass;//undo
            //System.Debug('RefClass' + refClass);
            if (refClass.class__c == '7')
            {
                //System.Debug('beforequryquotes');  
                //response.QuotesList = queryQuotesandQLIs(OppId).QuotesList;
                //response.QLIList = queryQuotesandQLIs(OppId).QLIList;               
                // System.Debug('afterquryquotes');
                // System.Debug('response.QuotesList=' + response.QuotesList);
                System.Debug('response.QLIList' + response.QLIList);
                response.QuotesList = queryQuotes(OppId);//undo
                //response.QLIList = queryQLIs(Qid);
                /***       //response.QLIList = queryQLIs(OppId , Qid);
                if(response.QuotesList.isEmpty()){
                response.isSUccess = false;
                response.message = 'Missing Quotes';//Use label
                return response;
                }       ***/         
            }
            response.refClass = refClass;//delete
            System.Debug('response.refClass='+ response.refClass);
        }
        catch(exception e){
            response.isSUccess = false;
            response.message = e.getMessage();			
        }
        return response;
    }
    
    @TestVisible
    private static List<QuoteWrapper>  queryQuotes(string OppId){
        RefClassResponseWrapper response = new RefClassResponseWrapper();
        response.isSUccess = true;
        List<QuoteWrapper> qwList = new List<QuoteWrapper>();
        list<Quote> allQuotes = [select Id, Name from Quote where OpportunityId =: OppId  with user_mode ];
        for (Quote qt: allQuotes)
        {
            QuoteWrapper qw = new QuoteWrapper(qt);
            qwList.add(qw);
            /*** for(QuoteLineItem qli: qt.QuoteLineItems)
            {	
            QLIWrapper qlw = new QLIWrapper(qli);
            QLIwlist.add(qlw);
            // response.message = 'super';
            
            } ***/    
        }	
                    /***   {                             
            //allQuotes.add(q);
            //  QuoteWrapper qw = new QuoteWrapper(q);
            //  qwList.add(qw);
            //   QLIWrapper qliw = new QLIWrapper(q.QuoteLineItems);
            
            // } 
            response.QuotesList = qwList;
            response.QLIList = QLIwlist;//undo ***/
        return qwList ; 
        // return response;           
    }
    
    @Auraenabled
    public static RefClassResponseWrapper queryQLIs(string QuId){
        RefClassResponseWrapper response = new RefClassResponseWrapper();
        try{
            response.isSuccess = true;
            List<QLIWrapper> qltwList = new List<QLIWrapper>();
            list<QuoteLineItem> allQLIs = queryQriData(QuId);//[select Id , LineNumber from QuoteLineItem where QuoteId =: QuId];
            for(QuoteLineItem qlim: allQLIs)
            {	
                System.debug('qlim=' +qlim);
                QLIWrapper qltw = new QLIWrapper(qlim);
                qltwList.add(qltw);
            } 
            response.QLIList = qltwList;
        }catch(exception e){
            throw new AuraHandledException('Error on method getLetterTypes');
        }
        return response;
    }
    
    public static list<QuoteLineItem> queryQriData (string QuId){
        list<QuoteLineItem> result = new list<QuoteLineItem>();
        result = [select Id , LineNumber , Terms__c ,Hours__c  ,PrevMainParts__c,UnitPrice,Epp__c,Digital__c  from QuoteLineItem where QuoteId =: QuId with user_mode];
        return result;
    }
    
    public class RefClassResponseWrapper implements GC_Aattributeable{
        @Auraenabled
        public string message {get;set;}
        @Auraenabled
        public boolean isSuccess {get;set;}
        @Auraenabled
        public SB_Ref_Table__c refClass {get;set;}
        @Auraenabled
        public List<QuoteWrapper> QuotesList {get;set;}
        @Auraenabled
        public List<QLIWrapper> QLIList {get;set;}
        public RefClassResponseWrapper(){
            QuotesList = new List<QuoteWrapper>();//undo
            QLIList = new List<QLIWrapper>();//undo
        }
    }
    
    /* a wrapper class that is used to represent an Quote in the UI*/
    public class QuoteWrapper implements GC_Aattributeable{
        @Auraenabled 
        public string Qid {get;set;}
        @Auraenabled 
        public string QuoteName {get;set;}
        @Auraenabled 
        public string Product {get;set;}
        @Auraenabled 
        public string Pfamily {get;set;}
        @Auraenabled 
        public string cvaSerialNumber {get;set;}
        @Auraenabled 
        public Quote Quote {get;set;}
        
        public QuoteWrapper (Quote Quot){
            Qid = Quot.Id;
            //Product = Quot.Product__c;
            QuoteName = Quot.Name;
            //Pfamily = Quot.Pfamily__c;
            //cvaSerialNumber = Quot.CVA_Serial_Number__c;
            this.Quote = Quot;
        }
    }
    
    /* a wrapper class that is used to represent an QuoteLineItems in the UI*/
    public class QLIWrapper implements GC_Aattributeable{
        @Auraenabled 
        public string QLIID {get;set;}
        @Auraenabled 
        public string LIN {get;set;}
        @Auraenabled 
        public string Terms {get;set;}
        @Auraenabled 
        public string Hours {get;set;}
        @Auraenabled 
        public string PrevMainParts {get;set;}
        @Auraenabled 
        public string UnitPrice {get;set;}
        @Auraenabled 
        public string EPP {get;set;}
        @Auraenabled 
        public string Digital {get;set;}
        @Auraenabled 
        public QuoteLineItem QLI {get;set;}
        public QLIWrapper(){}
        public QLIWrapper (QuoteLineItem Ql){
            QLIID = Ql.id;
            LIN = Ql.LineNumber;
            //10/10 Kranthi change start
            Terms = Ql.Terms__c;
            Hours = Ql.Hours__c;  
            PrevMainParts = Ql.PrevMainParts__c;
            UnitPrice = ConverterUtil.toString(Ql.UnitPrice);
            EPP = Ql.Epp__c;
            //SP 2901
            Digital = Ql.Digital__c;
            //10/10 Kranthi changeends 
            this.QLI = Ql;
        }
    }
    
    @Auraenabled
    public static GC_Utility.DetailedResponse generateOpportunityLetter(string selectedLetterType, id Oppid,id QuId, List<QuoteLineItem> QItemswraper, SObject letterRef)
    {
        GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
        try{
            
            OppId = String.escapeSingleQuotes(OppId);
            System.Debug(' oppid at 290 ' +OppId);
            list<sobject> oppRec = AccessControllUtil.AccessCheck(OppId);
            if (oppRec.size() == 0){
                throw new AuraHandledException('Access denied'); 
            }
            if(letterRef==null && selectedLetterType!=null && Oppid!=null){
                try{
                    RefClassResponseWrapper resp = getRefClass(selectedLetterType, Oppid);
                    if(resp.isSuccess){
                        letterRef = resp.refClass;
                    }
                } catch(Exception e){}
            }
            OppLetterQueryUtil.LetterReference refClass = new OppLetterQueryUtil.LetterReference(letterRef);
            /*System.Debug('This selectedLetterType'+ selectedLetterType);
            System.Debug('This is Oppid' + Oppid);
            System.Debug('This isrefClass '+ refClass);
            System.Debug('This is OpportunityLetter' + QuId);
            System.Debug('This is '+ QItemswraper);*/
            // validate and restrict records received from UI.
            // List<QLIWrapper> QLIList1 = (List<QLIWrapper>).JSON.deserialize(QItemswraper,List<QLIWrapper>.class);
            // QItemswraper = [select id from Quotelineitem where QUoteid =: Quid];
            
            if (Quid!= null && (QItemswraper== null || QItemswraper.size() == 0)){
                QItemswraper = queryQriData(QuId);
            } 
            System.Debug('quote line item = ' +QItemswraper);
            response= saveLetter(selectedLetterType, Oppid,  QuId, QItemswraper, refClass);
        }catch(exception e){
            System.Debug('Error on method getLetterTypes' + ' Line No: '+e.getLineNumber() + ' Trace: '+e.getStackTraceString());
            throw new AuraHandledException('Error on method getLetterTypes' + ' Line No: '+e.getLineNumber() + ' Trace: '+e.getStackTraceString());
            
        }
        return response;
    }
    
    public static GC_Utility.DetailedResponse saveLetter (string selectedLetterType, id Oppid,id QuId, List<QuoteLineItem> QItemswraper, SObject refClass)
    {  
        return saveLetter(selectedLetterType, Oppid, QuId, QItemswraper, new OppLetterQueryUtil.LetterReference(refClass));
    }
    
    public static GC_Utility.DetailedResponse saveLetter (string selectedLetterType, id Oppid,id QuId, List<QuoteLineItem> QItemswraper, OppLetterQueryUtil.LetterReference refClass)
    {    
        //System.debug('317 objID '+objId);
        string objectName = OppId.getSObjectType().getDescribe().getName();
        //System.Debug(' objectName 1 ='+objectName);
        if (ObjectName != 'Opportunity'){
            OppId = [select id, Opportunity__c from Online_Credit_Application__c where id=: OppId with user_mode].Opportunity__c;            
        }
        GC_Utility.DetailedResponse saveResponse= new GC_Utility.DetailedResponse();
        System.Debug('This is apexclass saveletter method');
        saveResponse.isSuccess = true;
        Opportunity_Letter__c OpportunityLetter = new Opportunity_Letter__c();
        OpportunityLetter.Letter_Type__c = selectedLetterType;//should be name MKR
        OpportunityLetter.Opportunity__c = Oppid;
        SFWSSFrequestOppletter.iib_APP_DOC_getOpportunityLetterSFDCSOAP WSDoc = new SFWSSFrequestOppletter.iib_APP_DOC_getOpportunityLetterSFDCSOAP ();
        SFWSSFrequestOppletter.OpportunityLetterRequestType  request1 = new OppLetterQueryUtil().populateToClass(selectedLetterType,Oppid,QuId,QItemswraper,refClass,OpportunityLetter);
        string WSResponse =  WSDoc.getOpportunityLetter(request1);
        SB_Utility toolkit = new SB_Utility();
        String error = toolkit.getError(WSResponse);
        System.Debug('==> error = ' + error );
        GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.USER_MODE);
        if(error == null) {
            //if(refclass.Name == 'CVA Agreement' && QItemswraper.size() == 1){ 
            //System.Debug(' Arrow 5');
            //System.debug('====> point this' + String.valueOf(refclass.Name));
            //System.debug('String.valueOf(refclass.Name).contains("CVA Agreement")' + String.valueOf(refclass.Name).contains('CVA Agreement'));
            //System.debug('QItemswraper.size() == 1' + QItemswraper.size());  
            if(String.valueOf(refclass.Name).contains('CVA Agreement') && QItemswraper.size() == 1){
                //Changes are done by Avinash for INC2487182 as 'CVA agreement' picklist value is not available, ALM2930
                //System.Debug(' Arrow 6');
                QItemswraper[0].Customer_Selection__c = true;
                ssv.doUpdate(QItemswraper);
                //update QItemswraper;
            }
            if(refclass.Name.startsWith('CVA Non-Financed') && refclass.ClassName == '2'){
                Opportunity opp = [select id, cva_doc_gen_cost__c, Total_Purchase_Price__c from Opportunity where id =: Oppid with user_mode];
                opp.cva_doc_gen_cost__c = opp.Total_Purchase_Price__c;
                ssv.doUpdate(opp);
                //update opp; 
            }
            String att = toolkit.getAttachment(WSResponse);
            saveResponse = saveAttachment(att, OpportunityLetter,Oppid);
        }
        else
        {
            saveResponse.message = 'Error Occured processing the request ['+error+']';
            saveResponse.isSUccess = false; 
        }
        return saveResponse;
    }
    public static GC_Utility.DetailedResponse saveAttachment(String att, Opportunity_Letter__c letterObj ,id Oppid)
    {
        GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE); //DML on ContentVersion should be in SYSTEM Mode 
        GC_Utility.DetailedResponse result = new GC_Utility.DetailedResponse();
        ContentVersion conVer = new ContentVersion();
        Online_Credit_Application__c oca = new Online_Credit_Application__c();
        System.debug('Oppid='+Oppid);
        if (letterObj.Letter_Type__c.contains('OCA')){
            //  oca = [select id from Online_Credit_Application__c where Opportunity__c =:Oppid]; Santoshi commented it to fix Dealer issue.
            oca = GC_OCA_Utils.getOcaApplicationByOpportunity(Oppid);// Added by Santoshi
        }
        conVer.ContentLocation = 'S'; // S specify this document is in SF, use E for external files
        conVer.PathOnClient = letterObj.Letter_Type__c+'.pdf'; // The files name, extension is very important here which will help the file in preview.
        conVer.Title = letterObj.Letter_Type__c; // Display name of the files
        conVer.VersionData = EncodingUtil.base64Decode(att); // converting your binary string to Blog
        if(System.isFuture())
        {
            String UserId =UserInfo.getUserId();
            //Fetch Network ID 
            NetworkMember membership = [SELECT NetworkID, MemberID FROM NetworkMember WHERE memberID = : UserId limit 1];
            system.debug('#########'+membership.NetworkID);
            conVer.NetworkId = membership.NetworkID;
            /*String netId = network.getNetworkId();
			conVer.NetworkId = netId;*/
            conVer.IsMajorVersion = true;
        }
        ssv.doInsert(conVer);  
        //insert conVer;
        
        Id conDoc = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:conVer.Id ].ContentDocumentId;
        System.debug('conDoc='+conDoc);
        
        ContentDistribution cd = new ContentDistribution();
        cd.name = conVer.PathOnClient;
        cd.ContentVersionId = conVer.Id;
        cd.PreferencesAllowOriginalDownload = true;
        cd.PreferencesAllowPDFDownload = true;
        cd.PreferencesAllowViewInBrowser = true;
        cd.PreferencesNotifyOnVisit = false; 
        ssv.doInsert(cd);
        // Update to remove password requirement while preserving the synchronously populated URL
        cd.PreferencesPasswordRequired = false;
        ssv.doUpdate(cd);
        //insert cd;
        //Create ContentDocumentLink
        /* ContentDocumentLink cDe = new ContentDocumentLink(); // Commented bt Santoshi and moved to a different method below
        cDe.ContentDocumentId = conDoc;
        if (letterObj.Letter_Type__c.contains('OCA')){
        System.Debug(' Arrow 6.1.7');
        cDe.LinkedEntityId = oca.Id;
        }else{
        System.Debug(' Arrow 6.1.8') ;
        cDe.LinkedEntityId = Oppid; // you can use objectId,GroupId etc
        }
        cDe.ShareType = 'I'; */
        System.debug('ContentDocumentLink');
          system.debug('oppid 446'+oppid);
        ContentDocumentLink cde = GC_OCA_Utils.createContentDocumentLink(conDoc,letterObj,oca,oppid); // Added by Santoshi to create pdf for Dealers.
        system.debug('cde'+cde);
        result.isSuccess = true;
        result.message = conDoc;
        return result;
    }
    
    
    public class OppLetterVO implements GC_Aattributeable
    {
        @Auraenabled
        public Attachment letter {get;set;}
        @Auraenabled
        public String name {get;set;}
        @Auraenabled
        public Datetime createdDate {get;set;}
        @Auraenabled
        public String attId {get;set;}
        @Auraenabled
        public String link {get; set;}
    }
}