@isTest
private class GC_AuditTrailMonitorTest {
    
    @isTest static void test1() {
       List<SetupAuditTrail> setupIdList = new List<SetupAuditTrail>();
        SetupAuditTrail setupId = new SetupAuditTrail();
System.debug('Here\'s a fourth change that\'s not authorized ¯\\_(ツ)_/¯');   
        
System.debug('Here\'s some change that is authorized - Maddie'); 
      	//setupId.CreatedById = '005F0000003akpmIAA';       
       	//setupIdList.add(setupId);
        //Database.insert(setupIdList);
       
       // List<AuditTrail__c> authIdList = new List<AuditTrail__c>();
      //  AuditTrail__c authId = new
       //	authId.add('005F0000003akpmIAA');
     //  insert new AuditTrail__c(CreatedById__c = '0051Y00000B7UlVQAV', Name = 'Id 1');
        
     //  insert new AuditTrail__c(CreatedById__c = '005F0000003akpmIAA', Name = 'Id 1');


	Test.startTest();
    GC_AuditTrailMonitor_Bch x = new GC_AuditTrailMonitor_Bch();
    database.executeBatch(x, 200);
    Test.stopTest();
        
        
    // System.assert
    }
}