global with sharing class ExpiringLeases_Batch implements Database.Batchable<SObject>, Database.AllowsCallouts, Database.Stateful  {
    global Database.QueryLocator start(Database.BatchableContext bc) {
        Date dateDurationTermination = System.today().addDays(-180);
        date todayDate = System.today();
        
        Expiring_Leases_Filter__mdt custMeta =[select id, Case_Status__c, Case_Type__c, Contract_Status_Code__c, Dealer_Code__c, Product_Code__c, Product_Description__c, Stream_Type__c, Product_Name__c, Regional_Office__c, Source_Database__c,Confidentiality__c,Regional_Office_1__c, Contract_Status_Code_1__c from Expiring_Leases_Filter__mdt where developername='Filters'];
        String[] caseStatus = custMeta.Case_Status__c.split(',');
        String[] caseType = custMeta.Case_Type__c.split(',');
        String[] contStatusCode = custMeta.Contract_Status_Code__c.split(',');
        String[] dealerCode = custMeta.Dealer_Code__c.split(',');
        String productCode = custMeta.Product_Code__c;
        String productdescription = custMeta.Product_Description__c;
        String[] productName = custMeta.Product_Name__c.split(',');
        String[] regionalOffice = custMeta.Regional_Office__c.split(',');
        String[] sourceDatabase = custMeta.Source_Database__c.split(',');
        String streamType = custMeta.Stream_Type__c;
        String regionalOffice1 = custMeta.Regional_Office_1__c;
        String contStatusCode1 = custMeta.Contract_Status_Code_1__c;
        String regionalOfficeQuery = '';
        String conStatusQuery = '';
        Boolean Confidentiality = custMeta.Confidentiality__c;    

        String query = 'select id, Name, DealerName__c,Account__c,Account__r.Name,Account__r.Account_Country__c, Contract_Status__c, Contract_Country__c,  Termination_Date__c,  Contract_Address__c,  Contract_City__c,  Contract_State_Province__c, Book_Classification__c,  Contract_Zip_Postal_Code__c, Country_Code__c, (select id,Name,Year__c, Model__c, SerialNumber__c, Current_Hours__c,Dealer_Code_new__c,EPP_Information__c,EPP_Expiration_Date__c,Manufacturer__c,ProductFamily__c,Primary_Asset_State__c  from Assets2__r where (Purchase_Option_Amount__c < 1 OR Purchase_Option_Amount__c > 110) AND ProductFamily__c !='+ productCode + ' AND ' + 'Dealer_Code_new__c NOT IN'+ dealerCode +'),(select id,Case__r.Status,Case__r.Type,Case__r.Subject,toLabel(Case__r.Sub_Type__c),toLabel(Case__r.Sub_Type_1__c) from CaseContracts__r where (Case__r.Status  IN'+ caseStatus + ') AND (Case__r.Type IN ' + caseType + ')) , (select id,name,Stream_Type__c from Open_Billables__r WHERE Stream_Type__c = '+streamType+'), Contract_Type__c from Contract_c__c where  Active_Assets__c > 0 AND (Termination_Date__c >= :todayDate AND Termination_Date__c <= NEXT_N_MONTHS:6) AND ( Product_Name__c IN '+ productName + ') AND Account__r.Confidentiality_Agmt__c = ' + Confidentiality + ' AND (SOURCE__c IN '+ sourceDatabase + ') AND (Regional_Office__c LIKE \'%'+regionalOffice1+'%\'';
        
        for(String ro : regionalOffice)
        {
            regionalOfficeQuery += ' OR Regional_Office__c LIKE \'%'+ro+'%\'';
        }
       
        query +=regionalOfficeQuery + ') AND (Product_Description__c LIKE \'%'+productDescription+'%\') AND (Contract_Status__c LIKE \'%'+contStatusCode1+'%\'';
        
        for(String co : contStatusCode)
        {
            conStatusQuery += ' OR Contract_Status__c LIKE \'%'+co+'%\'';
        }
       
        query += conStatusQuery + ')';
        return Database.getQueryLocator(query);
    }
    global void execute(Database.BatchableContext bc, List<sObject> scope)
    {
        
        List<Contract_c__c> scopeList = new List<Contract_c__c> ();
        for(Contract_c__c s:(List<Contract_c__c>)scope)
        {
            scopeList.add(s);
        }
        System.debug('List size is'+scopeList.size());
        ExpiringLeasesController controller = new ExpiringLeasesController();
        String payload =  controller.getContracts(scopeList);
        HttpRequest request = new HttpRequest();
        HttpResponse response = new HttpResponse();
        Http http= new Http();
        request.setEndpoint('callout:GISDataPower_FPDMiddleware_ExpiringLeases');
        request.setmethod('POST');
        request.setTimeout(120000);
        
        request.setBody(payload);
        System.debug('Request:'+request.getBody());
        try {
            response = http.send(request);
            System.debug(response.toString());
        } catch(System.CalloutException e) {
            System.debug('Callout error: '+ e.getMessage());
            System.debug(response.toString());
        }
    }
    global void finish(Database.BatchableContext bc)
    {
        
    }
}