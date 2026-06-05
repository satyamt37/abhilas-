public with sharing class GC_CVA_ContractDocumentsController {  

    public static OFAC_Result__c getOFACResult(Id oppId) {
		OfacResult oRes = new OfacResult();
        return oRes.getOfacResult(oppId);
    }

    public static void upsertOFAC(OFAC_Result__c ofac){
        OfacResult oRes = new OfacResult();
        oRes.upsertOFACResult(ofac);
    }

    //fetching envolope data.
    @AuraEnabled(cacheable=true) 
    public static Opportunity getEnvelopeData(Id oppId){
        List<sobject> oppRec = AccessControllUtil.AccessCheck(oppId);
        if (oppRec.size() == 0){
            throw new AuraHandledException('Access denied');
        }
        Opportunity opp=[
			SELECT Id, Docusign_Envelope_Sent_Date__c, Docusign_Envelope_Status__c, CVA_Doc_Gen_Cost__c,
				Docusign_Envelope_Complete__c, StageName
			FROM Opportunity WHERE Id=:oppId WITH USER_MODE
		];
        return opp;
    }

    @AuraEnabled(cacheable=true) 
    public static ContentDocumentLink getDocumentData(Id oppId){
        Opportunity oppRec = new Opportunity();
        try {
            oppRec = [SELECT Id, Renewal__c, CVA_Contract_Type__c, Renewal_Batch_Status__c FROM Opportunity WHERE Id = :oppId WITH USER_MODE];
        } catch(Exception e) {
            throw new AuraHandledException('Access denied');
        }
        ContentDocumentLink cdl;
		try{
            String docTitle = (String.isBlank(oppRec.Renewal_Batch_Status__c) || ! oppRec.CVA_Contract_Type__c.startsWithIgnoreCase('Auto Quote')) ? 'CVA Non-Financed Contract Letter' : 'CVA Non-Financed Auto Renewal Letter';
			cdl=[
				SELECT ContentDocumentId
				FROM ContentDocumentLink
				WHERE LinkedEntityId =: String.escapeSingleQuotes(oppRec.Id) and ContentDocument.Title = :docTitle
				WITH USER_MODE
                ORDER by ContentDocument.createdDate DESC LIMIT 1
			];
		} catch(Exception e){
			cdl = null;
		}
        return cdl;
    }

    @AuraEnabled
    public static void callDocusignFlow(Id OppId){
        String aftermarketRecTypeDevName = GC_CVA_Utilities.getSetting('Record Type', 'Opportunity', null);
        List<Opportunity> oppRec = [
            SELECT Id, Dealer__c, AccountId
            FROM Opportunity
            WHERE Id = :String.escapeSingleQuotes(OppId) 
            AND RecordType.DeveloperName = :String.escapeSingleQuotes(aftermarketRecTypeDevName)
            WITH USER_MODE
        ];
        if (oppRec.size() == 0){
            throw new AuraHandledException('Access denied');
        }
        GC_CVA_Utilities.GC_CVA_UserInfo uInfo = GC_CVA_Utilities.getUserInfo();
        if(uInfo.isDealer){
            EventBus.publish(new GC_CVA_DocusignEnvelope__e(
                OpportunityId__c = oppRec[0].Id,
                AccountId__c = oppRec[0].AccountId,
                SellingDealer__c = oppRec[0].Dealer__c,
                OnBehalfOf__c = UserInfo.getUserId()
            ));
        } else if(uInfo.isInternal){
            Schedule_PermissionSet PermQueue = new Schedule_PermissionSet(oppRec[0].Id,UserInfo.getUserId(), 'add', 'CVA_Contract_Document','Docusign_Callout');
            System.enqueueJob(PermQueue);
        }
    }

    @AuraEnabled(cacheable=true)
    public static String getSessionId() {
        if (Test.isRunningTest()) {
            return 'test-session-id';
        }
        return UserInfo.getSessionId();
    }
    
    
    /*******************************************************************************************************
    * @description Returns list of documents that can be included in this quote's doc package
    * @param totalnetCost the customer's total net cost on the quote
    * @param dealerManagedInvoice boolean value for whether or not the dealer is handling invoicing
    * @return the valid docs that can be included in the doc package
    */
    @AuraEnabled
    public static List<DocusignDoc> getDocuSignPacketDocs(Decimal totalnetCost, Boolean dealerManagedInvoice){
        List<DocusignDoc> docs = new List<DocusignDoc>();
        try {
            for(GC_CVA_Docusign_Document__mdt dsDoc : [
                SELECT Id, MasterLabel, Custom_Label__c, Letter_Code__c, Required__c, Selected__c, Sort__c
                FROM GC_CVA_Docusign_Document__mdt
                WHERE Active__c = true
                WITH USER_MODE
                ORDER BY Sort__c
            ]){
                if(!((totalnetCost == 0 || dealerManagedInvoice) && dsDoc.MasterLabel =='Payment Instructions Form') && dsDoc.MasterLabel != 'Auto Renewal Letter')
                {
                    DocusignDoc doc = new DocusignDoc();
                    doc.id = dsDoc.Id;
                    doc.label = System.Label.get('', dsDoc.Custom_Label__c, '');
                    if(doc.label==null){
                        doc.label = dsDoc.MasterLabel;
                    }
                    doc.required = dsDoc.Required__c;
                    doc.selected = dsDoc.Selected__c;
                    doc.code = dsDoc.Letter_Code__c;
                    docs.add(doc);
                }
            }
            return docs;
        } catch(Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        
    }
    
    public inherited sharing class DocusignDoc{
        @AuraEnabled public String id {get;set;}
        @AuraEnabled public String label {get;set;}
        @AuraEnabled public String code {get;set;}
		@AuraEnabled public Boolean selected {get;set;}
        @AuraEnabled public Boolean required {get;set;}
    }

    @AuraEnabled
    public static void UpdateDocNameonOpp(Id OppId, Object DocList){
        
         List<sobject> oppRec = AccessControllUtil.AccessCheck(oppId);
            if (oppRec.size() == 0){
                throw new AuraHandledException('Access denied');
            }
		List<String> docNameList  = new List<String>();
		List<String> finalDocNameList  = new List<String>();
		List<DocusignDoc> docs = (List<DocusignDoc>) JSON.deserialize(JSON.serialize(DocList), List<GC_CVA_ContractDocumentsController.DocusignDoc>.class);
        for(DocusignDoc doc : docs){
             if(doc.selected){
                 docNameList.add(doc.code);
            }
        }
       
		for(GC_CVA_Docusign_Document__mdt dsDoc : [
			SELECT Id, Letter_Code__c, Required__c, Sort__c FROM GC_CVA_Docusign_Document__mdt
			WHERE Letter_Code__c in :docNameList AND Active__c = true WITH USER_MODE ORDER BY Sort__c
		]){
			if(docNameList.contains(dsDoc.Letter_Code__c) || dsDoc.Required__c){
				finalDocNameList.add(dsDoc.Letter_Code__c);
			}
		}
        
        Opportunity opp = new Opportunity();
        opp.Id = OppId;
        opp.Customer_Docs__c = string.join(finalDocNameList,',');
        database.update(opp,AccessLevel.USER_MODE);
    }

    @AuraEnabled
    public static void UpdateDocUploadonOpp(Id OppId){
        List<sobject> oppRec = AccessControllUtil.AccessCheck(oppId);
        if (oppRec.size() == 0){
            throw new AuraHandledException('Access denied');
        }
        Opportunity opp = new Opportunity();
        opp.Id = OppId;
        opp.CVA_Document_Upload__c =  dateTime.now();
        database.update(opp,AccessLevel.USER_MODE);
    }

	private without sharing class OfacResult{
		public Boolean isCvaUser = (Test.isRunningTest()) ? true : GC_CVA_Utilities.isCvaUser();
		public OFAC_Result__c getOFACResult(Id oppId) {
			OFAC_Result__c ofac;
			if(isCvaUser){
				ofac = [
					SELECT Id, OFAC_Fail__c, Resolved__c, Status__c 
					FROM OFAC_Result__c  
					WHERE Aftermarkt_Opprtunity__c =:oppId with security_enforced LIMIT 1
				];
			}
			return ofac;
		}
        public void upsertOFACResult(OFAC_Result__c ofac){
			if(isCvaUser){
				Database.upsert(ofac, false, AccessLevel.SYSTEM_MODE);
			}
		}
	}
}