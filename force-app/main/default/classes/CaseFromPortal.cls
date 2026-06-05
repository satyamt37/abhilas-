/****************************************************************************************************
 *  Description: This class creates cases from Customer Portal.
 *  Created By: 
 *  Created Date: 02/17/2013 
 *  Revision History:
 *  Date        Modified by     Modification Details
 *  02/17/2013  Bala Krishna    Created.
 ****************************************************************************************************/
public class CaseFromPortal {
    //  Class variables declaration
    static Id queueId;
    static string queueEmailId;
    static Id accntId;
    static string accntCCAN;
    static Case newCase;
    static string casenum;
    static Account accntRec;
    static map<string, string> MapQueues = new map<string, string>();

    public CaseFromPortal(){}

    //  Thsi method creates case from Customer Portal.
    public static string createNewCase(String srAbstract, String Area, String subArea, String subArea1, String Description, String Owner, String SRNumber, 
            String orgID, String contractNumber, String CCAN, String country){
        try{
            system.debug('Owner :::' + Owner);
            findCaseQueue(Owner.replace('-', '_'));   //Get qeuue ID and queue email for the case.
            accntCCAN = CCAN;
            if(string.isNotEmpty(CCAN) && CCAN.contains(' ')){      //If CCAN contains space, then take first part of the CCAN variable.
                accntCCAN = CCAN.substring(0,CCAN.indexOf(' '));
            }
			//get office and division by user locale
			string div = '';
			string off = '';
			
			if (userinfo.getLocale().contains('US')){
				div = 'NA';
				off = 'NABC';
			}else if (userinfo.getLocale().contains('CA')){
				div = 'NA';
				off = 'CA';
			}
			
			
            //  Get current Portal users Account.
            // accntRec = [Select Id , Name From Account Where CCAN__c = :accntCCAN and SOURCE__c = :country];
            Contact cont = [select email, phone, accountid from contact where id = :([select contactId from User where id = :UserInfo.getUserId()].contactId)];
            Account acct = [select ccan__c, source__c from account where id = :cont.accountid]; 
            accntId = acct.Id;
            String reqBy;
            if(Area == 'Buyout'){       //Add default Requested By field value and add contract number to description. 
                reqBy = 'CFSC';
                if(string.isNotEmpty(contractNumber)){
                    Description = Description + '\n' + contractNumber; 
                }
            }

            String Case_Portfolio_Management = null;  //rmeda ALM 1583 01/12/2017 if purpose is insurence in email form of portal then only case will created with record type of Portfolio_Management.
            if(Area == 'Insurance') {
                 Case_Portfolio_Management  = [Select Id from RecordType where sObjectType ='Case' AND DeveloperName=:'Portfolio_Management' ].ID;
                 newCase = new Case(Origin = 'Portal', Subject = srAbstract, Description = Description, Type = Area, AccountId = accntId, ownerId = queueId, 
                 						Requested_By__c = reqBy, Sub_Type__c = subArea, Country__c = country, Office__c = 'NABC', 
                 						Business_Division__c = 'Customer Relations', RecordTypeID = Case_Portfolio_Management,
                 						FPD_Division__c = div, FPD_Office__c = off);
            
            }else {
                 newCase = new Case(Origin = 'Portal', Subject = srAbstract, Description = Description, Type = Area, AccountId = accntId, ownerId = queueId, Requested_By__c = reqBy, 
                 						Sub_Type__c = subArea, Country__c = country, Office__c = 'NABC', Business_Division__c = 'Customer Relations',
                 						FPD_Division__c = div, FPD_Office__c = off);
            
            }// rmeda ALM 1583 01/13/2017 changes ends.
            insert newCase;

            // sendNotificationToQueue();   //Send email notification.          
            return 'Success';
        }catch(Exception e){        //When case creation fails for any reason, Notify admin with Customer details.
            system.debug('Case insert error :::' + e.getMessage());
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            String[] toAddresses = new String[] {'ISCustomerPortal@cat.com'};
            mail.setToAddresses(toAddresses);
            mail.setSubject('Case creation from Customer Portal failed');
            string body = 'Case creation from customer portal failed <br/>' +
                    'Case Details: <br/>' +
                    'Case Type: ' + Area + '<br/>' +
                    'Case Sub Type: ' + ((string.isEmpty(subArea))? '' : subArea ) + '<br/>' +
                    'Subject: ' + srAbstract + '<br/><br/>' +
                    'Error Message: ' + e.getMessage();                                
            mail.setHtmlBody(body);
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
            return 'Failed';

        }
    }

    //  Find queue Id and set it as Case owner.
    static void findCaseQueue(string Owner){
        Group groupRec = [Select g.Email, g.Type, g.OwnerId, g.Name, g.Id, g.DeveloperName From Group g Where type ='Queue' and g.DeveloperName = :Owner ];
        queueId = groupRec.Id;
        queueEmailId = groupRec.Email;
    }
}