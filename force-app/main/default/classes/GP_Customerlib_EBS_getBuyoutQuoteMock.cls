@isTest

global with sharing class GP_Customerlib_EBS_getBuyoutQuoteMock implements WebServiceMock {
    
    @isTest
    public static GP_Customerlib_EBS_getBuyoutQuote.BuyoutQuoteResponse getBuyoutTest(){    
        
        GP_Customerlib_EBS_getBuyoutQuote.BuyoutQuoteRequestType oelement = new GP_Customerlib_EBS_getBuyoutQuote.BuyoutQuoteRequestType();
        
        GP_Customerlib_EBS_getBuyoutQuote.AssetNumbers AssetNumbers = new GP_Customerlib_EBS_getBuyoutQuote.AssetNumbers();
        GP_Customerlib_EBS_getBuyoutQuote.BuyoutQuoteResponse  oelem = new GP_Customerlib_EBS_getBuyoutQuote.BuyoutQuoteResponse();
        GP_Customerlib_EBS_getBuyoutQuote.Letter titem  = new GP_Customerlib_EBS_getBuyoutQuote.Letter();
        
        titem.RequestId = '123123123';
        titem.CountryCode ='CA';
        titem.CompanyCode='CFAL';
        titem.LetterCode='CAOAMPAYOFFLTR';
        titem.LetterDescription='CAOAMPAYOFFLTR';
        
        oelement.Letter = titem;
        oelement.ContractNumber = '0010-112465-100';
        oelement.System_x= 'OEBS';   
        oelement.PartialTermFlag = 'yes';
        oelement.AssetNumbers = AssetNumbers;
        oelement.QuoteBuyoutReason = 'Trade-in';
        oelement.RequestedBy = 'San';
        
        oelem.BuyoutAmount = 5000;
        oelem.TotalBuyoutAmount = 1000;
        oelem.DocumentResponse = 'DocumentResponse';
        oelem.DocumentResponse1 = 'DocumentResponse1';
        oelem.DocumentResponse2 = 'DocumentResponse2';
        oelem.NumberOfDocuments = 5;
        
        return oelem;
    }
    
    global void doInvoke(Object stub, Object request, Map<String, Object> response, String endpoint, String soapAction, String requestName, String responseNS,String responseName,String responseType) {
        if(requestName == 'BuyoutQuoteRequest'){
            GP_Customerlib_EBS_getBuyoutQuote.BuyoutQuoteRequestType req = (GP_Customerlib_EBS_getBuyoutQuote.BuyoutQuoteRequestType) request;  
            response.put('response_x', getBuyoutTest());
            
        }
        
    }
}