/****************************************************************************************************
 *  Description: Call Data Warehouse to get Pay History information for the specified Account.
 *  Created By: Infosys Ltd
 *  Created Date: 03/27/2014
 *  Revision History:
 *  Date        Modified by     Modification Details
 *  03/27/2014  Infosys Ltd.    Created.
 ****************************************************************************************************/
public class PayHistoryPerChargeCode { 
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
    transient customerservicelibCustomerservice.CustomerServiceExport1_CustomerServiceHttpPort callService;
    transient customerservicePayhistoryperchargecoder.PayHistoryPerChargeCodeResponse phResponse;
    transient customerservicePayhistoryperchargecoder.PayHistoryPerChargeCodeRequest req;
    list<payHistoryWrapper> payHistory;
    Id accId;
    String sourceDB;
    String ccan;
    static Integer RECORDS_PER_PAGE = 10;
    Integer pageNo;

    /*  Custom exception class declaration.
     *  This custom exception is used to throw exceptions when there is any problem with Data Warehouse callout, 
     *  or processing Data Warehouse response
     */
    public class customException extends Exception{}


    //Constructor to fetch Pay History from Data Warehouse for default Charge Code.
    public PayHistoryPerChargeCode(){
        accId = apexPages.currentPage().getParameters().get('Id');
        sourceDB = apexPages.currentPage().getParameters().get('sDB');
        ccan = apexPages.currentPage().getParameters().get('ccan');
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

    /*  Make call to Data Warehouse. Pass Charge Code, Source DB and list of Contract as parameters
     *  Make Data Warehouse callout. Get reponse which contains list of Pay History information.
     */ 
    public void fetchPayHistory(){  
        try{
            startTimeAll = DateTime.Now();
            pageNo = 1;
            payHistory = new list<payHistoryWrapper>();
            callService = new customerservicelibCustomerservice.CustomerServiceExport1_CustomerServiceHttpPort();
            callService.timeout_x = 84000;
            phResponse = new customerservicePayhistoryperchargecoder.PayHistoryPerChargeCodeResponse();
            req = new customerservicePayhistoryperchargecoder.PayHistoryPerChargeCodeRequest();
            chargeCode = (chargeCode == NULL)? 'LATE CHARGES':chargeCode;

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
        req.SourceDatabase = sourceDB;
        req.ChargeCode = chargeCode;
        list<String> conIds = new list<String>();
        //JTM - ALM 1929: Removed filter criteria for Disposed contracts.
        list<Contract_c__c> contList = [Select id, Name From Contract_c__c Where (account__c =:accId OR dealer_name__c =:accId)];
        contCount = contList.size();
        for(Contract_c__c c: contList){
            conIds.add(c.Name);         
        }
        req.ContractNumber = conIds;
        if(conIds.size() == 0){
            throw new customException(system.label.PayHistory_No_Contracts);
        }
    }

    //Makes callout to Data Warehouse.
    private void calloutDW(){
        try{
            startTime = Datetime.now();
            System.debug('SOMES req:'+req);
            System.debug('SOMES req:'+req.SourceDatabase);
            //JTM Changed 09/07/16: Removed WS Security Variables (ws.User_Name__c, ws.Password__c)
            //WS_Security__c ws = [SELECT User_Name__c,Password__c, EndPoint__c from WS_Security__c where Name ='WPS' LIMIT 1];
            //phResponse = callService.getPayHistoryPerChargeCodeObject(req, ws.User_Name__c, ws.Password__c);
            phResponse = callService.getPayHistoryPerChargeCodeObject(req);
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

        customerservicePayhistoryperchargecoder.ErrorReturn errorsRet = phResponse.ErrorReturn;
        if(errorsRet != null)
            throw new customException(system.label.PayHistory_No_Data);     
    }

    //Process Data Warehouse response.
    private void processResponse(){
        try{
            for(customerservicePayhistoryperchargecoder.PayHistoryPerChargeCodeDetails ph: phResponse.PayHistoryPerChargeCodeDetails){
                system.debug('Rec :::' + ph.DueDate);
                    payHistory.add(new payHistoryWrapper(ph));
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
        sortExpression = (tmpCol != NULL)? tmpCol:'PaymentAmount';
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
        public String TransactionNumber{get; set;}
        public String PaymentNumber{get; set;}
        public String DueDate{get; set;}
        public String OutstandingBalance{get; set;}
        public String ChargeDescription{get; set;}
        public String PaymentAmount{get; set;}
        public String DateReceived{get; set;}
        public String CheckNumber{get; set;}
        public String InvoiceNumber{get; set;}
        public String InvoiceAmount{get; set;}
        public String InvoiceDate{get; set;}
        public String CheckAmount{get; set;}
        public String AgingBucket{get; set;}
        public String BatchNumber{get; set;}
        public String PostingDate{get; set;}
        public String SystemDate{get; set;}
        public String PaymentMemo{get; set;}
        public String PaymentMethod{get; set;}
        public String PaymentType{get; set;}
        public String RemitToCode{get; set;}
        public String ChargeCode{get; set;}
        public String PaymentAdjCode{get; set;}
        public String PaymentAdjDes{get; set;}

        //Contructor to format data received from Data Warehouse.
        public payHistoryWrapper(customerservicePayhistoryperchargecoder.PayHistoryPerChargeCodeDetails ph){
            ContractNumber = ph.ContractNumber;
            TransactionNumber = ph.TransactionNumber;
            PaymentNumber = ph.PaymentNumber;
            DueDate = ph.DueDate;
            OutstandingBalance = ph.OutstandingBalance;
            ChargeDescription = ph.ChargeDescription;
            PaymentAmount = ph.PaymentAmount;
            DateReceived = ph.DateReceived;
            CheckNumber = ph.CheckNumber;
            InvoiceNumber = ph.InvoiceNumber;
            InvoiceAmount = ph.InvoiceAmount;
            InvoiceDate = ph.InvoiceDate;
            CheckAmount = ph.CheckAmount;
            AgingBucket = ph.AgingBucket;
            BatchNumber = ph.BatchNumber;
            PostingDate = ph.PostingDate;
            SystemDate = ph.SystemDate;
            PaymentMemo = ph.PaymentMemo;
            PaymentMethod = ph.PaymentMethod;
            PaymentType = ph.PaymentType;
            RemitToCode = ph.RemitToCode;
            ChargeCode = ph.ChargeCode;
            PaymentAdjCode = ph.PaymentAdjCode;
            PaymentAdjDes = ph.PaymentAdjDes;
        }

        //Default contructor.
        public payHistoryWrapper(){}

        //Method to sort Pay History data based on selected fields for sorting.
        public Integer compareTo(Object phw){    
            payHistoryWrapper ph = (payHistoryWrapper)phw;

            try{
                sortDirection = (sortDirection == NULL)? 'ASC':sortDirection;

                //Default sort order and Payment Amount sort order.
                if(sortExpression == NULL || sortExpression.equals('PaymentAmount')){
                    decimal payAmtNew = (ph.PaymentAmount == NULL)? 0:decimal.valueOf(ph.PaymentAmount);
                    decimal payAmtOld = (PaymentAmount == NULL)? 0:decimal.valueOf(PaymentAmount);
                    return (payAmtOld < payAmtNew && sortDirection.toLowerCase().equals('desc')) ? 1:((payAmtOld > payAmtNew && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                }               

                //Date fields sorting.
                else if(sortExpression.equals('DueDate')){
                    date dateNew = (ph.DueDate == NULL)? date.newInstance(1900, 1, 31):date.valueOf(ph.DueDate);
                    date dateOld = (DueDate == NULL)? date.newInstance(1900, 1, 31):date.valueOf(DueDate);
                    return (dateOld < dateNew && sortDirection.toLowerCase().equals('desc')) ? 1:((dateOld > dateNew && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                }
                else if(sortExpression.equals('PostingDate')){
                    date dateNew = (ph.PostingDate == NULL)? date.newInstance(1900, 1, 31):date.valueOf(ph.PostingDate);
                    date dateOld = (PostingDate == NULL)? date.newInstance(1900, 1, 31):date.valueOf(PostingDate);
                    return (dateOld < dateNew && sortDirection.toLowerCase().equals('desc')) ? 1:((dateOld > dateNew && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                } 
                else if(sortExpression.equals('SystemDate')){
                    date dateNew = (ph.SystemDate == NULL)? date.newInstance(1900, 1, 31):date.valueOf(ph.SystemDate);
                    date dateOld = (SystemDate == NULL)? date.newInstance(1900, 1, 31):date.valueOf(SystemDate);
                    return (dateOld < dateNew && sortDirection.toLowerCase().equals('desc')) ? 1:((dateOld > dateNew && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                }

                //Number fields sorting.
                else if(sortExpression.equals('InvoiceAmount')){
                    decimal payAmtNew = (ph.InvoiceAmount == NULL)? 0:decimal.valueOf(ph.InvoiceAmount);
                    decimal payAmtOld = (InvoiceAmount == NULL)? 0:decimal.valueOf(InvoiceAmount);
                    return (payAmtOld < payAmtNew && sortDirection.toLowerCase().equals('desc')) ? 1:((payAmtOld > payAmtNew && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                }
                else if(sortExpression.equals('InvoiceNumber')){
                    decimal payAmtNew = (ph.InvoiceNumber == NULL)? 0:decimal.valueOf(ph.InvoiceNumber);
                    decimal payAmtOld = (InvoiceNumber == NULL)? 0:decimal.valueOf(InvoiceNumber);
                    return (payAmtOld < payAmtNew && sortDirection.toLowerCase().equals('desc')) ? 1:((payAmtOld > payAmtNew && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                }
                else if(sortExpression.equals('OutstandingBalance')){
                    decimal payAmtNew = (ph.OutstandingBalance == NULL)? 0:decimal.valueOf(ph.OutstandingBalance);
                    decimal payAmtOld = (OutstandingBalance == NULL)? 0:decimal.valueOf(OutstandingBalance);
                    return (payAmtOld < payAmtNew && sortDirection.toLowerCase().equals('desc')) ? 1:((payAmtOld > payAmtNew && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                } 

                //String fields sorting.
                else if(sortExpression.equals('ContractNumber'))
                    return (ContractNumber < ph.ContractNumber && sortDirection.toLowerCase().equals('desc')) ? 1:((ContractNumber > ph.ContractNumber && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                else if(sortExpression.equals('PaymentMemo'))
                    return (PaymentMemo < ph.PaymentMemo && sortDirection.toLowerCase().equals('desc')) ? 1:((PaymentMemo > ph.PaymentMemo && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                else if(sortExpression.equals('ChargeDescription'))
                    return (ChargeDescription < ph.ChargeDescription && sortDirection.toLowerCase().equals('desc')) ? 1:((ChargeDescription > ph.ChargeDescription && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                else if(sortExpression.equals('AgingBucket'))
                    return (AgingBucket < ph.AgingBucket && sortDirection.toLowerCase().equals('desc')) ? 1:((AgingBucket > ph.AgingBucket && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                else if(sortExpression.equals('BatchNumber'))
                    return (BatchNumber < ph.BatchNumber && sortDirection.toLowerCase().equals('desc')) ? 1:((BatchNumber > ph.BatchNumber && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                else if(sortExpression.equals('PaymentMethod'))
                    return (PaymentMethod < ph.PaymentMethod && sortDirection.toLowerCase().equals('desc')) ? 1:((PaymentMethod > ph.PaymentMethod && sortDirection.toLowerCase().equals('asc'))? 1:-1);                                    
                else if(sortExpression.equals('PaymentAdjDes'))
                    return (PaymentAdjDes < ph.PaymentAdjDes && sortDirection.toLowerCase().equals('desc')) ? 1:((PaymentAdjDes > ph.PaymentAdjDes && sortDirection.toLowerCase().equals('asc'))? 1:-1);

                return 0;
            }catch(Exception e){
                apexPages.addMessage(new apexPages.Message(apexPages.Severity.ERROR, system.label.PayHistory_Sorting_Error));
                return -1;
            }
        } 
    }
}