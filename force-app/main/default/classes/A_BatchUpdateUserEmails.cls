public class A_BatchUpdateUserEmails implements Database.Batchable<SObject>, Database.Stateful {

    // Query to select active users with the specified profile ID
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([
            SELECT Id, Email, Contact.Email, Contact.Test_Contact__c
            FROM User
            WHERE IsActive = true AND ProfileId = '00eF0000001CBsB' AND Contact.Email != null AND email like '%.invalid'
        ]);
    }

    // Process each batch of records
    public void execute(Database.BatchableContext bc, List<User> scope) {
        List<User> usersToUpdate = new List<User>();

        for (User user : scope) {
            // Get the contact's email
            if (!user.Contact.Test_Contact__c){
                String contactEmail = user.Contact.Email;
                // Update the user's email field
                user.Email = contactEmail;                
            }else{
                user.Email = user.Email.substringbeforelast('.');
            }
            usersToUpdate.add(user);
        }

        // Deactivate workflows, flows, and triggers

        try {
            // Update the users
            update usersToUpdate;
        } catch (Exception e) {
            System.debug('Error updating users: ' + e.getMessage());
        } 
    }

    // Finish method
    public void finish(Database.BatchableContext bc) {
        System.debug('Batch process completed.');
    }
}