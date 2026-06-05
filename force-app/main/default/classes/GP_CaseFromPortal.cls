/**************************************************************************************************** 
Description: This class creates cases from Global Portal. 
****************************************************************************************************/
public class GP_CaseFromPortal {
    //  Class variables declaration
    static Id queueId;
    static string queueEmailId;
    static Id accntId;
    static string accntCCAN;
    static Case newCase;
    static string casenum;
    static Account accntRec;
    static map < string, string > MapQueues = new map < string, string > ();
    public static final String ACCID_STARTSWITH = Schema.Account.getSObjectType().getDescribe().getKeyPrefix();
    public static final String INVOICE_DELIVERY =GC_Setting__mdt.getInstance('Invoice_Delivery').Value__c;
    public static final String CVA_SOURCEDB =GC_CVA_Setting__mdt.getInstance('CVA_Source_Database').Value__c;
    public GP_CaseFromPortal() {}
    public static string createNewCaseForAccount(String selectedAccountId, String srAbstract, String Area, String subArea, String subArea1, String Description, String Owner, String accounts, String country) {
        try {
            system.debug('Owner :::' + Owner);
            findCaseQueue(Owner.replace('-', '_'));
            Contact cont = [select email, phone, accountid from contact where id = : ([select contactId from User where id = : UserInfo.getUserId()].contactId)];
            Account acct = [select ccan__c, source__c from account where id = : cont.accountid];
            accntId = acct.Id;
            String reqBy;
            System.debug('SOMES111:' + country);
            System.debug('SOMES111:' + GP_Utility.getCountryName(country));
            
            //rmeda ca changes starts. this will create case with record type of Portfolio_Management for insurance purpose in contact us (email form) page.
            String Case_Portfolio_Management = null;  
            if(Area == 'Insurance') {
                Case_Portfolio_Management  = [Select Id from RecordType where sObjectType ='Case' AND DeveloperName=:'Portfolio_Management' ].ID;
                newCase = new Case(Origin = 'Portal', Subject = srAbstract, Description = Description, Type = Area, AccountId = accntId, ownerId = queueId, 
                                   Requested_By__c = reqBy, Sub_Type__c = subArea, Country__c = GP_Utility.getCountryName(country), Office__c = 'NABC', 
                                   Business_Division__c = 'Customer Relations', RecordTypeID = Case_Portfolio_Management);
                
            }else {
                
                newCase = new Case(Origin = 'Portal', Subject = srAbstract, Description = Description, Type = Area, AccountId = accntId, ownerId = queueId, Requested_By__c = reqBy, Sub_Type__c = subArea, Country__c = GP_Utility.getCountryName(country), Office__c = 'NABC', Business_Division__c = 'Customer Relations');
            }
            
            //rmeda ca changes ends.
            insert newCase;
            return 'Success';
        } catch (Exception e) {
            system.debug('Case insert error :::' + e.getMessage());
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            String[] toAddresses = new String[] {
                'ISCustomerPortal@cat.com'
                    };
                        mail.setToAddresses(toAddresses);
            mail.setSubject('Case creation from Customer Portal failed');
            string body = 'Case creation from customer portal failed <br/>' +
                'Case Details: <br/>' +
                'Case Type: ' + Area + '<br/>' +
                'Case Sub Type: ' + ((string.isEmpty(subArea)) ? '' : subArea) + '<br/>' +
                'Subject: ' + srAbstract + '<br/><br/>' +
                'Error Message: ' + e.getMessage();
            mail.setHtmlBody(body);
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] {
                mail
                    });
            return 'Failed';
        }
    }
    
    public static string createNewCase(String srAbstract, String Area, String subArea, String subArea1, String Description, String Owner, String contractNumber, String CCAN, String country) {
        try {
            system.debug('Owner :::' + Owner);
            findCaseQueue(Owner.replace('-', '_'));
            accntCCAN = CCAN;
            if (string.isNotEmpty(CCAN) && CCAN.contains(' ')) {
                accntCCAN = CCAN.substring(0, CCAN.indexOf(' '));
            }
            
            Contact cont = [select email, phone, accountid from contact where id = : ([select contactId from User where id = : UserInfo.getUserId()].contactId) WITH USER_MODE];
            //Account acct = [select ccan__c, source__c from account where id = : cont.accountid];
            //
            //US 18957
            list<Contract_c__c> contracts = [SELECT name, Id , Account__c FROM Contract_c__c WHERE Name =: contractNumber WITH USER_MODE];
            Account acct;
            string query = 'select name, ccan__c, source__c from account where ';
            if (contracts.size() > 0){
                id accountid = contracts[0].Account__c;
                query = query + 'id = : accountid';
            }
            //US 31126 Code change Starts
            else if (string.isNotEmpty(Area) && Area.toLowerCase().contains(INVOICE_DELIVERY)){
                query = query + 'ccan__c = \''+ String.escapeSingleQuotes(CCAN)+'\''+' AND (NOT Source__c LIKE \''+CVA_SOURCEDB+'\')';
            }
            //US 31126 Code change Ends
            else if (string.isNotEmpty(CCAN) && CCAN.startsWith(ACCID_STARTSWITH)){
                query = query + 'id = \''+ String.escapeSingleQuotes(CCAN) +'\'';
            }else{
                query = query + 'id = \''+ String.escapeSingleQuotes(cont.accountid) +'\'';
            }
            acct = Database.query(query);
           // Account acct = [select name, ccan__c, source__c from account where name = : CCAN];
            accntId = acct.Id;
            String reqBy;
            
            System.debug('SOMES111:' + country);
            System.debug('SOMES111:' + GP_Utility.getCountryName(country));
            
            //rmeda ca changes starts. this will create case with record type of Portfolio_Management for insurance purpose in contact us (email form) page.
            String Case_Portfolio_Management = null;  
            if(Area == 'Insurance') {
                Case_Portfolio_Management  = [Select Id from RecordType where sObjectType ='Case' AND DeveloperName=:'Portfolio_Management' ].ID;
                newCase = new Case(Origin = 'Portal', Subject = srAbstract, Description = Description, Type = Area, AccountId = accntId, ownerId = queueId, 
                                   Requested_By__c = reqBy, Sub_Type__c = subArea, Country__c = GP_Utility.getCountryName(country), Office__c = 'NABC', 
                                   Business_Division__c = 'Customer Relations', RecordTypeID = Case_Portfolio_Management);
            } else {
                newCase = new Case(Origin = 'Portal', Subject = srAbstract, Description = Description, Type = Area, AccountId = accntId, ownerId = queueId, Requested_By__c = reqBy, Sub_Type__c = subArea, Country__c = GP_Utility.getCountryName(country), Office__c = 'NABC', Business_Division__c = 'Customer Relations');
            }
			// update newCase values relevant to dealer CVA requests
			if(Area == System.Label.GC_CVA_Dealer_CVA_Request){
				User u = [
					SELECT 
					Id, Contact.AccountId, FPD_Division__c, Country, 
					Portal_Country__c, FPD_Office__c, CurrencyIsoCode
					FROM User
					WHERE Id =: UserInfo.getUserId()
				];
				String userCountry = (u.Portal_Country__c!=null) ? u.Portal_Country__c : u.Country;
				if(userCountry!=null){
					if(userCountry.length()==2){
						userCountry = GP_Utility.getCountryName(userCountry);
					}
					newCase.Country__c = userCountry;
				}
				newCase.AccountId = u.Contact.AccountId;
				newCase.CurrencyISOCode = u.CurrencyISOCode;
				newCase.FPD_Division__c = u.FPD_Division__c;
				newCase.FPD_Office__c = u.FPD_Office__c;
				newCase.Dealer_Name__c = u.Contact.AccountId;
			}
            //rmeda ca changes ends.
            insert newCase;
             return 'Success';
        } catch (Exception e) {
            system.debug('Case insert error :::' + e.getMessage());
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            String[] toAddresses = new String[] {
                'ISCustomerPortal@cat.com'
                    };
                        mail.setToAddresses(toAddresses);
            mail.setSubject('Case creation from Customer Portal failed');
            string body = 'Case creation from customer portal failed <br/>' +
                'Case Details: <br/>' +
                'Case Type: ' + Area + '<br/>' +
                'Case Sub Type: ' + ((string.isEmpty(subArea)) ? '' : subArea) + '<br/>' +
                'Subject: ' + srAbstract + '<br/><br/>' +
                'Error Message: ' + e.getMessage();
            mail.setHtmlBody(body);
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] {
                mail
                    });
            return 'Failed';
        }
    }
    
    //  Find queue Id and set it as Case owner.
    static void findCaseQueue(string Owner) {
        System.debug('Owner:' + Owner);
        Group groupRec = [Select g.Email, g.Type, g.OwnerId, g.Name, g.Id, g.DeveloperName From Group g Where type = 'Queue'
                          and g.DeveloperName = : Owner
                         ];
        queueId = groupRec.Id;
        queueEmailId = groupRec.Email;
    }
}