global class UserOwnerRecordCount implements Database.Batchable<String>, Database.Stateful {

    private String userId;
    private String emailAddress;
    private Map<String, Integer> recordCounts = new Map<String, Integer>();

    global UserOwnerRecordCount(String userId, String emailAddress) {
        this.userId = userId;
        this.emailAddress = emailAddress;
    }

    global Iterable<String> start(Database.BatchableContext BC) {
        List<String> objectNames = new List<String>();
        Map<String, Schema.SObjectType> gd = Schema.getGlobalDescribe();

        for (String objName : gd.keySet()) {
            Schema.SObjectType objType = gd.get(objName);
            Schema.DescribeSObjectResult describe = objType.getDescribe();

            if (describe.isQueryable() && describe.fields.getMap().containsKey('OwnerId')) {
                objectNames.add(objName);
            }
        }

        return objectNames;
    }

    global void execute(Database.BatchableContext BC, List<String> scope) {
        for (String objName : scope) {
            try {
                String query = 'SELECT COUNT() FROM ' + objName + ' WHERE OwnerId = \'' + userId + '\'';
                Integer count = Database.countQuery(query);
                recordCounts.put(objName, count);
            } catch (Exception e) {
                System.debug('Skipping ' + objName + ': ' + e.getMessage());
            }
        }
    }

    global void finish(Database.BatchableContext BC) {
        Integer totalCount = 0;
        String body = 'Record count for user ID: ' + userId + '\n\n';

        for (String objName : recordCounts.keySet()) {
            Integer count = recordCounts.get(objName);
            totalCount += count;
            if(count > 0)
            body += objName + ': ' + count + '\n';
        }

        body += '\nTotal Records Owned: ' + totalCount;

        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setToAddresses(new String[] { emailAddress });
        mail.setSubject('Salesforce Record Ownership Summary');
        mail.setPlainTextBody(body);
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
    }
}