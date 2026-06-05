public without sharing class TA_Cls_Web_calculateQuote {
  // Call the new URL /services/data/v33.0/actions/custom/apex/TA_Cls_Web_calculateQuote
  public static HttpCalloutMock mock = null;
  //WRAPPER CLASS to handle request received from the mobile app
  public class Request {
    public String startDate;
    public String ExpirationDate;
    public String quoteCurrency;
    public String quoteName;
    public String quoteDescription;
    public String dealerNotes;
    public TA_Products__c[] products;
    public TA_merchandisePrograms__c[] merchandisePrograms;
    public String paymentTiming;
    public String downPayment;
    public String partnershipLevel;
    public String paymentFrequency;
    public String TermInMonths;
    public String dealerDiscount;
    public String SkipMonthsPayment;
    public String SkipMonthsInterest;
    public String gracePeriod;
    public String tradeIn;
    public String tradeInPayoff;
    public String EPP_ESC;
    public String PhysicalDamageInsurance;
    public String Tax1;
    public String Tax2;
    public String Tax3;
    public String NewTransactionState;
    public String additionalFees;
    public String additionalCosts;
    public String nonFinanceableFees;
    public String nonFinanceableCosts;
    public String dealerSpecificTax1;
    public String dealerSpecificTax2;
    public String dealerSpecificTax3;
    public String dealerSpecificAdditionalFees;
    public String dealerSpecificAdditionalCosts;
    public String dealerSpecificNonFinanceableFees;
    public String dealerSpecificNonFinanceableCosts;
    public Boolean isEdited;
    public String QuoteStandardRate;
    public String Option;
    public String CustomerRate; //not to be used first Time 
    public String ResidualValue;
    public string BalloonPayment;
    public String quoteType; //not to be used first Time
    public Boolean iseditedstandardRate;
    public Boolean iseditedCustomerRate;
    public Boolean iseditedDiscount;
    public Boolean iseditedBalloonPayment; //8245 change
    public Boolean iseditedOption; //8245 change
    public String CommencementDate;
    public String QuoteDate;
    public String TransactionStartDate;
    public String RiskRating;
    public String periodicity; //Not to be used
    public Decimal TransactionAmount;
    //public Integer DaysToDelayBasePeriod;
    public Integer FENumPmts;
    public Boolean isNegative = false;
    public List < Decimal > exchngDisc = new List < Decimal > ();
    public String currMerchandisingvalue;
    public String NonFinancedTax1;
    public String NonFinancedTax2;
    public String NonFinancedFee2;
  }

  //WRAPPER CLASS to handle response sent to the mobile app
  public class Response {
    public Boolean success;
    public String message;
    public TA_QuoteDetails__c[] quoteRslts;
  }

 
  public static List < Response > updateAccountDetails(List < Request > req) {
    System.debug('==Received Request1==' + req);
	Request usrRequest = req[0];
    List < Response > res = new List < Response > ();
    Response resp = new Response();
    
    //Create XML String with the Request Details received from Mobile App
    // SP 12_22 ALM2982
    if (String.isNotBlank(usrRequest.quoteCurrency) && usrRequest.quoteCurrency == 'AUD') {
      if (String.isNotBlank(usrRequest.tax1)) {
        for (TA_Products__c product: usrRequest.products) {
          if (usrRequest.tax1.contains('%')) {
            decimal taxAmount = TA_Cls_Web_SuperTrumpUtil.convertPercTOAmt(usrRequest.tax1, String.valueOf(product.salePrice__c), '1');
            product.salePrice__c = taxAmount + product.salePrice__c;
          }
        }
      }
    }
    // SP 12_22 ALM2982
    System.debug('==Received Request param ==' + usrRequest);
    String xmlReqToSuperTrump;
    Map <String, String> xmlReqToSuperTrumpReq = TA_Cls_Web_SuperTrumpUtil.getxmlRes(usrRequest);
    TA_QuoteDetails__c[] qtDtls;
    if (xmlReqToSuperTrumpReq.get('Error') == null) {
      xmlReqToSuperTrump = xmlReqToSuperTrumpReq.get('Success');
	  System.debug('==Supertrump input 1st call==' + xmlReqToSuperTrump);
      String superTrumpXMLResponse;
      //Call the super trump engine and receive the XML String response  
      if (Test.isRunningTest() && (mock != null)) {
        HttpRequest ht = new HttpRequest();
        ht.setEndPoint(usrRequest.isEdited + '');
        superTrumpXMLResponse = mock.respond(ht).getBody();
      } else
        superTrumpXMLResponse = IST.SuperTRUMPWebServices.ProcessXML(xmlReqToSuperTrump);
      //Read the input from super trump engine and create a new response to be sent back to the mobile app 
      System.debug('==Supertrump output 1st call==' + superTrumpXMLResponse);
      qtDtls = TA_Cls_Web_SuperTrumpUtil.parseSuperTrumpXMLResponse(superTrumpXMLResponse, usrRequest);
    }
    if (qtDtls <> null && !qtDtls.isEmpty()) {
      usrRequest.exchngDisc = new List <Decimal> ();
      for (TA_QuoteDetails__c qtRslts: qtDtls) {
        if (Test.isRunningTest() || (usrRequest.isEdited == true && (Decimal.valueof(qtRslts.quotecustRate__c.remove('%')) <= 0 || Decimal.valueof(qtRslts.quotePayment__c) <= 0))) {
          System.debug('==inside the second calculations===' + qtRslts.quotecustRate__c);
          usrRequest.paymentTiming = qtRslts.quotePymntTimeFrame__c;
          usrRequest.CustomerRate = '0';
          SET < String > merchPrgrmsId1 = new SET < String > ();
          if (usrRequest != null && usrRequest.merchandisePrograms != null) {
            for (TA_MerchandisePrograms__c m: usrRequest.merchandisePrograms) {
              merchPrgrmsId1.add(m.gcssProgramCode__c);
            }
          }
          TA_MerchandiseProgram__c t2 = new TA_MerchandiseProgram__c();
          if (merchPrgrmsId1.size() != 0) {
            t2 = [SELECT id, Name, Variance_Type__c, GCS_Program_Code__c, GCSS_Program_Code__c FROM TA_MerchandiseProgram__c WHERE GCSS_Program_Code__c IN: merchPrgrmsId1 Limit 1];
          }
          String xmlNgtvReq = TA_Cls_Web_SuperTrumpUtil.getxmlResOnEditCustomerRate(usrRequest, t2);
          System.debug('@ 2nd request input xml is ==' + xmlNgtvReq);
          String xmlNgtvRes;
          xmlNgtvRes = IST.SuperTRUMPWebServices.ProcessXML(xmlNgtvReq);
          System.debug('@2nd response xml is ==' + xmlNgtvRes);
          TA_QuoteDetails__c[] qtRsltsList = TA_Cls_Web_SuperTrumpUtil.parseSuperTrumpXMLResponse(xmlNgtvRes, usrRequest);
          qtDtls = qtRsltsList;
          System.debug('==the negative calculations results are==' + qtRsltsList);
          break;
        }

        if (qtRslts.exchngDiscnt__c <> null && qtRslts.exchngDiscnt__c == true) {
          if (qtRslts.quoteDealerDiscount__c <> null) {
            usrRequest.exchngDisc.add(Decimal.valueof(qtRslts.quoteDealerDiscount__c)); //ADD DEALER DISCOUNTS IN THE SAME ORDER
          }
        }
      }
      resp.success = true;
      resp.message = 'Values retrieved successfully';
      resp.quoteRslts = qtDtls;
      res.add(resp);
      System.debug('==the Output is ==' + resp);
      return res;
    } else {
      resp.success = false;
      if (xmlReqToSuperTrumpReq.get('Error') != null)
        resp.message = xmlReqToSuperTrumpReq.get('Error');
      else
        resp.message = 'Values retrieval failed';
      res.add(resp);
      return res;
    }
    //return null;
  }
}