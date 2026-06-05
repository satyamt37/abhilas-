public with sharing class GC_CVA_Vertex_Wrapper {
    public class vertexRequest{
        @AuraEnabled public string transactionId;
        @AuraEnabled public list<QuotationRequestVO> QuotationRequests;
        @AuraEnabled public string OPERATING_UNIT;
        @AuraEnabled public string URL;
    }
    public class statusVO{
        @AuraEnabled public string statusCode;
        @AuraEnabled public string messageCode;
        @AuraEnabled public string messageText;
        @AuraEnabled public string severity;
    }
    public class QuotationRequestVO{
        @AuraEnabled public datetime documentDate;
        @AuraEnabled public string transactionId;
        @AuraEnabled public string transactionType;
        @AuraEnabled public boolean returnAssistedParametersIndicator;
        @AuraEnabled public sellerVO Seller;
        @AuraEnabled public LineItemVO LineItem;
        
    }
    public class sellerVO{
        @AuraEnabled public string Company;
        @AuraEnabled public string Division;
        @AuraEnabled public String Department;
    }
    public class LineItemVO{
        @AuraEnabled public datetime postingDate;
        @AuraEnabled public string id;
        @AuraEnabled public partyVO Seller;
        @AuraEnabled public partyVO Customer;
        @AuraEnabled public productVO Product;
        @AuraEnabled public double Cost;
        @AuraEnabled public double ExtendedPrice;
        @AuraEnabled public flexFieldsVO FlexibleFields;
    }
    public class partyVO{
        @AuraEnabled public addressVO PhysicalOrigin;
        @AuraEnabled public addressVO Destination;
    }
    public class addressVO{
        @AuraEnabled public string City;
        @AuraEnabled public string MainDivision;
        @AuraEnabled public String SubDivision;
        @AuraEnabled public string PostalCode;
        @AuraEnabled public String Country;
    }
    public class productVO{
        @AuraEnabled public string ProductClass;
    }
    public class flexFieldsVO{
        @AuraEnabled public list<flexFieldVO> FlexibleCodeField;
        @AuraEnabled public list<flexFieldVO> FlexibleNumericField;
        @AuraEnabled public list<flexFieldVO> FlexibleDateField;
    }
    public class flexFieldVO{
        @AuraEnabled public string fieldId;
        @AuraEnabled public string value;
    }
    public class vertexResponse{        
        @AuraEnabled public string DatapowerError;
        @AuraEnabled public list<quotationResponseVO> QuotationResponses;
        @AuraEnabled public statusVO status;
        @AuraEnabled public boolean isError;
        @AuraEnabled public string calloutStatus;
    }
    public class quotationResponseVO{
        @AuraEnabled public string transactionId;
        @AuraEnabled public double TotalTax;
        @AuraEnabled public list<responselineItemVO> LineItem;
        @AuraEnabled public string messageText;
        @AuraEnabled public string severity;
        @AuraEnabled public string messageCode;
    }
    public class responselineItemVO{
        @AuraEnabled public list<taxesVO> Taxes;
    }
    public class taxesVO{
        @AuraEnabled public string jurisdictionLevel;
        @AuraEnabled public decimal calculatedTax;
    }

}