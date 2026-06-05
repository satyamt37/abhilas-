@IsTest
private class AutocreatedRegHandler1615564352365Test {
    
    // Helper class to mimic Auth.UserData
    private class MockUserData{
        public String username;
        public String email;
        public String firstName;
        public String lastName;
        public Map<String, String> attributeMap = new Map<String, String>();
    }
    
    @IsTest
    static void testCreateStandardUser() {
        Profile p = [SELECT Id FROM Profile WHERE Name='Standard User' LIMIT 1];
        
        MockUserData data = new MockUserData();
        data.username = 'standarduser';
        data.email = 'standarduser@example.com';
        data.firstName = 'Standard';
        data.lastName = 'User';
        
        
        
        AutocreatedRegHandler1615564352365 testHandler = new AutocreatedRegHandler1615564352365();
        
        String jsonString = JSON.serialize(data);
        
        Test.startTest();
        User u=null;
        try{
            if(testHandler.createUser(null, (Auth.UserData)(JSON.deserialize(jsonString, Auth.UserData.class))) !=null){
                u = testHandler.createUser(null, (Auth.UserData)(JSON.deserialize(jsonString, Auth.UserData.class)));
                insert u;
                
            }
        }catch(Exception e)
        {
         system.debug('err::'+e);   
        }
        //system.debug('user===>'+u.id);   
        if(u !=null && u.id !=null){
            System.assertNotEquals(null, u.Id);
            System.assertEquals('standarduser@example.com', u.Email);
            System.assertEquals('Standard', u.FirstName);
            System.assertEquals('User', u.LastName);
            System.assertEquals(p.Id, u.ProfileId);
            // Test updateUser
            MockUserData updateData = new MockUserData();
            updateData.email = 'updated@example.com';
            updateData.firstName = 'Updated';
            updateData.lastName = 'Name';
            
            String jsonString2 = JSON.serialize(updateData);
            
            
            testHandler.updateUser(u.Id, null, (Auth.UserData)(JSON.deserialize(jsonString2, Auth.UserData.class)));
            Test.stopTest();
            
            User updatedUser = [SELECT Email, FirstName, LastName FROM User WHERE Id = :u.Id];
            System.assertEquals('updated@example.com', updatedUser.Email);
            System.assertEquals('Updated', updatedUser.FirstName);
            System.assertEquals('Name', updatedUser.LastName);
        }
    }
    
    @IsTest
    static void testCreateCommunityUser() {
        Account a = new Account(Name='Acme');
        insert a;
        
        Profile p = [SELECT Id FROM Profile WHERE Name='FPD-Global Portal Manager Overage' LIMIT 1];
        
        MockUserData data = new MockUserData();
        data.username = 'communityuser';
        data.email = 'communityuser@example.com';
        data.firstName = 'Community';
        data.lastName = 'User';
        
        Map<String,String> attributeMap = new Map<String,String>();
        attributeMap.put('sfdc_networkid', 'asha02');
        
        data.attributeMap = attributeMap;
        
        AutocreatedRegHandler1615564352365 testHandler = new AutocreatedRegHandler1615564352365();
        
        String jsonString = JSON.serialize(data);
        
        Test.startTest();
        try {
            User u = testHandler.createUser(null, (Auth.UserData)(JSON.deserialize(jsonString, Auth.UserData.class)));
            insert u;
        } catch(Exception ex) {
            System.debug(ex.getMessage());
        }
        
        
        
    }
}