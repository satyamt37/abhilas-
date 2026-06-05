@IsTest
public class OAuth_handler_biometric_Test {
    static User user1 ;
    static UserRole userRole1 ;
    static UserRole userRole2 ;
    static map<string, id> recTypeMap = new map<string, id>();

    static void insertTestData(){
        userRole1 = utilTestCRMService.createRole('Manager All', null);
        userRole2 = utilTestCRMService.createRole('User Standard', userRole1.Id);
        user1 = utilTestCRMService.CreateUser('test','Test', 'UserData', 'testUser@cat.com', 'TestUser1@cat.com', 'Test Company', userRole2, 'System Administrator');
        list<RecordType> recTypes = [Select r.SobjectType, r.Name, r.Id, r.DeveloperName From RecordType r Where sobjecttype = 'Buyout__c'];
        for(RecordType rt: recTypes){
            recTypeMap.put(rt.DeveloperName, rt.Id);
        }
    }  

static testMethod void testCreateAndUpdateUser() {

        OAuth_handler_biometric handler = new OAuth_handler_biometric ();
        
      Profile pf= [Select Id from profile where Name='System Administrator']; 
        User uu=new User(firstname = 'testFirst', 
                         lastName = 'testLast', 
                         email = 'testuse8888exp7669r@example.org', 
                         Username = 'testuse8888exp7669r9875gfhgjk@example.org', 
                          EmailEncodingKey = 'ISO-8859-1', 
                         Alias = 'teste8r', 
                         TimeZoneSidKey = 'America/Los_Angeles', 
                         LocaleSidKey = 'en_US', 
                         LanguageLocaleKey = 'en_US', 
                         ProfileId = pf.Id,
                         FederationIdentifier = 'testbio123'
                        ); 
        
        // create user
        insert uu;
        
        Auth.UserData sampleData = new Auth.UserData('testId', 'testFirst', 'testLast',
                                                     'testFirst testLast', 'testuse8888r@example.org', 'catloginid', 'testuse8888r@example.org', 'en_US', 'sfdc_networkid',
                                                     'catrecid', new Map<String, String>{'language' => 'en_US','catrecid' => 'test'});
        
        
        
    Auth.UserData sampleData1 = null;
    
    
    Id pid=null;
    	try{
           insertTestData();
         	handler.canCreateUser(sampleData);
            Map<String,String> authProviderConfiguration = new Map<String,String>();
            authProviderConfiguration.put('test','test');
            
            handler.initiate(authProviderConfiguration,'');
            handler.createUser(pid,sampleData);
            handler.updateUser(uu.id,pid,sampleData);
        
             sampleData = new Auth.UserData('testId', 'testFirst', 'testLast',
                                                     'testFirst testLast', 'testuse8888r@example.org', '', 'testuse8888r@example.org', 'en_US', '',
                                                     '', new Map<String, String>{'language' => 'en_US'});
        
            handler.createUser(pid,sampleData);
        
            
            
        }catch(Exception e){

        }
        // User updatedUser = [SELECT userName, email, firstName, lastName, alias FROM user WHERE id=:uid];
}
}