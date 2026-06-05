@isTest
private class PreventUserfromAttachmentDelete_UT {

@isTest(SeeAllData=true)
static void test_trigger() {
Profile p = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        User u = [select Email from user where ProfileId  =:p.Id and IsActive =true].get(0); 
        
Profile p1 = [SELECT Id FROM Profile WHERE Name LIKE 'Delegated Admin%']; 
        User u1 = [select Email from user where ProfileId  =:p1.Id and IsActive =true].get(0); 
        
//Profile p2 = [SELECT Id FROM Profile WHERE Name LIKE 'NABC IL User']; 
Profile p2 = [SELECT Id FROM Profile WHERE Name LIKE 'OEBS Standard Users']; 
        User u2 = [select Email from user where ProfileId  =:p2.Id and IsActive =true].get(0);
            
System.runAs(u) {
    test.startTest();
    Account acct = new Account(Name='test');
            insert acct;
    Attachment att = new Attachment(Name='textAtt', ParentId = acct.Id, body = Blob.valueOf('Some Text'), Description='TestAttachment');
        insert att;
        System.assertNotEquals(null, att.Id);
        delete att;
        List<Attachment> at1 = [select id from Attachment where id=:att.Id];
        System.assertEquals(0, at1.size());
}

System.runAs(u1) {
    Account acct1 = new Account(Name='test1');
            insert acct1;
    Attachment att1 = new Attachment(Name='textAtt', ParentId = acct1.Id, body = Blob.valueOf('Some Text'), Description='TestAttachment');
        insert att1;
        System.assertNotEquals(null, att1.Id);
        delete att1;
        List<Attachment> at2 = [select id from Attachment where id=:att1.Id];
        System.assertEquals(0, at2.size());

}


System.runAs(u2) {
    Account acct2 = new Account(Name='test2');
            insert acct2;
    Attachment att2 = new Attachment(Name='textAtt', ParentId = acct2.Id, body = Blob.valueOf('Some Text'), Description='TestAttachment');
        insert att2;
        System.assertNotEquals(null, att2.Id);
        try{
        delete att2;
        }catch(Exception e){
            List<Attachment> at3 = [select id from Attachment where id=:att2.Id];
            System.assertEquals(1, at3.size());
        }
}

System.runAs(u2) {
    Account acct3 = new Account(Name='test3');
            insert acct3;
    Attachment att3 = new Attachment(Name='textAtt', ParentId = acct3.Id, body = Blob.valueOf('Some Text'), Description='TestAttachment');
        insert att3;
        System.assertNotEquals(null, att3.Id);
        PermissionSet ps = [select id from PermissionSet where name ='Attachment_Delete_Permission' LIMIT 1].get(0);
        PermissionSetAssignment pas = new PermissionSetAssignment(); 
        pas.PermissionSetId = ps.Id; 
        pas.AssigneeId = u2.Id; 
        insert pas;
        delete att3;
        List<Attachment> at4 = [select id from Attachment where id=:att3.Id];
        System.assertEquals(0, at4.size());
        test.stopTest();
}


}
}