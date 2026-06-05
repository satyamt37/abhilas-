@isTest
public class GC_CVA_Docusign_CalloutTest {
    @TestSetup
    static void makeData(){
        GC_CVA_TestUtilities.customDealerCode = new List<String>{'B420'};
        GC_CVA_TestUtilities.generateCvaQuoteTestData();
    }
    @IsTest
    static void TestSendDocusign(){
        dfsle.TestUtils.setMock(new dfsle.ESignatureAPIMock());
        Test.startTest();
        Opportunity opp = [select id, AccountId, Dealer__c from opportunity where name like '%Test Dealer Quote%' limit 1];
        User dUser = [SELECT Id FROM User WHERE AccountId = :opp.Dealer__c LIMIT 1];
        string quoteRecordtypeid = Quote.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Aftermarket_Quote_Type').getRecordTypeId();
        Quote q = new quote();
        q.name = 'test';
        q.opportunityid = opp.id;
        q.recordTypeId = quoteRecordtypeid;
        insert q;
        CVA_Quote_Offer__c o = new CVA_Quote_Offer__c();
        o.name = 'test';
        o.Quote__c = q.Id;
        o.cva_value__c = 1000;
        o.CVA_Customer_Cost__c = 900;
        o.CVA_Discounts_Applied__c = 100;
        o.CVA_Customer_Sales_Tax__c = 0.00;
        o.CVA_Customer_Cost__c = 0.00;
        insert o;
        User origUser = new User(Id=UserInfo.getUserId());
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        string apiPermissionId = [Select Id from PermissionSet where name = 'API_Enabled_Permission'  limit 1].Id;
        string DocuSignPermissionId = [Select Id from PermissionSet where name = 'DocuSign_Sender'  limit 1].Id;
        System.runAs(new User(Id=UserInfo.getUserId())){
            insert new PermissionsetAssignment(PermissionSetId=apiPermissionId,AssigneeId=testUser.Id);
            insert new PermissionsetAssignment(PermissionSetId=DocuSignPermissionId,AssigneeId=testUser.Id);
        }
        system.debug('oppid = ' + opp.id);
        List<Map<String, Object>> recipientList = new List<Map<String, Object>>{
            new Map<String, Object>{
                'name' => 'Test CC Recipient1',
                    'email' => 'Test.cc.Recipient1@fpd.cat.com'
                    },
                        new Map<String, Object>{
                            'name' => 'Test CC Recipient2',
                                'email' => 'Test.cc.Recipient2@fpd.cat.com'
                                },
                                    new Map<String, Object>{
                                        'name' => 'Test CC Recipient3',
                                            'email' => 'Test.cc.Recipient3@fpd.cat.com'
                                            },
                                                new Map<String, Object>{
                                                    'name' => 'Test CC Recipient4',
                                                        'email' => 'Test.cc.Recipient4@fpd.cat.com'
                                                        }
        };
            System.runAs(testUser){
                List<GC_CVA_Docusign_Document__mdt> activeDocs = [
                    SELECT Id, MasterLabel, Custom_Label__c, Letter_Code__c, Required__c, Sort__c
                    FROM GC_CVA_Docusign_Document__mdt
                    WHERE Active__c = true
                    ORDER BY Sort__c
                ];
                List<String> docs = new List<String>();
                for(GC_CVA_Docusign_Document__mdt doc : activeDocs){
                    docs.add(doc.Letter_Code__c);
                }
                update new Opportunity(Id=opp.Id, Customer_Docs__c = String.join(docs, ';'), Renewal__c=true, Renewal_Batch_Status__c='DocuSign Failed');
                GC_CVA_QuoteUtility.saveDocusignRecipients(opp.Id, recipientList);
                Opportunity_Letter__c OpportunityLetter = new Opportunity_Letter__c();
                OpportunityLetter.Letter_Type__c = 'CVA Non-Financed Contract Letter';
                OpportunityLetter.Opportunity__c = Opp.id;
                Blob valueBlob = Blob.valueOf('Testing');
                String att = EncodingUtil.base64Encode(valueBlob);  
                GC_Utility.DetailedResponse doc  = GenerateOppController.saveAttachment(att,OpportunityLetter, opp.id );
                GC_CVA_Docusign_Callout.sendEnvelopefromFlow(opp.id, 'CVA_Contract_Document', dUser.Id);
                Database.update(new Account(Id=opp.Dealer__c, Dealer_Code_del__c=null), System.AccessLevel.USER_MODE);
                GC_CVA_Docusign_Callout.sendEnvelopefromFlow(opp.id, 'CVA_Contract_Document', dUser.Id);
                Database.update(new Account(Id=opp.Dealer__c, Dealer_Code_del__c='00112'), System.AccessLevel.USER_MODE);
                GC_CVA_Docusign_Callout.sendEnvelopefromFlow(opp.id, 'CVA_Contract_Document', dUser.Id);
                GC_CVA_Docusign_Callout.sendEnvelopefromFlow(opp.id, 'CVA_Contract_Document', testUser.Id);
            }
        Test.stopTest();
        
    }
    
    @isTest
    static void buildTabPaymentTest() {
        GC_CVA_Docusign_Callout.TabWrapper tab =  new GC_CVA_Docusign_Callout.TabWrapper();
                        tab.name = 'Test payment';
                        tab.type = 'Payment';
                        tab.xPos = Integer.valueof('10.0');
                        tab.yPos = Integer.valueof('10.0');
                        tab.height = Integer.valueof('10.0');
                        tab.width = Integer.valueof('10.0');
                        tab.pageNo = 1;
                        tab.withAnchor = true;
                        tab.anchorName = 'Test Anchor';
                        tab.required = true;
                        tab.paymentValue = '1000';
                        tab.paymentMethods = 'Credit Card';
                        tab.paymentGateway = '48ecd736-7546-430a-8331-7ebced4ec0d7';
                        tab.paymentCurrency = 'USD';
                        tab.conditionParent = 'Test';
                        tab.conditionValue = 'Test condtion';
                        tab.tooltip = 'Payment tooltip';
                        tab.mergeFieldPath = 'Contact__C';
                        tab.dealerManagingInvoicing = false;
        GC_CVA_Docusign_Callout.buildtab(new List<GC_CVA_Docusign_Callout.TabWrapper>{tab});           
    }
    
    @IsTest
    static void TestSendDocusignWithoutRenewel(){
        dfsle.TestUtils.setMock(new dfsle.ESignatureAPIMock());
        Test.startTest();
        Opportunity opp = [select id from opportunity where name like '%Test Dealer Quote%' limit 1];
        
        string quoteRecordtypeid = Quote.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Aftermarket_Quote_Type').getRecordTypeId();
        Quote q = new quote();
        q.name = 'test';
        q.opportunityid = opp.id;
        q.recordTypeId = quoteRecordtypeid;
        insert q;
        CVA_Quote_Offer__c o = new CVA_Quote_Offer__c();
        o.name = 'test';
        o.Quote__c = q.Id;
        o.cva_value__c = 1000;
        o.CVA_Customer_Cost__c = 900;
        o.CVA_Discounts_Applied__c = 100;
        o.CVA_Customer_Sales_Tax__c = 0.00;
        o.CVA_Customer_Cost__c = 0.00;
        insert o;
    
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        string apiPermissionId = [Select Id from PermissionSet where name = 'API_Enabled_Permission'  limit 1].Id;
        string DocuSignPermissionId = [Select Id from PermissionSet where name = 'DocuSign_Sender'  limit 1].Id;
        System.runAs(new User(Id=UserInfo.getUserId())){
            insert new PermissionsetAssignment(PermissionSetId=apiPermissionId,AssigneeId=testUser.Id);
            insert new PermissionsetAssignment(PermissionSetId=DocuSignPermissionId,AssigneeId=testUser.Id);
        }
        system.debug('oppid = ' + opp.id);
        List<Map<String, Object>> recipientList = new List<Map<String, Object>>{
            new Map<String, Object>{
                'name' => 'Test CC Recipient1',
                    'email' => 'Test.cc.Recipient1@fpd.cat.com'
                    },
                        new Map<String, Object>{
                            'name' => 'Test CC Recipient2',
                                'email' => 'Test.cc.Recipient2@fpd.cat.com'
                                },
                                    new Map<String, Object>{
                                        'name' => 'Test CC Recipient3',
                                            'email' => 'Test.cc.Recipient3@fpd.cat.com'
                                            },
                                                new Map<String, Object>{
                                                    'name' => 'Test CC Recipient4',
                                                        'email' => 'Test.cc.Recipient4@fpd.cat.com'
                                                        }
        };
            System.runAs(testUser){
                List<GC_CVA_Docusign_Document__mdt> activeDocs = [
                    SELECT Id, MasterLabel, Custom_Label__c, Letter_Code__c, Required__c, Sort__c
                    FROM GC_CVA_Docusign_Document__mdt
                    WHERE Active__c = true
                    ORDER BY Sort__c
                ];
                List<String> docs = new List<String>();
                for(GC_CVA_Docusign_Document__mdt doc : activeDocs){
                    docs.add(doc.Letter_Code__c);
                }
                update new Opportunity(Id=opp.Id, Customer_Docs__c = String.join(docs, ';'));
                GC_CVA_QuoteUtility.saveDocusignRecipients(opp.Id, recipientList);
                Opportunity_Letter__c OpportunityLetter = new Opportunity_Letter__c();
                OpportunityLetter.Letter_Type__c = 'CVA Non-Financed Contract Letter';
                OpportunityLetter.Opportunity__c = Opp.id;
                Blob valueBlob = Blob.valueOf('Testing');
                String att = EncodingUtil.base64Encode(valueBlob);  
                GC_Utility.DetailedResponse doc  = GenerateOppController.saveAttachment(att,OpportunityLetter, opp.id );
                GC_CVA_Docusign_Callout.sendEnvelopefromFlow(opp.id, 'CVA_Contract_Document');
            }
        Test.stopTest();
        
    }
}