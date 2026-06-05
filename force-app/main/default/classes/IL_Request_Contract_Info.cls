/****************************************************************************************************
 *  Title: IL_Request_Contract_Info
 *  Description: Call Infolease to get contract information and update in Salesforce.com.
 *  Created By: 
 *  Created Date: 02/17/2013 
 *  Revision History:
 *  Date        Modified by     Modification Details
 *  02/17/2013  Bala Krishna    Created.
 ****************************************************************************************************/
global class IL_Request_Contract_Info{

    //  Initialize HTTP Request and Response.
    public static contractservicelibIntfContractservice.ContractServiceExport1_ContractServiceHttpPort callService = new contractservicelibIntfContractservice.ContractServiceExport1_ContractServiceHttpPort();
    public static contractserviceRequestcontractinformati.ContractDataResponse contractResponse = new contractserviceRequestcontractinformati.ContractDataResponse();
    public static contractserviceRequestcontractinformati.ContractDataRequest contractInfo = new contractserviceRequestcontractinformati.ContractDataRequest();
    public static string reqSource ;
    public static string reqCountry ;
    public static string reqCurrency ;
    public static string contractNum ;
    public static string reqId ;

    //  Constructor declaration.
    global IL_Request_Contract_Info(){}

    /* 
     *  Custom exception class declaration.
     *  This custom exception is used to throw exceptions when there is any problem with Infolease callout, 
     *  or processing Infolease response
     */
    global class customException extends Exception{}

    /* 
     *  Webservice method which is being called from Update Contract Button Javascript on Contract object.
     *  This method takes Salesforce's contract values as input, makes call out to Infolease.
     *  Response from Infolease is received as object of type contractserviceRequestcontractinformati.ContractDataResponse.
     *  Process the response received from Infolease, update Salesforce's contract record with contract response from Infolease. 
     */
    webservice static string fetchContractInfo(string inSource, string inCountry, string inCurrency, string contNum, id conId){
        try{
            reqSource = inSource ;
            reqCountry = inCountry ;
            reqCurrency = inCurrency ;
            contractNum = contNum ;
            reqId = conId ;

            //  Populate request data.
            contractReqData(contractNum);

            //  Call method to Make callout to Infolease.
            calloutInfolease();

            //  Call method to Process Infolease response.
            updateContract(contractResponse, reqId);

            // Return message to display information on the UI.
            return system.label.IL_Contract_Update_Success;

        }catch(Exception e){
            return e.getMessage();
        }

    }

    //  Method to populate Infolease request data information.    
    public static void contractReqData(string cNum){
        contractInfo.ContractNumber = cNum;
        contractInfo.RequestType = '';
        contractInfo.SourceID = '';
        contractInfo.Misc1 = '';
        contractInfo.Misc2 = '';        
    }

    //  Makes callout to Infolease.
    public static void calloutInfolease(){
        try{
        	//JTM Changed 09/07/16: Removed WS Security Variables
        	//WS_Security__c ws = [SELECT User_Name__c,Password__c, EndPoint__c from WS_Security__c where Name ='WPS' LIMIT 1];
        	//callservice.endpoint_x = Admin_Setting__c.getInstance('WPS URL').text_value__c + '/ContractServiceWeb/sca/ContractServiceExport';
            //contractResponse = callService.getContractDataObject(contractInfo, reqSource, reqCountry, reqCurrency, ws.User_Name__c, ws.Password__c);
            contractResponse = callService.getContractDataObject(contractInfo, reqSource, reqCountry, reqCurrency);
        }catch(Exception e){
            throw new customException(system.label.IL_Contract_Update_ErrCallout);
        }   
    }

    /*
     *  Supporting method to process Infolease response.
     *  If there are any error messages received from Infolease, those will be processed and thrown Exception on application UI.
     */
    public static void updateContract(contractserviceRequestcontractinformati.ContractDataResponse contResponse, id contId) {
        contractserviceRequestcontractinformati.OrderEntry_Orders contractOrders = new contractserviceRequestcontractinformati.OrderEntry_Orders();
        list<contractserviceRequestcontractinformati.ErrorReturn> errors = contResponse.ErrorReturn;

        //  Check for erorr message from Infolease and throw exception.
        if(errors != null && !errors.isEmpty()){
            contractserviceRequestcontractinformati.ErrorReturn firstError = errors.get(0);
            throw new customException(firstError.ErrorMessage);
        }

        contractOrders = contResponse.OrderEntry_Orders;
        System.debug('==the contract orders are=='+contractOrders);

        //  Fetch contract record from Salesforce. Update field values with data received from Infolease.
        try{
            Contract_c__c objContract = [Select Gross_Contract_Amount__c,Gross_Financed_Amount__c,Past_Due_1_30__c,Past_Due_31_60__c,Past_Due_61_90__c,Past_Due_91__c,Net_Investment__c,Program_Type__c,Contract_Type__c,Contract_Status__c,Contract_AR_Address__c,Contract_AR_Address2__c,
                                         Contract_AR_City__c,Contract_AR_Country__c,Contract_AR_Zip_Postal_Code__c,Last_Payment_Date__c,Next_Due_Date__c,Annual_Rate__c,Blended_Rate__c,Final_Payment_Date__c,First_Payment_Date__c,
                                         Termination_Date__c,Contract_Address__c,Contract_City__c,Contract_Country__c,Contract_State_Province__c,contract_Zip_Postal_Code__c,Region__c
                                         From Contract_c__c Where Id =:contId limit 1]; 

            system.debug('Contract data ::: ' + objContract) ;

            if(string.isNotEmpty(contractOrders.GrossContractAmount) && string.isNotBlank(contractOrders.GrossContractAmount))
            objContract.Gross_Contract_Amount__c = Decimal.valueOf(contractOrders.GrossContractAmount);
            
            if(string.isNotEmpty(contractOrders.PastDue1_30) && string.isNotBlank(contractOrders.PastDue1_30))
            objContract.Past_Due_1_30__c=Decimal.valueOf(contractOrders.PastDue1_30);
            
            if(string.isNotEmpty(contractOrders.PastDue31_60) && string.isNotBlank(contractOrders.PastDue31_60))
            objContract.Past_Due_31_60__c=Decimal.valueOf(contractOrders.PastDue31_60);
            
            if(string.isNotEmpty(contractOrders.PastDue61_90) && string.isNotBlank(contractOrders.PastDue61_90))
            objContract.Past_Due_61_90__c=Decimal.valueOf(contractOrders.PastDue61_90);
            
            if(string.isNotEmpty(contractOrders.PastDue91) && string.isNotBlank(contractOrders.PastDue91))
            objContract.Past_Due_91__c =Decimal.valueOf(contractOrders.PastDue91);
            
            if(string.isNotEmpty(contractOrders.NetInvestmentValue) && string.isNotBlank(contractOrders.NetInvestmentValue))
            objContract.Net_Investment__c=Decimal.valueOf(contractOrders.NetInvestmentValue);
            
            if(string.isNotEmpty(contractOrders.ProgramType) && string.isNotBlank(contractOrders.ProgramType))
            objContract.Program_Type__c=contractOrders.ProgramType;
            
            if(string.isNotEmpty(contractOrders.ContractType) && string.isNotBlank(contractOrders.ContractType))
            objContract.Contract_Type__c=contractOrders.ContractType;
            
            if(string.isNotEmpty(contractOrders.Status) && string.isNotBlank(contractOrders.Status))
            objContract.Contract_Status__c=contractOrders.Status;
            
            if(string.isNotEmpty(contractOrders.BillTo_Address) && string.isNotBlank(contractOrders.BillTo_Address))
            objContract.Contract_AR_Address__c=contractOrders.BillTo_Address;
            
            if(string.isNotEmpty(contractOrders.BillTo_Address2) && string.isNotBlank(contractOrders.BillTo_Address2))
            objContract.Contract_AR_Address2__c=contractOrders.BillTo_Address2;
            
            if(string.isNotEmpty(contractOrders.BillTo_City) && string.isNotBlank(contractOrders.BillTo_City))
            objContract.Contract_AR_City__c=contractOrders.BillTo_City;
            
            if(string.isNotEmpty(contractOrders.BillTo_Country) && string.isNotBlank(contractOrders.BillTo_Country))
            objContract.Contract_AR_Country__c=contractOrders.BillTo_Country;
            
            if(string.isNotEmpty(contractOrders.BillTo_Zip) && string.isNotBlank(contractOrders.BillTo_Zip))
            objContract.Contract_AR_Zip_Postal_Code__c=contractOrders.BillTo_Zip;
            
            if(string.isNotEmpty(contractOrders.ShipTo_Address) && string.isNotBlank(contractOrders.ShipTo_Address))
            objContract.Contract_Address__c=contractOrders.ShipTo_Address;
            
            if(string.isNotEmpty(contractOrders.ShipTo_City) && string.isNotBlank(contractOrders.ShipTo_City))
            objContract.Contract_City__c=contractOrders.ShipTo_City;
            
            if(string.isNotEmpty(contractOrders.ShipTo_Country) && string.isNotBlank(contractOrders.ShipTo_Country))
            objContract.Contract_Country__c=contractOrders.ShipTo_Country;
            
            if(string.isNotEmpty(contractOrders.ShipTo_State) && string.isNotBlank(contractOrders.ShipTo_State))
            objContract.Contract_State_Province__c=contractOrders.ShipTo_State;
            
            if(string.isNotEmpty(contractOrders.ShipTo_Zip) && string.isNotBlank(contractOrders.ShipTo_Zip))
            objContract.Contract_Zip_Postal_Code__c=contractOrders.ShipTo_Zip;
            
           // if(string.isNotEmpty(contractOrders.FloatingRateFlag) && string.isNotBlank(contractOrders.FloatingRateFlag))
           // objContract.Float_Rate__c=Boolean.valueOf(contractOrders.FloatingRateFlag);  
           
            if(string.isNotEmpty(contractOrders.TerminMonths) && string.isNotBlank(contractOrders.TerminMonths))
            objContract.Term__c=integer.valueof(contractOrders.TerminMonths);    
            
            if(string.isNotEmpty(contractOrders.LastPaymentDate) && string.isNotBlank(contractOrders.LastPaymentDate)){                           
              //objContract.Last_Payment_Date__c= date.parse(contractOrders.LastPaymentDate);
              objContract.Last_Payment_Date__c = UtilityCRMService.parseDate(contractOrders.LastPaymentDate); 
            }
            
            if(string.isNotEmpty(contractOrders.NextDueDate) && string.isNotBlank(contractOrders.NextDueDate)){            
              //objContract.Next_Due_Date__c= date.parse(contractOrders.NextDueDate);
              objContract.Next_Due_Date__c = UtilityCRMService.parseDate(contractOrders.NextDueDate);
            }
            
            if(string.isNotEmpty(contractOrders.MaturityDate) && string.isNotBlank(contractOrders.MaturityDate)){
              //objContract.Contract_Maturity_Date__c= date.parse(contractOrders.MaturityDate);
              objContract.Contract_Maturity_Date__c =  UtilityCRMService.parseDate(contractOrders.MaturityDate);
            }
            
            if(string.isNotEmpty(contractOrders.FirstPaymentDate) && string.isNotBlank(contractOrders.FirstPaymentDate)){
              //objContract.First_Payment_Date__c= date.parse(contractOrders.FirstPaymentDate);
              objContract.First_Payment_Date__c= UtilityCRMService.parseDate(contractOrders.FirstPaymentDate); 
            }
            
            if(string.isNotEmpty(contractOrders.FinalPaymentDate) && string.isNotBlank(contractOrders.FinalPaymentDate)){
              //objContract.Final_Payment_Date__c = date.parse(contractOrders.FinalPaymentDate);
              objContract.Final_Payment_Date__c = UtilityCRMService.parseDate(contractOrders.FinalPaymentDate); 
            }
            
            if(string.isNotEmpty(contractOrders.TerminationDate) && string.isNotBlank(contractOrders.TerminationDate)){
              //objContract.Termination_Date__c= date.parse(contractOrders.TerminationDate);
               objContract.Final_Payment_Date__c = UtilityCRMService.parseDate(contractOrders.TerminationDate);
            }
            
            update objContract;
        }catch(Exception e){
            throw new customException(system.label.IL_Contract_Update_ErrProcess);
        }
    }  
}