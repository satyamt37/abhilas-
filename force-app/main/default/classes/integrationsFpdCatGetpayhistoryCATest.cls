@isTest
public class integrationsFpdCatGetpayhistoryCATest {

    // Mock class to simulate SOAP response
    private class PayHistoryMock implements WebServiceMock {
        public void doInvoke(
            Object stub,
            Object request,
            Map<String, Object> response,
            String endpoint,
            String soapAction,
            String requestName,
            String responseNS,
            String responseName,
            String responseType
        ) {
            // Build fake response
            integrationsFpdCatGetpayhistoryCA.getPayHistoryByCustomerInfoResponseType mockResponse =
                new integrationsFpdCatGetpayhistoryCA.getPayHistoryByCustomerInfoResponseType();

            mockResponse.transactionId = 'TX12345';

            integrationsFpdCatGetpayhistoryCA.PayHistoryResponseType payHistoryResponse =
                new integrationsFpdCatGetpayhistoryCA.PayHistoryResponseType();

            // Response status
            integrationsFpdCatGetpayhistoryCA.ResponseStatusType respStatus =
                new integrationsFpdCatGetpayhistoryCA.ResponseStatusType();
            respStatus.RESPONSE_CODE = '200';
            respStatus.RESPONSE_MESSAGE = 'Success';
            respStatus.RESPONSE_SEVERITY = 'Info';

            payHistoryResponse.RESPONSE_STATUS = respStatus;

            // Party Info
            integrationsFpdCatComGetpayhistory.PartyType party = new integrationsFpdCatComGetpayhistory.PartyType();
            party.AccountNumber = 'ACC123';
            party.AccountName = 'Test Customer';
            party.Country = 'CA';
            payHistoryResponse.Party = party;
            
            
           

            mockResponse.PayHistoryResponse = payHistoryResponse;

            response.put('response_x', mockResponse);
        }
    }

    @isTest
    static void testGetPayHistoryByCustomerInfo() {
        Test.setMock(WebServiceMock.class, new PayHistoryMock());

        integrationsFpdCatGetpayhistoryCA.iib_APP_DWH_getPayHistoryByCustomerInfoSOAP ws =
            new integrationsFpdCatGetpayhistoryCA.iib_APP_DWH_getPayHistoryByCustomerInfoSOAP();

        Test.startTest();
        integrationsFpdCatGetpayhistoryCA.getPayHistoryByCustomerInfoResponseType result =
            ws.getPayHistoryByCustomerInfo(
                'TX12345',
                'REG123',
                'TID001',
                'John Doe',
                '123 Test Street',
                'CA',
                '12345',
                'DWH01'
            );
        Test.stopTest();

        System.assertNotEquals(null, result, 'Response should not be null');
        System.assertEquals('TX12345', result.transactionId);
        System.assertEquals('200', result.PayHistoryResponse.RESPONSE_STATUS.RESPONSE_CODE);
        System.assertEquals('ACC123', result.PayHistoryResponse.Party.AccountNumber);
        System.assertEquals('Test Customer', result.PayHistoryResponse.Party.AccountName);
    }
    @IsTest
    static void testPartyTypePojo() {
        
        integrationsFpdCatGetpayhistoryCA.PartyType party = new integrationsFpdCatGetpayhistoryCA.PartyType();

        
        party.SearchCriteria = 'Criteria1';
        party.TotalContracts = '5';
        party.ActiveContracts = '3';
        party.TimesInvoiced = '10';
        party.LegalStatus = 'Active';
        party.CurrentDelinquentContracts = '0';
        party.ActiveContractsPast36Months = '2';
        party.ActivePayHistoryInYears = '1';
        party.ActivePayMonthsPast36Months = '12';
        party.PastDueInvcP31Past24Months = '0';
        party.PastDueInvcP61Past24Months = '0';
        party.PastDueInvcP91Past24Months = '0';
        party.TotalCtrctInvcPast24Months = '15';
        party.PastDueRatePast24Months = '0';
        party.Currency_x = 'USD';
        party.AmountPastDue1 = '100';
        party.TimesPastDue1 = '1';
        party.LastPastDueDate1 = '2023-01-01';
        party.AmountPastDue30 = '200';
        party.TimesPastDue30 = '2';
        party.LastPastDueDate30 = '2023-02-01';
        party.AmountPastDue60 = '300';
        party.TimesPastDue60 = '3';
        party.LastPastDueDate60 = '2023-03-01';
        party.AmountPastDue90 = '400';
        party.TimesPastDue90 = '4';
        party.LastPastDueDate90 = '2023-04-01';
        party.RegistryId = 'R123';
        party.AccountNumber = 'ACC456';
        party.AccountName = 'Test Customer';
        party.Address = '123 Test St';
        party.City = 'TestCity';
        party.State = 'CA';
        party.Country = 'US';
        party.ZipCode = '90210';
        party.TaxIdNum = 'TAX123';
        party.TaxRefNum = 'REF456';
        party.DataSource = 'SystemX';
        party.PartyNumber = 'P789';
        party.OrgUnitCode = 'OU001';
        party.CustomerNetInvestmentAmount = '10000';
        party.MatchCount = '1';

        // Force Apex to touch the _type_info arrays by serializing
        String serialized = JSON.serialize(party);
        System.debug('Serialized PartyType: ' + serialized);

        // Assert a few values
        System.assertEquals('ACC456', party.AccountNumber);
        System.assertEquals('Test Customer', party.AccountName);
        System.assert(serialized.contains('ACC456'));
    }

}