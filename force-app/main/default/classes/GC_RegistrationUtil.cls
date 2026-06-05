public without sharing class GC_RegistrationUtil {
    public static User currentUser {
        get {
            if (currentUser == null) {
                currentUser = new User();
                list<User> prescreenedUser = [
                    SELECT Id, Name, Phone, Email, SmallPhotoUrl, UserType,
                    Portal_Country__c, Portal_Locale__c, Portal_Language__c,
                    Country__c, LocaleSidKey, LanguageLocaleKey,
                    AccountId, ContactId, Contact.Email, Contact.Phone
                    FROM User
                    WHERE Id = :UserInfo.getUserId()
                ];
                SObjectAccessDecision decision = Security.stripInaccessible(
	                                   AccessType.READABLE,
	                                   prescreenedUser);
                if (decision.getRecords().size()>0){
                    currentUser = (User) decision.getRecords()[0];
                }
            }
            return currentUser;
        }
        private set;
    }
}