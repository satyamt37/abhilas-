@istest(SeeAllData=true)
public with sharing class TA_Cls_Web_calculateQuote_UT{
      
    public static testMethod void testMethodAU(){
   
    
    Test.startTest();
        try{
        
      TA_Products__c  PR1 = new TA_Products__c();
     PR1 .Name='Test';            
            PR1 .family__c='NCE';
            PR1 .model__c='424D';
            PR1 .year__c='2015';
            PR1 .quantity__c=100;
            PR1 .salePrice__c=5000;
            PR1 .status__c='Waiting';
            PR1 .productId__c='product1';
     insert PR1 ;
     
        List<TA_Cls_Web_calculateQuote.Request> reqList = new List<TA_Cls_Web_calculateQuote.Request>();
         TA_Cls_Web_calculateQuote.Request reqst = new TA_Cls_Web_calculateQuote.Request();
            reqst.BalloonPayment='100'; 
            reqst.CommencementDate=null;
            reqst.CustomerRate='5.2';
            reqst.EPP_ESC='0'; 
            reqst.ExpirationDate='2015-11-02';
            //reqst.FENumPmts=null;
            //reqst.products=equiplist;
            reqst.products = new List<TA_Products__c>();
            reqst.products.add(PR1);
            reqst.NewTransactionState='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';
            reqst.Option=null;
            reqst.PhysicalDamageInsurance=null; 
            reqst.QuoteDate=null;
            reqst.QuoteStandardRate='5.2'; 
            reqst.ResidualValue=null;
            reqst.RiskRating=null;
            reqst.SkipMonthsInterest=null; 
            reqst.SkipMonthsPayment=null; 
            reqst.Tax1='1%'; 
            reqst.Tax2=null; 
            reqst.Tax3=null; 
            reqst.TermInMonths='24'; 
            reqst.TransactionAmount=null; 
            reqst.TransactionStartDate=null; 
            reqst.additionalCosts='0'; 
            reqst.additionalFees='0'; 
            reqst.dealerDiscount='100'; 
            reqst.dealerNotes='Test'; 
            reqst.dealerSpecificAdditionalCosts=null; 
            reqst.dealerSpecificAdditionalFees=null; 
            reqst.dealerSpecificNonFinanceableCosts=null; 
            reqst.dealerSpecificNonFinanceableFees=null; 
            reqst.dealerSpecificTax1=null; 
            reqst.dealerSpecificTax2=null; 
            reqst.dealerSpecificTax3=null; 
            reqst.downPayment='0%'; 
            reqst.gracePeriod=null; 
            reqst.isEdited=true; 
            reqst.iseditedCustomerRate=false; 
            reqst.iseditedDiscount=true; 
            reqst.iseditedstandardRate=false;
            reqst.nonFinanceableCosts=null; 
            reqst.nonFinanceableFees=null; 
            reqst.partnershipLevel='Diamond'; 
            reqst.paymentFrequency='Monthly'; 
            reqst.paymentTiming='Arrears'; 
            reqst.periodicity=null; 
            reqst.quoteCurrency='AUD'; 
            reqst.quoteDescription='Test'; 
            reqst.quoteName='Test'; 
            reqst.quoteType='Loan'; 
            reqst.startDate='2015-09-03'; 
        reqst.tradeIn='0'; 
        reqst.tradeInPayoff='0';
        reqList .add(reqst);

        Test.setMock(HttpCalloutMock.class, new SuperTrumpHttpResponseGenerator ());
        TA_Cls_Web_calculateQuote.mock = new SuperTrumpHttpResponseGenerator ();
        TA_Cls_Web_calculateQuote.updateAccountDetails(reqList );
          
           
        }catch(Exception e1){
                system.debug('error is '+e1.getMessage()+'at '+e1.getlinenumber());
        }
        
    Test.stopTest();
    }

    public static testMethod void testMethod1(){
   
    
    Test.startTest();
        try{
        
      TA_Products__c  PR1 = new TA_Products__c();
     PR1 .Name='Test';            
            PR1 .family__c='NCE';
            PR1 .model__c='424D';
            PR1 .year__c='2015';
            PR1 .quantity__c=100;
            PR1 .salePrice__c=5000;
            PR1 .status__c='Waiting';
            PR1 .productId__c='product1';
     insert PR1 ;
     
        List<TA_Cls_Web_calculateQuote.Request> reqList = new List<TA_Cls_Web_calculateQuote.Request>();
         TA_Cls_Web_calculateQuote.Request reqst = new TA_Cls_Web_calculateQuote.Request();
            reqst.BalloonPayment='100'; 
            reqst.CommencementDate=null;
            reqst.CustomerRate='5.2';
            reqst.EPP_ESC='0'; 
            reqst.ExpirationDate='2015-11-02';
            //reqst.FENumPmts=null;
            //reqst.products=equiplist;
            reqst.products = new List<TA_Products__c>();
            reqst.products.add(PR1);
            reqst.NewTransactionState='TG9hbgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAfeyjnA+UOQEQAAHgB7VwNcFTVFT4vCdmQjRAIUgV1X5BilIIJmNh2gLeb/cHVZLPuLgL9obNJFlkN2bDJGrCOUge1U/yttjN1nKkKIrRq6xQrtFattpWAKBoL1mrHn+LPlJkmONZRQHrOve++93b3ZfftBnWi3gz77jv3nHPP/e695/4+YlAFEuhhAEqhdyXshnHQUF9fDy9ADdTXN/owjqHpPE9bo9/VCtOhBGLQCaeQsMQ1SBKL0APDhtIKrnXDbc7JVT9H/qAz6FwAZ3Bq3+1OHhG/U5y+D95fGZ3UmEEX6dnPHWdc95+LdzyklKDuYsNT9lcgEAjzMqjlsKLrzl9QeE/hvEPq04qk4JEwU4vBWD8WRTjb9okDIAVWuFa4ChLLYh5SfjjlocVvXLlBiWSl5Sfo6Oix/FLpHGXgfWTi6SBJ2UXRTKI2+cjEuydeozUHXks7i6id9NwtvSXaIbE6lrTEy5gC+Bt0UrSEOlBX/Mpoe6xvleyOJhPdsI4SigylvEMWKU2dQcEWU1u0/KcjSDbBuvdmNVQ8cCNVKfmZtxOeD4f/d53Ca3pb1nNES6S/ND8Y/9eaQ1rbGFJQHQZso0OKRh1RnjHyVGrVKMvEmfSL6DxbEtFu2AXlcHEq0ReDv4MNFnQnumOLYD9W90x4GaaBO9oXifX2yXPkYDKxOt7bm0iukwPE/k/UsGRueC78uGYQlo/TrKA86K2MUZz9s12HLiY3+HBeg0OajlFE9j5LQcesSFXLnc/aVwCvsgGF1WNcqoI1jS83rWk010kFb6Ok+SwMGsuLmEuVBzb1LKx8Rifvt1dijZRCoPY0lH3VPgns+C5hJitZ2K9Ir9mbcPArw79SFVCAfUo51hkP+5TxMF6LVyGvoB8YUfnTg7Njp765dTTKa6qmQjWzlWdHzUvNOBO12tNGhZrQqz8/J9SEAaOokpFRO1RK7vXd0gYpEnK5L5K9y9yuS1yRtpDVARinKjR1EUYuW8x6unjN+UTODOaZmh4hKPqBRIOB1NA4F+dZsrstEI5Y7bMN5whdWmY/yMpGsGQ9cbR8tzSLirM7gMOl52Um6K1RpOjICAq8X6RceVk9zFDHRN3BTnEKxdrArjsPsBUhMw1lKmHZYq5XFCl3PtOLkJmJMhUFludslKkdSWbuTU6tig0YzGf5FFaeb7J8RpYxy2dhmYX2UHu+qC7t2VyknLe/AlqjHavi3TFY0F9FA2Ys2RPv6oomYWF/OcyfV+9rgeb+aniu/Xf9szf6WzbfcuzyGUOPHVH6hedGI/xlEwzdUB56vHpLaoHeljQzzSJimvCt7buuePyXv1LO/37PRQf/uFUZjDU8/NGOLerEeLPmo49uG36xtT2oBHT8zNQCtFcvQ52/1wTNuYqlZi2vSFEBTqHwfLXyVmYgpanSODSKGlHWLtgq37RmYSadvQvgTRNPGNHENo1kguVRmF1I1rQyOQrHYIKmk0l/lDIvslBtyNijrqpF0mf/NBhzwjInXI7BJ/A8n9ul6eXD4nvqjF6stAEu+M1jdx4+cNkicKWx44uv9ZJM0uf1/g+cOIZivfHOVLSL7ZV8Asdhiqk1r+PcM+BdCm/gSCF83ZvISdi8yX6P4yRihpCVIMCGrfSWxFIHcWkQwCUGEwKpTJoHsLfQQNmWSdXS+iJkC80rNz9ZUi2VSmdB2pxoiTvibwvgmgnncd5gRA65/C2hNpcnDOXSSeBOdPf2JVMdfXFcQtskBKQt4IWpUsHddapE+W9Jzbka4N82mkHusw1ybaIqLD1xkSppTRW3wriQmHIMKcGgFTXfyWByeTIIEKHVMAb+CDrJ4vTJZ3qLWYmpNMWD/TYbLOcbd6/YWuBMLDUNjWfgFCToJJk3VvARj5hhw21PAngw9wDt5AWdyxbbkCpYWrQdPMZiqxC4+bt7U8lod0dMpnVxPWnKE0oqsD+4RmYqADdDwc1xI4YTj5uYKehlyMItjYWNBozlD3bsg7DDvg68weC53rBbV2E5hrNyWt/oZddjgryUl1mfCCHLajUDmolXY/3y1yFlBoV79cWLrk0sXyawmXihMgNYy1jIOVTIPYAOq+BA3XQPAysSXSs3FCxPAtjQ08FK08LKagZWQmUjsIxT9vxgAQOrUJkBdPAR17KGUSPl6uyMk4eMdsm+WKw3rbS5X4psVj0GpAptIrTAK1RmACaCy+Px01DhavF5veETiZk70dtXAGhWWhfHJ60rrjFgVmhLIcwKlRlAlHXM3G3hyOhAe2Zic+62ZJqaeQbjdCzhfL7W8bhPp/sdoi71BINiT1I80ZOzuXJL+oyZNu8iEdQQVnVc6FgAQe4BWQY/2z/rXfvcSYs68VRL95t1T7JEiDtRTKJhGC2gIVvaA9/mSbhdzE9HtmtPcTKVSRfvJWyKtgcijjpmLilCU7jFVET8R690MsCDBCscNxNNXfUPK6K8fEP0aTXvO9T5Mp55SMIzCw4AGkg4dac2r7bhzjT90bDPJw3pU4cKp2oCy13YQ5atckzStLFEAibuqMatFTJ0Z6PI6irHd5kOKhClUAlxus5+DT8SRII8CYmieCSBa2miq/8knH0wAqorp+jVDnYKadCkR9c7PCCFYt19EFuJuwhUtYYgVaD4zsZyEBUThKpzb58ZOIRnAV9nmbzllH+y8ejNTk2PPEv2NrOdaKOe67P0aKl6gYlEeqA70Sd3WrTnS6ZnF7ZEtbppYN8F1zquASncF+3ujCY75RBuAGmIYMTzJ/D7BSEodh6kzsGm2L7rf62Ip9jEAXhiwl3z793+KJ4Zj1PF9Km4qCnaDBXtjZiYCe5Ubx8d72Wb8JjRBDGjy2GCcA5WTFBt5Cb4QyE5GHH7oK4nljxbJOGz1WY0wQIKwoQyCyiIfBgKrf6wT3aRDRk9ySNBa6tgDU578KHo7KvuVnKgIJySmQkIP7kKdNa8IoReZkKozQumnQd9h1c3Yfiu6U/87cLnFEmcEIqn3hbEmVHBJiy5SHYFQ8Iqw3OJBG5t0AsevOqtPx/zb1MkAbd4cglqeIJiZgI2R1MUbnUsZwoQ8swwkfks8t/ZaRm8HdBBTGKM4KlDyp2OS9RsM/jzvIpexNhofMwK9zlOSqdtcdRQRZOxoqhk0f2Ok5GPkxEAPWx1nMpMY8xIVmWJJsHr9sf1oSk9H/VNnUaYphmIX7EZwKCo2s7rnBn0jNevcBslIKdV3Yxjn+i3M533Tn/nxg8912adD0jYvUM+XLKKASwjX8BFOk6LCg4iP7QA58o0yk7BRZQnFu3CQS+casfNzHVwMlxesOJzWMdEqzLCIpcoLNx1unlZX8y2gGYFJ4NctZa5iAyVn9oruSMRHrVjfBfez/EkOlKrcWpJa2hLG61CAzQ2ZWzOaCkUYXgt5RnqTk03AD6GephASlgQrlc/vtRZdfdOuH0MR4qUPIKb9OO1ArPVyy6GgS8Zi1+6ikPwDbkj0bMuDxLcZvxtbMq152IJg+qCMKhlZnMMipEkDCpALbABApycru5hbSBmCYG9YxuCcmAFNgDgi3fFuy9lCFhoALjpP7YBsAEvsAGBtr5V6CTJDagtAFeJvraQ1784MMfV0iK3RS7whoAfXMySQ7gbJcLGsdgLyoEV2ACA2MK12AMMTeBrSi5XyDyZmStcrQKY6QqtbL2au0KrktwNiALzRSqNBtoRB+R3guzgSzQBGJMQVII/EF4ScgXcXkM74FvweM5jzROmtYNcw4GldmB06vlrc6ThwKoktQN1O15vBFT+eWBlHFTPPg2NYKyWf15G/c//kpV/vqH8mQcruU+4jUOhJSfAukHalLB4PziBmZ09Jczf/rkktf+sQxa9JxiQ4Mcl+aYGBfUEzjwiErWGiWH+8vC7FhyJYiQJieyjEx0KvJOBe890+t1Jc4TevP3DAEX+wTEPFMZ1QmFQFCPJocA7Fz5/gIYGDzt6M4fCUrMwQJHfP+aBopi6HV2rmEQXRgQU/ERNx0JdWvMhk04U842ZBWHB14Aj9pDPfqy0g8fravGG2AG2KQrWBs4vDArGcdPQFqwNn18YFIyjp4qCYehg7nLkQdSAwhh0lBPUHoGH7hluMhuIPM7SAMQYdJO4zchcAwIxgpO0PoQakMjfJPI4yWJGwGImVHwCQmPnJBUJPmyYtwojFrmbhQGLMdgqJqdhYWwYNHo8aq+Qf6Sdny0Jy5FkLIqXDM0+m2zxN7eZHddxfDroymgUbwiYhhJY30R/GYni4K5SnonXHUrZzRR+iWCzUgpPf1D3vVueug+/JeMbsNsUu9yMfPRtmaReNtisVGl8p2h8M+FslPyg7gFlgVa4tbAZv207sOm3irusUrNDgjsmNWtv1iPGrWySqquarG1ui63kIeWsqpVIbY/2ph23W8+Fjm4pCI38zezdW+ZgidQXBYJEYOd7LAVOr2IXfybL8zmdU3P8UhnpgJCdDVJrmSwP1TCTXkApIrwAr6qxV2FQjQ3CSzA5S+v6JuJ/iUkN1Rzup9PVYfz2pARPa0CN0bcmnGbXYlRTRCtl3xDyGE3HeIzuKfLYqRjblHoHf/OGjV3vHNk2/NMn1NKJuwx55dIZMqsEU1/76xr2UcvInUScFGffxzd8EaTPNtNzpLdbXYePHz/+X+WeVMbNgWxWixT9IN9MgCrtntRBVrlm6blorOm4VI7LKtSYwO3TurN9tDH94hXlzweoLFv3205Sb8mwW+oH4VncimI33Z/Di8PuZjeMw+9p6QNi2ZNgX0s9j0cXnugV8U75AtiHB3wrE0m5D789xo17/MqgDPx4/3avUPI2fivr8y/zevByfcSLh0azwfDllexji9k4Xh4Nx5JXxDtivbI7kexJJKPs1v1RVOP2oT6qgk2p+1N0HUyE3Zi3QRfeylQNJ+b7Uzf0lyFnCQygSSQ0gPEG/M8oxuP/QVFf3zCnvoFpHWC/N/QP17QKxUU8p6pnq6JiWX66sUMK2TSAf5X45MFI012czkfWUzDyiXNaI00c0Bpp5E4oGGnqf6GRRhMfthn5xLBgpJEromCkiU+YBW03u6vH+bhj3M2gHa6pO1PkTbUwlbHQf1iQHqbB/wG9HS1hGgA=';
            reqst.Option=null;
            reqst.PhysicalDamageInsurance=null; 
            reqst.QuoteDate=null;
            reqst.QuoteStandardRate='5.2'; 
            reqst.ResidualValue=null;
            reqst.RiskRating=null;
            reqst.SkipMonthsInterest=null; 
            reqst.SkipMonthsPayment=null; 
            reqst.Tax1='0'; 
            reqst.Tax2=null; 
            reqst.Tax3=null; 
            reqst.TermInMonths='24'; 
            reqst.TransactionAmount=null; 
            reqst.TransactionStartDate=null; 
            reqst.additionalCosts='0'; 
            reqst.additionalFees='0'; 
            reqst.dealerDiscount='100'; 
            reqst.dealerNotes='Test'; 
            reqst.dealerSpecificAdditionalCosts=null; 
            reqst.dealerSpecificAdditionalFees=null; 
            reqst.dealerSpecificNonFinanceableCosts=null; 
            reqst.dealerSpecificNonFinanceableFees=null; 
            reqst.dealerSpecificTax1=null; 
            reqst.dealerSpecificTax2=null; 
            reqst.dealerSpecificTax3=null; 
            reqst.downPayment='0%'; 
            reqst.gracePeriod=null; 
            reqst.isEdited=true; 
            reqst.iseditedCustomerRate=false; 
            reqst.iseditedDiscount=true; 
            reqst.iseditedstandardRate=false;
            reqst.nonFinanceableCosts=null; 
            reqst.nonFinanceableFees=null; 
            reqst.partnershipLevel='Diamond'; 
            reqst.paymentFrequency='Monthly'; 
            reqst.paymentTiming='Arrears'; 
            reqst.periodicity=null; 
            reqst.quoteCurrency='USD'; 
            reqst.quoteDescription='Test'; 
            reqst.quoteName='Test'; 
            reqst.quoteType='Loan'; 
            reqst.startDate='2015-09-03'; 
        reqst.tradeIn='0'; 
        reqst.tradeInPayoff='0';
        reqList .add(reqst);

        Test.setMock(HttpCalloutMock.class, new SuperTrumpHttpResponseGenerator ());
        TA_Cls_Web_calculateQuote.mock = new SuperTrumpHttpResponseGenerator ();
        TA_Cls_Web_calculateQuote.updateAccountDetails(reqList );
           reqst.isEdited=false; 
        TA_Cls_Web_calculateQuote.updateAccountDetails(reqList );   
           
        }catch(Exception e1){
                system.debug('error is '+e1.getMessage()+'at '+e1.getlinenumber());
        }
        
    Test.stopTest();
    }
    
    
     public static testMethod void testMethod2(){
   
    
    Test.startTest();
        try{
        
      TA_Products__c  PR1 = new TA_Products__c();
     PR1 .Name='Test';            
            PR1 .family__c='NCE';
            PR1 .model__c='424D';
            PR1 .year__c='2015';
            PR1 .quantity__c=100;
            PR1 .salePrice__c=5000;
            PR1 .status__c='Waiting';
            PR1 .productId__c='product1';
     insert PR1 ;
     
        List<TA_Cls_Web_calculateQuote.Request> reqList = new List<TA_Cls_Web_calculateQuote.Request>();
         TA_Cls_Web_calculateQuote.Request reqst = new TA_Cls_Web_calculateQuote.Request();
            reqst.BalloonPayment='100'; 
            reqst.CommencementDate=null;
            reqst.CustomerRate='5.2';
            reqst.EPP_ESC='0'; 
            reqst.ExpirationDate='2015-11-02';
            //reqst.FENumPmts=null;
            //reqst.products=equiplist;
            reqst.products = new List<TA_Products__c>();
            reqst.products.add(PR1);
            reqst.NewTransactionState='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';
            reqst.Option=null;
            reqst.PhysicalDamageInsurance=null; 
            reqst.QuoteDate=null;
            reqst.QuoteStandardRate='5.2'; 
            reqst.ResidualValue=null;
            reqst.RiskRating=null;
            reqst.SkipMonthsInterest=null; 
            reqst.SkipMonthsPayment=null; 
            reqst.Tax1='0'; 
            reqst.Tax2=null; 
            reqst.Tax3=null; 
            reqst.TermInMonths='24'; 
            reqst.TransactionAmount=null; 
            reqst.TransactionStartDate=null; 
            reqst.additionalCosts='0'; 
            reqst.additionalFees='0'; 
            reqst.dealerDiscount='100'; 
            reqst.dealerNotes='Test'; 
            reqst.dealerSpecificAdditionalCosts=null; 
            reqst.dealerSpecificAdditionalFees=null; 
            reqst.dealerSpecificNonFinanceableCosts=null; 
            reqst.dealerSpecificNonFinanceableFees=null; 
            reqst.dealerSpecificTax1=null; 
            reqst.dealerSpecificTax2=null; 
            reqst.dealerSpecificTax3=null; 
            reqst.downPayment='0%'; 
            reqst.gracePeriod=null; 
            reqst.isEdited=true; 
            reqst.iseditedCustomerRate=false; 
            reqst.iseditedDiscount=true; 
            reqst.iseditedstandardRate=false;
            reqst.nonFinanceableCosts=null; 
            reqst.nonFinanceableFees=null; 
            reqst.partnershipLevel='Diamond'; 
            reqst.paymentFrequency='Monthly'; 
            reqst.paymentTiming='Arrears'; 
            reqst.periodicity=null; 
            reqst.quoteCurrency='USD'; 
            reqst.quoteDescription='Test'; 
            reqst.quoteName='Test'; 
            reqst.quoteType='Loan'; 
            reqst.startDate='2015-09-03'; 
        reqst.tradeIn='0'; 
        reqst.tradeInPayoff='0';
        reqList .add(reqst);

        Test.setMock(HttpCalloutMock.class, new SuperTrumpHttpFailedResponseGenerator ());
        TA_Cls_Web_calculateQuote.mock = new SuperTrumpHttpFailedResponseGenerator ();
        TA_Cls_Web_calculateQuote.updateAccountDetails(reqList );
           reqst.isEdited=false; 
        TA_Cls_Web_calculateQuote.updateAccountDetails(reqList );   
           
        }catch(Exception e1){
                system.debug('error is '+e1.getMessage()+'at '+e1.getlinenumber());
        }
    Test.stopTest();
    }
    public class SuperTrumpHttpResponseGenerator implements HttpCalloutMock{
        public HTTPResponse respond(HTTPRequest req){   
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'text/xml');
            res.setBody('<Response><Result>success</Result><Message/><SUPERTRUMP><TRANSACTION><PassThruData><QuoteTypes>Loan</QuoteTypes><PaymentTimings>Advance</PaymentTimings><StandardRate>5.200%</StandardRate></PassThruData><Assets count="1"><Asset index="0"><CQSAssetData><Totalfinancedamount>1121</Totalfinancedamount></CQSAssetData></Asset></Assets><Assets count="2"><Asset index="1"><CQSAssetData><Totalfinancedamount>1121</Totalfinancedamount></CQSAssetData></Asset></Assets><CqsData><BasePayment>42.1427961899385</BasePayment><WeeklyEquiv>9.72526065921658</WeeklyEquiv><HourlyEquiv>0.24313151648041</HourlyEquiv><MiddleEastFlatRate>0</MiddleEastFlatRate><MiddleEastFlatCustomerRate>0.025563583532231</MiddleEastFlatCustomerRate><MiddleEastReducingRate>0.052</MiddleEastReducingRate><AnnualFlatRate>0.025563583532231</AnnualFlatRate><TotalInterestRate>0.12781791766116</TotalInterestRate><TotalInterestPaid>286.567771396311</TotalInterestPaid><CISOverPayment>0.023017491678419</CISOverPayment><BlendedCustomerRate>-0.050091575956035</BlendedCustomerRate><FENumPmts>60</FENumPmts></CqsData><TermInMonths>60</TermInMonths><Fees count="4"><Fee index="0"><Description>EPP/ESC</Description><Amount>0</Amount><FeeDate>2015-09-28</FeeDate><IsAnExpense>false</IsAnExpense><IsLesseeObligation>true</IsLesseeObligation><KeptAsAPercent>false</KeptAsAPercent><PercentOfTotalCost>0</PercentOfTotalCost></Fee></Fees><Yields index="*" count="6"><Yield Name="UK APR"><NPT>0.051257763619993</NPT></Yield></Yields><Subsidies count="2"><Subsidy index="0"><AssociationIndex>0</AssociationIndex><CQSSubsidyData><ProgramName>Dealer Subsidy</ProgramName><ManufMax>0</ManufMax><DealerMax>0</DealerMax><CFSCMax>0</CFSCMax><Other1Max>0</Other1Max><ManufAmt>0</ManufAmt><DealerAmt>4.9999999999998</DealerAmt><CFSCAmt>0</CFSCAmt><Other1Amt>0</Other1Amt><Adjustable>true</Adjustable><ManufPct>0</ManufPct><DealerPct>0.0044603033006243</DealerPct><CFSCPct>0</CFSCPct><Other1Pct>0</Other1Pct></CQSSubsidyData></Subsidy><Subsidy index="1"><AssociationIndex>1</AssociationIndex><CQSSubsidyData><ProgramName>Dealer Subsidy</ProgramName><ManufMax>0</ManufMax><DealerMax>0</DealerMax><CFSCMax>0</CFSCMax><Other1Max>0</Other1Max><ManufAmt>0</ManufAmt><DealerAmt>4.9999999999998</DealerAmt><CFSCAmt>0</CFSCAmt><Other1Amt>0</Other1Amt><Adjustable>true</Adjustable><ManufPct>0</ManufPct><DealerPct>0.0044603033006243</DealerPct><CFSCPct>0</CFSCPct><Other1Pct>0</Other1Pct></CQSSubsidyData></Subsidy></Subsidies><TransactionState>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</TransactionState><Rents count="2"><Rent index="0"><IsActive>true</IsActive><Description>NONE</Description><FedTaxMethod>Default</FedTaxMethod><StateTaxMethod>Default</StateTaxMethod><AutoFunding>Amount to finance</AutoFunding><SumOfFundings>1121</SumOfFundings><FedTaxablePct>1</FedTaxablePct><StateTaxablePct>1</StateTaxablePct><DefaultBalancingFor>Payments</DefaultBalancingFor><DefaultBalancingHow>Proportional</DefaultBalancingHow><SkipMethod>Zero</SkipMethod><SkipPaymentAmount>0</SkipPaymentAmount><UseFundingsAndRate>true</UseFundingsAndRate><StepwiseEOMTreatment>false</StepwiseEOMTreatment><NoTaxEffect>false</NoTaxEffect><AssociationIndex>0</AssociationIndex><AdjustOnTarget>true</AdjustOnTarget><AdjustWhileEditingCost>true</AdjustWhileEditingCost><AdjustWhileTargetingCost>false</AdjustWhileTargetingCost><CompoundMonthly>false</CompoundMonthly><FirstStartAccrual>2015-09-28</FirstStartAccrual><AssociationMethod>Asset</AssociationMethod><IncludeinMLPPVwoballoon>false</IncludeinMLPPVwoballoon><IncludeinMLPPVballoononly>false</IncludeinMLPPVballoononly><ResidualAsFunding>Yes</ResidualAsFunding><AdvancePayment>0</AdvancePayment><StCreationID>0</StCreationID><Inflationfactor>0</Inflationfactor><PID>102</PID><FID>101</FID><IncludeEquityFeesinFundings>false</IncludeEquityFeesinFundings><SumOfPayments>1264.28388569816</SumOfPayments><CashflowSteps><CashflowStep index="0"><EndAccrual>2015-09-28</EndAccrual><FirstPaymentDate>2015-09-28</FirstPaymentDate><Type>Funding</Type><Amount>-1121</Amount><AmountLocked>false</AmountLocked><Balance>1121</Balance><FEType>Funding</FEType></CashflowStep><CashflowStep index="1"><NumberOfPayments>60</NumberOfPayments><DaysInPeriod>30</DaysInPeriod><Periodicity>Monthly</Periodicity><StartAccrual>2015-09-28</StartAccrual><EndAccrual>2020-09-28</EndAccrual><FirstPaymentDate>2015-09-28</FirstPaymentDate><Type>Payment</Type><IsStub>false</IsStub><IsAdvance>true</IsAdvance><Rate>0.050091577464143</Rate><Amount>21.0713980949693</Amount><AmountLocked>false</AmountLocked><RateLocked>false</RateLocked><Balance>0.0000050697206930295</Balance><PaymentTiming>Advance</PaymentTiming><LeaseRateFactor>0.0093984826471763</LeaseRateFactor><FEType>Payment</FEType></CashflowStep></CashflowSteps><YearWhen>Full-term</YearWhen><YearCalculated>360</YearCalculated><YearSkipWeekends>false</YearSkipWeekends><YearApplied>360</YearApplied><YearMove30th>true</YearMove30th><Structure>Level</Structure><StatisticalModePayment>21.0713980949693</StatisticalModePayment><AmortOverMonths>60</AmortOverMonths><UIName>NONE</UIName><Disabled>false</Disabled><DownPayment>0</DownPayment><NumberOfPayments>60</NumberOfPayments><Periodicity>Monthly</Periodicity><AvgPayment>21.0713980949693</AvgPayment></Rent></Rents><Results><Stream query="yes" name="Rent"><Type>Activity</Type><Total>2528.56777139631</Total><Amounts><Amount date="2015-09-28">42.1427961899385</Amount></Amounts></Stream></Results></TRANSACTION><Exceptions><Exception><Number>15</Number><Description>Error Getting Variable</Description><XPath>/SUPERTRUMP/TRANSACTION/Yields/Yield/NPT</XPath><SourceOffset>278219</SourceOffset><SourceLine>1</SourceLine></Exception></Exceptions></SUPERTRUMP></Response>');
            res.setStatusCode(200);
            return res;
        }
    }
     public class SuperTrumpHttpFailedResponseGenerator implements HttpCalloutMock{
        public HTTPResponse respond(HTTPRequest req){   
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'text/xml');
            res.setBody('<Response><Message>Error</Message></Response>');
            res.setStatusCode(400);
            return res;
        }
    }
}