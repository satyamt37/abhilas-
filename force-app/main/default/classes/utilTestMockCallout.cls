/****************************************************************************************************
 *  Title: utilTestMockCallout
 *  Description: Mock webservice callout response data created in this class. While executing test
                classes which makes callout to external systems, this will be returned as response.
 *  Created By: 
 *  Created Date: 02/17/2013 
 *  Revision History:
 *  Date        Modified by     Modification Details
 *  02/17/2013  Rajendiran K    Created.
 ****************************************************************************************************/
@isTest
public class utilTestMockCallout{

    //  Mock data for Asset update Infolease call out in the class IL_Request_Asset_Info.
    public class ILRequestAssetMock implements WebServiceMock {
        public void doInvoke(
                Object stub,
                Object request,
                Map<String, Object> response,
                String endpoint,
                String soapAction,
                String requestName,
                String responseNS,
                String responseName,
                String responseType) {

            assetservicelibAssetservice.getAssetDataObjectResponse_element AssetDataResponseEle = new assetservicelibAssetservice.getAssetDataObjectResponse_element();
            assetserviceGetassetdataSbo.AssetDataResponse AssetResponse = new assetserviceGetassetdataSbo.AssetDataResponse();
            assetserviceGetassetdataSbo.AssetInfo AssetInfo = new assetserviceGetassetdataSbo.AssetInfo();

            AssetInfo.ModelNumber = '111';
            AssetInfo.SerialNumber = '222';
            AssetInfo.AssetDescription = 'Test Description 1';
            AssetInfo.Manufacture = 'Caterpillar';
            AssetInfo.YearManufactured = '2000';
            AssetInfo.AssetStatus = 'Active';
            AssetInfo.PurchaseOption = 'Opt';
            AssetInfo.PurchaseOptionDate = '02/28/2001';
            AssetInfo.UsageCode = '444';
            AssetInfo.PurchaseOptionAmount = '10';
            AssetResponse.AssetInfo = AssetInfo;
            AssetDataResponseEle.AssetDataResponse = AssetResponse;

            response.put('response_x', AssetDataResponseEle); 
        }
    }

    //  Mock data for Customer update Infolease call out in the class IL_Request_Customer_Info.
    public class ILRequestCustomerMock implements WebServiceMock {
        public void doInvoke(
                Object stub,
                Object request,
                Map<String, Object> response,
                String endpoint,
                String soapAction,
                String requestName,
                String responseNS,
                String responseName,
                String responseType) {      

            customerservicelibCustomerservice.getCustomerDataObjectResponse_element custILResEle = new customerservicelibCustomerservice.getCustomerDataObjectResponse_element();
            customerserviceCustomerinformationCire.CustomerInformationResponse custILRes = new customerserviceCustomerinformationCire.CustomerInformationResponse ();
            customerserviceCustomerinformationCire.Account accRec = new customerserviceCustomerinformationCire.Account();
            customerserviceCustomerinformationCire.Contract conRet = new customerserviceCustomerinformationCire.Contract();
            customerserviceCustomerinformationCire.PrimaryAccountAddress primAddress = new customerserviceCustomerinformationCire.PrimaryAccountAddress();

            accRec.VATRegistrationNumber = 'Tax1';
            accRec.MainPhoneNumber = '128939';
            accRec.MainFaxNumber = '128939';
            accRec.ContactName = 'Test Contact Name';
            accRec.ContactPhone = '128939';
            accRec.ContactFax = '128939';
            accRec.Name = 'A-0001';
            primAddress.PrimaryAccountStreetAddress = 'Street 1';
            primAddress.PrimaryAccountCity = 'City 1';
            primAddress.PrimaryAccountState = 'ST';
            primAddress.PrimaryAccountCountry = 'USA';
            primAddress.PrimaryAccountPostalCode = '12893';
            accRec.PrimaryAccountAddress = primAddress;
            custILRes.Account = accRec;
            custILResEle.CustomerDataResponse = custILRes;
            response.put('response_x', custILResEle);
        }   
    }

    //  Contract - Infolease webservice callout mock data for contract update.
    public class ILRequestContractMock implements WebServiceMock {
        public void doInvoke(
                Object stub,
                Object request,
                Map<String, Object> response,
                String endpoint,
                String soapAction,
                String requestName,
                String responseNS,
                String responseName,
                String responseType) {

            contractservicelibIntfContractservice.getContractDataObjectResponse_element contILResEle = new contractservicelibIntfContractservice.getContractDataObjectResponse_element();
            contractserviceRequestcontractinformati.ContractDataResponse contILRes = new contractserviceRequestcontractinformati.ContractDataResponse();
            contractserviceRequestcontractinformati.OrderEntry_Orders ordEntryOrds = new contractserviceRequestcontractinformati.OrderEntry_Orders();
            contractserviceRequestcontractinformati.Contract conRet = new contractserviceRequestcontractinformati.Contract();
            contractserviceRequestcontractinformati.Asset assetRet = new contractserviceRequestcontractinformati.Asset();

            ordEntryOrds.GrossContractAmount = '100';
            ordEntryOrds.PastDue1_30 = '200';
            ordEntryOrds.PastDue31_60 = '300';
            ordEntryOrds.PastDue61_90 = '400';
            ordEntryOrds.PastDue91 = '400';
            ordEntryOrds.NetInvestmentValue = '500';
            ordEntryOrds.ProgramType = '0039';
            ordEntryOrds.ContractType = 'CS';
            ordEntryOrds.Status = 'Open';
            ordEntryOrds.BillTo_Address = 'Cat 1';
            ordEntryOrds.BillTo_Address2 = 'Cat 2';
            ordEntryOrds.BillTo_City = 'Nashville';
            ordEntryOrds.BillTo_Country = 'USA';
            ordEntryOrds.BillTo_Zip = '37203';
            ordEntryOrds.ShipTo_Address = 'CAT 3';
            ordEntryOrds.ShipTo_City = 'Nashville';
            ordEntryOrds.ShipTo_Country = 'USA';
            ordEntryOrds.ShipTo_State = 'TN';
            ordEntryOrds.ShipTo_Zip = '37203';
            ordEntryOrds.FloatingRateFlag = 'TRUE';
            ordEntryOrds.TerminMonths = '120';
            ordEntryOrds.LastPaymentDate = '01/17/2014';
            ordEntryOrds.NextDueDate = '02/23/2014';
            ordEntryOrds.MaturityDate = '12/31/2014';
            ordEntryOrds.FirstPaymentDate = '01/01/2013';
            ordEntryOrds.FinalPaymentDate = '12/31/2014';
            ordEntryOrds.TerminationDate = '12/13/2014';

            contILRes.OrderEntry_Orders = ordEntryOrds;
            contILResEle.response = contILRes;
            response.put('response_x', contILResEle);
        }   
    }

    //  Mock data for PCL Popup controller. Set up the mock response data from the WSDL VMT_Webservices_WSDL.
    public class VMTWebServiceMock implements WebServiceMock {
        public void doInvoke(
                Object stub,
                Object request,
                Map<String, Object> response,
                String endpoint,
                String soapAction,
                String requestName,
                String responseNS,
                String responseName,
                String responseType) {
                    
            //Variables for the requests not covered by the response.
            VMT_Webservices_WSDL.RequestTerm_element requestTermEle = new VMT_Webservices_WSDL.RequestTerm_element();
            VMT_Webservices_WSDL.RequestTermDetails_element requestTermDetailEle = new VMT_Webservices_WSDL.RequestTermDetails_element();
            List<VMT_Webservices_WSDL.RequestTerm_element> lstRequestTermEle = new List<VMT_Webservices_WSDL.RequestTerm_element>();
            VMT_Webservices_WSDL.RequestUsageDetails_element requestUsageDetailsEle = new VMT_Webservices_WSDL.RequestUsageDetails_element();
            VMT_Webservices_WSDL.RequestUsage_element requestUsageEle = new VMT_Webservices_WSDL.RequestUsage_element();
            List<VMT_Webservices_WSDL.RequestUsage_element> lstrequestUsageEle = new List<VMT_Webservices_WSDL.RequestUsage_element>();
            
            //Request test data
            requestTermEle.RequestTermAmt = '84';
            
            
            requestUsageEle.RequestUsageAmt = '40';
            requestUsageEle.RequestUsageType = 'Test';
            lstrequestUsageEle.add(requestUsageEle);
            
            requestUsageDetailsEle.RequestUsage = lstrequestUsageEle;
            requestTermEle.RequestUsageDetails = requestUsageDetailsEle;
            
            lstRequestTermEle.add(requestTermEle);
            requestTermDetailEle.RequestTerm = lstRequestTermEle;

            //  Variables and lists declaration.
            VMT_Webservices_WSDL.RemarketingResponse remarketingResp = new VMT_Webservices_WSDL.RemarketingResponse();  
            VMT_Webservices_WSDL.Response_Status_element respStatus = new VMT_Webservices_WSDL.Response_Status_element();
            VMT_Webservices_WSDL.ResponseAssetDetails_element respAssetDetailElm = new  VMT_Webservices_WSDL.ResponseAssetDetails_element();
            List<VMT_Webservices_WSDL.ResponseAsset_element> responseAssetEleLst = new List<VMT_Webservices_WSDL.ResponseAsset_element>();
            VMT_Webservices_WSDL.ResponseAsset_element responseAssetEle = new VMT_Webservices_WSDL.ResponseAsset_element();
            VMT_Webservices_WSDL.ResponseAsset_element responseAssetEle2 = new VMT_Webservices_WSDL.ResponseAsset_element();
            List<VMT_Webservices_WSDL.AssetResponse_element> assetResponseElemLst = new List<VMT_Webservices_WSDL.AssetResponse_element>();
            VMT_Webservices_WSDL.AssetResponse_element assetResponseElem = new VMT_Webservices_WSDL.AssetResponse_element();
            VMT_Webservices_WSDL.AssetResponse_element assetResponseElem2 = new VMT_Webservices_WSDL.AssetResponse_element();

            List<Asset__c> assetRecLst = [Select id From Asset__c Where PCL_Manual_Flag__c = false limit 3];

            //  First set of Asset list prepared for first Asset. 
            assetResponseElem.Term ='65';
            assetResponseElem.Amount = '1000';
            assetResponseElem.Currency_x = 'USD';
            assetResponseElem.AuthorizedBy = 'James Collins';
            assetResponseElem.Comments = 'this is a test';
            assetResponseElemLst.add(assetResponseElem);
            responseAssetEle.AssetResponse = assetResponseElemLst;

            responseAssetEle.AssetId = assetRecLst.get(0).Id;
            responseAssetEle.AssetManufacturer = 'Cat';
            responseAssetEle.AssetGPS = 'None';
            responseAssetEle.AssetModel = 'DS3';
            responseAssetEle.AssetSerial = 'UNK12356732';
            responseAssetEle.AssetVIN = 'VIN6583909';
            responseAssetEle.AssetYear = '1999';

            responseAssetEleLst.add(responseAssetEle);


            //  Second set of Asset list prepared for the second Asset.
            assetResponseElemLst = new List<VMT_Webservices_WSDL.AssetResponse_element>();

            assetResponseElem2.Term ='65';
            assetResponseElem2.Amount = '0';
            assetResponseElem2.Currency_x = 'USD';
            assetResponseElem2.AuthorizedBy = 'James Collins';
            assetResponseElem2.Comments = 'this is a test';
            assetResponseElemLst.add(assetResponseElem2);
            responseAssetEle2.AssetResponse = assetResponseElemLst;

            responseAssetEle2.AssetId = assetRecLst.get(1).Id;
            responseAssetEle2.AssetManufacturer = 'CATERPILLAR';
            responseAssetEle2.AssetGPS = 'None';
            responseAssetEle2.AssetModel = 'DS3';
            responseAssetEle2.AssetSerial = 'UNK12356732';
            responseAssetEle2.AssetVIN = 'VIN6583909';
            responseAssetEle2.AssetYear = '1999';

            responseAssetEleLst.add(responseAssetEle2);

            //  Add response code information from VMT.
            respStatus.Response_Code = 'SUCCESS';
            respStatus.Response_Severity = 'INFO';
            respStatus.Response_Message = 'Collaterals were successfully retrieved.';

            //  This details is not used in our processing. But just to fill up the information, these have been entered.
            remarketingResp.ResponseVMTId = 'Shannon Test Cases';
            remarketingResp.ResponseSourceId = 'SFDC';
            remarketingResp.ResponseReturnURL = 'https://salesforce.cat.com';
            remarketingResp.ResponseDealId = 'VMTSFDC123';

            //  Add individual Asset elements to the Asset Details.
            respAssetDetailElm.ResponseAsset = responseAssetEleLst;
            remarketingResp.ResponseAssetDetails = respAssetDetailElm;
            remarketingResp.Response_Status = respStatus;

            // Map the response to respons code.
            response.put('response_x', remarketingResp); 

        }   
    }

    //  Mock data for Pay History Per Charge Code response from Data Warehouse.
    public class PayHistoryPerChargeCodeMock implements WebServiceMock {
        public void doInvoke(
                Object stub,
                Object request,
                Map<String, Object> response,
                String endpoint,
                String soapAction,
                String requestName,
                String responseNS,
                String responseName,
                String responseType) {

            customerservicePayhistoryperchargecoder.PayHistoryPerChargeCodeResponse phResponse = new customerservicePayhistoryperchargecoder.PayHistoryPerChargeCodeResponse();
            customerservicePayhistoryperchargecoder.PayHistoryPerChargeCodeDetails phInfo = new customerservicePayhistoryperchargecoder.PayHistoryPerChargeCodeDetails();
            customerservicePayhistoryperchargecoder.PayHistoryPerChargeCodeDetails phInfo2 = new customerservicePayhistoryperchargecoder.PayHistoryPerChargeCodeDetails();                    
            list<customerservicePayhistoryperchargecoder.PayHistoryPerChargeCodeDetails> phInfoList = new list<customerservicePayhistoryperchargecoder.PayHistoryPerChargeCodeDetails>();            
            customerservicelibCustomerservice.getPayHistoryPerChargeCodeObjectResponse_element phResponseElement = new customerservicelibCustomerservice.getPayHistoryPerChargeCodeObjectResponse_element();        

            phInfo.ContractNumber = '100';
            phInfo.TransactionNumber = '101';
            phInfo.PaymentNumber = '102';
            phInfo.DueDate = '02/23/2014';
            phInfo.OutstandingBalance = '104';
            phInfo.ChargeDescription = '105';
            phInfo.PaymentAmount = '106';
            phInfo.DateReceived = '107';
            phInfo.CheckNumber = '108';
            phInfo.InvoiceNumber = '109';
            phInfo.InvoiceAmount = '02/23/2014';
            phInfo.InvoiceDate = '111';
            phInfo.CheckAmount = '112';
            phInfo.AgingBucket = '113';
            phInfo.BatchNumber = '114';
            phInfo.PostingDate = '02/23/2014';
            phInfo.SystemDate = '02/23/2014';
            phInfo.PaymentMemo = '117';
            phInfo.PaymentMethod = '118';
            phInfo.PaymentType = '119';
            phInfo.RemitToCode = '120';
            phInfo.ChargeCode = '121';
            phInfo.PaymentAdjCode = '122';
            phInfo.PaymentAdjDes = '123';

            phInfo2.ContractNumber = '100';
            phInfo2.TransactionNumber = '101';
            phInfo2.PaymentNumber = '102';
            phInfo2.DueDate = '02/23/2014';
            phInfo2.OutstandingBalance = '104';
            phInfo2.ChargeDescription = '105';
            phInfo2.PaymentAmount = '106';
            phInfo2.DateReceived = '107';
            phInfo2.CheckNumber = '108';
            phInfo2.InvoiceNumber = '109';
            phInfo2.InvoiceAmount = '02/23/2014';
            phInfo2.InvoiceDate = '111';
            phInfo2.CheckAmount = '112';
            phInfo2.AgingBucket = '113';
            phInfo2.BatchNumber = '114';
            phInfo2.PostingDate = '02/23/2014';
            phInfo2.SystemDate = '02/23/2014';
            phInfo2.PaymentMemo = '117';
            phInfo2.PaymentMethod = '118';
            phInfo2.PaymentType = '119';
            phInfo2.RemitToCode = '120';
            phInfo2.ChargeCode = '121';
            phInfo2.PaymentAdjCode = '122';
            phInfo2.PaymentAdjDes = '123';                    
                    
            phInfoList.add(phInfo);
            phInfoList.add(phInfo2);        
            phResponse.PayHistoryPerChargeCodeDetails = phInfoList;
            phResponseElement.PayHistoryPerChargeCodeResponse = phResponse;

            response.put('response_x', phResponseElement); 
        }
    }
	
	//  Account - TSYS webservice callout mock data for account update
	/* //Commercial account removal project kjhb 8/2018
	public class TSYSRequestAccountMock implements WebServiceMock {
		public void doInvoke(
				Object stub,
				Object request,
				Map<String, Object> response,
				String endpoint,
				String soapAction,
				String requestName,
				String responseNS,
				String responseName,
				String responseType) {
					
			CP_CA_CommercialAccount.getGeneralAndOutstandingCreditResponse_element TsysRespEle = new CP_CA_CommercialAccount.getGeneralAndOutstandingCreditResponse_element();
			CP_CA_AccountLib.GeneralAndOutstandingCreditResponse TsysResp = new CP_CA_AccountLib.GeneralAndOutstandingCreditResponse();

			TsysResp.totalAvailableCredit = '5000.00';
			TsysResp.totalOutstandingAuth = '2000.00';
			TsysResp.availableCredit = '2500.00';
			TsysResp.OutstandingAuth = '1000.00';
			
			TsysRespEle.generalAndOutstandingBalanceResponse = TsysResp;
			
			response.put('response_x', TsysRespEle);
        }   
    } */   
}