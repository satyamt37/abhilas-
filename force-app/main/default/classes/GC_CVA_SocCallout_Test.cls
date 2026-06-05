@isTest
public with sharing class GC_CVA_SocCallout_Test {
    @TestSetup
    static void TestData(){
        Asset__c newAsset = new Asset__c();
        newAsset.Name = 'test New Asset';
        newAsset.Agreement_Type__c = 'Convenience - New';
        newAsset.SerialNumber__c = 'testNew';
        insert newAsset;
        Asset__c usedAsset = new Asset__c();
        usedAsset.Name = 'test Used Asset';
        usedAsset.Agreement_Type__c = 'Convenience - Used';
        usedAsset.SerialNumber__c = 'testUsed';
        insert usedAsset;

        for (integer i = 0; i <=4; i++){
            Preventative_Maintenance__c pm = new Preventative_Maintenance__c();
            integer usedInterval = 0;
            if (i == 1){
                usedInterval = 3;
            }else if (i == 2 || i == 4){
                usedInterval = 2;
            }else if (i == 3){
                usedInterval = 4;
            }
            pm.Interval_sequence__c = i*500;
            pm.Asset__c = newAsset.id;
            pm.Interval_Name__c = 'New PM ' + i +' / Used PM ' + usedInterval;
            insert pm;
        }
        for (integer i = 0; i <=4; i++){
            Preventative_Maintenance__c pm = new Preventative_Maintenance__c();
            integer usedInterval = 0;
            if (i == 1){
                usedInterval = 3;
            }else if (i == 2 || i == 4){
                usedInterval = 2;
            }else if (i == 3){
                usedInterval = 4;
            }
            pm.Interval_sequence__c = i*500;
            pm.Asset__c = usedAsset.id;
            pm.Interval_Name__c = 'New PM ' + i +' / Used PM ' + usedInterval;
            insert pm;
        }

    }
    private class Mock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HTTPResponse res = new HTTPResponse();
            if (req.getendpoint().contains('serviceOptions')){
                string sampleResponse = '{"serviceOptions": [{"isPM": true,"firstInterval": 500,"descriptionShort": "PM 2 PERFORM","associatedMedias": [{"media": {"language": "en-US","pdfLinks": [{"link": "https://testlink500.com"  }]}}]},{"isPM": true,"firstInterval": 250,"descriptionShort": "PM 1 PERFORM","associatedMedias": [{"media": {"language": "en-US","pdfLinks": [{"link": "https://testlink250.com"}]}}]},     {"isPM": true,"firstInterval": 1000,"descriptionShort": "PM 1 PERFORM","associatedMedias": [{"media": {"language": "en-US","pdfLinks": [{"link": "https://testlink1000.com"}]}}]},{"isPM": true,"firstInterval": 1500,"descriptionShort": "PM 3 PERFORM","associatedMedias": [{"media": {"pdfLinks": [{"link": "https://testlink1500.com"}]}}]}]}';                
                res.setBody(sampleResponse);
                res.setStatusCode(200);
                res.setStatus('OK');
                return res;
            }else{
                res.setBody('{"access_token": "testToken"}');
                res.setStatusCode(200);
                res.setStatus('OK');
                return res;
            }            
            
        }
    }
    
     private class Mock2 implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HTTPResponse res = new HTTPResponse();
                string sampleResponse = '{"serviceOptions": [{"isPM": true,"firstInterval": 500,"descriptionShort": "PM 2 PERFORM","associatedMedias": [{"media": {"language": "en-US","pdfLinks": [{"link": "https://testlink500.com"  }]}}]},{"isPM": true,"firstInterval": 250,"descriptionShort": "PM 1 PERFORM","associatedMedias": [{"media": {"language": "en-US","pdfLinks": [{"link": "https://testlink250.com"}]}}]},     {"isPM": true,"firstInterval": 1000,"descriptionShort": "PM 1 PERFORM","associatedMedias": [{"media": {"language": "en-US","pdfLinks": [{"link": "https://testlink1000.com"}]}}]},{"isPM": true,"firstInterval": 1500,"descriptionShort": "PM 3 PERFORM","associatedMedias": [{"media": {"pdfLinks": [{"link": "https://testlink1500.com"}]}}]}]}';                
                res.setBody(sampleResponse);
                res.setStatusCode(400);
                res.setStatus('ERROR');
                return res;
             
        }
    }
    @IsTest
    static void testBatch() {
        Test.setMock(HttpCalloutMock.class, new Mock());
        test.starttest();
            list<Preventative_Maintenance__c> pmlist = [select id, SOC_Manual_Name__c,
                                                            name, Interval_sequence__c, Interval_Name__c, Asset__r.Agreement_Type__c, 
                                                            SOC_Link__c, SOC_Processed__c, SOC_Error__c, asset__r.SerialNumber__c
                                                            from Preventative_Maintenance__c where SOC_Processed__c = false 
                                                            and SOC_Error_Message__c != 'Manual not found'];
            system.debug('pm list = ' + pmList);
            GC_CVA_SOC_Batch callout = new GC_CVA_SOC_Batch(pmlist);
            database.executebatch(callout, 25);
        test.stoptest();
        list<Preventative_Maintenance__c> pmResult = [select id, SOC_Link__c, SOC_Processed__c, SOC_Error__c from Preventative_Maintenance__c where SOC_Processed__c = true];
        system.assertnotequals (pmResult.size(), 0);
    }

    @IsTest
    static void testBatch2() {
        Test.setMock(HttpCalloutMock.class, new Mock2());
        test.starttest();
            list<Preventative_Maintenance__c> pmlist = [select id, SOC_Manual_Name__c,
                                                            name, Interval_sequence__c, Interval_Name__c, Asset__r.Agreement_Type__c, 
                                                            SOC_Link__c, SOC_Processed__c, SOC_Error__c, asset__r.SerialNumber__c
                                                            from Preventative_Maintenance__c where SOC_Processed__c = false 
                                                            and SOC_Error_Message__c != 'Manual not found'];
            system.debug('pm list = ' + pmList);
            GC_CVA_SOC_Batch callout = new GC_CVA_SOC_Batch(pmlist);
            database.executebatch(callout, 25);
        test.stoptest();
        list<Preventative_Maintenance__c> pmResult = [select id, SOC_Link__c, SOC_Processed__c, SOC_Error__c from Preventative_Maintenance__c where SOC_Processed__c = true];
        system.assertequals (pmResult.size()-8, 0);
    }
    @IsTest
    static void testScheduler() {
        Test.setMock(HttpCalloutMock.class, new Mock());
        test.starttest();           
            GC_CVA_SocScheduleBatch callout = new GC_CVA_SocScheduleBatch();  
            //String cronExpr = '0 0 0 15 * ? *';   
            //String jobId = System.schedule('testJob', cronExpr, callout);
            callout.execute(null);       
        test.stoptest();
        Integer executedJobs = [
            SELECT count() FROM AsyncApexJob
            WHERE JobType = 'BatchApex'
            AND ApexClass.Name = 'GC_CVA_SOC_Batch'
        ];
        system.debug('executed job = ' + executedJobs);
        system.assertequals (executedJobs, 1);
    }

}