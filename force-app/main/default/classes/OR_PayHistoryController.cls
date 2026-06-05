public class OR_PayHistoryController {

    public String totalOB { get; set; }

    //Get Set variables declaration
    public datetime startTime{get; set;}
    public datetime endTime{get; set;}
    public decimal responseTime{get;set;}
    public datetime startTimeAll{get; set;}
    public datetime endTimeAll{get; set;}
    public decimal responseTimeAll{get;set;}    
    public Integer contCount{get; set;}
    public Integer totalLateCharges{get; set;}
    public String chargeCode{get; set;}
    public Boolean renderAsXls{get; set;}
    public Boolean renderAsPDF{get;set;}

    //Variables for sorting
    public static String sortExpression {get; set;}
    public static String sortDirection {get; set;}
    public String sortExp {get; set;}
    public String sortDir {get; set;}    

    //Class variables declaration.    
    transient GP_CustomerLibEbsCustomerservice.EBS_CustomerServiceExport_EBS_CustomerServiceHttpPort callService;
    transient GP_CustomerLibOpenbillables.OpenBillablesRequest req;
    transient GP_CustomerLibOpenbillables.OpenBillablesResponse phResponse;
    list<payHistoryWrapper> payHistory;
    
    Id accId;
    //String sourceDB;
    //String ccan;
    static Integer RECORDS_PER_PAGE = 10;
    Integer pageNo;

    /*  Custom exception class declaration.
     *  This custom exception is used to throw exceptions when there is any problem with Data Warehouse callout, 
     *  or processing Data Warehouse response
     */
    public class customException extends Exception{}


    //Constructor to fetch Pay History from Data Warehouse for default Charge Code.
    public OR_PayHistoryController(){
        accId = apexPages.currentPage().getParameters().get('Id');
        chargeCode = 'Open Streams';
        fetchPayHistory();
    }

    //Fetch Pay History based on selected Charge Code.
    public PageReference PayHistorySelected(){
        try{
            totalLateCharges = 0;
            totalPages = 0;
            fetchPayHistory();
        }catch(Exception e){
            apexPages.addMessage(new apexPages.Message(apexPages.Severity.ERROR, e.getMessage()));
        }
        return null;
    }

    /*  Make call to Data Warehouse. 
     *  Make Data Warehouse callout. Get reponse which contains list of Pay History information.
     */ 
    public void fetchPayHistory(){  
        try{
            startTimeAll = DateTime.Now();
            pageNo = 1;
            payHistory = new list<payHistoryWrapper>();
            callService = new GP_CustomerLibEbsCustomerservice.EBS_CustomerServiceExport_EBS_CustomerServiceHttpPort();
            callService.timeout_x = 84000;
            phResponse = new GP_CustomerLibOpenbillables.OpenBillablesResponse();
            req = new GP_CustomerLibOpenbillables.OpenBillablesRequest();

            phReqData();        //Populate request data.
            calloutDW();        //Call method to Make callout to Infolease.
            validateResponse(); //Check for erorr message from Data Warehouse and throw exception. 
            processResponse();  //Process the data received.
            endTimeAll = DateTime.Now();
            responseTimeAll = (endTimeAll.getTime() - startTimeAll.getTime());
        }catch(Exception e){
            apexPages.addMessage(new apexPages.Message(apexPages.Severity.ERROR, e.getMessage()));
        }
    }

    //Set up request data for Data Warehouse call.
    private void phReqData(){
        system.debug('charge code = ' + chargeCode);
        if (chargeCode == 'Open Invoice Groups')
            req.ByStream = 'N';
        else 
            req.ByStream = 'Y';
        system.debug('ByStream = ' + req.ByStream);
        list<String> conIds = new list<String>();
        list<Contract_c__c> contList = [Select id, Name From Contract_c__c Where (Contract_Status__c != 'DISPOSED') AND (account__c =:accId OR dealer_name__c =:accId) AND Active_Assets__c > 0];
        contCount = contList.size();
        for(Contract_c__c c: contList){
            conIds.add(c.Name);         
        }
        Account acc = [select id, CCAN__C from Account where id =: accId];
        req.customerNo = acc.CCAN__C;
        req.ContractNumber = conIds;
        /*if(conIds.size() == 0){
            throw new customException(system.label.PayHistory_No_Contracts);
        }*/
    }

    //Makes callout to Data Warehouse.
    private void calloutDW(){
        try{
            startTime = Datetime.now();
            System.debug('SOMES req:'+req);
            phResponse = callService.getOpenBillables(req);
            endTime = Datetime.now();
            responseTime = (endTime.getTime() - startTime.getTime());            
        }catch(Exception e){
            System.debug('e:'+e.getMessage());
            endTime = Datetime.now();
            responseTime = (endTime.getTime() - startTime.getTime());         
            throw new customException(system.label.PayHistory_Call_Out_Error);           
        }   
    }

    //Validate Data Warehouse response.
    private void validateResponse(){
        if(phResponse == NULL)
            throw new customException(system.label.PayHistory_No_Data);

        GP_CustomerLibEbsCustomerservice.ErrorReturn errorsRet = phResponse.ErrorReturn;
        if(errorsRet != null)
            throw new customException(system.label.PayHistory_No_Data);     
    }

    //Process Data Warehouse response.
    private void processResponse(){
        try{
            for(GP_CustomerLibOpenbillables.OpenBillablesList ph: phResponse.OpenBillablesList){
                system.debug('Rec :::' + ph.DueDate);
                    payHistory.add(new payHistoryWrapper(ph, chargeCode));
            }
            sortByField();
            totalLateCharges = payHistory.size();
            //
        }catch(Exception e){
            throw new customException(system.label.PayHistory_Processing_Error);
        }       
    }

    //Sort Pay History data based on field selected for sorting.
    public void sortByField(){
        String tmpCol = ApexPages.currentPage().getParameters().get('srtColumn');
        String tmpDir = ApexPages.currentPage().getParameters().get('srtDir');
        sortExpression = (tmpCol != NULL)? tmpCol:'ContractNumber';
        sortDirection = (tmpDir != NULL)? tmpDir:'ASC';
        sortExp = sortExpression;
        sortDir = sortDirection;
        payHistory.sort();
    }

    /*  Getter method to get data for the current page data. 
     *  Uses current page number and Records Per Page to determine the set of records to be displayed.
     */
    public list<payHistoryWrapper> getDisplay(){ 
        list<payHistoryWrapper> dispList = new list<payHistoryWrapper>();
        try{
            Integer startRec = (pageNo - 1) * RECORDS_PER_PAGE;
            Integer endRec = startRec + RECORDS_PER_PAGE;
            for(Integer i=startRec; i < endRec; i++){
                payHistoryWrapper disp = new payHistoryWrapper();
                disp = payHistory.get(i);
                dispList.add(disp);
            }
            return dispList;                
        }catch(Exception e){
            return dispList;
        }
    }

    //Set Page Numbers based on the buttons(First, Previous, Next, Last) being clicked on VF page.
    public void setPageFirst(){
        pageNo = 1;
    }
    public void setPagePrev(){
        pageNo--;
    }
    public void setPageNext(){
        pageNo++;
    }
    public void setPageLast(){
        pageNo = totalPages;
    }

    //Enable or Disable Previous and First button based on current page selection.
    public Boolean getDisablePrev(){
        return (pageNo == 1);
    }
    public Boolean getDisableNext(){
        return (pageNo == totalPages || totalPages == 0);
    }

    //Get current page number and total pages.
    public Integer getPageNo(){
        return (totalPages == 0)? 0:pageNo;
    }
    public Integer TotalPages{
        get{
            return (payHistory.size() / RECORDS_PER_PAGE) + ( math.mod(payHistory.size(), RECORDS_PER_PAGE) > 0? 1:0 );
        }
        set{}
    }
    
    //Set Excel sheet rendering.
    public void setRenderAsXls(){
        renderAsXls = true;
        pageNo = 1;
        RECORDS_PER_PAGE = totalLateCharges;
        sortExp = null;
        sortDir = null;
    }
    public void setRenderAsPDF(){
        renderAsPDF = true;
        pageNo = 1;
        RECORDS_PER_PAGE = totalLateCharges;
    }

    //Wrapper to generate Pay History data for VF page table.
    public class payHistoryWrapper implements Comparable{
        public String ContractNumber{get; set;}
        public String OperatingUnit{get; set;}
        public String LineAmount{get; set;}
        public String LineTaxAmount{get; set;}
        public String LineAmountApplied{get; set;}
        public String RemainingAmount{get; set;}
        public String TotalDue{get; set;}  
        public String LineType{get; set;}
        public String DueDate{get; set;}
        public String Aging{get; set;}
        public String InvoiceNumber{get; set;}
        public String LineTypeLocal {get; set;}
        // SP ALM2972
        public String transactionType{get;set;}

        //Contructor to format data received from Data Warehouse.
        public payHistoryWrapper(GP_CustomerLibOpenbillables.OpenBillablesList ph, string chargeCode){
            ContractNumber = ph.contractNumber;
            OperatingUnit = ph.operatingUnit;
            LineAmount = ph.lineAmount.toPlainString();
            LineTaxAmount = ph.lineTaxAmount.toPlainString();
            LineAmountApplied = ph.lineAmountApplied;
            RemainingAmount = ph.remainingAmount;
            TotalDue = ph.totalDueAmount;
            if (chargeCode == 'Open Streams')
                LineType = ph.streamTypeName;
            else 
                LineType = ph.streamGroupNameEnglish;
            DueDate = ph.dueDate;
            Aging = ph.pastduebucket;
            InvoiceNumber = ph.invoicenumber;  
            // SP ALM2972
            transactionType = ph.transactionType;
            LineTypeLocal = ph.streamGroupNameLocal;      
        }

        //Default contructor.
        public payHistoryWrapper(){
            
        }

        //Method to sort Pay History data based on selected fields for sorting.
        public Integer compareTo(Object phw){    
            payHistoryWrapper ph = (payHistoryWrapper)phw;

            try{
                sortDirection = (sortDirection == NULL)? 'ASC':sortDirection;

                //Default sort order and Contract Number sort order.
                if(sortExpression == NULL || sortExpression.equals('ContractNumber'))
                    return (ContractNumber < ph.ContractNumber && sortDirection.toLowerCase().equals('desc')) ? 1:((ContractNumber > ph.ContractNumber && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                    
                //Date fields sorting.
                else if(sortExpression.equals('DueDate')){
                    date dateNew = (ph.DueDate == NULL)? date.newInstance(1900, 1, 31):date.valueOf(ph.DueDate);
                    date dateOld = (DueDate == NULL)? date.newInstance(1900, 1, 31):date.valueOf(DueDate);
                    return (dateOld < dateNew && sortDirection.toLowerCase().equals('desc')) ? 1:((dateOld > dateNew && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                }
                //Number fields sorting.
                else if(sortExpression.equals('InvoiceNumber')){
                    decimal payAmtNew = (ph.InvoiceNumber == NULL)? 0:decimal.valueOf(ph.InvoiceNumber);
                    decimal payAmtOld = (InvoiceNumber == NULL)? 0:decimal.valueOf(InvoiceNumber);
                    return (payAmtOld < payAmtNew && sortDirection.toLowerCase().equals('desc')) ? 1:((payAmtOld > payAmtNew && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                }
                else if(sortExpression.equals('LineAmount')){
                    decimal payAmtNew = (ph.LineAmount == NULL)? 0:decimal.valueOf(ph.LineAmount);
                    decimal payAmtOld = (LineAmount == NULL)? 0:decimal.valueOf(LineAmount);
                    return (payAmtOld < payAmtNew && sortDirection.toLowerCase().equals('desc')) ? 1:((payAmtOld > payAmtNew && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                }   
                else if(sortExpression.equals('LineTaxAmount')){
                    decimal payAmtNew = (ph.LineTaxAmount == NULL)? 0:decimal.valueOf(ph.LineTaxAmount);
                    decimal payAmtOld = (LineTaxAmount == NULL)? 0:decimal.valueOf(LineTaxAmount);
                    return (payAmtOld < payAmtNew && sortDirection.toLowerCase().equals('desc')) ? 1:((payAmtOld > payAmtNew && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                }                
                else if(sortExpression.equals('LineAmountApplied')){
                    decimal payAmtNew = (ph.LineAmountApplied == NULL)? 0:decimal.valueOf(ph.LineAmountApplied);
                    decimal payAmtOld = (LineAmountApplied == NULL)? 0:decimal.valueOf(LineAmountApplied);
                    return (payAmtOld < payAmtNew && sortDirection.toLowerCase().equals('desc')) ? 1:((payAmtOld > payAmtNew && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                }
                else if(sortExpression.equals('RemainingAmount')){
                    decimal payAmtNew = (ph.RemainingAmount == NULL)? 0:decimal.valueOf(ph.RemainingAmount);
                    decimal payAmtOld = (RemainingAmount == NULL)? 0:decimal.valueOf(RemainingAmount);
                    return (payAmtOld < payAmtNew && sortDirection.toLowerCase().equals('desc')) ? 1:((payAmtOld > payAmtNew && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                }
                else if(sortExpression.equals('TotalDue')){
                    decimal payAmtNew = (ph.TotalDue == NULL)? 0:decimal.valueOf(ph.TotalDue);
                    decimal payAmtOld = (TotalDue == NULL)? 0:decimal.valueOf(TotalDue);
                    return (payAmtOld < payAmtNew && sortDirection.toLowerCase().equals('desc')) ? 1:((payAmtOld > payAmtNew && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                }
                //String fields sorting.
                else if(sortExpression.equals('LineType'))
                    return (LineType < ph.LineType && sortDirection.toLowerCase().equals('desc')) ? 1:((LineType > ph.LineType && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                else if(sortExpression.equals('LineTypeLocal'))
                    return (LineTypeLocal < ph.LineTypeLocal && sortDirection.toLowerCase().equals('desc')) ? 1:((LineTypeLocal > ph.LineTypeLocal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                else if(sortExpression.equals('Aging'))
                    return (Aging < ph.Aging && sortDirection.toLowerCase().equals('desc')) ? 1:((Aging > ph.Aging && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                // SP ALM2972 Begin
                else if(sortExpression.equals('transactionType'))
                    return (transactionType < ph.transactionType && sortDirection.toLowerCase().equals('desc')) ? 1:((transactionType > ph.transactionType && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                // SP ALM2972 End
                return 0;
            }catch(Exception e){
                apexPages.addMessage(new apexPages.Message(apexPages.Severity.ERROR, system.label.PayHistory_Sorting_Error));
                return -1;
            }
        } 
    }

    
}