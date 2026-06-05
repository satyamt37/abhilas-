@isTest
global class CP_WU_Speedpay_ServiceMock implements WebServiceMock {
    public String indicatorVar;
    public CP_WU_Speedpay_ServiceMock(string indicatorVar){
        this.indicatorVar = indicatorVar;
    }
    
    global void doInvoke(Object stub, Object request, Map<String, Object> response, String endpoint, String soapAction, String requestName, String responseNS,String responseName,String responseType) {
        system.debug('request name:'+requestName);
        if(requestName.equals('GetWalletInfo')){
            CP_WU_Speedpay.GetWalletInfoResponse_element getwalletinfoResp = new CP_WU_Speedpay.GetWalletInfoResponse_element ();
            getwalletinfoResp.GetWalletInfoResult = 0;
            getwalletinfoResp.walletInfo = new CP_WU_Speedpay.WalletResult ();
            getwalletinfoResp.walletInfo.responseCode = 0;
            if(indicatorVar == 'noError'){
                getwalletinfoResp.walletInfo.errorText = '';
                getwalletinfoResp.walletInfo.walletRecord = new CP_WU_Speedpay.ArrayOfWalletRecord ();
                getwalletinfoResp.walletInfo.walletRecord.WalletRecord = new list<CP_WU_Speedpay.WalletRecord> ();
                
                CP_WU_Speedpay.WalletRecord wr = new CP_WU_Speedpay.WalletRecord ();
                wr.walletId = '1';
                wr.debitAccount = '1';
                wr.debitRouting = '123';
                wr.paymentType = 'ACH';
                wr.debitZip = '1234';
                wr.transType = 'checking';
                wr.accountNickName = 'keinon';
                wr.creditAccount = '12345';
                getwalletinfoResp.walletInfo.walletRecord.WalletRecord.add(wr);
            }else if(indicatorVar == 'Error'){
                getwalletinfoResp.walletInfo.errorText = 'error';
                getwalletinfoResp.walletInfo.walletRecord = new CP_WU_Speedpay.ArrayOfWalletRecord ();
                getwalletinfoResp.walletInfo.walletRecord.WalletRecord = new list<CP_WU_Speedpay.WalletRecord> ();
            }
            
            response.put('response_x', getwalletinfoResp);
        }else if(requestName.equals('DeleteWallet') ){
            CP_WU_Speedpay.DeleteWalletResponse_element deleteWalletResp = new CP_WU_Speedpay.DeleteWalletResponse_element ();
            deleteWalletResp.DeleteWalletResult = 0;
            deleteWalletResp.spresult = new CP_WU_Speedpay.SpeedpayWalletPostResult ();
            deleteWalletResp.spresult.walletId = 'wal_deleted';
            deleteWalletResp.spresult.responseCode = 0;
            if(indicatorVar == 'noError'){
                deleteWalletResp.spresult.errorText = '';            
            }else if(indicatorVar == 'Error'){
                deleteWalletResp.spresult.walletId = '';
                deleteWalletResp.spresult.responseCode = 1;
                deleteWalletResp.spresult.errorText = 'error';            
            }
            response.put('response_x', deleteWalletResp);
            system.debug('delete response is:'+deleteWalletResp);
        }else if(requestName.equals('GetPaymentHistory') ){
            CP_WU_Speedpay.GetPaymentHistoryResponse_element GetPaymentHistoryResp = new CP_WU_Speedpay.GetPaymentHistoryResponse_element ();
            GetPaymentHistoryResp.responseCode = 0;
            if(indicatorVar == 'noError'){
                GetPaymentHistoryResp.errorText = '';
                GetPaymentHistoryResp.history = new CP_WU_Speedpay.ArrayOfPaymentRecord ();
                GetPaymentHistoryResp.history.PaymentRecord = new list<CP_WU_Speedpay.PaymentRecord> ();
                
                CP_WU_Speedpay.PaymentRecord pmtRcrdLst = new CP_WU_Speedpay.PaymentRecord ();
                pmtRcrdLst.paymentId = '1';
                pmtRcrdLst.paymentInformation = new CP_WU_Speedpay.PaymentInformation ();
                pmtRcrdLst.paymentInformation.scheduledPaymentDate = system.today();
                pmtRcrdLst.paymentInformation.paymentAmount = 5.00;
    
                pmtRcrdLst.processedPaymentInformation = new CP_WU_Speedpay.processedPaymentInformation ();
                pmtRcrdLst.processedPaymentInformation.paymentActuatedDate = system.today();
                pmtRcrdLst.processedPaymentInformation.paymentEnteredDate = system.today();
                
                pmtRcrdLst.PaymentProcessingDirections = new CP_WU_Speedpay.PaymentProcessingDirections ();
                pmtRcrdLst.PaymentProcessingDirections.creditSiteId = 'test';
                
                GetPaymentHistoryResp.history.PaymentRecord.add(pmtRcrdLst);
            }else if(indicatorVar == 'Error'){
                GetPaymentHistoryResp.errorText = 'error';
                GetPaymentHistoryResp.history = new CP_WU_Speedpay.ArrayOfPaymentRecord ();
                GetPaymentHistoryResp.history.PaymentRecord = new list<CP_WU_Speedpay.PaymentRecord> ();
            }
            response.put('response_x', GetPaymentHistoryResp);
        }else if(requestName.equals('DeletePayment') ){
            CP_WU_SpeedPay.DeletePaymentResponse_element DeletePaymentresponse = new CP_WU_SpeedPay.DeletePaymentResponse_element ();
            DeletePaymentresponse.spresult = new CP_WU_Speedpay.SpeedpayResult();
            if(indicatorVar == 'noError'){
                DeletePaymentresponse.spresult.responseCode = 0;
                DeletePaymentresponse.spresult.errorText = '';
            }else if(indicatorVar == 'Error'){
                DeletePaymentresponse.spresult.responseCode = 1;
                DeletePaymentresponse.spresult.errorText = 'error';
            }
            response.put('response_x', DeletePaymentresponse);
        }else if(requestName.equals('InsertPayment') ){
            CP_WU_Speedpay.InsertPaymentResponse_element InsertPaymentresponse = new CP_WU_Speedpay.InsertPaymentResponse_element();
            InsertPaymentresponse.spresult = new CP_WU_Speedpay.SpeedpayPaymentPostResult();
            if(indicatorVar == 'noError'){
                InsertPaymentresponse.spresult.paymentId = '123';
            	InsertPaymentresponse.spresult.errorText = '';
            }else if(indicatorVar == 'Error'){
                InsertPaymentresponse.spresult.paymentId = '';
            	InsertPaymentresponse.spresult.errorText = 'Payment Amount must be greater than 0.';
            }
            response.put('response_x', InsertPaymentresponse);
        }else if(requestName.equals('InsertWallet') ){
            CP_WU_Speedpay.InsertWalletResponse_element insertWalletResp = new CP_WU_Speedpay.InsertWalletResponse_element ();
            insertWalletResp.InsertWalletResult = 0;
            insertWalletResp.spresult = new CP_WU_Speedpay.SpeedpayWalletPostResult ();
            if(indicatorVar == 'noError'){
                insertWalletResp.spresult.walletId = '123';
                insertWalletResp.spresult.errorText = '';
            }else if(indicatorVar == 'Error'){
                insertWalletResp.spresult.walletId = null;
                insertWalletResp.spresult.errorText = 'Account nickname already exists for this credit account.';
            }
            response.put('response_x', insertWalletResp);
        }else if(requestName.equals('UpdateWallet') ){
            CP_WU_Speedpay.UpdateWalletResponse_element updateWalletResp = new CP_WU_Speedpay.UpdateWalletResponse_element ();
            updateWalletResp.UpdateWalletResult = 0;
            updateWalletResp.spresult = new CP_WU_Speedpay.SpeedpayWalletPostResult ();
            if(indicatorVar == 'noError'){
                updateWalletResp.spresult.walletId = '123';
                updateWalletResp.spresult.errorText = '';
            }else if(indicatorVar == 'Error'){
                updateWalletResp.spresult.walletId = null;
                updateWalletResp.spresult.errorText = 'Account nickname already exists for this credit account.';
            }
            response.put('response_x', updateWalletResp);
        }
        
    }
}