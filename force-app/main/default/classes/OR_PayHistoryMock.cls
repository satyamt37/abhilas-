public class OR_PayHistoryMock implements WebServiceMock {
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

            GP_CustomerLibOpenbillables.OpenBillablesResponse phResponse = new GP_CustomerLibOpenbillables.OpenBillablesResponse();
            GP_CustomerLibOpenbillables.OpenBillablesList phInfo = new GP_CustomerLibOpenbillables.OpenBillablesList();
            GP_CustomerLibOpenbillables.OpenBillablesList phInfo2 = new GP_CustomerLibOpenbillables.OpenBillablesList();                    
            list<GP_CustomerLibOpenbillables.OpenBillablesList> phInfoList = new list<GP_CustomerLibOpenbillables.OpenBillablesList>();            
            GP_CustomerLibEbsCustomerservice.getOpenBillablesResponse_element phResponseElement = new GP_CustomerLibEbsCustomerservice.getOpenBillablesResponse_element();        

            phInfo.contractNumber = '100';
            phInfo.streamGroupNameEnglish = 'test1';
            phInfo.streamGroupNameLocal = 'test1';
            phInfo.dueDate = '02/23/2014';
            phInfo.lineAmount = 104;
            phInfo.lineTaxAmount = 105;
            phInfo.totalDueAmount = '106';
            phInfo.lineAmountApplied = '107';
            phInfo.currency_x = 'USD';
            phInfo.pastduebucket = 'P109';
            phInfo.invoicenumber = '12345';
            
            phInfo2.contractNumber = '101';
            phInfo2.streamGroupNameEnglish = 'test2';
            phInfo2.streamGroupNameLocal = 'test2';
            phInfo2.dueDate = '02/24/2014';
            phInfo2.lineAmount = 105;
            phInfo2.lineTaxAmount = 106;
            phInfo2.totalDueAmount = '107';
            phInfo2.lineAmountApplied = '108';
            phInfo2.currency_x = 'USD';
            phInfo2.pastduebucket = 'P109';
            phInfo2.invoicenumber = '12346';       
                    
            phInfoList.add(phInfo);
            phInfoList.add(phInfo2);        
            phResponse.OpenBillablesList = phInfoList;
            phResponseElement.OpenBillablesResponse = phResponse;

            response.put('response_x', phResponseElement); 
        }
    }