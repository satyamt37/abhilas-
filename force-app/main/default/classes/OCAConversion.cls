/**
 * Created by dvieser on 2019-01-17.
 */

public with sharing class OCAConversion {

    public static void convert() {

        List<Online_Credit_Application__c> creditApplications = [SELECT Account__c, ACN__c, Bank_Reference_1_Account_Number__c, Bank_Reference_1_Average_Balance__c, Bank_Reference_1_Contact_Last_Name__c, Bank_Reference_1_Contact_Name__c, Bank_Reference_1_Contact_Number__c, Bank_Reference_1_Name__c, Bank_Reference_2_Account_Number__c, Bank_Reference_2_Average_Balance__c, Bank_Reference_2_Contact_Last_Name__c, Bank_Reference_2_Contact_Name__c, Bank_Reference_2_Contact_Number__c, Bank_Reference_2_Name__c, Bankruptcy_Description__c, Business_Contact__c, ConnectionReceivedId, ConnectionSentId, CreatedById, CreatedDate, Credit_Amount__c, CurrencyIsoCode, Federal_Tax_ID_Number__c, Id, IsDeleted, LastActivityDate, LastModifiedById, LastModifiedDate, Name, Opportunity__c, Owner_1__c, Owner_1_Annual_Income__c, Owner_1_Date_of_Birth__c, Owner_1_Drivers_Licence_Number__c, Owner_1_Drivers_License_Country__c, Owner_1_Drivers_License_State__c, Owner_1_Net_Worth__c, Owner_1_of_Ownership__c, Owner_1_Signed__c, Owner_1_Social_Security_Number__c, Owner_1_Total_Net_Personal_Assets__c, Owner_1_Total_Net_Personal_Liabilities__c, Owner_2__c, Owner_2_Annual_Income__c, Owner_2_Date_of_Birth__c, Owner_2_Drivers_Licence_Number__c, Owner_2_Drivers_License_Country__c, Owner_2_Drivers_License_State__c, Owner_2_Net_Worth__c, Owner_2_of_Ownership__c, Owner_2_Signed__c, Owner_2_Social_Security_Number__c, Owner_2_Total_Net_Personal_Assets__c, Owner_2_Total_Net_Personal_Liabilities__c, Owner_3__c, Owner_3_Annual_Income__c, Owner_3_Date_of_Birth__c, Owner_3_Drivers_Licence_Number__c, Owner_3_Drivers_License_Country__c, Owner_3_Drivers_License_State__c, Owner_3_Net_Worth__c, Owner_3_of_Ownership__c, Owner_3_Signed__c, Owner_3_Social_Security_Number__c, Owner_3_Total_Net_Personal_Assets__c, Owner_3_Total_Net_Personal_Liabilities__c, Owner_4__c, Owner_4_Annual_Income__c, Owner_4_Date_of_Birth__c, Owner_4_Drivers_Licence_Number__c, Owner_4_Drivers_License_Country__c, Owner_4_Drivers_License_State__c, Owner_4_Net_Worth__c, Owner_4_of_Ownership__c, Owner_4_Signed__c, Owner_4_Social_Security_Number__c, Owner_4_Total_Net_Personal_Assets__c, Owner_4_Total_Net_Personal_Liabilities__c, OwnerId, Prior_Bankruptcy__c, Sales_Tax_Exempt__c, Status__c, Submitter_is_Owner__c, SystemModstamp, Type_of_Equipment__c, Owner_1__r.OwnerId, Owner_2__r.OwnerId, Owner_3__r.OwnerId, Owner_4__r.OwnerId FROM Online_Credit_Application__c];

        List<Online_Credit_Application_Owner__c> onlineCreditApplicationOwnersList = [select Online_Credit_Application__r.Id from Online_Credit_Application_Owner__c];
        Set<Id> onlineCreditApplicationOwners = new Set<Id>();
        for (Online_Credit_Application_Owner__c onlineCreditApplicationOwner : onlineCreditApplicationOwnersList) {
            if (onlineCreditApplicationOwner.Online_Credit_Application__r.Id != null) {
                onlineCreditApplicationOwners.add(onlineCreditApplicationOwner.Online_Credit_Application__r.Id);
            }
        }
        System.debug('Previous Translated Owners = ' + onlineCreditApplicationOwners);

        List<Online_Credit_Application_Bank_Reference__c> onlineCreditApplicationBanksList = [select Online_Credit_Application__r.Id from Online_Credit_Application_Bank_Reference__c];
        Set<Id> onlineCreditApplicationBanks = new Set<Id>();
        for (Online_Credit_Application_Bank_Reference__c onlineCreditApplicationBank : onlineCreditApplicationBanksList) {
            if (onlineCreditApplicationBank.Online_Credit_Application__r.Id != null) {
                onlineCreditApplicationBanks.add(onlineCreditApplicationBank.Online_Credit_Application__r.Id);
            }
        }
        System.debug('Previous Translated Banks = ' + onlineCreditApplicationBanks);

        Set<Id> ownerContactIds = new Set<Id>();
        for (Online_Credit_Application__c creditApplication : creditApplications) {
            //ownerContactIds.add(creditApplication.OwnerId);
            if (creditApplication.Owner_1__c != null) {
                ownerContactIds.add(creditApplication.Owner_1__c);
            }
            if (creditApplication.Owner_2__c != null) {
                ownerContactIds.add(creditApplication.Owner_2__c);
            }
            if (creditApplication.Owner_3__c != null) {
                ownerContactIds.add(creditApplication.Owner_3__c);
            }
            if (creditApplication.Owner_4__c != null) {
                ownerContactIds.add(creditApplication.Owner_4__c);
            }
        }

        List<User> userList = [SELECT Id, ContactId FROM User where ContactId IN :ownerContactIds];
        Map<Id, User> userContactMap = new Map<Id, User>();
        for (User user : userList) {
            userContactMap.put(user.ContactId, user);
        }
        System.debug('Contact List = ' + userContactMap);

        List<Online_Credit_Application_Owner__c> creditApplicationOwners = new List<Online_Credit_Application_Owner__c>();
        List<Online_Credit_Application_Bank_Reference__c> bankReferences = new List<Online_Credit_Application_Bank_Reference__c>();

        for (Online_Credit_Application__c creditApplication : creditApplications) {

            // If credit application hasn't been converted to new structure
            if (!onlineCreditApplicationOwners.contains(creditApplication.Id)) {
                // OWNER 1
                if (creditApplication.Owner_1__c != null) {
                    Online_Credit_Application_Owner__c owner = new Online_Credit_Application_Owner__c();
                    owner.Annual_Income__c = creditApplication.Owner_1_Annual_Income__c;
                    owner.Application_Status__c = creditApplication.Status__c;
                    owner.Contact__c = creditApplication.Owner_1__c;
                    owner.CurrencyIsoCode = creditApplication.CurrencyIsoCode;
                    owner.Date_of_Birth__c = creditApplication.Owner_1_Date_of_Birth__c;
                    owner.Drivers_Licence_Number__c = creditApplication.Owner_1_Drivers_Licence_Number__c;
                    owner.Drivers_License_Country__c = creditApplication.Owner_1_Drivers_License_Country__c;
                    owner.Drivers_License_State__c = creditApplication.Owner_1_Drivers_License_State__c;
                    owner.Net_Worth__c = creditApplication.Owner_1_Net_Worth__c;
                    owner.of_Ownership__c = creditApplication.Owner_1_of_Ownership__c;
                    owner.Online_Credit_Application__c = creditApplication.Id;
                    owner.Signed__c = creditApplication.Owner_1_Signed__c;
                    owner.Social_Security_Number__c = creditApplication.Owner_1_Social_Security_Number__c;
                    owner.Total_Net_Personal_Assets__c = creditApplication.Owner_1_Total_Net_Personal_Assets__c;
                    owner.Total_Net_Personal_Liabilities__c = creditApplication.Owner_1_Total_Net_Personal_Liabilities__c;

                    // If the OCA is in progress, Owner owner should be the user who created the OCA If the OCA != In progress, owner should be user related to the contact (if the user is registered) or the owner of the OCA
                    User userOwner = userContactMap.get(creditApplication.Owner_1__c);
                    if (creditApplication.Status__c != 'In Progress' && userOwner != null) {
                        owner.OwnerId = userOwner.Id;
                    } else {
                        owner.OwnerId = creditApplication.OwnerId;
                    }

                    // if the OCA record owner is the same as Owner1, then the submitter is an owner
                    if(userOwner != null && userOwner.Id == creditApplication.OwnerId){
                        creditApplication.Submitter_is_Owner__c = true;
                    }

                    // if any of the personal information fields are non-null set the submitter has owner information to true
                    if (owner.Date_of_Birth__c != null || owner.Social_Security_Number__c != null || owner.Drivers_Licence_Number__c != null || owner.Drivers_License_Country__c != null || owner.Drivers_License_State__c != null || owner.of_Ownership__c != null || owner.Total_Net_Personal_Assets__c != null || owner.Total_Net_Personal_Liabilities__c != null || owner.Net_Worth__c != null || owner.Annual_Income__c != null) {
                        owner.Submitter_has_Owner_Information__c = true;
                    } else {
                        owner.Submitter_has_Owner_Information__c = false;
                    }

                    creditApplicationOwners.add(owner);
                }

                // OWNER 2
                if (creditApplication.Owner_2__c != null) {
                    Online_Credit_Application_Owner__c owner = new Online_Credit_Application_Owner__c();
                    owner.Annual_Income__c = creditApplication.Owner_2_Annual_Income__c;
                    owner.Application_Status__c = creditApplication.Status__c;
                    owner.Contact__c = creditApplication.Owner_2__c;
                    owner.CurrencyIsoCode = creditApplication.CurrencyIsoCode;
                    owner.Date_of_Birth__c = creditApplication.Owner_2_Date_of_Birth__c;
                    owner.Drivers_Licence_Number__c = creditApplication.Owner_2_Drivers_Licence_Number__c;
                    owner.Drivers_License_Country__c = creditApplication.Owner_2_Drivers_License_Country__c;
                    owner.Drivers_License_State__c = creditApplication.Owner_2_Drivers_License_State__c;
                    owner.Net_Worth__c = creditApplication.Owner_2_Net_Worth__c;
                    owner.of_Ownership__c = creditApplication.Owner_2_of_Ownership__c;
                    owner.Online_Credit_Application__c = creditApplication.Id;
                    owner.Signed__c = creditApplication.Owner_2_Signed__c;
                    owner.Social_Security_Number__c = creditApplication.Owner_2_Social_Security_Number__c;
                    owner.Total_Net_Personal_Assets__c = creditApplication.Owner_2_Total_Net_Personal_Assets__c;
                    owner.Total_Net_Personal_Liabilities__c = creditApplication.Owner_2_Total_Net_Personal_Liabilities__c;

                    // If the OCA is in progress, Owner owner should be the user who created the OCA If the OCA != In progress, owner should be user related to the contact (if the user is registered) or the owner of the OCA
                    User userOwner = userContactMap.get(creditApplication.Owner_2__c);
                    if (creditApplication.Status__c != 'In Progress' && userOwner != null) {
                        owner.OwnerId = userOwner.Id;
                    } else {
                        owner.OwnerId = creditApplication.OwnerId;
                    }

                    // if the OCA record owner is the same as Owner2, then the submitter is an owner
                    if(userOwner != null && userOwner.Id == creditApplication.OwnerId){
                        creditApplication.Submitter_is_Owner__c = true;
                    }

                    // if any of the personal information fields are non-null set the submitter has owner information to true
                    if (owner.Date_of_Birth__c != null || owner.Social_Security_Number__c != null || owner.Drivers_Licence_Number__c != null || owner.Drivers_License_Country__c != null || owner.Drivers_License_State__c != null || owner.of_Ownership__c != null || owner.Total_Net_Personal_Assets__c != null || owner.Total_Net_Personal_Liabilities__c != null || owner.Net_Worth__c != null || owner.Annual_Income__c != null) {
                        owner.Submitter_has_Owner_Information__c = true;
                    } else {
                        owner.Submitter_has_Owner_Information__c = false;
                    }

                    creditApplicationOwners.add(owner);
                }

                // OWNER 3
                if (creditApplication.Owner_3__c != null) {
                    Online_Credit_Application_Owner__c owner = new Online_Credit_Application_Owner__c();
                    owner.Annual_Income__c = creditApplication.Owner_3_Annual_Income__c;
                    owner.Application_Status__c = creditApplication.Status__c;
                    owner.Contact__c = creditApplication.Owner_3__c;
                    owner.CurrencyIsoCode = creditApplication.CurrencyIsoCode;
                    owner.Date_of_Birth__c = creditApplication.Owner_3_Date_of_Birth__c;
                    owner.Drivers_Licence_Number__c = creditApplication.Owner_3_Drivers_Licence_Number__c;
                    owner.Drivers_License_Country__c = creditApplication.Owner_3_Drivers_License_Country__c;
                    owner.Drivers_License_State__c = creditApplication.Owner_3_Drivers_License_State__c;
                    owner.Net_Worth__c = creditApplication.Owner_3_Net_Worth__c;
                    owner.of_Ownership__c = creditApplication.Owner_3_of_Ownership__c;
                    owner.Online_Credit_Application__c = creditApplication.Id;
                    owner.Signed__c = creditApplication.Owner_3_Signed__c;
                    owner.Social_Security_Number__c = creditApplication.Owner_3_Social_Security_Number__c;
                    owner.Total_Net_Personal_Assets__c = creditApplication.Owner_3_Total_Net_Personal_Assets__c;
                    owner.Total_Net_Personal_Liabilities__c = creditApplication.Owner_3_Total_Net_Personal_Liabilities__c;

                    // If the OCA is in progress, Owner owner should be the user who created the OCA If the OCA != In progress, owner should be user related to the contact (if the user is registered) or the owner of the OCA
                    User userOwner = userContactMap.get(creditApplication.Owner_3__c);
                    if (creditApplication.Status__c != 'In Progress' && userOwner != null) {
                        owner.OwnerId = userOwner.Id;
                    } else {
                        owner.OwnerId = creditApplication.OwnerId;
                    }

                    // if the OCA record owner is the same as Owner3, then the submitter is an owner
                    if(userOwner != null && userOwner.Id == creditApplication.OwnerId){
                        creditApplication.Submitter_is_Owner__c = true;
                    }

                    // if any of the personal information fields are non-null set the submitter has owner information to true
                    if (owner.Date_of_Birth__c != null || owner.Social_Security_Number__c != null || owner.Drivers_Licence_Number__c != null || owner.Drivers_License_Country__c != null || owner.Drivers_License_State__c != null || owner.of_Ownership__c != null || owner.Total_Net_Personal_Assets__c != null || owner.Total_Net_Personal_Liabilities__c != null || owner.Net_Worth__c != null || owner.Annual_Income__c != null) {
                        owner.Submitter_has_Owner_Information__c = true;
                    } else {
                        owner.Submitter_has_Owner_Information__c = false;
                    }

                    creditApplicationOwners.add(owner);
                }

                // OWNER 4
                if (creditApplication.Owner_4__c != null) {
                    Online_Credit_Application_Owner__c owner = new Online_Credit_Application_Owner__c();
                    owner.Annual_Income__c = creditApplication.Owner_4_Annual_Income__c;
                    owner.Application_Status__c = creditApplication.Status__c;
                    owner.Contact__c = creditApplication.Owner_4__c;
                    owner.CurrencyIsoCode = creditApplication.CurrencyIsoCode;
                    owner.Date_of_Birth__c = creditApplication.Owner_4_Date_of_Birth__c;
                    owner.Drivers_Licence_Number__c = creditApplication.Owner_4_Drivers_Licence_Number__c;
                    owner.Drivers_License_Country__c = creditApplication.Owner_4_Drivers_License_Country__c;
                    owner.Drivers_License_State__c = creditApplication.Owner_4_Drivers_License_State__c;
                    owner.Net_Worth__c = creditApplication.Owner_4_Net_Worth__c;
                    owner.of_Ownership__c = creditApplication.Owner_4_of_Ownership__c;
                    owner.Online_Credit_Application__c = creditApplication.Id;
                    owner.Signed__c = creditApplication.Owner_4_Signed__c;
                    owner.Social_Security_Number__c = creditApplication.Owner_4_Social_Security_Number__c;
                    owner.Total_Net_Personal_Assets__c = creditApplication.Owner_4_Total_Net_Personal_Assets__c;
                    owner.Total_Net_Personal_Liabilities__c = creditApplication.Owner_4_Total_Net_Personal_Liabilities__c;

                    // If the OCA is in progress, Owner owner should be the user who created the OCA If the OCA != In progress, owner should be user related to the contact (if the user is registered) or the owner of the OCA
                    User userOwner = userContactMap.get(creditApplication.Owner_4__c);
                    if (creditApplication.Status__c != 'In Progress' && userOwner != null) {
                        owner.OwnerId = userOwner.Id;
                    } else {
                        owner.OwnerId = creditApplication.OwnerId;
                    }

                    // if the OCA record owner is the same as Owner4, then the submitter is an owner
                    if(userOwner != null && userOwner.Id == creditApplication.OwnerId){
                        creditApplication.Submitter_is_Owner__c = true;
                    }

                    // if any of the personal information fields are non-null set the submitter has owner information to true
                    if (owner.Date_of_Birth__c != null || owner.Social_Security_Number__c != null || owner.Drivers_Licence_Number__c != null || owner.Drivers_License_Country__c != null || owner.Drivers_License_State__c != null || owner.of_Ownership__c != null || owner.Total_Net_Personal_Assets__c != null || owner.Total_Net_Personal_Liabilities__c != null || owner.Net_Worth__c != null || owner.Annual_Income__c != null) {
                        owner.Submitter_has_Owner_Information__c = true;
                    } else {
                        owner.Submitter_has_Owner_Information__c = false;
                    }

                    creditApplicationOwners.add(owner);
                }

                if (creditApplication.Bank_Reference_1_Account_Number__c != null) {
                    Online_Credit_Application_Bank_Reference__c bankReference = new Online_Credit_Application_Bank_Reference__c();
                    bankReference.Account_Number__c = creditApplication.Bank_Reference_1_Account_Number__c;
                    bankReference.Average_Balance__c = creditApplication.Bank_Reference_1_Average_Balance__c;
                    bankReference.Bank_Name__c = creditApplication.Bank_Reference_1_Name__c;
                    bankReference.Contact_First_Name__c = creditApplication.Bank_Reference_1_Contact_Name__c;
                    bankReference.Contact_Last_Name__c = creditApplication.Bank_Reference_1_Contact_Last_Name__c;
                    bankReference.Contact_Number__c = creditApplication.Bank_Reference_1_Contact_Number__c;
                    bankReference.CurrencyIsoCode = creditApplication.CurrencyIsoCode;
                    bankReference.Online_Credit_Application__c = creditApplication.Id;

                    bankReferences.add(bankReference);
                }

                if (creditApplication.Bank_Reference_2_Account_Number__c != null) {
                    Online_Credit_Application_Bank_Reference__c bankReference = new Online_Credit_Application_Bank_Reference__c();
                    bankReference.Account_Number__c = creditApplication.Bank_Reference_2_Account_Number__c;
                    bankReference.Average_Balance__c = creditApplication.Bank_Reference_2_Average_Balance__c;
                    bankReference.Bank_Name__c = creditApplication.Bank_Reference_2_Name__c;
                    bankReference.Contact_First_Name__c = creditApplication.Bank_Reference_2_Contact_Name__c;
                    bankReference.Contact_Last_Name__c = creditApplication.Bank_Reference_2_Contact_Last_Name__c;
                    bankReference.Contact_Number__c = creditApplication.Bank_Reference_2_Contact_Number__c;
                    bankReference.CurrencyIsoCode = creditApplication.CurrencyIsoCode;
                    bankReference.Online_Credit_Application__c = creditApplication.Id;

                    bankReferences.add(bankReference);
                }
            }
        }

        System.debug('New Owners = ' + creditApplicationOwners.size());
        System.debug(creditApplicationOwners);
        System.debug('New Bank Refernces = ' + bankReferences.size());
        System.debug(bankReferences);
        System.debug('Updated Credit Applications = ' + creditApplications.size());
        System.debug(creditApplications);

        insert(creditApplicationOwners);
        insert(bankReferences);
        upsert(creditApplications);
    }
}