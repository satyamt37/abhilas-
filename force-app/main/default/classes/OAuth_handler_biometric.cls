global class OAuth_handler_biometric implements Auth.RegistrationHandler{
global boolean canCreateUser(Auth.UserData data) {
    
   
    return true;
}
    
    
//*SP

    global PageReference initiate(Map<String,String> authProviderConfiguration, String stateToPropagate){
        for(String s: authProviderConfiguration.keySet()){
            System.debug('intiate method config key:'+s+' config value:'+authProviderConfiguration.get(s));            
        }
        system.debug('state::'+stateToPropagate);
        pageReference p = new PageReference('https://oauth-catfinancialna.cs10.force.com/mycatfinancial/apex/AuthTest');
        p.setRedirect(true);
        return p;
    }

global User createUser(Id portalId, Auth.UserData data){
    if(!canCreateUser(data)) {
        //Returning null or throwing an exception fails the SSO flow
        return null;
    }
    if(data.attributeMap.containsKey('sfdc_networkid')) {  
    
    
        String sub = data.attributeMap.get('catrecid');
        system.debug('catrecid canCreateUser == ' + sub );
    
        String username = data.attributeMap.get('catloginid');
        system.debug('catloginid catloginid == ' + username );


        User u = [SELECT ID FROM User Where FederationIdentifier = :sub];
              
        return u;
        
    } else {
        User u = new User();
        Profile p = [SELECT Id FROM profile WHERE name='Standard User'];
       
        String alias = data.username;
        if(alias.length() > 8) {
            alias = alias.substring(0, 8);
        }
        u.alias = alias;
        u.languagelocalekey = UserInfo.getLocale();
        u.localesidkey = UserInfo.getLocale();
        u.emailEncodingKey = 'UTF-8';
        u.timeZoneSidKey = 'America/Los_Angeles';
        u.profileId = p.Id;
        return u;
    }
}

global void updateUser(Id userId, Id portalId, Auth.UserData data){
   /* User u = new User(id=userId);
    
     String username = data.attributeMap.get('catloginid');
        system.debug('catloginid catloginid == ' + username );
           
           
           
            String alias = username ;

    u.email = data.email;
    u.lastName = data.lastName;
    u.firstName = data.firstName;
    u.alias = alias;
    u.FPD_Division__c = 'FPD';
   u.FPD_Office__c = 'Support';
   u.Business_Division__c = 'Support';
        u.languagelocalekey = UserInfo.getLocale();
        u.localesidkey = UserInfo.getLocale();
        u.emailEncodingKey = 'UTF-8';
        u.timeZoneSidKey = 'America/Los_Angeles';
        
           String nickname = 'njbvnm';
   u.CommunityNickname = nickname;
    update(u);*/
    
     String sub = data.attributeMap.get('catrecid');
        system.debug('catrecid canCreateUser == ' + sub );
    
        String username = data.attributeMap.get('catloginid');
        system.debug('catloginid catloginid == ' + username );


        User u = [SELECT ID FROM User Where FederationIdentifier = :sub];
              
update(u);

}
}