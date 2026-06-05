public with sharing class GP_InvoicesController extends GP_Pagination {
   
    public List<GP_hovIntegration.hovDocument> invoicePages  {get; set;}
    public GP_hovIntegration.hovDocument[] invoiceList {get;set;}
    public boolean invoicesLoaded {get; set;}
    public string invoiceNums {get; set;}
    public boolean isMobileDetect{get;set;}
    public string invoiceNum {get;set;}
    public boolean pdfError {get; set;}
    public string date_format {get; set;}
    public string number_format {get; set;}
    public string user_locale {get;set;}
    public TA_Country__c settings {get; set;}
    public string currencyCode {get; set;}
    public contract_c__c contDetails {
  get;
  set;
 }
    public GP_InvoicesController() {
        isMobileDetect = GP_Utility.detectDevice();
        
        user_locale = GP_Utility.getLocale();
        settings = GP_Utility.getCountrySettings();
   date_format = GP_Utility.getDualDateFormat();
        contract = [select name, source__c, HOV_Invoices__c, Account__r.name, currencyIsoCode from contract_c__c where id =: ApexPages.CurrentPage().getParameters().get('contractId')];
        number_format = GP_Utility.getCurrencyFormat(contract.currencyIsoCode, settings.GP_Currency_Format__c);
        currencyCode = contract.currencyIsoCode;
        system.debug('current contract = ' + contract.Name);
        system.debug('current account = ' + contract.Account__r.name);
    }
    
    public void getInvoices(){
        invoicesLoaded = true;
        contract = [select name, source__c, HOV_Invoices__c,  Account__r.name, Account__r.Id, currencyIsoCode from contract_c__c where id =: ApexPages.CurrentPage().getParameters().get('contractId')];
        system.debug('current contract = ' + contract.Name);
        system.debug('11111111111111111111111 ' + invoicesLoaded);
        Account acc = [select id, name, CCAN__c from account where id =: contract.Account__r.id WITH USER_MODE];
        String customerNumber = acc.CCAN__c;
        GP_hovIntegration HI =  new GP_hovIntegration();
        string SourceCountry;
        
        string profitcentercode = contract.Profit_Center_Code__c;
        system.debug('current profitcentercode = ' + profitcentercode);

		string SourceDatabase = contract.source__c;
        system.debug('SourceDatabase SourceDatabase = ' + SourceDatabase);
        try {
                // system.debug('#Contract Source is: ' + contract.source__c);
                if (contract.source__c.startswith('CA'))
                {
                    SourceCountry = 'CANADA';
                }
                
            invoiceList = HI.getInvoices(contract.name,customerNumber, SourceCountry, profitcentercode, SourceDatabase );
                system.debug('#@Invoice List size: ' + invoiceList.size());
                system.debug('#@Invoice List: ' + invoiceList);
            
                //Make note of all the invoice numbers for this contract and save to HOV field.
                // this is used later on the invoice details page to decide whether or not to render a PDF link
                for (GP_hovIntegration.hovDocument inv : invoiceList){
                    invoiceNums += ',' + inv.CA_GIN;
                }
                GP_ContractSharing gpShare = new GP_ContractSharing();
                if (invoiceNums != null && (contract.HOV_Invoices__c == null || invoiceNums != contract.HOV_Invoices__c)){
                    gpShare.updateContractInvoices(contract, invoiceNums);
            }
            System.debug('the size at init ' + invoiceList.size());
            getInvoicePages();            
        }
        catch (System.CalloutException coe){
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.Unable_to_load_Invoice_Table + coe.getMessage() + '.'));
            string error = 'Summary constructor: '+ coe.getMessage() + ' Trace: ' + coe.getStackTraceString();
            system.debug('Error: ' + error);
            GP_Utility.sendEmail(error);                                               
        }       
        
    }

    public void getInvoicePages() {
            try{
            invoicePages = new List<GP_hovIntegration.hovDocument>();   
            system.debug('##@Invoice List is ' + invoiceList);                      
            if(invoiceList!=null){
                if(invoiceList.size()>0){
                            system.debug('invoice list size ' + invoiceList.size());                
                    List<GP_hovIntegration.hovDocument> workingList = new List<GP_hovIntegration.hovDocument>();                                
                    workingList.addAll(invoiceList);
                    String tmpCol = ApexPages.currentPage().getParameters().get('srtColumn');
                    String tmpDir = ApexPages.currentPage().getParameters().get('srtDir');
                    if(tmpCol!=null && tmpDir!=null && (tmpCol!=sortExpression||tmpDir!=sortDirection)) {
                        sortExpression = tmpCol;
                        sortDirection = tmpDir;
                        system.debug('SORT expr ' + sortExpression + ' dir ' + sortDirection);
                        sortList(workingList, sortExpression, sortDirection);
                        system.debug('workign list ' + workingList.size() + ' ' + workingList);
                    } else if (sortExpression != null && sortDirection != null){
                        system.debug('SORT expr ' + sortExpression + ' dir ' + sortDirection);
                        sortList(workingList, sortExpression, sortDirection);
                        system.debug('workign list ' + workingList.size() + ' ' + workingList);                     
                    }
                    total=workingList.size();
                    if(workingList.size()>0){
                        //Moving to client side pagination
                        /*
                        for(integer i=0;i<=(end_num-start_num);i++){
                            invoicePages.add(workingList[i+((page-1)*page_lim)]);  
                            //system.debug('#@Invoice Page: ' + invoicePages);                                         
                        }
                        */
                        for(GP_hovIntegration.hovDocument xp:workingList){
                               invoicePages.add(xp);
                         }
                    }                                       
                }       
            }
            }catch (Exception e){
                string error = 'getinvpages : '+ e.getMessage() + ' Trace: ' + e.getStackTraceString();
                            system.debug('Error: ' + error);
                            GP_Utility.sendEmail(error);
            } 
        }
    public static void sortList(List<GP_hovIntegration.hovDocument> items, String sortField, String order){
        try{
        List<GP_hovIntegration.hovDocument> resultList = new List<GP_hovIntegration.hovDocument>();
        
        //Create a map that can be used for sorting
        Map<object, List<GP_hovIntegration.hovDocument>> objectMap = new Map<object, List<GP_hovIntegration.hovDocument>>();
        system.debug('the sortField' + ' ' + sortField + ' ' + ' the sort order ' + ' ' + order);
        
        if(sortField == 'amount'){
                for(GP_hovIntegration.hovDocument ob : items){
                    if(objectMap.get(ob.getValDecimal(sortField)) == null){  // For non Sobject use obj.ProperyName
                        objectMap.put(ob.getValDecimal(sortField), new List<GP_hovIntegration.hovDocument>());
                    }
                    objectMap.get(ob.getValDecimal(sortField)).add(ob);
                    system.debug('the list adding' + ' ' + ob);
                }               
        } else if (sortField == 'invDate'){
                for(GP_hovIntegration.hovDocument ob : items){
                    if(objectMap.get(ob.getValDate(sortField)) == null){  // For non Sobject use obj.ProperyName
                        objectMap.put(ob.getValDate(sortField), new List<GP_hovIntegration.hovDocument>());
                    }
                    objectMap.get(ob.getValDate(sortField)).add(ob);
                    system.debug('the list adding' + ' ' + ob);
                }
        } else {
                for(GP_hovIntegration.hovDocument ob : items){
                    if(objectMap.get(ob.getValString(sortField)) == null){  // For non Sobject use obj.ProperyName
                        objectMap.put(ob.getValString(sortField), new List<GP_hovIntegration.hovDocument>());
                    }
                    objectMap.get(ob.getValString(sortField)).add(ob);
                    system.debug('the list adding' + ' ' + ob);
                }
        }                     
        //Sort the keys
        List<object> keys = new List<object>(objectMap.keySet());
        keys.sort();
        system.debug('the keys' + ' ' + keys);
        
        for(object key : keys){
            resultList.addAll(objectMap.get(key));
        }
        system.debug('the resultList ' + ' ' + resultList + ' one more time the order ' + order.toLowerCase());
        //Apply the sorted values to the source list
        items.clear();
        system.debug('the resultList ' + ' ' + items);
        if(order.toLowerCase() == 'asc'){
            for(GP_hovIntegration.hovDocument ob : resultList){
                items.add(ob);
                system.debug('in ascending ' + ' ' + items);
            }
        }else if(order.toLowerCase() == 'desc'){
            for(integer i = resultList.size()-1; i >= 0; i--){
                items.add(resultList[i]);
                system.debug('in descending' + ' ' + items);
            }
        }
        }catch (Exception e){
            string error = 'sort : '+ e.getMessage() + ' Trace: ' + e.getStackTraceString();
                        system.debug('Error: ' + error);
                        GP_Utility.sendEmail(error);
        }        
    }
    
    public PageReference getPDF(){
        try {
            system.debug('invoiceNum: ' + invoiceNum);
            GP_hovIntegration HI =  new GP_hovIntegration();
                string source = ApexPages.currentPage().getParameters().get('source');
                string isFCC = ApexPages.currentPage().getParameters().get('isFCC');
                string ProfitCode = ApexPages.currentPage().getParameters().get('ProfitCode');
                string Database = ApexPages.currentPage().getParameters().get('source');

            PageReference PageRef = HI.getPDF(invoiceNum, contract.source__c, isFCC, ProfitCode, Database); 
            if (PageRef == null){
                system.debug('Unable to load PDF: problem parsing binary' );
                pdfError = true;
            }
            return HI.getPDF(invoiceNum, contract.source__c, isFCC, ProfitCode, Database);
        }
        catch (Exception e){
            string error = 'getPDF : '+ e.getMessage() + ' Trace: ' + e.getStackTraceString();
                        system.debug('Error: ' + error);
                        GP_Utility.sendEmail(error);
                pdfError = true;
                return null;
        }
        
    }
    
}