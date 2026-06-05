/**
 * @description       : Handler for POST /contracts/{contractId}/payments.
 *                      US: Western Union InsertPayment (Speedpay).
 */
public with sharing class GC_CatC_Retail_PaymentCreateHandler {

    public static GC_MCF_API_Utility.ApiResponse handle(RestRequest req) {
        try {
            
            String contractId = GC_MCF_API_Utility.extractParamIdFromUri('contracts', req.requestURI);
            if (String.isBlank(contractId)) {
                return GC_MCF_API_Utility.buildMissingFieldError(GC_MCF_API_Constants.FIELD_CONTRACT_ID);
            }

            List<Contract_c__c> contracts = [
                SELECT Id, Account__c, SOURCE__c, Branch__c
                FROM Contract_c__c
                WHERE Id = :contractId
                WITH USER_MODE
                LIMIT 1
            ];
            if (contracts.isEmpty()) {
                return new GC_MCF_API_Utility.ApiResponse(
                    GC_MCF_API_Constants.HTTP_404,
                    GC_MCF_API_Constants.ERROR_SUB_CODE_404_001,
                    GC_MCF_API_Constants.MSG_CONTRACT_NOT_FOUND
                );
            }
            Contract_c__c contract = contracts[0];

            if (req.requestBody == null) {
                return GC_MCF_API_Utility.buildMissingFieldError('body');
            }
            GC_CatCentral_RetailApiModels.PaymentRequestBody body;
            try {
                body = (GC_CatCentral_RetailApiModels.PaymentRequestBody)
                    JSON.deserialize(req.requestBody.toString(), GC_CatCentral_RetailApiModels.PaymentRequestBody.class);
            } catch (Exception e) {
                return GC_MCF_API_Utility.buildInvalidFieldError(
                    null,
                    'Invalid payment request payload.'
                );
            }

            if (String.isBlank(body.paymentAccountId)) {
                return GC_MCF_API_Utility.buildMissingFieldError('paymentAccountId');
            }
            if (body.paymentAmount == null) {
                return GC_MCF_API_Utility.buildMissingFieldError('paymentAmount');
            }
            if (String.isBlank(body.scheduledPaymentDate)) {
                return GC_MCF_API_Utility.buildMissingFieldError('scheduledPaymentDate');
            }

            Datetime schedDt;
            try {
                String normalized = body.scheduledPaymentDate;
                if (normalized.endsWith('Z')) {
                    normalized = normalized.substring(0, normalized.length() - 1);
                }
                schedDt = Datetime.valueOfGmt(normalized);
            } catch (Exception e) {
                return GC_MCF_API_Utility.buildInvalidFieldError(
                    'scheduledPaymentDate',
                    'scheduledPaymentDate must be a valid ISO-8601 date-time string.'
                );
            }
            Date scheduledDate = schedDt.date();

            WuPaymentResult wuResult = insertRetailPaymentViaWesternUnion(
                contract.Id,
                body.paymentAccountId,
                body.paymentAmount,
                scheduledDate,
                body.openItems,
                body.futurePaymentAmount,
                body.principleReductionAmount,
                body.principleReductionType
            );

            if (!wuResult.isSuccess) {
                return new GC_MCF_API_Utility.ApiResponse(
                    GC_MCF_API_Constants.HTTP_500,
                    GC_MCF_API_Constants.ERROR_SUB_CODE_500_001,
                    String.isNotBlank(wuResult.message)
                        ? wuResult.message
                        : GC_MCF_API_Constants.MSG_UNCAUGHT_ERROR
                );
            }

            GC_CatCentral_RetailApiModels.PaymentResponse resp =
                new GC_CatCentral_RetailApiModels.PaymentResponse();
            resp.status    = 'SUCCESS';
            resp.paymentId = wuResult.paymentId;
            resp.bankName  = wuResult.bankName;

            return new GC_MCF_API_Utility.ApiResponse(resp);

        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'GC_CatC_Retail_PaymentCreateHandler: ' + e.getStackTraceString());
            return new GC_MCF_API_Utility.ApiResponse(
                GC_MCF_API_Constants.HTTP_500,
                GC_MCF_API_Constants.ERROR_SUB_CODE_500_001,
                GC_MCF_API_Constants.MSG_UNCAUGHT_ERROR
            );
        }
    }

    private class WuPaymentResult {
        Boolean isSuccess;
        String message;
        String paymentId;
        String bankName;
    }

    private static WuPaymentResult insertRetailPaymentViaWesternUnion(
        Id contractId,
        String walletId,
        Decimal paymentAmount,
        Date scheduledDate,
        List<GC_CatCentral_RetailApiModels.PaymentOpenItemInvoice> openItems,
        Decimal futurePaymentAmount,
        Decimal principalReductionAmount,
        String principalReductionType
    ) {
        WuPaymentResult result = new WuPaymentResult();
        result.isSuccess = false;

        Integer futureScheduleDays = 30;
        if (scheduledDate != null && (scheduledDate < System.today() || scheduledDate > System.today().addDays(futureScheduleDays))) {
            result.message = String.format(
                System.Label.GP_Buyout_Date_must_be_greater_than_todays_date,
                new List<String>{ String.valueOf(futureScheduleDays) }
            );
            return result;
        }
        if (paymentAmount != null && paymentAmount > 250000) {
            result.message = System.Label.CP_WU_Payments_above_limit;
            return result;
        }

        try {
            Contract_c__c contract = GC_WesternUnion.getContract((String)contractId);
            String accountNumber = contract.Name.replaceAll('-', '');
            String wuSpeedpayURL = GC_WesternUnion.getSpeedpayURLForWesternUnion(contract.SOURCE__c, contract.Branch__c);

            GC_WesternUnion.setParametersForWesternUnion(contract.Name.replaceAll('-', ''), contract.SOURCE__c, contract.Branch__c);

            CP_WU_Speedpay.CustomerInformation customerInformation = new CP_WU_Speedpay.CustomerInformation();
            customerInformation.creditAccount = contract.Name.replaceAll('-', '');

            String addressline = contract.Contract_Bill_To_Address1__c;
            if (addressline != null && addressline.length() > 36) {
                customerInformation.debitAddress1 = addressline.substring(0, 35);
                if (addressline.length() > 72) {
                    customerInformation.debitAddress2 = addressline.substring(35, 71);
                } else {
                    customerInformation.debitAddress2 = addressline.substring(35);
                }
            } else {
                customerInformation.debitAddress1 = addressline;
                customerInformation.debitAddress2 = '';
            }

            if (contract.Contract_Bill_To_City__c != null && contract.Contract_Bill_To_City__c.length() > 25) {
                contract.Contract_Bill_To_City__c = contract.Contract_Bill_To_City__c.substring(0, 24);
            } else {
                customerInformation.creditCity = contract.Contract_Bill_To_City__c;
            }

            String firstName = UserInfo.getFirstName();
            String lastName = UserInfo.getLastName();

            if (String.isNotBlank(firstName) && firstName.length() > 15) {
                firstName = firstName.substring(0, 14);
            }
            if (String.isNotBlank(lastName) && lastName.length() > 50) {
                lastName = lastName.substring(0, 49);
            }

            String contractZip = contract.Contract_Bill_To_Zip_Postal_Code__c;
            String postalcontractzip = contractZip != null ? contractZip.substring(0, 5) : contractZip;

            customerInformation.debitCity = contract.Contract_Bill_To_City__c;
            customerInformation.debitState = contract.Contract_Bill_To_State_Province__c;
            customerInformation.debitZip = postalcontractzip;
            customerInformation.creditZip = postalcontractzip;

            if (contract.SOURCE__c == 'US') {
                String addresslineUS = contract.Contract_Address__c;
                if (addresslineUS != null && addresslineUS.length() > 36) {
                    customerInformation.debitAddress1 = addresslineUS.substring(0, 35);
                    if (addresslineUS.length() > 72) {
                        customerInformation.debitAddress2 = addresslineUS.substring(35, 71);
                    } else {
                        customerInformation.debitAddress2 = addresslineUS.substring(35);
                    }
                } else {
                    customerInformation.debitAddress1 = addresslineUS;
                    customerInformation.debitAddress2 = '';
                }

                customerInformation.debitCity = contract.Contract_City__c;
                customerInformation.debitState = contract.Contract_State_Province__c;
                String contractzipUS = contract.Contract_Zip_Postal_Code__c;
                if (contractzipUS != null) {
                    customerInformation.debitZip = contractzipUS.substring(0, 5);
                }
            }

            if (contract.Contract_AR_Zip_Postal_Code__c != null &&
                contract.Contract_AR_Zip_Postal_Code__c.contains('-')) {
                if (customerInformation.debitZip != null) {
                    customerInformation.debitZip = customerInformation.debitZip.replaceAll('-', '');
                }
                if (customerInformation.creditZip != null) {
                    customerInformation.creditZip = customerInformation.creditZip.replaceAll('-', '');
                }
            }

            customerInformation.creditFirstname = firstName;
            customerInformation.creditLastname = lastName;
            customerInformation.debitName = firstName + ' ' + lastName;
            customerInformation.creditState = contract.Contract_Bill_To_State_Province__c;
            if (customerInformation.debitName != null && customerInformation.debitName.length() > 50) {
                customerInformation.debitName = customerInformation.debitName.substring(0, 49);
            }

            List<CP_WU_Speedpay.WalletRecord> wrList =
                GC_WesternUnion.getWalletInfo(accountNumber, null, wuSpeedpayURL);
            CP_WU_Speedpay.WalletRecord currentWalletRecord;
            if (wrList != null) {
                for (CP_WU_Speedpay.WalletRecord wr : wrList) {
                    if (wr.walletId == walletId) {
                        currentWalletRecord = wr;
                        break;
                    }
                }
            }

            CP_WU_Speedpay.DebitInformation debitInformation = new CP_WU_Speedpay.DebitInformation();
            if (String.isNotBlank(walletId) && currentWalletRecord != null) {
                debitInformation.paymentType = currentWalletRecord.paymentType;
                debitInformation.debitRouting = currentWalletRecord.debitRouting;
                debitInformation.debitAccount = 'X' + currentWalletRecord.debitAccount;
                debitInformation.expDate = currentWalletRecord.expirationDate;
                debitInformation.transtype = currentWalletRecord.transType;
                debitInformation.retrieveWallet = true;
            }

            CP_WU_Speedpay.PaymentInformation paymentInformation = new CP_WU_Speedpay.PaymentInformation();
            paymentInformation.paymentAmount = paymentAmount;
            paymentInformation.scheduledPaymentDate = scheduledDate;

            Boolean isSandbox = [SELECT IsSandbox FROM Organization LIMIT 1].IsSandbox;
            String email;
            User currentUser = [SELECT Contact.Email FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
            if (currentUser.Contact != null && String.isNotBlank(currentUser.Contact.Email)) {
                email = currentUser.Contact.Email;
            } else if (isSandbox) {
                email = GC_Setting__mdt.getInstance('Speedpay_Customer_Email').Value__c;
            } else {
                email = GC_Utility.currentUser.Contact.Email;
            }
            paymentInformation.emailAddress = email;

            paymentInformation.feeAmount = 0;
            paymentInformation.feeChargeType = 'INCLUDED';
            paymentInformation.collectorId = 'webservice';
            paymentInformation.collectorGroup = 'WEB';

            CP_WU_Speedpay.PaymentProcessingDirections paymentProcessingDirections =
                new CP_WU_Speedpay.PaymentProcessingDirections();
            if (contract.SOURCE__c.startsWith('US')) {
                paymentProcessingDirections.creditSiteId = 'PROD';
            } else if (contract.SOURCE__c.startsWith('FCC')) {
                paymentProcessingDirections.creditSiteId = 'FCCC';
            }
            paymentProcessingDirections.creditInstId = 'WEB';
            paymentProcessingDirections.payeecode = 'WEB';

            CP_WU_Speedpay.ArrayOfSplit arrayOfSplit = new CP_WU_Speedpay.ArrayOfSplit();
            List<CP_WU_Speedpay.Split> splitList = new List<CP_WU_Speedpay.Split>();

            if (openItems != null) {
                for (GC_CatCentral_RetailApiModels.PaymentOpenItemInvoice oi : openItems) {
                    if (oi == null) continue;
                    CP_WU_Speedpay.Split split = new CP_WU_Speedpay.Split();
                    split.splitAccount = contract.Name;
                    split.postingInfoMapAccount = oi.invoiceNumber;
                    split.splitAmount = oi.invoiceAmount;
                    splitList.add(split);
                }
            }

            if (futurePaymentAmount != null && futurePaymentAmount != 0) {
                CP_WU_Speedpay.Split splitFuture = new CP_WU_Speedpay.Split();
                splitFuture.splitAccount = contract.Name;
                splitFuture.postingInfoMapAccount = '';
                splitFuture.postingInfoAccount = 'PAY';
                splitFuture.splitAmount = futurePaymentAmount;
                splitList.add(splitFuture);
            }

            if (principalReductionAmount != null && principalReductionAmount != 0) {
                CP_WU_Speedpay.Split splitPr = new CP_WU_Speedpay.Split();
                splitPr.splitAccount = contract.Name;
                splitPr.postingInfoMapAccount = '';
                splitPr.postingInfoAccount = 'PAY';
                splitPr.splitAmount = principalReductionAmount;
                splitList.add(splitPr);
            }

            if (!splitList.isEmpty()) {
                arrayOfSplit.Split = splitList;
            }

            CP_WU_Speedpay.PaymentInsertRecord payment = new CP_WU_Speedpay.PaymentInsertRecord();
            payment.customerInformation = customerInformation;
            payment.debitInformation = debitInformation;
            payment.paymentInformation = paymentInformation;
            payment.paymentProcessingDirections = paymentProcessingDirections;
            if (!splitList.isEmpty()) {
                payment.splits = arrayOfSplit;
            }

            CP_WU_Speedpay.SpeedpayPaymentPostResult spresult =
                new CP_WU_Speedpay.SpeedpayPaymentPostResult();
            spresult.responseCode = 0;

            CP_WU_Speedpay.SpeedpayExtendedServiceSoap service =
                new CP_WU_Speedpay.SpeedpayExtendedServiceSoap();
            service.timeout_x = 120000;
            service.endpoint_x = 'callout:GISDataPower_FPDMiddleware_WU_insertPayment';

            CP_WU_Speedpay.InsertPaymentResponse_element paymentResponse =
                service.InsertPayment(payment, spresult, wuSpeedpayURL);

            if (paymentResponse != null &&
                paymentResponse.spresult != null &&
                paymentResponse.spresult.responseCode == 0 &&
                String.isBlank(paymentResponse.spresult.errorText)) {

                result.isSuccess = true;
                result.paymentId = paymentResponse.spresult.paymentId;
                result.bankName = paymentResponse.spresult.bankName;
                result.message = null;
            } else {
                result.isSuccess = false;
                if (paymentResponse != null && paymentResponse.spresult != null) {
                    if (paymentResponse.spresult.responseCode == 3802 ||
                        paymentResponse.spresult.errorText == 'CREDIT: Velocity Warning Msg - Count=2 Days=1') {
                        result.message = System.Label.CP_WU_Maximum_payments;
                    } else if (paymentResponse.spresult.responseCode == 3006 ||
                               paymentResponse.spresult.errorText == 'Payment Amount must be greater than 0.') {
                        result.message = System.Label.CP_WU_Total_Amount_To_Pay;
                    } else if (paymentResponse.spresult.responseCode == 3823) {
                        result.message = System.Label.CP_WU_Invalid_User_Email_Address;
                    } else if (paymentResponse.spresult.responseCode == 3307) {
                        result.message = System.Label.CP_WU_Unable_to_Process_duplicate_payments;
                    } else {
                        result.message = paymentResponse.spresult.errorText;
                    }
                }
            }
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'insertRetailPaymentViaWesternUnion: ' + e.getStackTraceString());
            result.isSuccess = false;
            result.message = System.Label.Error_occured_processing_request;
        }

        return result;
    }

}