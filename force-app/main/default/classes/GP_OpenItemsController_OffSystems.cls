public with sharing class GP_OpenItemsController_OffSystems extends GP_Pagination {

    public List <GP_OpenBIllables_Brazil.BillableType> openItems{
        get;
        set;
    }
    public List <vsDecimalOpenItem> decimalOpenItemsList {
        get;
        set;
    }
    public List <vsDecimalOpenItem> dateFilterList {
        get;
        set;
    }
    public list <vsDecimalOpenItem> openItemsPages {
        get;
        set;
    }
    public string invoiceNum {
        get;
        set;
    }
    public boolean isError {
        get;
        set;
    }
    public String isBrazil{
        get;
        set;
    } 
    public String renderAs {
        get;
        set;
    }
    public string errMessage {
        get;
        set;
    }
    public string currencyCode {
        get;
        set;
    }
    public string date_format {
        get;
        set;
    }
    public string number_format {
        get;
        set;
    }
    public TA_Country__c settings {
        get;
        set;
    }
    public Date d1 {
        get;
        set;
    }
    public Date d2 {
        get;
        set;
    }
    public boolean isMobileDetect {
        get;
        set;
    }
    public string OpenItemDetailsVerbage {
        get;
        set;
    }
    //Added by DP
    public string country {
        get;
        set;
    }
    

    Case proxyObject;
    Date startDate;
    Date endDate;

    public Case getProxyObject() {
        if (proxyObject == null) proxyObject = new Case(CurrencyIsoCode = 'BRL');
            return proxyObject;
    }

    public String DateStringProperty {
        get;
        set;
    }

    public void dateFilter() {
        if (proxyObject.Start_Date__c > proxyObject.End_Date__c) {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning, system.Label.GP_Start_Date_must_be_less_than_End_Date));
        } else if(proxyObject.Start_Date__c == null || proxyObject.End_Date__c == null) {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning, system.Label.GP_Please_enter_both_a_Start_Date_and_an_End_Date));
        }
        else{
            startDate = proxyObject.Start_Date__c;
            endDate = proxyObject.End_Date__c;
            page_num = null;
            getOpenItemsPages();
        }
    }

    public void clearDateFilter(){
        page_num = '1';
        page_size = page_size_select;
        startDate = null;
        endDate = null;
        proxyObject.Start_Date__c = null;
        proxyObject.End_Date__c = null;
        dateFilterList = null;
        getOpenItemsPages();
    }

    public GP_OpenItemsController_OffSystems() {
        renderAs = ApexPages.currentPage().getParameters().get('renderAs');
        isMobileDetect = GP_Utility.detectDevice();
        System.debug('contract here :' + contract);
        System.debug('contract here :' + contract.source__c + ' contract country code:' + contract.Country_Code__c);
        //SP ALM3016
        //string country = GP_Utility.getCountryBySource(contract.source__c, contract.Country_Code__c);
        string country = contract.source__c.substring(0, 2);
        if(country == 'UK'){
            country = 'GB';
        }
        //SP Changes end.
        settings = GP_Utility.getCountrySettings(country);
        System.debug('settings.GP_financialCorporationName__c:' + settings.GP_financialCorporationName__c);
        //date_format = settings.GP_Date_Format__c;
        date_format = GP_Utility.getDualDateFormat();
        isBrazil = '';
        //Added by DP
        TA_Country__c userCountryDetails = GP_Utility.getCountrySettings();
        if(userCountryDetails.OpenItemDetailsVerbageBrazil__c)
            isBrazil = 'Yes';
            
        number_format = GP_Utility.getCurrencyFormat(contract.currencyIsoCode, settings.GP_Currency_Format__c);
        string availInvoices = contract.HOV_Invoices__c; //Keep track of invoices we should link to PDF
        openItems = getOpenItemsHistory(contract);
        string contractCountry = contract.Source__c;
        Date chargeDueDate;
        //Added by DP
        country = GP_Utility.getCountryFromCookie();
        openItemsPages = new List <vsDecimalOpenItem> ();
        //here we convert the openItems into a list with decimal 
        //values (instead of string) for currency for standard formatting for pages     
        decimalOpenItemsList = new List <vsDecimalOpenItem> ();
        if(openItems != null){
            for (GP_OpenBIllables_Brazil.BillableType oid: openItems) {
                if(UserInfo.getLocale().startsWithIgnoreCase('en_')) {
                    decimalOpenItemsList.add(new vsDecimalOpenItem(oid.dueDate, oid.invoiceNumber, oid.InvoiceAmount));
                } 
                else {
                    decimalOpenItemsList.add(new vsDecimalOpenItem(oid.dueDate, oid.invoiceNumber, oid.InvoiceAmount));
                }
                //decimalOpenItemsList.add(new vsDecimalOpenItem(oid.dueDate,oid.lineAmount ,oid.lineTaxAmount,oid.totalDueAmount,oid.lineAmountApplied,oid.remainingAmount));
            }
            getopenItemsPages();
        }
        if(contractId != null){
            contract = Database.query('select Account__r.Name,source__c, branch__c, Branch_Code__c, name, currencyisocode, Active_Assets__c from contract_c__c where id = \'' + contractId + '\'');
        }
        if(renderAs == 'PDF'){
            renderPdf();
        }
    }

    public List <GP_OpenBIllables_Brazil.BillableType> getOpenItemsHistory(Contract_c__c contract) {
        /*
        GP_CustomerLibEbsCustomerservice.EBS_CustomerServiceExport_EBS_CustomerServiceHttpPort service = new GP_CustomerLibEbsCustomerservice.EBS_CustomerServiceExport_EBS_CustomerServiceHttpPort();
        service.timeout_x = 60000;


        GP_CustomerLibOpenbillables.OpenBillablesRequest request = new GP_CustomerLibOpenbillables.OpenBillablesRequest();
        System.debug('contract.Name:' + contract.Name);
        request.contractNumber = new list <String> {
            contract.Name
        };
        //request.contractNumber = '835-700430124';
        GP_CustomerLibOpenbillables.OpenBillablesResponse response = service.getOpenBillables(request);
        */
        GP_OpenBIllables_Brazil.iib_APP_DWH_getNonEBSOpenBillablesSOAP service = new GP_OpenBIllables_Brazil.iib_APP_DWH_getNonEBSOpenBillablesSOAP();
        service.timeout_x = 60000;

        GP_OpenBIllables_Brazil.OpenBillablesResponseType response = service.getNonEBSOpenBillables(/*'MOP50781'*/Contract.Name,'1026');
       
        System.debug('response:' + response);
        System.debug('response11:' + response.OpenBillables);
       // System.debug('response22:' + response.OpenBillablesResponseType.OpenBillables);
      //  System.debug('response:' + response.OpenBillables.Billable);
        if (response == null || response.OpenBillables == null) {
            //isError = true;
            return null;
        }
        
        currencyCode = contract.CurrencyIsoCode;

        return response.OpenBillables.Billable;
        
    }

    public void getOpenItemsPages() {
        System.debug('getOpenItemsPages');
        dateFilterList = new List <vsDecimalOpenItem> ();
        openItemsPages = new List <vsDecimalOpenItem> ();
        if (openItems != null) {
            List <vsDecimalOpenItem> workingList = new List <vsDecimalOpenItem> ();
            workingList.addAll(decimalOpenItemsList);
            String tmpCol = ApexPages.currentPage().getParameters().get('srtColumn');
            String tmpDir = ApexPages.currentPage().getParameters().get('srtDir');
            system.debug('the tmpCol' + ' ' + tmpCol + ' ' + 'the tmpDir' + ' ' + tmpDir);
            if (tmpCol != null && tmpDir != null && (tmpCol != sortExpression || tmpDir != sortDirection)) {
                sortExpression = tmpCol;
                sortDirection = tmpDir;
                system.debug('SORT expr ' + sortExpression + ' dir ' + sortDirection);
                sortList(workingList, sortExpression, sortDirection);
                system.debug('working list ' + workingList.size() + ' ' + workingList);
            } else if (sortExpression != null && sortDirection != null) {
                system.debug('SORT expr ' + sortExpression + ' dir ' + sortDirection);
                sortList(workingList, sortExpression, sortDirection);
                system.debug('working list ' + workingList.size() + ' ' + workingList);
            }
            if (workingList.size() > 0) {
                if(startDate != null && endDate != null) {
                    for (vsDecimalOpenItem OI: workingList) {
                    //if(OI.dueDatex!=null){
                        if ((OI.dueDateBR == null) || (OI.dueDateBR >= startDate && OI.dueDateBR <= endDate)) {
                        dateFilterList.add(OI);
                        }
                    //}
                    }
                    if (dateFilterList.size() == 0) {
                        total = 0;
                    } else {
                        total = dateFilterList.size();
                        //for(integer i=0;i<=(end_num-start_num);i++){
                        //    openItemsPages.add(dateFilterList[i+((page-1)*page_lim)]);                      
                        //} 
                        for (vsDecimalOpenItem xp: dateFilterList) {
                            openItemsPages.add(xp);
                        }
                    }
                } else {
                    total = workingList.size();
                    //for(integer i=0;i<=(end_num-start_num)&&i<total;i++){
                    //    openItemsPages.add(workingList[i+((page-1)*page_lim)]);
                    //system.debug('the open items pages worked' + ' ' + openItemsPages);                     
                    //}   
                    for (vsDecimalOpenItem xp: workingList) {
                        openItemsPages.add(xp);
                    }
                }
            }
        }
        system.debug('the open items ' + ' ' + openItemsPages + ' ' + openItemsPages.size());
    }

    public static void sortList(List <vsDecimalOpenItem> items, String sortField, String order) {
        List <vsDecimalOpenItem> resultList = new List <vsDecimalOpenItem> ();

        //Create a map that can be used for sorting
        Map <object, List <vsDecimalOpenItem>> objectMap = new Map <object, List <vsDecimalOpenItem>> ();

        if (sortField == 'invAmount' || sortField == 'paymentAmount') {
            for (vsDecimalOpenItem ob: items) {
                if (objectMap.get(ob.getValDecimal(sortField)) == null) { // For non Sobject use obj.ProperyName
                 objectMap.put(ob.getValDecimal(sortField), new List <vsDecimalOpenItem> ());
                }
                objectMap.get(ob.getValDecimal(sortField)).add(ob);
            }
        } else if(sortField == 'dueDate' || sortField == 'postDate') {
            for (vsDecimalOpenItem ob: items) {
                if (objectMap.get(ob.getValDate(sortField)) == null) { // For non Sobject use obj.ProperyName
                    objectMap.put(ob.getValDate(sortField), new List <vsDecimalOpenItem> ());
                }
                objectMap.get(ob.getValDate(sortField)).add(ob);
            }
        } else if (sortField == 'invNbr' || sortField == 'checkNbr') {
            for (vsDecimalOpenItem ob: items) {
                if (objectMap.get(ob.getValInteger(sortField)) == null) { // For non Sobject use obj.ProperyName
                    objectMap.put(ob.getValInteger(sortField), new List <vsDecimalOpenItem> ());
                }
                objectMap.get(ob.getValInteger(sortField)).add(ob);
            }
        } else{
            for (vsDecimalOpenItem ob: items) {
                if (objectMap.get(ob.getValString(sortField)) == null) { // For non Sobject use obj.ProperyName
                    objectMap.put(ob.getValString(sortField), new List <vsDecimalOpenItem> ());
                }
                objectMap.get(ob.getValString(sortField)).add(ob);
            }
        }
        
        //Sort the keys
        List <object> keys = new List <object> (objectMap.keySet());
        keys.sort();

        for (object key: keys) {
            resultList.addAll(objectMap.get(key));
        }

        //Apply the sorted values to the source list
        items.clear();
        if (order.toLowerCase() == 'asc') {
            for (vsDecimalOpenItem ob: resultList) {
                items.add(ob);
            }
        } else if (order.toLowerCase() == 'desc') {
            for (integer i = resultList.size() - 1; i >= 0; i--) {
                items.add(resultList[i]);
            }
        }
    }

    public void runQuery() {
        System.debug('the page size selected at runquery' + ' ' + 'page_size_select: ' + page_size_select);
        recalculatePage();
        getOpenItemsPages();
    }

    //This method is invoked when clicking on Print View button. Sets page size and displays all invoices on PDF page.
    public void renderPdf() {
        system.debug('you got here');
        page_size = string.valueOf(decimalOpenItemsList.size()); //Set page size to total payHistory size, so that all invoices displayed in PDF view.
        system.debug('you also got here');
        page_num = '1'; //Set page number to first page, so that all payHistory from first page till last page is displayed in PDF view.
        //getPayHistoryPages();

        String paramStartDate = ApexPages.currentPage().getParameters().get('startDate');
        String paramEndDate = ApexPages.currentPage().getParameters().get('endDate');

        system.debug('start date is:' + paramStartDate);
        system.debug('end date is:' + paramEndDate);

        if (paramStartDate == null || paramEndDate == null) {
            getopenitemsPages();
        } else {
            startDate = date.parse(paramStartDate);
            endDate = date.parse(paramEndDate);
            page_num = '1';
            getopenitemsPages();
        }
    }

    public PageReference printPDF() {
        renderAs = 'PDF';
        PageReference result = ApexPages.currentPage();
        result.getParameters().put('renderAs', 'PDF');
        if (startDate != null) {
            result.getParameters().put('startDate', startDate.format());
        }
        if (endDate != null) {
            result.getParameters().put('endDate', endDate.format());
        }
        result.setRedirect(true);
        return result;
    }

    public string OpenItemsVerbage {
        get {
            return GP_Utility.getOpenItemsVerbiage(GP_Utility.getUsersPortalCountry());
        }
        set {}
    }

    //Used to get list with correct formatting for dollar amounts
    /*
    public class vsDecimalOpenItem {

        public Date dueDatex {
            get;
            set;
        }
        public Decimal lineAmountx {
            get;
            set;
        }
        public Decimal lineTaxAmountx {
            get;
            set;
        }
        public Decimal totalDueAmountx {
            get;
            set;
        }
        public String invoiceLineTypex {
            get;
            set;
        }
        public Decimal lineAmountAppliedx {
            get;
            set;
        }
        public Decimal remainingAmountx {
            get;
            set;
        }

        @TestVisible private vsDecimalOpenItem(String dueDate, Decimal lineAmount, Decimal lineTaxAmount, String totalDueAmount, String invoiceLineType, String lineAmountApplied, String remainingAmount) {
            if (dueDate != null && dueDate != '')
                dueDatex = Date.valueOf(dueDate);
            lineAmountx = lineAmount;
            lineTaxAmountx = lineTaxAmount;
            if (totalDueAmount != null && totalDueAmount != '') {
                totalDueAmountx = Decimal.ValueOf(totalDueAmount);
            }
            invoiceLineTypex = invoiceLineType;
            if (lineAmountApplied != null && lineAmountApplied != '') {
                lineAmountAppliedx = Decimal.ValueOf(lineAmountApplied);
            }

            if (remainingAmount != null && remainingAmount != '') {
                remainingAmountx = Decimal.ValueOf(remainingAmount);
            }
        }

        public String getValString(String label) {
            if (label == 'invoiceLineType') {
                return invoiceLineTypex;
            }
            return null;
        }
        public Date getValDate(String label) {
            if (label == 'dueDate') {
                return dueDatex;
            }
            return null;
        }

        public Decimal getValDecimal(String label) {
            if (label == 'lineAmount') {
                return lineAmountx;
            } else if (label == 'lineTaxAmount') {
                return lineTaxAmountx;
            } else if (label == 'totalDueAmt') {
                return totalDueAmountx;
            } else if (label == 'lineAmtApplied') {
                return lineAmountAppliedx;
            } else if (label == 'remainingAmt') {
                return remainingAmountx;
            }
            return null;
        }
        public Integer getValInteger(String label) {
            return null;
        }
    }
    
    //Added by DP
    public void getOpenItemsPages() {
        System.debug('getOpenItemsPages');
        dateFilterList = new List <vsDecimalOpenItem> ();
        openItemsPages = new List <vsDecimalOpenItem> ();

        if (openItems != null) {
        List < vsDecimalOpenItem > workingList = new List < vsDecimalOpenItem > ();
        workingList.addAll(decimalOpenItemsList);
        String tmpCol = ApexPages.currentPage().getParameters().get('srtColumn');
        String tmpDir = ApexPages.currentPage().getParameters().get('srtDir');
        system.debug('the tmpCol' + ' ' + tmpCol + ' ' + 'the tmpDir' + ' ' + tmpDir);
        if (tmpCol != null && tmpDir != null && (tmpCol != sortExpression || tmpDir != sortDirection)) {
        sortExpression = tmpCol;
        sortDirection = tmpDir;
        system.debug('SORT expr ' + sortExpression + ' dir ' + sortDirection);
        sortList(workingList, sortExpression, sortDirection);
        system.debug('working list ' + workingList.size() + ' ' + workingList);
        } else if (sortExpression != null && sortDirection != null) {
        system.debug('SORT expr ' + sortExpression + ' dir ' + sortDirection);
        sortList(workingList, sortExpression, sortDirection);
        system.debug('working list ' + workingList.size() + ' ' + workingList);
        }
        if (workingList.size() > 0) {
        if (startDate != null && endDate != null) {
         for (vsDecimalOpenItem OI: workingList) {
          //if(OI.dueDatex!=null){
          if ((OI.dueDatex == null) || (OI.dueDatex >= startDate && OI.dueDatex <= endDate)) {
           dateFilterList.add(OI);
          }
          //}
         }
         if (dateFilterList.size() == 0) {
          total = 0;
         } else {
          total = dateFilterList.size();
          //for(integer i=0;i<=(end_num-start_num);i++){
          //    openItemsPages.add(dateFilterList[i+((page-1)*page_lim)]);                      
          //} 
          for (vsDecimalOpenItem xp: dateFilterList) {
           openItemsPages.add(xp);
          }
         }
        } else {
         total = workingList.size();
         //for(integer i=0;i<=(end_num-start_num)&&i<total;i++){
         //    openItemsPages.add(workingList[i+((page-1)*page_lim)]);
         //system.debug('the open items pages worked' + ' ' + openItemsPages);                     
         //}   
         for (vsDecimalOpenItem xp: workingList) {
          openItemsPages.add(xp);
         }
        }
        }
        }
         
        system.debug('the open items @@@' + ' ' + openItemsPages + ' ' + openItemsPages.size());
    }
    */
    //Used to get list with correct formatting for dollar amounts
    public class vsDecimalOpenItem {
        
        private string formattedNumbersText(Decimal i){
            String s = (i.setScale(2) + 0.001 ).format();
            return s.substring(0,s.length()-1);
        }
        public Date dueDateBR {
            get;
            set;
        }
        public String invoicenumberBR {
            get;
            set;
        }
        public Decimal invoiceAmountBR {
            get;
            set;
        }
        public String invoiceAmountBRText {
            get;
            set;
        }

        @TestVisible private vsDecimalOpenItem(String dueDate, String invoiceNumber, String InvoiceAmount) {
            if (dueDate != null && dueDate != '')
                dueDateBR = Date.valueOf(dueDate);
            invoicenumberBR = invoiceNumber;
            invoiceAmountBR = Decimal.Valueof(InvoiceAmount);
            invoiceAmountBRText = formattedNumbersText(invoiceAmountBR);
        }

        public String getValString(String label) {
            if (label == 'invoiceNumber') {
                return invoicenumberBR;
            }
            return null;
        }
        public Date getValDate(String label) {
            if (label == 'dueDate') {
                return dueDateBR;
            }
            return null;
        }

        public Decimal getValDecimal(String label) {
            if(label == 'InvoiceAmount') {
                return invoiceAmountBR;
            } 
            return null;
        }
        
        public Integer getValInteger(String label) {
            return null;
            }
    }
}