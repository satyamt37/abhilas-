@isTest
public class TA_Cls_Web_SuperTrumpUtil_test {
    public static TA_Country__c cntry= new TA_Country__c();
    public static string mylocale;
    public static string myCountry;
    
    static void loaddata() {
        
        mylocale =[select id , Portal_Locale__c from user where id = :  UserInfo.getuserid()].Portal_Locale__c;
        TA_Country__c countr1= new TA_Country__c();
        system.debug('mylocale---->'+mylocale) ;
        if(mylocale != null && mylocale.length() == 5)
        {
            String loca = mylocale.substring(3, 5);
            countr1.Name=loca;
            countr1.Country_Code__c=loca;
            myCountry=loca;
        }       
        else if(mylocale != null && mylocale.contains('Canada'))
        {
            countr1.Name='CA';
            countr1.Country_Code__c='CA';
            countr1.Geo_Region__c='North America';myCountry='CA';
        }
        else
        {
            countr1.Name='US';
            countr1.Country_Code__c='US';
            countr1.Geo_Region__c='North America';
            myCountry='US';
        }
        insert countr1;
        
        cntry= countr1;
        
    }
    public static    User user;
    static {   
        //setting up CP_Properties__c
        cpProperties();                        
        loaddata();
    }
    
    static void cpProperties(){
        CP_Properties__c cpp = new CP_Properties__c();
        cpp.name='Portal Manager Overage ID';
        cpp.value__c = '00eF0000000FYdOIAW';
        insert cpp;
        
        CP_Properties__c cpp1 = new CP_Properties__c();
        cpp1.name='Dealer Logged-In Profile ID'; //kjhb 6/2016 - ALM 667 (Dealer License Migration Project) changed 'Portal Partner Id' to 'Dealer Logged-In Profile ID'
        cpp1.value__c = '00eF0000001IUBO';
        insert cpp1;
    }
    
    static void insertTestData(){
        
        
        // UserRole userRole1 = utilTestCRMService.createRole('Manager All', null);
        Profile profile = [Select Id, Name From Profile where Name ='System Administrator'];
        user = new User(alias = 'alias', firstName = 'testuniquef', lastname= 'testuniquel',  email= 'testunique@test.com',  emailencodingkey='UTF-8', languagelocalekey='ja', 
                        localesidkey='ja', profileid = profile.Id,  timezonesidkey='America/Los_Angeles',  username = 'testunique@test.com',
                        companyName = 'test', 
                        Country__c = 'CHINA');
        try {
            insert user;
        } catch (Exception e) {
            System.debug('An error occurred');
        }
    }

    public static testmethod void testMethodParseXML(){
  //    	String xmlResponse = '<?xml version="1.0" encoding="UTF-8"?><root><element1/><element3/><element2/><SUPERTRUMP><TRANSACTION><PassThruData><QuoteTypes>Type1</QuoteTypes><PaymentTimings>Timing1</PaymentTimings><StandardRate>10%</StandardRate></PassThruData><Assets><Asset><CQSAssetData><Totalfinancedamount>5000</Totalfinancedamount><ZeroInterestPaymentAmount>100</ZeroInterestPaymentAmount><ZeroInterestSubsidyAmount>50</ZeroInterestSubsidyAmount></CQSAssetData></Asset></Assets><CqsData><BasePayment>828.23354177098</BasePayment><WeeklyEquiv>50</WeeklyEquiv><HourlyEquiv>10</HourlyEquiv><MiddleEastFlatCustomerRate>3</MiddleEastFlatCustomerRate><MiddleEastReducingRate>2.5</MiddleEastReducingRate><AnnualFlatRate>4</AnnualFlatRate><TotalInterestRate>5</TotalInterestRate><TotalInterestPaid>300</TotalInterestPaid><CISOverPayment>1</CISOverPayment><BlendedCustomerRate>6</BlendedCustomerRate></CqsData><TermInMonths>12</TermInMonths><Fees><Fee><NonFinanceableFee>500</NonFinanceableFee></Fee></Fees><Yields><Yield><CQSSubsidyData><ProgramName>DealerSubsidy</ProgramName><DealerAmt>100</DealerAmt></CQSSubsidyData></Yield></Yields><Rents><CashFlowSteps><FEType>Balloon</FEType><Amount>1000</Amount></CashFlowSteps><StatisticalModePayment>200</StatisticalModePayment></Rents></TRANSACTION></SUPERTRUMP></root> ';
//        String xmlResponse='<Response><Result>success</Result><Message/><SUPERTRUMP><TRANSACTION><PassThruData><QuoteTypes>Loan</QuoteTypes><PaymentTimings>Advance</PaymentTimings><StandardRate>4.000%</StandardRate></PassThruData><Assets count="1"><Asset index="0"><CQSAssetData><Totalfinancedamount>112080000</Totalfinancedamount><ZeroInterestPaymentAmount>1868000</ZeroInterestPaymentAmount><ZeroInterestSubsidyAmount>10311237.0901369</ZeroInterestSubsidyAmount></CQSAssetData></Asset></Assets><Assets count="2"><Asset index="1"><CQSAssetData><Totalfinancedamount>112080000</Totalfinancedamount><ZeroInterestPaymentAmount>1868000</ZeroInterestPaymentAmount><ZeroInterestSubsidyAmount>10311237.090137</ZeroInterestSubsidyAmount></CQSAssetData></Asset></Assets><CqsData><BasePayment>4114532.47567225</BasePayment><WeeklyEquiv>949507.4943859</WeeklyEquiv><HourlyEquiv>23737.6873596476</HourlyEquiv><MiddleEastFlatRate>0</MiddleEastFlatRate><MiddleEastFlatCustomerRate>0.020264051160185</MiddleEastFlatCustomerRate><MiddleEastReducingRate>0.04</MiddleEastReducingRate><AnnualFlatRate>0.020264051160185</AnnualFlatRate><TotalInterestRate>0.10132025580092</TotalInterestRate><TotalInterestPaid>22711948.5403351</TotalInterestPaid><CISOverPayment>0.046871948540335</CISOverPayment><BlendedCustomerRate>0.040000000003272</BlendedCustomerRate><FENumPmts>60</FENumPmts></CqsData><TermInMonths>60</TermInMonths><Fees count="6"><Fee index="0"><Description>CTAX</Description><Amount>16000000</Amount><FeeDate>2018-03-08</FeeDate><IsAnExpense>true</IsAnExpense><IsLesseeObligation>true</IsLesseeObligation><KeptAsAPercent>false</KeptAsAPercent><PercentOfTotalCost>0.08</PercentOfTotalCost></Fee><Fee index="1"><Description>EPP/ESC</Description><Amount>0</Amount><FeeDate>2018-03-08</FeeDate><IsAnExpense>false</IsAnExpense><IsLesseeObligation>true</IsLesseeObligation><KeptAsAPercent>false</KeptAsAPercent><PercentOfTotalCost>0</PercentOfTotalCost></Fee><Fee index="2"><Description>Physical Damage Insurance</Description><Amount>8160000</Amount><FeeDate>2018-03-08</FeeDate><IsAnExpense>false</IsAnExpense><IsLesseeObligation>true</IsLesseeObligation><KeptAsAPercent>false</KeptAsAPercent><PercentOfTotalCost>0.0408</PercentOfTotalCost></Fee><Fee index="3"><Description>Tax 2</Description><Amount>0</Amount><FeeDate>2018-03-08</FeeDate><IsAnExpense>true</IsAnExpense><IsLesseeObligation>true</IsLesseeObligation><KeptAsAPercent>false</KeptAsAPercent><PercentOfTotalCost>0</PercentOfTotalCost></Fee><Fee index="4"><Description>Additional Fees</Description><Amount>0</Amount><FeeDate>2018-03-08</FeeDate><IsAnExpense>false</IsAnExpense><IsLesseeObligation>true</IsLesseeObligation><KeptAsAPercent>false</KeptAsAPercent><PercentOfTotalCost>0</PercentOfTotalCost></Fee><Fee index="5"><Description>Additional Costs</Description><Amount>0</Amount><FeeDate>2018-03-08</FeeDate><IsAnExpense>true</IsAnExpense><IsLesseeObligation>false</IsLesseeObligation><KeptAsAPercent>false</KeptAsAPercent><PercentOfTotalCost>0</PercentOfTotalCost></Fee></Fees><Yields index="*" count="6"><Yield Name="UK APR"><NPT>0.093078694012683</NPT></Yield></Yields><Subsidies count="2"><Subsidy index="0"><AssociationIndex>0</AssociationIndex><CQSSubsidyData><ProgramName>Dealer Subsidy</ProgramName><ManufMax>0</ManufMax><DealerMax>0</DealerMax><CFSCMax>0</CFSCMax><Other1Max>0</Other1Max><ManufAmt>0</ManufAmt><DealerAmt>-0.00043412978852512</DealerAmt><CFSCAmt>0</CFSCAmt><Other1Amt>0</Other1Amt><Adjustable>true</Adjustable><ManufPct>0</ManufPct><DealerPct>-0.0000000000038733921174618</DealerPct><CFSCPct>0</CFSCPct><Other1Pct>0</Other1Pct></CQSSubsidyData></Subsidy><Subsidy index="1"><AssociationIndex>1</AssociationIndex><CQSSubsidyData><ProgramName>Dealer Subsidy</ProgramName><ManufMax>0</ManufMax><DealerMax>0</DealerMax><CFSCMax>0</CFSCMax><Other1Max>0</Other1Max><ManufAmt>0</ManufAmt><DealerAmt>-0.00043411869169543</DealerAmt><CFSCAmt>0</CFSCAmt><Other1Amt>0</Other1Amt><Adjustable>true</Adjustable><ManufPct>0</ManufPct><DealerPct>-0.0000000000038732931093454</DealerPct><CFSCPct>0</CFSCPct><Other1Pct>0</Other1Pct></CQSSubsidyData></Subsidy></Subsidies><TransactionState>TG9h</TransactionState><Rents count="2"><Rent index="0"><IsActive>true</IsActive><Description>NONE</Description><FedTaxMethod>Default</FedTaxMethod><StateTaxMethod>Default</StateTaxMethod><AutoFunding>Amount to finance</AutoFunding><SumOfFundings>112080000</SumOfFundings><FedTaxablePct>1</FedTaxablePct><StateTaxablePct>1</StateTaxablePct><DefaultBalancingFor>Payments</DefaultBalancingFor><DefaultBalancingHow>Proportional</DefaultBalancingHow><SkipMethod>Zero</SkipMethod><SkipPaymentAmount>0</SkipPaymentAmount><UseFundingsAndRate>true</UseFundingsAndRate><StepwiseEOMTreatment>false</StepwiseEOMTreatment><NoTaxEffect>false</NoTaxEffect><AssociationIndex>0</AssociationIndex><AdjustOnTarget>true</AdjustOnTarget><AdjustWhileEditingCost>true</AdjustWhileEditingCost><AdjustWhileTargetingCost>false</AdjustWhileTargetingCost><CompoundMonthly>false</CompoundMonthly><FirstStartAccrual>2018-03-08</FirstStartAccrual><AssociationMethod>Asset</AssociationMethod><IncludeinMLPPVwoballoon>false</IncludeinMLPPVwoballoon><IncludeinMLPPVballoononly>false</IncludeinMLPPVballoononly><ResidualAsFunding>Yes</ResidualAsFunding><AdvancePayment>0</AdvancePayment><StCreationID>0</StCreationID><Inflationfactor>0</Inflationfactor><PID>102</PID><FID>101</FID><IncludeEquityFeesinFundings>false</IncludeEquityFeesinFundings><SumOfPayments>123435974.270168</SumOfPayments><CashflowSteps><CashflowStep index="0"><EndAccrual>2018-03-08</EndAccrual><FirstPaymentDate>2018-03-08</FirstPaymentDate><Type>Funding</Type><Amount>-112080000</Amount><AmountLocked>false</AmountLocked><Balance>112080000</Balance><FEType>Funding</FEType></CashflowStep><CashflowStep index="1"><NumberOfPayments>60</NumberOfPayments><DaysInPeriod>30</DaysInPeriod><Periodicity>Monthly</Periodicity><StartAccrual>2018-03-08</StartAccrual><EndAccrual>2023-03-08</EndAccrual><FirstPaymentDate>2018-03-08</FirstPaymentDate><Type>Payment</Type><IsStub>false</IsStub><IsAdvance>true</IsAdvance><Rate>0.040000000001636</Rate><Amount>2057266.23783613</Amount><AmountLocked>false</AmountLocked><RateLocked>false</RateLocked><Balance>-0.0000000013969838619232</Balance><PaymentTiming>Advance</PaymentTiming><LeaseRateFactor>0.010286331189181</LeaseRateFactor><FEType>Payment</FEType></CashflowStep></CashflowSteps><YearWhen>Full-term</YearWhen><YearCalculated>360</YearCalculated><YearSkipWeekends>false</YearSkipWeekends><YearApplied>360</YearApplied><YearMove30th>true</YearMove30th><Structure>Level</Structure><StatisticalModePayment>2057266.23783613</StatisticalModePayment><AmortOverMonths>60</AmortOverMonths><UIName>NONE</UIName><Disabled>false</Disabled><DownPayment>0</DownPayment><NumberOfPayments>60</NumberOfPayments><Periodicity>Monthly</Periodicity><AvgPayment>2057266.23783613</AvgPayment></Rent><Rent index="1"><IsActive>true</IsActive><FedTaxMethod>Default</FedTaxMethod><StateTaxMethod>Default</StateTaxMethod><AutoFunding>Amount to finance</AutoFunding><SumOfFundings>112080000</SumOfFundings><FedTaxablePct>1</FedTaxablePct><StateTaxablePct>1</StateTaxablePct><DefaultBalancingFor>Payments</DefaultBalancingFor><DefaultBalancingHow>Proportional</DefaultBalancingHow><SkipMethod>Zero</SkipMethod><SkipPaymentAmount>0</SkipPaymentAmount><UseFundingsAndRate>true</UseFundingsAndRate><StepwiseEOMTreatment>false</StepwiseEOMTreatment><NoTaxEffect>false</NoTaxEffect><AssociationIndex>1</AssociationIndex><AdjustOnTarget>true</AdjustOnTarget><AdjustWhileEditingCost>true</AdjustWhileEditingCost><AdjustWhileTargetingCost>false</AdjustWhileTargetingCost><CompoundMonthly>false</CompoundMonthly><FirstStartAccrual>2018-03-08</FirstStartAccrual><AssociationMethod>Asset</AssociationMethod><IncludeinMLPPVwoballoon>false</IncludeinMLPPVwoballoon><IncludeinMLPPVballoononly>false</IncludeinMLPPVballoononly><ResidualAsFunding>Yes</ResidualAsFunding><AdvancePayment>0</AdvancePayment><StCreationID>0</StCreationID><Inflationfactor>0</Inflationfactor><PID>115</PID><FID>114</FID><IncludeEquityFeesinFundings>false</IncludeEquityFeesinFundings><SumOfPayments>123435974.270168</SumOfPayments><CashflowSteps><CashflowStep index="0"><EndAccrual>2018-03-08</EndAccrual><FirstPaymentDate>2018-03-08</FirstPaymentDate><Type>Funding</Type><Amount>-112080000</Amount><AmountLocked>false</AmountLocked><Balance>112080000</Balance><FEType>Funding</FEType></CashflowStep><CashflowStep index="1"><NumberOfPayments>60</NumberOfPayments><DaysInPeriod>30</DaysInPeriod><Periodicity>Monthly</Periodicity><StartAccrual>2018-03-08</StartAccrual><EndAccrual>2023-03-08</EndAccrual><FirstPaymentDate>2018-03-08</FirstPaymentDate><Type>Payment</Type><IsStub>false</IsStub><IsAdvance>true</IsAdvance><Rate>0.040000000001636</Rate><Amount>2057266.23783613</Amount><AmountLocked>false</AmountLocked><RateLocked>false</RateLocked><Balance>-0.000000014202669262886</Balance><PaymentTiming>Advance</PaymentTiming><LeaseRateFactor>0.010286331189181</LeaseRateFactor><FEType>Payment</FEType></CashflowStep></CashflowSteps><YearWhen>Full-term</YearWhen><YearCalculated>360</YearCalculated><YearSkipWeekends>false</YearSkipWeekends><YearApplied>360</YearApplied><YearMove30th>true</YearMove30th><Structure>Level</Structure><StatisticalModePayment>2057266.23783613</StatisticalModePayment><AmortOverMonths>60</AmortOverMonths><UIName>Rents #2</UIName><Disabled>false</Disabled><DownPayment>0</DownPayment><NumberOfPayments>60</NumberOfPayments><Periodicity>Monthly</Periodicity><AvgPayment>2057266.23783613</AvgPayment></Rent></Rents><Results><Stream query="yes" name="Rent"><Type>Activity</Type><Total>246871948.540335</Total><Amounts><Amount date="2018-03-08">4114532.47567225</Amount><Amount date="2018-04-08">4114532.47567225</Amount><Amount date="2018-05-08">4114532.47567225</Amount><Amount date="2018-06-08">4114532.47567225</Amount><Amount date="2018-07-08">4114532.47567225</Amount><Amount date="2018-08-08">4114532.47567225</Amount><Amount date="2018-09-08">4114532.47567225</Amount><Amount date="2018-10-08">4114532.47567225</Amount><Amount date="2018-11-08">4114532.47567225</Amount><Amount date="2018-12-08">4114532.47567225</Amount><Amount date="2019-01-08">4114532.47567225</Amount><Amount date="2019-02-08">4114532.47567225</Amount><Amount date="2019-03-08">4114532.47567225</Amount><Amount date="2019-04-08">4114532.47567225</Amount><Amount date="2019-05-08">4114532.47567225</Amount><Amount date="2019-06-08">4114532.47567225</Amount><Amount date="2019-07-08">4114532.47567225</Amount><Amount date="2019-08-08">4114532.47567225</Amount><Amount date="2019-09-08">4114532.47567225</Amount><Amount date="2019-10-08">4114532.47567225</Amount><Amount date="2019-11-08">4114532.47567225</Amount><Amount date="2019-12-08">4114532.47567225</Amount><Amount date="2020-01-08">4114532.47567225</Amount><Amount date="2020-02-08">4114532.47567225</Amount><Amount date="2020-03-08">4114532.47567225</Amount><Amount date="2020-04-08">4114532.47567225</Amount><Amount date="2020-05-08">4114532.47567225</Amount><Amount date="2020-06-08">4114532.47567225</Amount><Amount date="2020-07-08">4114532.47567225</Amount><Amount date="2020-08-08">4114532.47567225</Amount><Amount date="2020-09-08">4114532.47567225</Amount><Amount date="2020-10-08">4114532.47567225</Amount><Amount date="2020-11-08">4114532.47567225</Amount><Amount date="2020-12-08">4114532.47567225</Amount><Amount date="2021-01-08">4114532.47567225</Amount><Amount date="2021-02-08">4114532.47567225</Amount><Amount date="2021-03-08">4114532.47567225</Amount><Amount date="2021-04-08">4114532.47567225</Amount><Amount date="2021-05-08">4114532.47567225</Amount><Amount date="2021-06-08">4114532.47567225</Amount><Amount date="2021-07-08">4114532.47567225</Amount><Amount date="2021-08-08">4114532.47567225</Amount><Amount date="2021-09-08">4114532.47567225</Amount><Amount date="2021-10-08">4114532.47567225</Amount><Amount date="2021-11-08">4114532.47567225</Amount><Amount date="2021-12-08">4114532.47567225</Amount><Amount date="2022-01-08">4114532.47567225</Amount><Amount date="2022-02-08">4114532.47567225</Amount><Amount date="2022-03-08">4114532.47567225</Amount><Amount date="2022-04-08">4114532.47567225</Amount><Amount date="2022-05-08">4114532.47567225</Amount><Amount date="2022-06-08">4114532.47567225</Amount><Amount date="2022-07-08">4114532.47567225</Amount><Amount date="2022-08-08">4114532.47567225</Amount><Amount date="2022-09-08">4114532.47567225</Amount><Amount date="2022-10-08">4114532.47567225</Amount><Amount date="2022-11-08">4114532.47567225</Amount><Amount date="2022-12-08">4114532.47567225</Amount><Amount date="2023-01-08">4114532.47567225</Amount><Amount date="2023-02-08">4114532.47567225</Amount></Amounts></Stream><Stream query="yes" name="RoundedRentWithResidual"><Type>Activity</Type><Total>246871948.8</Total><Amounts><Amount date="2018-03-08">4114532.48</Amount><Amount date="2018-04-08">4114532.48</Amount><Amount date="2018-05-08">4114532.48</Amount><Amount date="2018-06-08">4114532.48</Amount><Amount date="2018-07-08">4114532.48</Amount><Amount date="2018-08-08">4114532.48</Amount><Amount date="2018-09-08">4114532.48</Amount><Amount date="2018-10-08">4114532.48</Amount><Amount date="2018-11-08">4114532.48</Amount><Amount date="2018-12-08">4114532.48</Amount><Amount date="2019-01-08">4114532.48</Amount><Amount date="2019-02-08">4114532.48</Amount><Amount date="2019-03-08">4114532.48</Amount><Amount date="2019-04-08">4114532.48</Amount><Amount date="2019-05-08">4114532.48</Amount><Amount date="2019-06-08">4114532.48</Amount><Amount date="2019-07-08">4114532.48</Amount><Amount date="2019-08-08">4114532.48</Amount><Amount date="2019-09-08">4114532.48</Amount><Amount date="2019-10-08">4114532.48</Amount><Amount date="2019-11-08">4114532.48</Amount><Amount date="2019-12-08">4114532.48</Amount><Amount date="2020-01-08">4114532.48</Amount><Amount date="2020-02-08">4114532.48</Amount><Amount date="2020-03-08">4114532.48</Amount><Amount date="2020-04-08">4114532.48</Amount><Amount date="2020-05-08">4114532.48</Amount><Amount date="2020-06-08">4114532.48</Amount><Amount date="2020-07-08">4114532.48</Amount><Amount date="2020-08-08">4114532.48</Amount><Amount date="2020-09-08">4114532.48</Amount><Amount date="2020-10-08">4114532.48</Amount><Amount date="2020-11-08">4114532.48</Amount><Amount date="2020-12-08">4114532.48</Amount><Amount date="2021-01-08">4114532.48</Amount><Amount date="2021-02-08">4114532.48</Amount><Amount date="2021-03-08">4114532.48</Amount><Amount date="2021-04-08">4114532.48</Amount><Amount date="2021-05-08">4114532.48</Amount><Amount date="2021-06-08">4114532.48</Amount><Amount date="2021-07-08">4114532.48</Amount><Amount date="2021-08-08">4114532.48</Amount><Amount date="2021-09-08">4114532.48</Amount><Amount date="2021-10-08">4114532.48</Amount><Amount date="2021-11-08">4114532.48</Amount><Amount date="2021-12-08">4114532.48</Amount><Amount date="2022-01-08">4114532.48</Amount><Amount date="2022-02-08">4114532.48</Amount><Amount date="2022-03-08">4114532.48</Amount><Amount date="2022-04-08">4114532.48</Amount><Amount date="2022-05-08">4114532.48</Amount><Amount date="2022-06-08">4114532.48</Amount><Amount date="2022-07-08">4114532.48</Amount><Amount date="2022-08-08">4114532.48</Amount><Amount date="2022-09-08">4114532.48</Amount><Amount date="2022-10-08">4114532.48</Amount><Amount date="2022-11-08">4114532.48</Amount><Amount date="2022-12-08">4114532.48</Amount><Amount date="2023-01-08">4114532.48</Amount><Amount date="2023-02-08">4114532.48</Amount></Amounts></Stream><Stream query="yes" admin="foo" name="Rent"><Type>Activity</Type><Total>246871948.540335</Total><Amounts><Amount date="2018-03-08">4114532.47567225</Amount><Amount date="2018-04-08">4114532.47567225</Amount><Amount date="2018-05-08">4114532.47567225</Amount><Amount date="2018-06-08">4114532.47567225</Amount><Amount date="2018-07-08">4114532.47567225</Amount><Amount date="2018-08-08">4114532.47567225</Amount><Amount date="2018-09-08">4114532.47567225</Amount><Amount date="2018-10-08">4114532.47567225</Amount><Amount date="2018-11-08">4114532.47567225</Amount><Amount date="2018-12-08">4114532.47567225</Amount><Amount date="2019-01-08">4114532.47567225</Amount><Amount date="2019-02-08">4114532.47567225</Amount><Amount date="2019-03-08">4114532.47567225</Amount><Amount date="2019-04-08">4114532.47567225</Amount><Amount date="2019-05-08">4114532.47567225</Amount><Amount date="2019-06-08">4114532.47567225</Amount><Amount date="2019-07-08">4114532.47567225</Amount><Amount date="2019-08-08">4114532.47567225</Amount><Amount date="2019-09-08">4114532.47567225</Amount><Amount date="2019-10-08">4114532.47567225</Amount><Amount date="2019-11-08">4114532.47567225</Amount><Amount date="2019-12-08">4114532.47567225</Amount><Amount date="2020-01-08">4114532.47567225</Amount><Amount date="2020-02-08">4114532.47567225</Amount><Amount date="2020-03-08">4114532.47567225</Amount><Amount date="2020-04-08">4114532.47567225</Amount><Amount date="2020-05-08">4114532.47567225</Amount><Amount date="2020-06-08">4114532.47567225</Amount><Amount date="2020-07-08">4114532.47567225</Amount><Amount date="2020-08-08">4114532.47567225</Amount><Amount date="2020-09-08">4114532.47567225</Amount><Amount date="2020-10-08">4114532.47567225</Amount><Amount date="2020-11-08">4114532.47567225</Amount><Amount date="2020-12-08">4114532.47567225</Amount><Amount date="2021-01-08">4114532.47567225</Amount><Amount date="2021-02-08">4114532.47567225</Amount><Amount date="2021-03-08">4114532.47567225</Amount><Amount date="2021-04-08">4114532.47567225</Amount><Amount date="2021-05-08">4114532.47567225</Amount><Amount date="2021-06-08">4114532.47567225</Amount><Amount date="2021-07-08">4114532.47567225</Amount><Amount date="2021-08-08">4114532.47567225</Amount><Amount date="2021-09-08">4114532.47567225</Amount><Amount date="2021-10-08">4114532.47567225</Amount><Amount date="2021-11-08">4114532.47567225</Amount><Amount date="2021-12-08">4114532.47567225</Amount><Amount date="2022-01-08">4114532.47567225</Amount><Amount date="2022-02-08">4114532.47567225</Amount><Amount date="2022-03-08">4114532.47567225</Amount><Amount date="2022-04-08">4114532.47567225</Amount><Amount date="2022-05-08">4114532.47567225</Amount><Amount date="2022-06-08">4114532.47567225</Amount><Amount date="2022-07-08">4114532.47567225</Amount><Amount date="2022-08-08">4114532.47567225</Amount><Amount date="2022-09-08">4114532.47567225</Amount><Amount date="2022-10-08">4114532.47567225</Amount><Amount date="2022-11-08">4114532.47567225</Amount><Amount date="2022-12-08">4114532.47567225</Amount><Amount date="2023-01-08">4114532.47567225</Amount><Amount date="2023-02-08">4114532.47567225</Amount></Amounts></Stream></Results></TRANSACTION></SUPERTRUMP></Response>';  
	
              	String xmlResponse = '<?xml version="1.0" encoding="UTF-8"?><Response><element1/><element2/><SUPERTRUMP><TRANSACTION><PassThruData><QuoteTypes>Type1</QuoteTypes><PaymentTimings>Timing1</PaymentTimings><StandardRate>10%</StandardRate></PassThruData></TRANSACTION></SUPERTRUMP></Response> ';

         
    insert new CP_Properties__c(name = 'Portal Partner ID', value__c = '00eF0000000FWu9IAG');
        insert new CP_Properties__c(name = 'Dealer Logged-In Profile ID', value__c = '00eF0000000i6XZIAY'); //ss changed according to Train profile id
     
        
        
        
        TA_Cls_Web_calculateQuote.Request rqDtls = new TA_Cls_Web_calculateQuote.Request();
        rqDtls.NonFinancedTax2='100';
        rqDtls.NonFinancedFee2='100';
        rqDtls.nonFinanceableCosts='100';
        rqDtls.nonFinanceableFees='100';
        rqDtls.downPayment='100';
        String s1='<Response><Result>success</Result><Message/><SUPERTRUMP><TRANSACTION><PassThruData><QuoteTypes>Loan</QuoteTypes><PaymentTimings>Advance</PaymentTimings><StandardRate>4.000%</StandardRate></PassThruData><Assets count="1"><Asset index="0"><CQSAssetData><Totalfinancedamount>112080000</Totalfinancedamount><ZeroInterestPaymentAmount>1868000</ZeroInterestPaymentAmount><ZeroInterestSubsidyAmount>10311237.0901369</ZeroInterestSubsidyAmount></CQSAssetData></Asset></Assets><Assets count="2"><Asset index="1"><CQSAssetData><Totalfinancedamount>112080000</Totalfinancedamount><ZeroInterestPaymentAmount>1868000</ZeroInterestPaymentAmount><ZeroInterestSubsidyAmount>10311237.090137</ZeroInterestSubsidyAmount></CQSAssetData></Asset></Assets><CqsData><BasePayment>4114532.47567225</BasePayment><WeeklyEquiv>949507.4943859</WeeklyEquiv><HourlyEquiv>23737.6873596476</HourlyEquiv><MiddleEastFlatRate>0</MiddleEastFlatRate><MiddleEastFlatCustomerRate>0.020264051160185</MiddleEastFlatCustomerRate><MiddleEastReducingRate>0.04</MiddleEastReducingRate><AnnualFlatRate>0.020264051160185</AnnualFlatRate><TotalInterestRate>0.10132025580092</TotalInterestRate><TotalInterestPaid>22711948.5403351</TotalInterestPaid><CISOverPayment>0.046871948540335</CISOverPayment><BlendedCustomerRate>0.040000000003272</BlendedCustomerRate><FENumPmts>60</FENumPmts></CqsData><TermInMonths>60</TermInMonths><Fees count="6"><Fee index="0"><Description>CTAX</Description><Amount>16000000</Amount><FeeDate>2018-03-08</FeeDate><IsAnExpense>true</IsAnExpense><IsLesseeObligation>true</IsLesseeObligation><KeptAsAPercent>false</KeptAsAPercent><PercentOfTotalCost>0.08</PercentOfTotalCost></Fee><Fee index="1"><Description>EPP/ESC</Description><Amount>0</Amount><FeeDate>2018-03-08</FeeDate><IsAnExpense>false</IsAnExpense><IsLesseeObligation>true</IsLesseeObligation><KeptAsAPercent>false</KeptAsAPercent><PercentOfTotalCost>0</PercentOfTotalCost></Fee><Fee index="2"><Description>Physical Damage Insurance</Description><Amount>8160000</Amount><FeeDate>2018-03-08</FeeDate><IsAnExpense>false</IsAnExpense><IsLesseeObligation>true</IsLesseeObligation><KeptAsAPercent>false</KeptAsAPercent><PercentOfTotalCost>0.0408</PercentOfTotalCost></Fee><Fee index="3"><Description>Tax 2</Description><Amount>0</Amount><FeeDate>2018-03-08</FeeDate><IsAnExpense>true</IsAnExpense><IsLesseeObligation>true</IsLesseeObligation><KeptAsAPercent>false</KeptAsAPercent><PercentOfTotalCost>0</PercentOfTotalCost></Fee><Fee index="4"><Description>Additional Fees</Description><Amount>0</Amount><FeeDate>2018-03-08</FeeDate><IsAnExpense>false</IsAnExpense><IsLesseeObligation>true</IsLesseeObligation><KeptAsAPercent>false</KeptAsAPercent><PercentOfTotalCost>0</PercentOfTotalCost></Fee><Fee index="5"><Description>Additional Costs</Description><Amount>0</Amount><FeeDate>2018-03-08</FeeDate><IsAnExpense>true</IsAnExpense><IsLesseeObligation>false</IsLesseeObligation><KeptAsAPercent>false</KeptAsAPercent><PercentOfTotalCost>0</PercentOfTotalCost></Fee></Fees><Yields index="*" count="6"><Yield Name="UK APR"><NPT>0.093078694012683</NPT></Yield></Yields><Subsidies count="2"><Subsidy index="0"><AssociationIndex>0</AssociationIndex><CQSSubsidyData><ProgramName>Dealer Subsidy</ProgramName><ManufMax>0</ManufMax><DealerMax>0</DealerMax><CFSCMax>0</CFSCMax><Other1Max>0</Other1Max><ManufAmt>0</ManufAmt><DealerAmt>-0.00043412978852512</DealerAmt><CFSCAmt>0</CFSCAmt><Other1Amt>0</Other1Amt><Adjustable>true</Adjustable><ManufPct>0</ManufPct><DealerPct>-0.0000000000038733921174618</DealerPct><CFSCPct>0</CFSCPct><Other1Pct>0</Other1Pct></CQSSubsidyData></Subsidy><Subsidy index="1"><AssociationIndex>1</AssociationIndex><CQSSubsidyData><ProgramName>Dealer Subsidy</ProgramName><ManufMax>0</ManufMax><DealerMax>0</DealerMax><CFSCMax>0</CFSCMax><Other1Max>0</Other1Max><ManufAmt>0</ManufAmt><DealerAmt>-0.00043411869169543</DealerAmt><CFSCAmt>0</CFSCAmt><Other1Amt>0</Other1Amt><Adjustable>true</Adjustable><ManufPct>0</ManufPct><DealerPct>-0.0000000000038732931093454</DealerPct><CFSCPct>0</CFSCPct><Other1Pct>0</Other1Pct></CQSSubsidyData></Subsidy></Subsidies><TransactionState>TG9h</TransactionState><Rents count="2"><Rent index="0"><IsActive>true</IsActive><Description>NONE</Description><FedTaxMethod>Default</FedTaxMethod><StateTaxMethod>Default</StateTaxMethod><AutoFunding>Amount to finance</AutoFunding><SumOfFundings>112080000</SumOfFundings><FedTaxablePct>1</FedTaxablePct><StateTaxablePct>1</StateTaxablePct><DefaultBalancingFor>Payments</DefaultBalancingFor><DefaultBalancingHow>Proportional</DefaultBalancingHow><SkipMethod>Zero</SkipMethod><SkipPaymentAmount>0</SkipPaymentAmount><UseFundingsAndRate>true</UseFundingsAndRate><StepwiseEOMTreatment>false</StepwiseEOMTreatment><NoTaxEffect>false</NoTaxEffect><AssociationIndex>0</AssociationIndex><AdjustOnTarget>true</AdjustOnTarget><AdjustWhileEditingCost>true</AdjustWhileEditingCost><AdjustWhileTargetingCost>false</AdjustWhileTargetingCost><CompoundMonthly>false</CompoundMonthly><FirstStartAccrual>2018-03-08</FirstStartAccrual><AssociationMethod>Asset</AssociationMethod><IncludeinMLPPVwoballoon>false</IncludeinMLPPVwoballoon><IncludeinMLPPVballoononly>false</IncludeinMLPPVballoononly><ResidualAsFunding>Yes</ResidualAsFunding><AdvancePayment>0</AdvancePayment><StCreationID>0</StCreationID><Inflationfactor>0</Inflationfactor><PID>102</PID><FID>101</FID><IncludeEquityFeesinFundings>false</IncludeEquityFeesinFundings><SumOfPayments>123435974.270168</SumOfPayments><CashflowSteps><CashflowStep index="0"><EndAccrual>2018-03-08</EndAccrual><FirstPaymentDate>2018-03-08</FirstPaymentDate><Type>Funding</Type><Amount>-112080000</Amount><AmountLocked>false</AmountLocked><Balance>112080000</Balance><FEType>Funding</FEType></CashflowStep><CashflowStep index="1"><NumberOfPayments>60</NumberOfPayments><DaysInPeriod>30</DaysInPeriod><Periodicity>Monthly</Periodicity><StartAccrual>2018-03-08</StartAccrual><EndAccrual>2023-03-08</EndAccrual><FirstPaymentDate>2018-03-08</FirstPaymentDate><Type>Payment</Type><IsStub>false</IsStub><IsAdvance>true</IsAdvance><Rate>0.040000000001636</Rate><Amount>2057266.23783613</Amount><AmountLocked>false</AmountLocked><RateLocked>false</RateLocked><Balance>-0.0000000013969838619232</Balance><PaymentTiming>Advance</PaymentTiming><LeaseRateFactor>0.010286331189181</LeaseRateFactor><FEType>Payment</FEType></CashflowStep></CashflowSteps><YearWhen>Full-term</YearWhen><YearCalculated>360</YearCalculated><YearSkipWeekends>false</YearSkipWeekends><YearApplied>360</YearApplied><YearMove30th>true</YearMove30th><Structure>Level</Structure><StatisticalModePayment>2057266.23783613</StatisticalModePayment><AmortOverMonths>60</AmortOverMonths><UIName>NONE</UIName><Disabled>false</Disabled><DownPayment>0</DownPayment><NumberOfPayments>60</NumberOfPayments><Periodicity>Monthly</Periodicity><AvgPayment>2057266.23783613</AvgPayment></Rent><Rent index="1"><IsActive>true</IsActive><FedTaxMethod>Default</FedTaxMethod><StateTaxMethod>Default</StateTaxMethod><AutoFunding>Amount to finance</AutoFunding><SumOfFundings>112080000</SumOfFundings><FedTaxablePct>1</FedTaxablePct><StateTaxablePct>1</StateTaxablePct><DefaultBalancingFor>Payments</DefaultBalancingFor><DefaultBalancingHow>Proportional</DefaultBalancingHow><SkipMethod>Zero</SkipMethod><SkipPaymentAmount>0</SkipPaymentAmount><UseFundingsAndRate>true</UseFundingsAndRate><StepwiseEOMTreatment>false</StepwiseEOMTreatment><NoTaxEffect>false</NoTaxEffect><AssociationIndex>1</AssociationIndex><AdjustOnTarget>true</AdjustOnTarget><AdjustWhileEditingCost>true</AdjustWhileEditingCost><AdjustWhileTargetingCost>false</AdjustWhileTargetingCost><CompoundMonthly>false</CompoundMonthly><FirstStartAccrual>2018-03-08</FirstStartAccrual><AssociationMethod>Asset</AssociationMethod><IncludeinMLPPVwoballoon>false</IncludeinMLPPVwoballoon><IncludeinMLPPVballoononly>false</IncludeinMLPPVballoononly><ResidualAsFunding>Yes</ResidualAsFunding><AdvancePayment>0</AdvancePayment><StCreationID>0</StCreationID><Inflationfactor>0</Inflationfactor><PID>115</PID><FID>114</FID><IncludeEquityFeesinFundings>false</IncludeEquityFeesinFundings><SumOfPayments>123435974.270168</SumOfPayments><CashflowSteps><CashflowStep index="0"><EndAccrual>2018-03-08</EndAccrual><FirstPaymentDate>2018-03-08</FirstPaymentDate><Type>Funding</Type><Amount>-112080000</Amount><AmountLocked>false</AmountLocked><Balance>112080000</Balance><FEType>Funding</FEType></CashflowStep><CashflowStep index="1"><NumberOfPayments>60</NumberOfPayments><DaysInPeriod>30</DaysInPeriod><Periodicity>Monthly</Periodicity><StartAccrual>2018-03-08</StartAccrual><EndAccrual>2023-03-08</EndAccrual><FirstPaymentDate>2018-03-08</FirstPaymentDate><Type>Payment</Type><IsStub>false</IsStub><IsAdvance>true</IsAdvance><Rate>0.040000000001636</Rate><Amount>2057266.23783613</Amount><AmountLocked>false</AmountLocked><RateLocked>false</RateLocked><Balance>-0.000000014202669262886</Balance><PaymentTiming>Advance</PaymentTiming><LeaseRateFactor>0.010286331189181</LeaseRateFactor><FEType>Payment</FEType></CashflowStep></CashflowSteps><YearWhen>Full-term</YearWhen><YearCalculated>360</YearCalculated><YearSkipWeekends>false</YearSkipWeekends><YearApplied>360</YearApplied><YearMove30th>true</YearMove30th><Structure>Level</Structure><StatisticalModePayment>2057266.23783613</StatisticalModePayment><AmortOverMonths>60</AmortOverMonths><UIName>Rents #2</UIName><Disabled>false</Disabled><DownPayment>0</DownPayment><NumberOfPayments>60</NumberOfPayments><Periodicity>Monthly</Periodicity><AvgPayment>2057266.23783613</AvgPayment></Rent></Rents><Results><Stream query="yes" name="Rent"><Type>Activity</Type><Total>246871948.540335</Total><Amounts><Amount date="2018-03-08">4114532.47567225</Amount><Amount date="2018-04-08">4114532.47567225</Amount><Amount date="2018-05-08">4114532.47567225</Amount><Amount date="2018-06-08">4114532.47567225</Amount><Amount date="2018-07-08">4114532.47567225</Amount><Amount date="2018-08-08">4114532.47567225</Amount><Amount date="2018-09-08">4114532.47567225</Amount><Amount date="2018-10-08">4114532.47567225</Amount><Amount date="2018-11-08">4114532.47567225</Amount><Amount date="2018-12-08">4114532.47567225</Amount><Amount date="2019-01-08">4114532.47567225</Amount><Amount date="2019-02-08">4114532.47567225</Amount><Amount date="2019-03-08">4114532.47567225</Amount><Amount date="2019-04-08">4114532.47567225</Amount><Amount date="2019-05-08">4114532.47567225</Amount><Amount date="2019-06-08">4114532.47567225</Amount><Amount date="2019-07-08">4114532.47567225</Amount><Amount date="2019-08-08">4114532.47567225</Amount><Amount date="2019-09-08">4114532.47567225</Amount><Amount date="2019-10-08">4114532.47567225</Amount><Amount date="2019-11-08">4114532.47567225</Amount><Amount date="2019-12-08">4114532.47567225</Amount><Amount date="2020-01-08">4114532.47567225</Amount><Amount date="2020-02-08">4114532.47567225</Amount><Amount date="2020-03-08">4114532.47567225</Amount><Amount date="2020-04-08">4114532.47567225</Amount><Amount date="2020-05-08">4114532.47567225</Amount><Amount date="2020-06-08">4114532.47567225</Amount><Amount date="2020-07-08">4114532.47567225</Amount><Amount date="2020-08-08">4114532.47567225</Amount><Amount date="2020-09-08">4114532.47567225</Amount><Amount date="2020-10-08">4114532.47567225</Amount><Amount date="2020-11-08">4114532.47567225</Amount><Amount date="2020-12-08">4114532.47567225</Amount><Amount date="2021-01-08">4114532.47567225</Amount><Amount date="2021-02-08">4114532.47567225</Amount><Amount date="2021-03-08">4114532.47567225</Amount><Amount date="2021-04-08">4114532.47567225</Amount><Amount date="2021-05-08">4114532.47567225</Amount><Amount date="2021-06-08">4114532.47567225</Amount><Amount date="2021-07-08">4114532.47567225</Amount><Amount date="2021-08-08">4114532.47567225</Amount><Amount date="2021-09-08">4114532.47567225</Amount><Amount date="2021-10-08">4114532.47567225</Amount><Amount date="2021-11-08">4114532.47567225</Amount><Amount date="2021-12-08">4114532.47567225</Amount><Amount date="2022-01-08">4114532.47567225</Amount><Amount date="2022-02-08">4114532.47567225</Amount><Amount date="2022-03-08">4114532.47567225</Amount><Amount date="2022-04-08">4114532.47567225</Amount><Amount date="2022-05-08">4114532.47567225</Amount><Amount date="2022-06-08">4114532.47567225</Amount><Amount date="2022-07-08">4114532.47567225</Amount><Amount date="2022-08-08">4114532.47567225</Amount><Amount date="2022-09-08">4114532.47567225</Amount><Amount date="2022-10-08">4114532.47567225</Amount><Amount date="2022-11-08">4114532.47567225</Amount><Amount date="2022-12-08">4114532.47567225</Amount><Amount date="2023-01-08">4114532.47567225</Amount><Amount date="2023-02-08">4114532.47567225</Amount></Amounts></Stream><Stream query="yes" name="RoundedRentWithResidual"><Type>Activity</Type><Total>246871948.8</Total><Amounts><Amount date="2018-03-08">4114532.48</Amount><Amount date="2018-04-08">4114532.48</Amount><Amount date="2018-05-08">4114532.48</Amount><Amount date="2018-06-08">4114532.48</Amount><Amount date="2018-07-08">4114532.48</Amount><Amount date="2018-08-08">4114532.48</Amount><Amount date="2018-09-08">4114532.48</Amount><Amount date="2018-10-08">4114532.48</Amount><Amount date="2018-11-08">4114532.48</Amount><Amount date="2018-12-08">4114532.48</Amount><Amount date="2019-01-08">4114532.48</Amount><Amount date="2019-02-08">4114532.48</Amount><Amount date="2019-03-08">4114532.48</Amount><Amount date="2019-04-08">4114532.48</Amount><Amount date="2019-05-08">4114532.48</Amount><Amount date="2019-06-08">4114532.48</Amount><Amount date="2019-07-08">4114532.48</Amount><Amount date="2019-08-08">4114532.48</Amount><Amount date="2019-09-08">4114532.48</Amount><Amount date="2019-10-08">4114532.48</Amount><Amount date="2019-11-08">4114532.48</Amount><Amount date="2019-12-08">4114532.48</Amount><Amount date="2020-01-08">4114532.48</Amount><Amount date="2020-02-08">4114532.48</Amount><Amount date="2020-03-08">4114532.48</Amount><Amount date="2020-04-08">4114532.48</Amount><Amount date="2020-05-08">4114532.48</Amount><Amount date="2020-06-08">4114532.48</Amount><Amount date="2020-07-08">4114532.48</Amount><Amount date="2020-08-08">4114532.48</Amount><Amount date="2020-09-08">4114532.48</Amount><Amount date="2020-10-08">4114532.48</Amount><Amount date="2020-11-08">4114532.48</Amount><Amount date="2020-12-08">4114532.48</Amount><Amount date="2021-01-08">4114532.48</Amount><Amount date="2021-02-08">4114532.48</Amount><Amount date="2021-03-08">4114532.48</Amount><Amount date="2021-04-08">4114532.48</Amount><Amount date="2021-05-08">4114532.48</Amount><Amount date="2021-06-08">4114532.48</Amount><Amount date="2021-07-08">4114532.48</Amount><Amount date="2021-08-08">4114532.48</Amount><Amount date="2021-09-08">4114532.48</Amount><Amount date="2021-10-08">4114532.48</Amount><Amount date="2021-11-08">4114532.48</Amount><Amount date="2021-12-08">4114532.48</Amount><Amount date="2022-01-08">4114532.48</Amount><Amount date="2022-02-08">4114532.48</Amount><Amount date="2022-03-08">4114532.48</Amount><Amount date="2022-04-08">4114532.48</Amount><Amount date="2022-05-08">4114532.48</Amount><Amount date="2022-06-08">4114532.48</Amount><Amount date="2022-07-08">4114532.48</Amount><Amount date="2022-08-08">4114532.48</Amount><Amount date="2022-09-08">4114532.48</Amount><Amount date="2022-10-08">4114532.48</Amount><Amount date="2022-11-08">4114532.48</Amount><Amount date="2022-12-08">4114532.48</Amount><Amount date="2023-01-08">4114532.48</Amount><Amount date="2023-02-08">4114532.48</Amount></Amounts></Stream><Stream query="yes" admin="foo" name="Rent"><Type>Activity</Type><Total>246871948.540335</Total><Amounts><Amount date="2018-03-08">4114532.47567225</Amount><Amount date="2018-04-08">4114532.47567225</Amount><Amount date="2018-05-08">4114532.47567225</Amount><Amount date="2018-06-08">4114532.47567225</Amount><Amount date="2018-07-08">4114532.47567225</Amount><Amount date="2018-08-08">4114532.47567225</Amount><Amount date="2018-09-08">4114532.47567225</Amount><Amount date="2018-10-08">4114532.47567225</Amount><Amount date="2018-11-08">4114532.47567225</Amount><Amount date="2018-12-08">4114532.47567225</Amount><Amount date="2019-01-08">4114532.47567225</Amount><Amount date="2019-02-08">4114532.47567225</Amount><Amount date="2019-03-08">4114532.47567225</Amount><Amount date="2019-04-08">4114532.47567225</Amount><Amount date="2019-05-08">4114532.47567225</Amount><Amount date="2019-06-08">4114532.47567225</Amount><Amount date="2019-07-08">4114532.47567225</Amount><Amount date="2019-08-08">4114532.47567225</Amount><Amount date="2019-09-08">4114532.47567225</Amount><Amount date="2019-10-08">4114532.47567225</Amount><Amount date="2019-11-08">4114532.47567225</Amount><Amount date="2019-12-08">4114532.47567225</Amount><Amount date="2020-01-08">4114532.47567225</Amount><Amount date="2020-02-08">4114532.47567225</Amount><Amount date="2020-03-08">4114532.47567225</Amount><Amount date="2020-04-08">4114532.47567225</Amount><Amount date="2020-05-08">4114532.47567225</Amount><Amount date="2020-06-08">4114532.47567225</Amount><Amount date="2020-07-08">4114532.47567225</Amount><Amount date="2020-08-08">4114532.47567225</Amount><Amount date="2020-09-08">4114532.47567225</Amount><Amount date="2020-10-08">4114532.47567225</Amount><Amount date="2020-11-08">4114532.47567225</Amount><Amount date="2020-12-08">4114532.47567225</Amount><Amount date="2021-01-08">4114532.47567225</Amount><Amount date="2021-02-08">4114532.47567225</Amount><Amount date="2021-03-08">4114532.47567225</Amount><Amount date="2021-04-08">4114532.47567225</Amount><Amount date="2021-05-08">4114532.47567225</Amount><Amount date="2021-06-08">4114532.47567225</Amount><Amount date="2021-07-08">4114532.47567225</Amount><Amount date="2021-08-08">4114532.47567225</Amount><Amount date="2021-09-08">4114532.47567225</Amount><Amount date="2021-10-08">4114532.47567225</Amount><Amount date="2021-11-08">4114532.47567225</Amount><Amount date="2021-12-08">4114532.47567225</Amount><Amount date="2022-01-08">4114532.47567225</Amount><Amount date="2022-02-08">4114532.47567225</Amount><Amount date="2022-03-08">4114532.47567225</Amount><Amount date="2022-04-08">4114532.47567225</Amount><Amount date="2022-05-08">4114532.47567225</Amount><Amount date="2022-06-08">4114532.47567225</Amount><Amount date="2022-07-08">4114532.47567225</Amount><Amount date="2022-08-08">4114532.47567225</Amount><Amount date="2022-09-08">4114532.47567225</Amount><Amount date="2022-10-08">4114532.47567225</Amount><Amount date="2022-11-08">4114532.47567225</Amount><Amount date="2022-12-08">4114532.47567225</Amount><Amount date="2023-01-08">4114532.47567225</Amount><Amount date="2023-02-08">4114532.47567225</Amount></Amounts></Stream></Results></TRANSACTION></SUPERTRUMP></Response>';

        try{
        TA_Cls_Web_SuperTrumpUtil.parseSuperTrumpXMLResponse(xmlResponse, rqDtls);
        
        
       // String superTrumpXMLResponse = IST.SuperTRUMPWebServices.ProcessXML(xmlReqToSuperTrump); 
        TA_Cls_Web_SuperTrumpUtil.parseSuperTrumpXMLResponse(s1,rqDtls);
        }catch(Exception e ){}
    }
    
     public static testmethod void testMethodJP(){
        system.debug('##############cntry'+cntry);
        CP_testData.addPortalManagerOverageIDForTests();
        //loaddata();
        List<TA_Country__c> cntryList= new List<TA_Country__c>();
        TA_Country__c cntry = new TA_Country__c();
        cntry.Name='JAPAN';
        cntry.Country_Code__c='JP';
        cntry.Geo_Region__c='North America';
        cntryList.add(cntry);
        
      insert cntryList;
        
        
        
        
        GC_CVA_Feature_Active__c features = new GC_CVA_Feature_Active__c();
        features.Name = 'QQ_ContentVersion';
        features.Active__c = true;
        insert features;
        
        
        
        TA_Cls_Web_SuperTrumpUtil.usrCntry = cntry.Name;
        
         Map<String,String> mapRType = TA_Cls_GenericUtility.getRTypesBySobjName('TA_QuoteSetting__c');
         TA_QuoteSetting__c quoteInSetting = new TA_QuoteSetting__c();
         quoteInSetting.RecordTypeId = mapRType.get('TA_RT_Quote_Input_Record_Type');
         quoteInSetting.Database_Field__c = 'Term';
         quoteInSetting.English_field_Name__c = 'Down Payment';
         quoteInSetting.Field_Type__c = 'Free Form-Amount';
         quoteInSetting.Default_value__c = '12';
         quoteInSetting.Country_Field__c = cntry.id;
         quoteInSetting.Partnership_Level__c = 'Gold1';
         quoteInSetting.Equipment_Quote_Type__c='All';
         quoteInSetting.Include_in_Payment__c = 'last';
         insert quoteInSetting;
         
         TA_QuoteSetting__c quoteInSetting1 = new TA_QuoteSetting__c();
         quoteInSetting1.RecordTypeId = mapRType.get('TA_RT_Term_Rate_Record_Type');
         quoteInSetting1.Database_Field__c = 'PartnershipLevel';
         quoteInSetting1.English_field_Name__c = 'PartnershipLevel';
         quoteInSetting1.Field_Type__c = 'Free Form-Amount';
         quoteInSetting1.Default_value__c = 'Gold';
         quoteInSetting1.Partnership_Level__c = 'Gold';
         quoteInSetting1.Country_Field__c = cntry.id;
         quoteInSetting1.Equipment_Quote_Type__c='All';
         quoteInSetting1.Min_Term__c = 0;
         quoteInSetting1.Max_Term__c= 82;
         insert quoteInSetting1;
         
          TA_QuoteSetting__c quoteInSetting2 = new TA_QuoteSetting__c();
         quoteInSetting2.RecordTypeId = mapRType.get('TA_RT_Term_Rate_Record_Type');
         quoteInSetting2.Database_Field__c = 'TermSpecificCharges';
         quoteInSetting2.English_field_Name__c = 'TermSpecificCharges';
         quoteInSetting2.Field_Type__c = 'Free Form-Amount';
         quoteInSetting2.Default_value__c = '1';
         quoteInSetting2.Partnership_Level__c = 'Gold3';
         quoteInSetting2.Country_Field__c = cntry.id;
         quoteInSetting2.Equipment_Quote_Type__c='All';
         quoteInSetting2.Min_Term__c = 0;
         quoteInSetting2.Max_Term__c= 82;
         insert quoteInSetting2; 
         
         TA_QuoteSetting__c quoteInSetting12 = new TA_QuoteSetting__c();
         quoteInSetting12.RecordTypeId = mapRType.get('TA_RT_Term_Rate_Record_Type');
         quoteInSetting12.Database_Field__c = 'JPCtaxAmount';
         quoteInSetting12.English_field_Name__c = 'JPCtaxAmount';
         quoteInSetting12.Field_Type__c = 'Free Form-Amount';
         quoteInSetting12.Default_value__c = '1';
         quoteInSetting12.Partnership_Level__c = 'Gold2';
         quoteInSetting12.Country_Field__c = cntry.id;
         quoteInSetting12.Equipment_Quote_Type__c='All';
         quoteInSetting12.Min_Term__c = 0;
         quoteInSetting12.Max_Term__c= 82;
         quoteInSetting12.Choices__c='9,8,8';
         insert quoteInSetting12;
         
         TA_QuoteTranslation__c qt = new TA_QuoteTranslation__c();
         qt.Translated_Choices__c = '1,2,3';
         qt.Translated_Value__c='HELLO';
         qt.QuoteSetting__c =quoteInSetting12.Id;
         qt.English_Field_Name__c ='Skip Payment (Interest Principle)';
         insert qt;

         
         
         
          TA_QuoteSetting__c quoteInSettingProd = new TA_QuoteSetting__c();
        quoteInSettingProd.RecordTypeId = mapRType.get('TA_RT_Financial_Product_Record_Type');
        quoteInSettingProd.Database_Field__c = 'Loan';
        
        quoteInSettingProd.English_field_Name__c = 'Loan';
        
        quoteInSettingProd.Country_Field__c = cntry.id;
        insert quoteInSettingProd;
        
         
         TA_Quotesetting_Config__c  c = new TA_Quotesetting_Config__c ();
         c.Quotesetting__c = quoteInSetting1.Id;
         c.Max_Downpay__c = '100%';
         c.Financial_Products__c='Loan';
         c.quotecurrency__c ='USD';
         c.DefaultSetting__c =true;
         c.Rate__c ='4%';
         c.Min_Downpay__c = '0%';
         c.MaxTerm__c =100;
         insert c;
        
        
        
        TA_Products__c  PR1 = new TA_Products__c();
        PR1 .Name='Test';            
        PR1 .family__c='NCE';
        PR1 .model__c='424D';
        PR1 .year__c='2015';
        PR1 .quantity__c=100;
        PR1 .salePrice__c=5000;
        PR1 .status__c='Waiting';
        PR1.ResidualAmount__c = '12-5000,24-1000,36-4000';
        PR1 .productId__c='product1';
        insert PR1 ;
        
        IST__SuperTRUMP_Template__c suprTemp= new IST__SuperTRUMP_Template__c();
        suprTemp.CurrencyIsoCode='USD';
        suprTemp.isActive__c = TRUE;
        suprTemp.Name =  'QuoteTypes';
        insert suprTemp;
         
        
        
        ContentVersion cvlist = new Contentversion(); 
        cvlist.Title = 'Loan'; 
        cvlist.PathOnClient = 'Loan'; 
        cvlist.VersionData = EncodingUtil.base64Decode('Unit Test Attachment Body'); 
        insert cvlist;
        
        ContentDocumentLink contentlink = new ContentDocumentLink();
        contentlink.contentdocumentid=[select contentdocumentid from contentversion where id =: cvlist.id].contentdocumentid;
        contentlink.ShareType = 'I';
        contentlink.Visibility = 'AllUsers'; 
        contentlink.LinkedEntityId= suprTemp.id;
        insert contentlink;
        
        
        quoteInSetting = new TA_QuoteSetting__c();
        quoteInSetting.RecordTypeId = mapRType.get('TA_RT_Quote_Input_Record_Type');
        quoteInSetting.Database_Field__c = 'JPCTaxAmount';
        quoteInSetting.English_field_Name__c = 'Down Payment';
        quoteInSetting.Field_Type__c = 'Free Form-Amount';
        quoteInSetting.Default_value__c = '12';
        quoteInSetting.Country_Field__c = cntry.id;
        insert quoteInSetting;
        
        suprTemp= new IST__SuperTRUMP_Template__c();
        suprTemp.CurrencyIsoCode='USD';
        suprTemp.isActive__c = false;
        suprTemp.Name =  'Loan';
        insert suprTemp;
        
        ContentVersion cvlist1 = new Contentversion(); 
        cvlist1.Title = 'Loan'; 
        cvlist1.PathOnClient = 'Loan'; 
        cvlist1.VersionData = EncodingUtil.base64Decode('Unit Test Attachment Body'); 
        insert cvlist1;
        
        ContentDocumentLink contentlink1 = new ContentDocumentLink();
        contentlink1.contentdocumentid=[select contentdocumentid from contentversion where id =: cvlist.id].contentdocumentid;
        contentlink1.ShareType = 'I';
        contentlink1.Visibility = 'AllUsers'; 
        contentlink1.LinkedEntityId= suprTemp.id;
        insert contentlink1;
        
        TA_Advance_QuoteSettings__c sq = new TA_Advance_QuoteSettings__c();
        sq.name='JapanInsurancePremiumRate';
        sq.rate__c =10;
        insert sq;
        List<TA_Cls_Web_calculateQuote.Request> reqList = new List<TA_Cls_Web_calculateQuote.Request>();
        TA_Cls_Web_calculateQuote.Request reqst = new TA_Cls_Web_calculateQuote.Request();
        reqst.BalloonPayment='100'; 
        reqst.CommencementDate=null;
        reqst.CustomerRate='5.2';
        reqst.EPP_ESC='0'; 
        reqst.ExpirationDate='2015-11-02';
        //reqst.FENumPmts=null;
        //reqst.products=equiplist;
        reqst.iseditedBalloonPayment = true;
        reqst.products = new List<TA_Products__c>();
        reqst.products.add(PR1);
        reqst.NewTransactionState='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';
        reqst.Option=null;
        reqst.PhysicalDamageInsurance='100%'; 
        reqst.QuoteDate=null;
        reqst.QuoteStandardRate='5.2'; 
        reqst.gracePeriod= '30';
        reqst.ResidualValue=null;
        reqst.RiskRating=null;
        reqst.SkipMonthsInterest='5,6'; 
        reqst.SkipMonthsPayment='5,6'; 
        reqst.Tax1='0'; 
        reqst.Tax2='100%'; 
        reqst.Tax3='100%';  
        reqst.TermInMonths='24'; 
        reqst.TransactionAmount=null; 
        reqst.TransactionStartDate=null; 
        reqst.additionalCosts='0'; 
        reqst.additionalFees='0'; 
        reqst.dealerDiscount='100'; 
        reqst.dealerNotes='Test'; 
        reqst.dealerSpecificAdditionalCosts='100%';
        reqst.dealerSpecificAdditionalFees='100%'; 
        reqst.dealerSpecificNonFinanceableCosts='100%'; 
        reqst.dealerSpecificNonFinanceableFees='100%'; 
        reqst.dealerSpecificTax1='100%';
        reqst.dealerSpecificTax2='100%';
        reqst.dealerSpecificTax3='100%';
        reqst.downPayment='1%'; 
       // reqst.isEdited=true; 
        reqst.iseditedCustomerRate=false; 
        reqst.iseditedDiscount=false; 
        reqst.iseditedstandardRate=false;  
        // reqst.iseditedBalloonPayment=false;
        reqst.iseditedOption=false;
        //reqst.merchandisePrograms=null; 
        //     reqst.nonFinanceableCosts='100';
        reqst.NonFinancedTax1='100';
        reqst.NonFinancedTax2='100';
        reqst.NonFinancedFee2='100';
          
        reqst.nonFinanceableCosts='100%';
        reqst.nonFinanceableFees='100%'; 
        reqst.partnershipLevel='Gold'; 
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
        
         System.assertEquals(TA_Cls_GenericUtility.getCountry(myCountry),myCountry);
         Test.startTest();
         TA_Cls_Web_SuperTrumpUtil cls =new TA_Cls_Web_SuperTrumpUtil();
         Map <String, String> xmlReqToSuperTrumpReq  =  TA_Cls_Web_SuperTrumpUtil.getxmlRes(reqst);
         String xmlReqToSuperTrump = xmlReqToSuperTrumpReq.get('Success');
         String superTrumpXMLResponse = IST.SuperTRUMPWebServices.ProcessXML(xmlReqToSuperTrump); 
         try{
             TA_Cls_Web_SuperTrumpUtil.parseSuperTrumpXMLResponse(superTrumpXMLResponse,null);
         }catch(exception e){}
         
         
         //EDIT
         reqst.isEdited=true; 
         reqList .add(reqst);
         Map <String, String> xmlReqToSuperTrumpReq1  =  TA_Cls_Web_SuperTrumpUtil.getxmlRes(reqst);
         xmlReqToSuperTrump = xmlReqToSuperTrumpReq1.get('Success');
         String superTrumpXMLResponse1 = IST.SuperTRUMPWebServices.ProcessXML(xmlReqToSuperTrump); 
         try{
             TA_Cls_Web_SuperTrumpUtil.parseSuperTrumpXMLResponse(superTrumpXMLResponse1,null);
         }catch(exception e){}
         
          //EDIT
         reqst.isEdited=true; 
        reqst.iseditedCustomerRate=true; 
        reqst.iseditedDiscount=false; 
        reqst.iseditedstandardRate=false;  
         reqList .add(reqst);
         Map <String, String> xmlReqToSuperTrumpReq2  =  TA_Cls_Web_SuperTrumpUtil.getxmlRes(reqst);
         xmlReqToSuperTrump = xmlReqToSuperTrumpReq2.get('Success');
         String superTrumpXMLResponse2 = IST.SuperTRUMPWebServices.ProcessXML(xmlReqToSuperTrump); 
         try{
             TA_Cls_Web_SuperTrumpUtil.parseSuperTrumpXMLResponse(superTrumpXMLResponse2,null);
         }catch(exception e){}
         
           //EDIT
         reqst.isEdited=true; 
        reqst.iseditedCustomerRate=false; 
        reqst.iseditedDiscount=true; 
        reqst.iseditedstandardRate=false;  
         reqList .add(reqst);
         Map <String, String> xmlReqToSuperTrumpReq3  =  TA_Cls_Web_SuperTrumpUtil.getxmlRes(reqst);
         xmlReqToSuperTrump = xmlReqToSuperTrumpReq3.get('Success');
         String superTrumpXMLResponse3 = IST.SuperTRUMPWebServices.ProcessXML(xmlReqToSuperTrump); 
         try{
             TA_Cls_Web_SuperTrumpUtil.parseSuperTrumpXMLResponse(superTrumpXMLResponse3,null);
         }catch(exception e){}
         
         
         
         
           //EDIT
         reqst.isEdited=true; 
        reqst.iseditedCustomerRate=false; 
        reqst.iseditedDiscount=false; 
        reqst.iseditedstandardRate=true;  
         reqList .add(reqst);
         Map <String, String> xmlReqToSuperTrumpReq4  =  TA_Cls_Web_SuperTrumpUtil.getxmlRes(reqst);
         xmlReqToSuperTrump = xmlReqToSuperTrumpReq4.get('Success');
         String superTrumpXMLResponse4 = IST.SuperTRUMPWebServices.ProcessXML(xmlReqToSuperTrump); 
         try{
             TA_Cls_Web_SuperTrumpUtil.parseSuperTrumpXMLResponse(superTrumpXMLResponse4,null);
         }catch(exception e){}
         
         TA_merchandisePrograms__c m = new TA_merchandisePrograms__c();
         m.name='MP';
         m.productId__c ='424D';
         insert m;
         Set<String> mid = new Set<String>();
         mid.add(m.Id);
         TA_MerchandiseProgram__c ta=TA_Cls_Web_SuperTrumpUtil.MerchandisePrgRec(mid);
        
         
         TA_Cls_GenericUtility.customDateFormat('12','2020-02-20');
         
         
         List<TA_merchandisePrograms__c> ml = new List<TA_merchandisePrograms__c>();
         ml.add(m);
         reqst.merchandisePrograms=ml;  
         TA_Cls_GenericUtility.getOptMP(reqst.merchandisePrograms,'320E','Gold');
         TA_Cls_GenericUtility.calcDownPayment(reqst,100,100);
         
        Test.stopTest();
        
         
    }
    
      public static testmethod void testMethodJPFL(){
        system.debug('##############cntry'+cntry);
            TA_Cls_Web_calculateQuote.Request reqst = new TA_Cls_Web_calculateQuote.Request();
        CP_testData.addPortalManagerOverageIDForTests();
        //loaddata();
        List<TA_Country__c> cntryList= new List<TA_Country__c>();
        TA_Country__c cntry = new TA_Country__c();
        cntry.Name='JAPAN';
        cntry.Country_Code__c='JP';
        cntry.Geo_Region__c='North America';
        cntryList.add(cntry);
        
      insert cntryList;
        
        TA_merchandisePrograms__c m = new TA_merchandisePrograms__c();
        m.name='MP';
        m.productId__c ='424D';
         m.interest_rate__c='Gold';
          m.variancePercent__c='7%';
        List<TA_merchandisePrograms__c> ml = new List<TA_merchandisePrograms__c>();
        ml.add(m);
        reqst.merchandisePrograms=ml;  
        
        
        GC_CVA_Feature_Active__c features = new GC_CVA_Feature_Active__c();
        features.Name = 'QQ_ContentVersion';
        features.Active__c = true;
        insert features;
        
        
        
        TA_Cls_Web_SuperTrumpUtil.usrCntry = cntry.Name;
        
         Map<String,String> mapRType = TA_Cls_GenericUtility.getRTypesBySobjName('TA_QuoteSetting__c');
         TA_QuoteSetting__c quoteInSetting = new TA_QuoteSetting__c();
         quoteInSetting.RecordTypeId = mapRType.get('TA_RT_Quote_Input_Record_Type');
         quoteInSetting.Database_Field__c = 'Term';
         quoteInSetting.English_field_Name__c = 'Down Payment';
         quoteInSetting.Field_Type__c = 'Free Form-Amount';
         quoteInSetting.Default_value__c = '12';
         quoteInSetting.Country_Field__c = cntry.id;
         quoteInSetting.Partnership_Level__c = 'Gold1';
         quoteInSetting.Equipment_Quote_Type__c='All';
         quoteInSetting.Include_in_Payment__c = 'last';
         insert quoteInSetting;
         
         TA_QuoteSetting__c quoteInSetting1 = new TA_QuoteSetting__c();
         quoteInSetting1.RecordTypeId = mapRType.get('TA_RT_Term_Rate_Record_Type');
         quoteInSetting1.Database_Field__c = 'PartnershipLevel';
         quoteInSetting1.English_field_Name__c = 'PartnershipLevel';
         quoteInSetting1.Field_Type__c = 'Free Form-Amount';
         quoteInSetting1.Default_value__c = 'Gold';
         quoteInSetting1.Partnership_Level__c = 'Gold';
         quoteInSetting1.Country_Field__c = cntry.id;
         quoteInSetting1.Equipment_Quote_Type__c='All';
         quoteInSetting1.Min_Term__c = 0;
         quoteInSetting1.Max_Term__c= 82;
         insert quoteInSetting1;
         
          TA_QuoteSetting__c quoteInSetting2 = new TA_QuoteSetting__c();
         quoteInSetting2.RecordTypeId = mapRType.get('TA_RT_Term_Rate_Record_Type');
         quoteInSetting2.Database_Field__c = 'TermSpecificCharges';
         quoteInSetting2.English_field_Name__c = 'TermSpecificCharges';
         quoteInSetting2.Field_Type__c = 'Free Form-Amount';
         quoteInSetting2.Default_value__c = '1';
         quoteInSetting2.Partnership_Level__c = 'Gold3';
         quoteInSetting2.Country_Field__c = cntry.id;
         quoteInSetting2.Equipment_Quote_Type__c='All';
         quoteInSetting2.Min_Term__c = 0;
         quoteInSetting2.Max_Term__c= 82;
         insert quoteInSetting2; 
         
         TA_QuoteSetting__c quoteInSetting12 = new TA_QuoteSetting__c();
         quoteInSetting12.RecordTypeId = mapRType.get('TA_RT_Term_Rate_Record_Type');
         quoteInSetting12.Database_Field__c = 'JPCtaxAmount';
         quoteInSetting12.English_field_Name__c = 'JPCtaxAmount';
         quoteInSetting12.Field_Type__c = 'Free Form-Amount';
         quoteInSetting12.Default_value__c = '1';
         quoteInSetting12.Partnership_Level__c = 'Gold2';
         quoteInSetting12.Country_Field__c = cntry.id;
         quoteInSetting12.Equipment_Quote_Type__c='All';
         quoteInSetting12.Min_Term__c = 0;
         quoteInSetting12.Max_Term__c= 82;
         insert quoteInSetting12;
         
         
          TA_QuoteSetting__c quoteInSettingProd = new TA_QuoteSetting__c();
        quoteInSettingProd.RecordTypeId = mapRType.get('TA_RT_Financial_Product_Record_Type');
        quoteInSettingProd.Database_Field__c = 'Loan';
        
        quoteInSettingProd.English_field_Name__c = 'Loan';
        
        quoteInSettingProd.Country_Field__c = cntry.id;
        insert quoteInSettingProd;
        
         
         TA_Quotesetting_Config__c  c = new TA_Quotesetting_Config__c ();
         c.Quotesetting__c = quoteInSetting1.Id;
         c.Max_Downpay__c = '100%';
         c.Financial_Products__c='Loan';
         c.quotecurrency__c ='USD';
         c.DefaultSetting__c =true;
         c.Rate__c ='4%';
         c.Min_Downpay__c = '0%';
         c.MaxTerm__c =100;
         insert c;
        
        
        
        TA_Products__c  PR1 = new TA_Products__c();
        PR1 .Name='Test';            
        PR1 .family__c='NCE';
        PR1 .model__c='424D';
        PR1 .year__c='2015';
        PR1 .quantity__c=100;
        PR1 .salePrice__c=5000;
        PR1 .status__c='Waiting';
        PR1.ResidualAmount__c = '12-5000,24-1000,36-4000';
        PR1 .productId__c='product1';
        insert PR1 ;
        
        IST__SuperTRUMP_Template__c suprTemp= new IST__SuperTRUMP_Template__c();
        suprTemp.CurrencyIsoCode='USD';
        suprTemp.isActive__c = TRUE;
        suprTemp.Name =  'QuoteTypes';
        insert suprTemp;
         
        
        
        ContentVersion cvlist = new Contentversion(); 
        cvlist.Title = 'Loan'; 
        cvlist.PathOnClient = 'Loan'; 
        cvlist.VersionData = EncodingUtil.base64Decode('Unit Test Attachment Body'); 
        insert cvlist;
        
        ContentDocumentLink contentlink = new ContentDocumentLink();
        contentlink.contentdocumentid=[select contentdocumentid from contentversion where id =: cvlist.id].contentdocumentid;
        contentlink.ShareType = 'I';
        contentlink.Visibility = 'AllUsers'; 
        contentlink.LinkedEntityId= suprTemp.id;
        insert contentlink;
        
        
        quoteInSetting = new TA_QuoteSetting__c();
        quoteInSetting.RecordTypeId = mapRType.get('TA_RT_Quote_Input_Record_Type');
        quoteInSetting.Database_Field__c = 'JPCTaxAmount';
        quoteInSetting.English_field_Name__c = 'Down Payment';
        quoteInSetting.Field_Type__c = 'Free Form-Amount';
        quoteInSetting.Default_value__c = '12';
        quoteInSetting.Country_Field__c = cntry.id;
        insert quoteInSetting;
        
        suprTemp= new IST__SuperTRUMP_Template__c();
        suprTemp.CurrencyIsoCode='USD';
        suprTemp.isActive__c = false;
        suprTemp.Name =  'Loan';
        insert suprTemp;
        
        ContentVersion cvlist1 = new Contentversion(); 
        cvlist1.Title = 'test'; 
        cvlist1.PathOnClient = 'test'; 
        cvlist1.VersionData = EncodingUtil.base64Decode('Unit Test Attachment Body'); 
        insert cvlist1;
        
        ContentDocumentLink contentlink1 = new ContentDocumentLink();
        contentlink1.contentdocumentid=[select contentdocumentid from contentversion where id =: cvlist.id].contentdocumentid;
        contentlink1.ShareType = 'I';
        contentlink1.Visibility = 'AllUsers'; 
        contentlink1.LinkedEntityId= suprTemp.id;
        insert contentlink1;
        
        TA_Advance_QuoteSettings__c sq = new TA_Advance_QuoteSettings__c();
        sq.name='JapanInsurancePremiumRate';
        sq.rate__c =10;
        insert sq;
        List<TA_Cls_Web_calculateQuote.Request> reqList = new List<TA_Cls_Web_calculateQuote.Request>();
      
        reqst.BalloonPayment='100'; 
        reqst.CommencementDate=null;
        reqst.CustomerRate='5.2';
        reqst.EPP_ESC='0'; 
        reqst.ExpirationDate='2015-11-02';
        //reqst.FENumPmts=null;
        //reqst.products=equiplist;
        reqst.iseditedBalloonPayment = true;
        reqst.products = new List<TA_Products__c>();
        reqst.products.add(PR1);
        reqst.NewTransactionState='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';
        reqst.Option=null;
        reqst.PhysicalDamageInsurance='100%'; 
        reqst.QuoteDate=null;
        reqst.QuoteStandardRate='5.2'; 
        reqst.gracePeriod= '30';
        reqst.ResidualValue=null;
        reqst.RiskRating=null;
        reqst.SkipMonthsInterest='5,6'; 
        reqst.SkipMonthsPayment='5,6'; 
        reqst.Tax1='0'; 
        reqst.Tax2='100%'; 
        reqst.Tax3='100%';  
        reqst.TermInMonths='24'; 
        reqst.TransactionAmount=null; 
        reqst.TransactionStartDate=null; 
        reqst.additionalCosts='0'; 
        reqst.additionalFees='0'; 
        reqst.dealerDiscount='100'; 
        reqst.dealerNotes='Test'; 
        reqst.dealerSpecificAdditionalCosts='100%';
        reqst.dealerSpecificAdditionalFees='100%'; 
        reqst.dealerSpecificNonFinanceableCosts='100%'; 
        reqst.dealerSpecificNonFinanceableFees='100%'; 
        reqst.dealerSpecificTax1='100%';
        reqst.dealerSpecificTax2='100%';
        reqst.dealerSpecificTax3='100%';
        reqst.downPayment='2%'; 
       // reqst.isEdited=true; 
        reqst.iseditedCustomerRate=false; 
        reqst.iseditedDiscount=false; 
        reqst.iseditedstandardRate=false;  
        // reqst.iseditedBalloonPayment=false;
        reqst.iseditedOption=false;
        reqst.merchandisePrograms=ml; 
        reqst.nonFinanceableCosts='100%';
        reqst.nonFinanceableFees='100%'; 
        reqst.partnershipLevel='Gold'; 
        reqst.paymentFrequency='Monthly'; 
        reqst.paymentTiming='Arrears'; 
        reqst.periodicity=null; 
        reqst.quoteCurrency='USD'; 
        reqst.quoteDescription='Test'; 
        reqst.quoteName='Test'; 
        reqst.quoteType='FinanceLease'; 
        reqst.startDate='2015-09-03'; 
        reqst.tradeIn='0'; 
        reqst.tradeInPayoff='0';
        reqList .add(reqst);
        
         System.assertEquals(TA_Cls_GenericUtility.getCountry(myCountry),myCountry);
         Test.startTest();
         TA_Cls_Web_SuperTrumpUtil cls =new TA_Cls_Web_SuperTrumpUtil();
         Map <String, String> xmlReqToSuperTrumpReq  =  TA_Cls_Web_SuperTrumpUtil.getxmlRes(reqst);
         String xmlReqToSuperTrump = xmlReqToSuperTrumpReq.get('Success');
         String superTrumpXMLResponse = IST.SuperTRUMPWebServices.ProcessXML(xmlReqToSuperTrump); 
         try{
             TA_Cls_Web_SuperTrumpUtil.parseSuperTrumpXMLResponse(superTrumpXMLResponse,null);
         }catch(exception e){}
         
         
         //EDIT
         reqst.isEdited=true; 
         reqList .add(reqst);
         Map <String, String> xmlReqToSuperTrumpReq1  =  TA_Cls_Web_SuperTrumpUtil.getxmlRes(reqst);
         xmlReqToSuperTrump = xmlReqToSuperTrumpReq1.get('Success');
         String superTrumpXMLResponse1 = IST.SuperTRUMPWebServices.ProcessXML(xmlReqToSuperTrump); 
         try{
             TA_Cls_Web_SuperTrumpUtil.parseSuperTrumpXMLResponse(superTrumpXMLResponse1,null);
         }catch(exception e){}
         
          //EDIT
         reqst.isEdited=true; 
        reqst.iseditedCustomerRate=true; 
        reqst.iseditedDiscount=false; 
        reqst.iseditedstandardRate=false;  
         reqList .add(reqst);
         Map <String, String> xmlReqToSuperTrumpReq2  =  TA_Cls_Web_SuperTrumpUtil.getxmlRes(reqst);
         xmlReqToSuperTrump = xmlReqToSuperTrumpReq2.get('Success');
         String superTrumpXMLResponse2 = IST.SuperTRUMPWebServices.ProcessXML(xmlReqToSuperTrump); 
         try{
             TA_Cls_Web_SuperTrumpUtil.parseSuperTrumpXMLResponse(superTrumpXMLResponse2,null);
         }catch(exception e){}
         
           //EDIT
         reqst.isEdited=true; 
        reqst.iseditedCustomerRate=false; 
        reqst.iseditedDiscount=true; 
        reqst.iseditedstandardRate=false;  
         reqList .add(reqst);
         Map <String, String> xmlReqToSuperTrumpReq3  =  TA_Cls_Web_SuperTrumpUtil.getxmlRes(reqst);
         xmlReqToSuperTrump = xmlReqToSuperTrumpReq3.get('Success');
         String superTrumpXMLResponse3 = IST.SuperTRUMPWebServices.ProcessXML(xmlReqToSuperTrump); 
         try{
             TA_Cls_Web_SuperTrumpUtil.parseSuperTrumpXMLResponse(superTrumpXMLResponse3,null);
         }catch(exception e){}
         
         
         
         
           //EDIT
         reqst.isEdited=true; 
        reqst.iseditedCustomerRate=false; 
        reqst.iseditedDiscount=false; 
        reqst.iseditedstandardRate=true;  
         reqList .add(reqst);
         Map <String, String> xmlReqToSuperTrumpReq4  =  TA_Cls_Web_SuperTrumpUtil.getxmlRes(reqst);
         xmlReqToSuperTrump = xmlReqToSuperTrumpReq4.get('Success');
         String superTrumpXMLResponse4 = IST.SuperTRUMPWebServices.ProcessXML(xmlReqToSuperTrump); 
         try{
             TA_Cls_Web_SuperTrumpUtil.parseSuperTrumpXMLResponse(superTrumpXMLResponse4,null);
         }catch(exception e){}
         
         TA_Cls_GenericUtility.customDateFormat('12','2020-02-20');
        
        TA_merchandisePrograms__c m1 = new TA_merchandisePrograms__c();
        m1.name='MP';
        m1.productId__c ='424D';
        List<TA_merchandisePrograms__c> ml1 = new List<TA_merchandisePrograms__c>();
        ml1.add(m1);
        reqst.merchandisePrograms=ml1;  
        TA_Cls_GenericUtility.getOptMP(reqst.merchandisePrograms,'320E','Gold');
        TA_Cls_GenericUtility.calcDownPayment(reqst,100,100);
       
        Test.stopTest();
        
         
    }
    
     public static testmethod void testMethodFR(){
        
        CP_testData.addPortalManagerOverageIDForTests();
        //loaddata();
        List<TA_Country__c> cntryFrList= new List<TA_Country__c>();
        TA_Country__c cntryFr = new TA_Country__c();
        cntryFr.Name='FRANCE';
        cntryFr.Country_Code__c='FR';
        cntryFr.Geo_Region__c='North America';
         cntryFr.MQA_Accelerated_Down_Payment_Products__c ='Loan';
       insert cntryFr;
        
        
        
        
        GC_CVA_Feature_Active__c features = new GC_CVA_Feature_Active__c();
        features.Name = 'QQ_ContentVersion';
        features.Active__c = true;
        insert features;
        
        
        
         TA_Cls_Web_SuperTrumpUtil.usrcntry = cntryFr.Name;
        
         Map<String,String> mapRType = TA_Cls_GenericUtility.getRTypesBySobjName('TA_QuoteSetting__c');
         TA_QuoteSetting__c quoteInSetting = new TA_QuoteSetting__c();
         quoteInSetting.RecordTypeId = mapRType.get('TA_RT_Quote_Input_Record_Type');
         quoteInSetting.Database_Field__c = 'Term';
         quoteInSetting.English_field_Name__c = 'Down Payment';
         quoteInSetting.Field_Type__c = 'Free Form-Amount';
                  quoteInSetting.Partnership_Level__c = 'Gold1';

         quoteInSetting.Default_value__c = '12';
         quoteInSetting.Country_Field__c = cntryFr.id;
         quoteInSetting.Equipment_Quote_Type__c='All';
         insert quoteInSetting;
         
         TA_QuoteSetting__c quoteInSetting1 = new TA_QuoteSetting__c();
         quoteInSetting1.RecordTypeId = mapRType.get('TA_RT_Term_Rate_Record_Type');
         quoteInSetting1.Database_Field__c = 'PartnershipLevel';
         quoteInSetting1.English_field_Name__c = 'PartnershipLevel';
         quoteInSetting1.Field_Type__c = 'Free Form-Amount';
         quoteInSetting1.Default_value__c = 'Gold';
         quoteInSetting1.Partnership_Level__c = 'Gold';
         quoteInSetting1.Country_Field__c = cntryFr.id;
         quoteInSetting1.Equipment_Quote_Type__c='All';
         quoteInSetting1.Min_Term__c = 0;
         quoteInSetting1.Max_Term__c= 82;
         insert quoteInSetting1;
         
        TA_QuoteSetting__c quoteInSetting2 = new TA_QuoteSetting__c();
         quoteInSetting2.RecordTypeId = mapRType.get('TA_RT_Term_Rate_Record_Type');
         quoteInSetting2.Database_Field__c = 'TermSpecificCharges';
         quoteInSetting2.English_field_Name__c = 'TermSpecificCharges';
         quoteInSetting2.Field_Type__c = 'Free Form-Amount';
         quoteInSetting2.Default_value__c = '1';
         quoteInSetting2.Partnership_Level__c = 'Gold0';
         quoteInSetting2.Country_Field__c = cntryFr.id;
         quoteInSetting2.Equipment_Quote_Type__c='All';
         quoteInSetting2.Min_Term__c = 0;
         quoteInSetting2.Max_Term__c= 82;
         insert quoteInSetting2; 
         
         
            TA_QuoteSetting__c quoteInSetting22 = new TA_QuoteSetting__c();
         quoteInSetting22.RecordTypeId = mapRType.get('TA_RT_Term_Rate_Record_Type');
         quoteInSetting22.Database_Field__c = 'NonFinanceableFees';
         quoteInSetting22.English_field_Name__c = 'NonFinanceableFees';
         quoteInSetting22.Field_Type__c = 'Free Form-Amount';
         quoteInSetting22.Default_value__c = '1';
         quoteInSetting22.IncludeinAPRcalculation__c = true;
         quoteInSetting22.Partnership_Level__c = 'Gold2';
         quoteInSetting22.Country_Field__c = cntryFr.id;
         quoteInSetting22.Equipment_Quote_Type__c='All';
         quoteInSetting22.Min_Term__c = 0;
         quoteInSetting22.Max_Term__c= 82;
         insert quoteInSetting22;
 
             TA_QuoteSetting__c quoteInSetting23 = new TA_QuoteSetting__c();
         quoteInSetting23.RecordTypeId = mapRType.get('TA_RT_Term_Rate_Record_Type');
         quoteInSetting23.Database_Field__c = 'NonFinanceableCosts';
         quoteInSetting23.English_field_Name__c = 'NonFinanceableCosts';
         quoteInSetting23.Field_Type__c = 'Free Form-Amount';
         quoteInSetting23.Default_value__c = '1';
         quoteInSetting23.IncludeinAPRcalculation__c = true;
         quoteInSetting23.Partnership_Level__c = 'Gold3';
         quoteInSetting23.Country_Field__c = cntryFr.id;
         quoteInSetting23.Equipment_Quote_Type__c='All';
         quoteInSetting23.Min_Term__c = 0;
         quoteInSetting23.Max_Term__c= 82;
         insert quoteInSetting23;
         
         
         
             TA_QuoteSetting__c quoteInSetting24 = new TA_QuoteSetting__c();
         quoteInSetting24.RecordTypeId = mapRType.get('TA_RT_Term_Rate_Record_Type');
         quoteInSetting24.Database_Field__c = 'NonFinancedTax1';
         quoteInSetting24.English_field_Name__c = 'NonFinancedTax1';
         quoteInSetting24.Field_Type__c = 'Free Form-Amount';
         quoteInSetting24.Default_value__c = '1';
         quoteInSetting24.IncludeinAPRcalculation__c = true;
         quoteInSetting24.Partnership_Level__c = 'Gold4';
         quoteInSetting24.Country_Field__c = cntryFr.id;
         quoteInSetting24.Equipment_Quote_Type__c='All';
         quoteInSetting24.IncludeinAPRcalculation__c = true;
         quoteInSetting24.Min_Term__c = 0;
         quoteInSetting24.Max_Term__c= 82;
         insert quoteInSetting24;
         
         
             TA_QuoteSetting__c quoteInSetting25 = new TA_QuoteSetting__c();
         quoteInSetting25.RecordTypeId = mapRType.get('TA_RT_Term_Rate_Record_Type');
         quoteInSetting25.Database_Field__c = 'NonFinancedTax2';
         quoteInSetting25.English_field_Name__c = 'NonFinancedTax2';
         quoteInSetting25.Field_Type__c = 'Free Form-Amount';
         quoteInSetting25.IncludeinAPRcalculation__c = true;
         quoteInSetting25.Default_value__c = '1';
         quoteInSetting25.IncludeinAPRcalculation__c = true;
         quoteInSetting25.Partnership_Level__c = 'Gold5';
         quoteInSetting25.Country_Field__c = cntryFr.id;
         quoteInSetting25.Equipment_Quote_Type__c='All';
         quoteInSetting25.Min_Term__c = 0;
         quoteInSetting25.Max_Term__c= 82;
         insert quoteInSetting25;
         
         
             TA_QuoteSetting__c quoteInSetting26 = new TA_QuoteSetting__c();
         quoteInSetting26.RecordTypeId = mapRType.get('TA_RT_Term_Rate_Record_Type');
         quoteInSetting26.Database_Field__c = 'NonFinancedFee2';
         quoteInSetting26.English_field_Name__c = 'NonFinancedFee2';
         quoteInSetting26.Field_Type__c = 'Free Form-Amount';
         quoteInSetting26.Default_value__c = '1';
         quoteInSetting26.IncludeinAPRcalculation__c = true;
         quoteInSetting26.IncludeinAPRcalculation__c = true;
         quoteInSetting26.Partnership_Level__c = 'Gold6';
         quoteInSetting26.Country_Field__c = cntryFr.id;
         quoteInSetting26.Equipment_Quote_Type__c='All';
         quoteInSetting26.Min_Term__c = 0;
         quoteInSetting26.Max_Term__c= 82;
         insert quoteInSetting26;
         
         
         TA_QuoteSetting__c quoteInSettingProd = new TA_QuoteSetting__c();
        quoteInSettingProd.RecordTypeId = mapRType.get('TA_RT_Financial_Product_Record_Type');
        quoteInSettingProd.Database_Field__c = 'Loan';
        
        quoteInSettingProd.English_field_Name__c = 'Loan';
        
        quoteInSettingProd.Country_Field__c = cntryFr.id;
        insert quoteInSettingProd;
        
         
         TA_Quotesetting_Config__c  c = new TA_Quotesetting_Config__c ();
         c.Quotesetting__c = quoteInSetting1.Id;
         c.Max_Downpay__c = '100%';
         c.Financial_Products__c='Loan';
         c.quotecurrency__c ='USD';
         c.DefaultSetting__c =true;
         c.Rate__c ='4%';
         c.Min_Downpay__c = '0%';
         c.MaxTerm__c =100;
         insert c;
        
        
        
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
        
        IST__SuperTRUMP_Template__c suprTemp= new IST__SuperTRUMP_Template__c();
        suprTemp.CurrencyIsoCode='USD';
        suprTemp.isActive__c = TRUE;
        suprTemp.Name =  'QuoteTypes';
        insert suprTemp;
         
        
        
        ContentVersion cvlist = new Contentversion(); 
        cvlist.Title = 'Loan'; 
        cvlist.PathOnClient = 'Loan'; 
        cvlist.VersionData = EncodingUtil.base64Decode('Unit Test Attachment Body'); 
        insert cvlist;
        
        ContentDocumentLink contentlink = new ContentDocumentLink();
        contentlink.contentdocumentid=[select contentdocumentid from contentversion where id =: cvlist.id].contentdocumentid;
        contentlink.ShareType = 'I';
        contentlink.Visibility = 'AllUsers'; 
        contentlink.LinkedEntityId= suprTemp.id;
        insert contentlink;
        
        
        quoteInSetting = new TA_QuoteSetting__c();
        quoteInSetting.RecordTypeId = mapRType.get('TA_RT_Quote_Input_Record_Type');
        quoteInSetting.Database_Field__c = 'JPCTaxAmount';
        quoteInSetting.English_field_Name__c = 'Down Payment';
        quoteInSetting.Field_Type__c = 'Free Form-Amount';
        quoteInSetting.Default_value__c = '12';
        quoteInSetting.Country_Field__c = cntryFr.id;
        insert quoteInSetting;
        
        suprTemp= new IST__SuperTRUMP_Template__c();
        suprTemp.CurrencyIsoCode='USD';
        suprTemp.isActive__c = TRUE;
        suprTemp.Name =  'Loan';
        insert suprTemp;
        
        ContentVersion cvlist1 = new Contentversion(); 
        cvlist1.Title = 'Loan'; 
        cvlist1.PathOnClient = 'Loan'; 
        cvlist1.VersionData = EncodingUtil.base64Decode('Unit Test Attachment Body'); 
        insert cvlist1;
        
        ContentDocumentLink contentlink1 = new ContentDocumentLink();
        contentlink1.contentdocumentid=[select contentdocumentid from contentversion where id =: cvlist.id].contentdocumentid;
        contentlink1.ShareType = 'I';
        contentlink1.Visibility = 'AllUsers'; 
        contentlink1.LinkedEntityId= suprTemp.id;
        insert contentlink1;
        
         
           TA_merchandisePrograms__c m = new TA_merchandisePrograms__c();
        m.name='MP';
        m.productId__c ='424D';
        List<TA_merchandisePrograms__c> ml = new List<TA_merchandisePrograms__c>();
        ml.add(m);
         
        TA_Advance_QuoteSettings__c sq = new TA_Advance_QuoteSettings__c();
        sq.name='InsurancePremiumRate';
        sq.rate__c =10;
        insert sq;
        List<TA_Cls_Web_calculateQuote.Request> reqList = new List<TA_Cls_Web_calculateQuote.Request>();
        TA_Cls_Web_calculateQuote.Request reqst = new TA_Cls_Web_calculateQuote.Request();
        reqst.BalloonPayment='100'; 
        reqst.CommencementDate=null;
        reqst.CustomerRate='5.2';
        reqst.EPP_ESC='0'; 
        reqst.ExpirationDate='2015-11-02';
        //reqst.FENumPmts=null;
        //reqst.products=equiplist;
        reqst.iseditedBalloonPayment = true;
        reqst.products = new List<TA_Products__c>();
        reqst.products.add(PR1);
        reqst.NewTransactionState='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';
        reqst.Option=null;
        reqst.PhysicalDamageInsurance='100%'; 
        reqst.QuoteDate=null;
        reqst.QuoteStandardRate='5.2'; 
        reqst.gracePeriod= '30';
        reqst.ResidualValue=null;
        reqst.RiskRating=null;
        reqst.SkipMonthsInterest='5,6'; 
        reqst.SkipMonthsPayment='5,6'; 
        reqst.Tax1='0'; 
        reqst.Tax2='100%'; 
        reqst.Tax3='100%';  
        reqst.TermInMonths='24'; 
        reqst.TransactionAmount=null; 
        reqst.TransactionStartDate=null; 
        reqst.additionalCosts='0'; 
        reqst.additionalFees='0'; 
        reqst.dealerDiscount='100'; 
        reqst.dealerNotes='Test'; 
        reqst.dealerSpecificAdditionalCosts='100%';
        reqst.dealerSpecificAdditionalFees='100%'; 
        reqst.dealerSpecificNonFinanceableCosts='100%'; 
        reqst.dealerSpecificNonFinanceableFees='100%'; 
        reqst.dealerSpecificTax1='100%';
        reqst.dealerSpecificTax2='100%';
        reqst.dealerSpecificTax3='100%';
        reqst.downPayment='1%'; 
       reqst.isEdited=true; 
        reqst.iseditedCustomerRate=false; 
        reqst.iseditedDiscount=false; 
        reqst.iseditedstandardRate=false;  
        reqst.physicalDamageInsurance='1';
        reqst.iseditedOption=false;
        //reqst.merchandisePrograms=ml; 
         reqst.nonFinanceableCosts='100';
        reqst.NonFinancedTax1='100';
        reqst.NonFinancedTax2='100';
        reqst.NonFinancedFee2='100';
        reqst.nonFinanceableFees='100'; 
         
        reqst.nonFinanceableCosts='100%';
        reqst.nonFinanceableFees='100%'; 
        reqst.partnershipLevel='Gold'; 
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
        
         System.assertEquals(TA_Cls_GenericUtility.getCountry(myCountry),myCountry);
         Test.startTest();
         TA_Cls_Web_SuperTrumpUtil cls =new TA_Cls_Web_SuperTrumpUtil();
         Map <String, String> xmlReqToSuperTrumpReq  =  TA_Cls_Web_SuperTrumpUtil.getxmlRes(reqst);
         String xmlReqToSuperTrump = xmlReqToSuperTrumpReq.get('Success');
         String superTrumpXMLResponse = IST.SuperTRUMPWebServices.ProcessXML(xmlReqToSuperTrump); 
         try{
             TA_Cls_Web_SuperTrumpUtil.parseSuperTrumpXMLResponse(superTrumpXMLResponse,null);
         }catch(exception e){}
         
         
         //EDIT
         reqst.isEdited=true; 
         reqList .add(reqst);
         Map <String, String> xmlReqToSuperTrumpReq1  =  TA_Cls_Web_SuperTrumpUtil.getxmlRes(reqst);
         xmlReqToSuperTrump = xmlReqToSuperTrumpReq1.get('Success');
         String superTrumpXMLResponse1 = IST.SuperTRUMPWebServices.ProcessXML(xmlReqToSuperTrump); 
         try{
             TA_Cls_Web_SuperTrumpUtil.parseSuperTrumpXMLResponse(superTrumpXMLResponse1,null);
         }catch(exception e){}
         
          //EDIT
         reqst.isEdited=true; 
        reqst.iseditedCustomerRate=true; 
        reqst.iseditedDiscount=false; 
        reqst.iseditedstandardRate=false;  
         reqList .add(reqst);
         Map <String, String> xmlReqToSuperTrumpReq2  =  TA_Cls_Web_SuperTrumpUtil.getxmlRes(reqst);
         xmlReqToSuperTrump = xmlReqToSuperTrumpReq2.get('Success');
         String superTrumpXMLResponse2 = IST.SuperTRUMPWebServices.ProcessXML(xmlReqToSuperTrump); 
         try{
             TA_Cls_Web_SuperTrumpUtil.parseSuperTrumpXMLResponse(superTrumpXMLResponse2,null);
         }catch(exception e){}
         
           //EDIT
         reqst.isEdited=true; 
        reqst.iseditedCustomerRate=false; 
        reqst.iseditedDiscount=true; 
        reqst.iseditedstandardRate=false;  
         reqList .add(reqst);
         Map <String, String> xmlReqToSuperTrumpReq3  =  TA_Cls_Web_SuperTrumpUtil.getxmlRes(reqst);
         xmlReqToSuperTrump = xmlReqToSuperTrumpReq3.get('Success');
         String superTrumpXMLResponse3 = IST.SuperTRUMPWebServices.ProcessXML(xmlReqToSuperTrump); 
         try{
             TA_Cls_Web_SuperTrumpUtil.parseSuperTrumpXMLResponse(superTrumpXMLResponse3,null);
         }catch(exception e){}
         
         TA_Cls_Web_SuperTrumpUtil.calcMerchVariance(reqst, 'MP-100','12','Loan');
         TA_Cls_Web_SuperTrumpUtil.convertPercTOAmt('100','10','2');
         TA_Cls_Web_SuperTrumpUtil.getCTaxQS('JP');
         
           //EDIT
         reqst.isEdited=true; 
        reqst.iseditedCustomerRate=false; 
        reqst.iseditedDiscount=false; 
        reqst.iseditedstandardRate=true;  
         reqList .add(reqst);
         Map <String, String> xmlReqToSuperTrumpReq4  =  TA_Cls_Web_SuperTrumpUtil.getxmlRes(reqst);
         xmlReqToSuperTrump = xmlReqToSuperTrumpReq4.get('Success');
         String superTrumpXMLResponse4 = IST.SuperTRUMPWebServices.ProcessXML(xmlReqToSuperTrump); 
         try{
             TA_Cls_Web_SuperTrumpUtil.parseSuperTrumpXMLResponse(superTrumpXMLResponse4,null);
         }catch(exception e){}
         
         
       
        Test.stopTest();
        
         
    }
    
    public static testmethod void testMethodCNwithoutMP(){
        TA_Advance_QuoteSettings__c  taprop = new TA_Advance_QuoteSettings__c ();
        taprop .name='CHINAInsurancePremiumRate'; //kjhb 6/2016 - ALM 667 (Dealer License Migration Project) changed 'Portal Partner Id' to 'Dealer Logged-In Profile ID'
        taprop .rate__c= 1;
        insert taprop ;
        
        
        
        CP_testData.addPortalManagerOverageIDForTests();
        cpProperties();insertTestData();
        //loaddata();
        system.debug('TEST CLASS COUTRY'+cntry);
         
        TA_Cls_Web_SuperTrumpUtil.usrCntry = cntry.Name;
        Map<String,String> mapRType = TA_Cls_GenericUtility.getRTypesBySobjName('TA_QuoteSetting__c');
        TA_QuoteSetting__c quoteInSetting = new TA_QuoteSetting__c();
        quoteInSetting.RecordTypeId = mapRType.get('TA_RT_Quote_Input_Record_Type');
        quoteInSetting.Database_Field__c = 'Term';
        quoteInSetting.English_field_Name__c = 'Down Payment';
        quoteInSetting.Field_Type__c = 'Free Form-Amount';
        quoteInSetting.Default_value__c = '12';
        quoteInSetting.Country_Field__c = cntry.id;
        insert quoteInSetting;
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
        
        IST__SuperTRUMP_Template__c suprTemp= new IST__SuperTRUMP_Template__c();
        suprTemp.CurrencyIsoCode='USD';
        suprTemp.isActive__c = TRUE;
        suprTemp.Name =  'QuoteTypes';
        insert suprTemp;
        
        
        ContentVersion cvlist = new Contentversion(); 
        cvlist.Title = 'test'; 
        cvlist.PathOnClient = 'test'; 
        cvlist.VersionData = EncodingUtil.base64Decode('Unit Test Attachment Body'); 
        insert cvlist;
        
        ContentDocumentLink contentlink = new ContentDocumentLink();
        contentlink.contentdocumentid=[select contentdocumentid from contentversion where id =: cvlist.id].contentdocumentid;
        contentlink.ShareType = 'I';
        contentlink.Visibility = 'AllUsers'; 
        contentlink.LinkedEntityId= suprTemp.id;
        insert contentlink;
      
        TA_merchandisePrograms__c m = new TA_merchandisePrograms__c();
        m.name='MP';
        m.productId__c ='424D';
        List<TA_merchandisePrograms__c> ml = new List<TA_merchandisePrograms__c>();
        ml.add(m);
        
        
        List<TA_Cls_Web_calculateQuote.Request> reqList = new List<TA_Cls_Web_calculateQuote.Request>();
        TA_Cls_Web_calculateQuote.Request reqst = new TA_Cls_Web_calculateQuote.Request();
        reqst.BalloonPayment='100'; 
        reqst.currMerchandisingvalue='100';
        reqst.CommencementDate=null;
        reqst.CustomerRate='5.2';
        reqst.EPP_ESC='0'; 
        reqst.ExpirationDate='2015-11-02';
        reqst.isNegative=true;
        reqst.merchandisePrograms=ml;
        reqst.products = new List<TA_Products__c>();
        reqst.products.add(PR1);
        reqst.NewTransactionState='TG9hbgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAfeyjnA+UOQEQAAHgB7VwNcFTVFT4vCdmQjRAIUgV1X5BilIIJmNh2gLeb/cHVZLPuLgL9obNJFlkN2bDJGrCOUge1U/yttjN1nKkKIrRq6xQrtFattpWAKBoL1mrHn+LPlJkmONZRQHrOve++93b3ZfftBnWi3gz77jv3nHPP/e695/4+YlAFEuhhAEqhdyXshnHQUF9fDy9ADdTXN/owjqHpPE9bo9/VCtOhBGLQCaeQsMQ1SBKL0APDhtIKrnXDbc7JVT9H/qAz6FwAZ3Bq3+1OHhG/U5y+D95fGZ3UmEEX6dnPHWdc95+LdzyklKDuYsNT9lcgEAjzMqjlsKLrzl9QeE/hvEPq04qk4JEwU4vBWD8WRTjb9okDIAVWuFa4ChLLYh5SfjjlocVvXLlBiWSl5Sfo6Oix/FLpHGXgfWTi6SBJ2UXRTKI2+cjEuydeozUHXks7i6id9NwtvSXaIbE6lrTEy5gC+Bt0UrSEOlBX/Mpoe6xvleyOJhPdsI4SigylvEMWKU2dQcEWU1u0/KcjSDbBuvdmNVQ8cCNVKfmZtxOeD4f/d53Ca3pb1nNES6S/ND8Y/9eaQ1rbGFJQHQZso0OKRh1RnjHyVGrVKMvEmfSL6DxbEtFu2AXlcHEq0ReDv4MNFnQnumOLYD9W90x4GaaBO9oXifX2yXPkYDKxOt7bm0iukwPE/k/UsGRueC78uGYQlo/TrKA86K2MUZz9s12HLiY3+HBeg0OajlFE9j5LQcesSFXLnc/aVwCvsgGF1WNcqoI1jS83rWk010kFb6Ok+SwMGsuLmEuVBzb1LKx8Rifvt1dijZRCoPY0lH3VPgns+C5hJitZ2K9Ir9mbcPArw79SFVCAfUo51hkP+5TxMF6LVyGvoB8YUfnTg7NCN765dTTKa6qmQjWzlWdHzUvNOBO12tNGhZrQqz8/J9SEAaOokpFRO1RK7vXd0gYpEnK5L5K9y9yuS1yRtpDVARinKjR1EUYuW8x6unjN+UTODOaZmh4hKPqBRIOB1NA4F+dZsrstEI5Y7bMN5whdWmY/yMpGsGQ9cbR8tzSLirM7gMOl52Um6K1RpOjICAq8X6RceVk9zFDHRN3BTnEKxdrArjsPsBUhMw1lKmHZYq5XFCl3PtOLkJmJMhUFludslKkdSWbuTU6tig0YzGf5FFaeb7J8RpYxy2dhmYX2UHu+qC7t2VyknLe/AlqjHavi3TFY0F9FA2Ys2RPv6oomYWF/OcyfV+9rgeb+aniu/Xf9szf6WzbfcuzyGUOPHVH6hedGI/xlEwzdUB56vHpLaoHeljQzzSJimvCt7buuePyXv1LO/37PRQf/uFUZjDU8/NGOLerEeLPmo49uG36xtT2oBHT8zNQCtFcvQ52/1wTNuYqlZi2vSFEBTqHwfLXyVmYgpanSODSKGlHWLtgq37RmYSadvQvgTRNPGNHENo1kguVRmF1I1rQyOQrHYIKmk0l/lDIvslBtyNijrqpF0mf/NBhzwjInXI7BJ/A8n9ul6eXD4nvqjF6stAEu+M1jdx4+cNkicKWx44uv9ZJM0uf1/g+cOIZivfHOVLSL7ZV8Asdhiqk1r+PcM+BdCm/gSCF83ZvISdi8yX6P4yRihpCVIMCGrfSWxFIHcWkQwCUGEwKpTJoHsLfQQNmWSdXS+iJkC80rNz9ZUi2VSmdB2pxoiTvibwvgmgnncd5gRA65/C2hNpcnDOXSSeBOdPf2JVMdfXFcQtskBKQt4IWpUsHddapE+W9Jzbka4N82mkHusw1ybaIqLD1xkSppTRW3wriQmHIMKcGgFTXfyWByeTIIEKHVMAb+CDrJ4vTJZ3qLWYmpNMWD/TYbLOcbd6/YWuBMLDUNjWfgFCToJJk3VvARj5hhw21PAngw9wDt5AWdyxbbkCpYWrQdPMZiqxC4+bt7U8lod0dMpnVxPWnKE0oqsD+4RmYqADdDwc1xI4YTj5uYKehlyMItjYWNBozlD3bsg7DDvg68weC53rBbV2E5hrNyWt/oZddjgryUl1mfCCHLajUDmolXY/3y1yFlBoV79cWLrk0sXyawmXihMgNYy1jIOVTIPYAOq+BA3XQPAysSXSs3FCxPAtjQ08FK08LKagZWQmUjsIxT9vxgAQOrUJkBdPAR17KGUSPl6uyMk4eMdsm+WKw3rbS5X4psVj0GpAptIrTAK1RmACaCy+Px01DhavF5veETiZk70dtXAGhWWhfHJ60rrjFgVmhLIcwKlRlAlHXM3G3hyOhAe2Zic+62ZJqaeQbjdCzhfL7W8bhPp/sdoi71BINiT1I80ZOzuXJL+oyZNu8iEdQQVnVc6FgAQe4BWQY/2z/rXfvcSYs68VRL95t1T7JEiDtRTKJhGC2gIVvaA9/mSbhdzE9HtmtPcTKVSRfvJWyKtgcijCNmLilCU7jFVET8R690MsCDBCscNxNNXfUPK6K8fEP0aTXvO9T5Mp55SMIzCw4AGkg4dac2r7bhzjT90bDPJw3pU4cKp2oCy13YQ5atckzStLFEAibuqMatFTJ0Z6PI6irHd5kOKhClUAlxus5+DT8SRII8CYmieCSBa2miq/8knH0wAqorp+jVDnYKadCkR9c7PCCFYt19EFuJuwhUtYYgVaD4zsZyEBUThKpzb58ZOIRnAV9nmbzllH+y8ejNTk2PPEv2NrOdaKOe67P0aKl6gYlEeqA70Sd3WrTnS6ZnF7ZEtbppYN8F1zquASncF+3ujCY75RBuAGmIYMTzJ/D7BSEodh6kzsGm2L7rf62Ip9jEAXhiwl3z793+KJ4Zj1PF9Km4qCnaDBXtjZiYCe5Ubx8d72Wb8JjRBDGjy2GCcA5WTFBt5Cb4QyE5GHH7oK4nljxbJOGz1WY0wQIKwoQyCyiIfBgKrf6wT3aRDRk9ySNBa6tgDU578KHo7KvuVnKgIJySmQkIP7kKdNa8IoReZkKozQumnQd9h1c3Yfiu6U/87cLnFEmcEIqn3hbEmVHBJiy5SHYFQ8Iqw3OJBG5t0AsevOqtPx/zb1MkAbd4cglqeIJiZgI2R1MUbnUsZwoQ8swwkfks8t/ZaRm8HdBBTGKM4KlDyp2OS9RsM/jzvIpexNhofMwK9zlOSqdtcdRQRZOxoqhk0f2Ok5GPkxEAPWx1nMpMY8xIVmWJJsHr9sf1oSk9H/VNnUaYphmIX7EZwKCo2s7rnBn0jNevcBslIKdV3Yxjn+i3M533Tn/nxg8912adD0jYvUM+XLKKASwjX8BFOk6LCg4iP7QA58o0yk7BRZQnFu3CQS+casfNzHVwMlxesOJzWMdEqzLCIpcoLNx1unlZX8y2gGYFJ4NctZa5iAyVn9oruSMRHrVjfBfez/EkOlKrcWpJa2hLG61CAzQ2ZWzOaCkUYXgt5RnqTk03AD6GephASlgQrlc/vtRZdfdOuH0MR4qUPIKb9OO1ArPVyy6GgS8Zi1+6ikPwDbkj0bMuDxLcZvxtbMq152IJg+qCMKhlZnMMipEkDCpALbABApycru5hbSBmCYG9YxuCcmAFNgDgi3fFuy9lCFhoALCNP7YBsAEvsAGBtr5V6CTJDagtAFeJvraQ1784MMfV0iK3RS7whoAfXMySQ7gbJcLGsdgLyoEV2ACA2MK12AMMTeBrSi5XyDyZmStcrQKY6QqtbL2au0KrktwNiALzRSqNBtoRB+R3guzgSzQBGJMQVII/EF4ScgXcXkM74FvweM5jzROmtYNcw4GldmB06vlrc6ThwKoktQN1O15vBFT+eWBlHFTPPg2NYKyWf15G/c//kpV/vqH8mQcruU+4jUOhJSfAukHalLB4PziBmZ09Jczf/rkktf+sQxa9JxiQ4Mcl+aYGBfUEzjwiErWGiWH+8vC7FhyJYiQJieyjEx0KvJOBe890+t1Jc4TevP3DAEX+wTEPFMZ1QmFQFCPJocA7Fz5/gIYGDzt6M4fCUrMwQJHfP+aBopi6HV2rmEQXRgQU/ERNx0JdWvMhk04U842ZBWHB14Aj9pDPfqy0g8fravGG2AG2KQrWBs4vDArGcdPQFqwNn18YFIyCN4qCYehg7nLkQdSAwhh0lBPUHoGH7hluMhuIPM7SAMQYdJO4zchcAwIxgpO0PoQakMjfCNI4yWJGwGImVHwCQmPnJBUCNmyYtwojFrmbhQGLMdgqJqdhYWwYNHo8aq+Qf6Sdny0Jy5FkLIqXDM0+m2zxN7eZHddxfDroymgUbwiYhhJY30R/GYni4K5SnonXHUrZzRR+iWCzUgpPf1D3vVueug+/JeMbsNsUu9yMfPRtmaReNtisVGl8p2h8M+FslPyg7gFlgVa4tbAZv207sOm3irusUrNDgjsmNWtv1iPGrWySqquarG1ui63kIeWsqpVIbY/2ph23W8+Fjm4pCI38zezdW+ZgidQXBYJEYOd7LAVOr2IXfybL8zmdU3P8UhnpgJCdDVJrmSwP1TCTXkApIrwAr6qxV2FQjQ3CSzA5S+v6JuJ/iUkN1Rzup9PVYfz2pARPa0CN0bcmnGbXYlRTRCtl3xDyGE3HeIzuKfLYqRjblHoHf/OGjV3vHNk2/NMn1NKJuwx55dIZMqsEU1/76xr2UcvInUScFGffxzd8EaTPNtNzpLdbXYePHz/+X+WeVMbNgWxWixT9IN9MgCrtntRBVrlm6blorOm4VI7LKtSYwO3TurN9tDH94hXlzweoLFv3205Sb8mwW+oH4VncimI33Z/Di8PuZjeMw+9p6QNi2ZNgX0s9j0cXnugV8U75AtiHB3wrE0m5D789xo17/MqgDPx4/3avUPI2fivr8y/zevByfcSLh0azwfDllexji9k4Xh4Nx5JXxDtivbI7kexJJKPs1v1RVOP2oT6qgk2p+1N0HUyE3Zi3QRfeylQNJ+b7Uzf0lyFnCQygSSQ0gPEG/M8oxuP/QVFf3zCnvoFpHWC/N/QP17QKxUU8p6pnq6JiWX66sUMK2TSAf5X45MFI012czkfWUzDyiXNaI00c0Bpp5E4oGGnqf6GRRhMfthn5xLBgpJEromCkiU+YBW03u6vH+bhj3M2gHa6pO1PkTbUwlbHQf1iQHqbB/wG9HS1hGgA=';
        reqst.Option=null;
        reqst.PhysicalDamageInsurance='100%'; 
        reqst.QuoteDate=null;
        reqst.QuoteStandardRate='5.2'; 
        reqst.ResidualValue=null;
        reqst.RiskRating=null;
        reqst.SkipMonthsInterest='5,6'; 
        reqst.SkipMonthsPayment='5,6'; 
        reqst.Tax1='0'; 
        reqst.Tax2='100%'; 
        reqst.Tax3='100%';  
        reqst.TermInMonths='24'; 
        reqst.TransactionAmount=null; 
        reqst.TransactionStartDate=null; 
        reqst.additionalCosts='0'; 
        reqst.additionalFees='0'; 
        reqst.dealerDiscount='100'; 
        reqst.dealerNotes='Test'; 
        reqst.gracePeriod ='30';
        reqst.dealerSpecificAdditionalCosts='100%';
        reqst.dealerSpecificAdditionalFees='100%'; 
        reqst.dealerSpecificNonFinanceableCosts='100%'; 
        reqst.dealerSpecificNonFinanceableFees='100%'; 
        reqst.dealerSpecificTax1='100%';
        reqst.dealerSpecificTax2='100%';
        reqst.dealerSpecificTax3='100%';
        reqst.downPayment='0%'; 
        reqst.gracePeriod=null; 
        reqst.isEdited=false; 
        reqst.iseditedCustomerRate=false; 
        reqst.iseditedDiscount=false; 
        reqst.iseditedstandardRate=false;  
        reqst.iseditedBalloonPayment=false;
        reqst.iseditedOption=false;
        reqst.merchandisePrograms=null; 
        reqst.nonFinanceableCosts='100%';
        reqst.nonFinanceableFees='100%'; 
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
        
        Test.startTest();
        
        Test.stopTest();
        
        String xmlReqToSuperTrump ;
        System.runAs(user){
            TA_Cls_Web_SuperTrumpUtil cls =new TA_Cls_Web_SuperTrumpUtil();
            try{
                Map <String, String> xmlReqToSuperTrumpReq  =  TA_Cls_Web_SuperTrumpUtil.getxmlRes(reqst);
                xmlReqToSuperTrump = xmlReqToSuperTrumpReq.get('Success');
            }catch(exception e){}
        }
        
        String superTrumpXMLResponse = IST.SuperTRUMPWebServices.ProcessXML(xmlReqToSuperTrump); 
        try{
            TA_Cls_Web_SuperTrumpUtil.parseSuperTrumpXMLResponse(superTrumpXMLResponse,null);        
            
            
        }catch(exception e){}
        
        
    }
    public static testmethod void testMethodCN(){
        TA_Advance_QuoteSettings__c  taprop = new TA_Advance_QuoteSettings__c ();
        taprop .name='CHINAInsurancePremiumRate'; //kjhb 6/2016 - ALM 667 (Dealer License Migration Project) changed 'Portal Partner Id' to 'Dealer Logged-In Profile ID'
        taprop .rate__c= 1;
        insert taprop ;
        
        
        
        CP_testData.addPortalManagerOverageIDForTests();
        cpProperties();insertTestData();
         
        TA_Cls_Web_SuperTrumpUtil.usrCntry = cntry.Name;
        Map<String,String> mapRType = TA_Cls_GenericUtility.getRTypesBySobjName('TA_QuoteSetting__c');
        TA_QuoteSetting__c quoteInSetting = new TA_QuoteSetting__c();
        quoteInSetting.RecordTypeId = mapRType.get('TA_RT_Quote_Input_Record_Type');
        quoteInSetting.Database_Field__c = 'Term';
        quoteInSetting.English_field_Name__c = 'Down Payment';
        quoteInSetting.Field_Type__c = 'Free Form-Amount';
        quoteInSetting.Default_value__c = '12';
        quoteInSetting.Country_Field__c = cntry.id;
        insert quoteInSetting;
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
        
        IST__SuperTRUMP_Template__c suprTemp= new IST__SuperTRUMP_Template__c();
        suprTemp.CurrencyIsoCode='USD';
        suprTemp.isActive__c = TRUE;
        suprTemp.Name =  'QuoteTypes';
        insert suprTemp;
        
        
        
        ContentVersion cvlist = new Contentversion(); 
        cvlist.Title = 'test'; 
        cvlist.PathOnClient = 'test'; 
        cvlist.VersionData = EncodingUtil.base64Decode('Unit Test Attachment Body'); 
        insert cvlist;
        
        ContentDocumentLink contentlink = new ContentDocumentLink();
        contentlink.contentdocumentid=[select contentdocumentid from contentversion where id =: cvlist.id].contentdocumentid;
        contentlink.ShareType = 'I';
        contentlink.Visibility = 'AllUsers'; 
        contentlink.LinkedEntityId= suprTemp.id;
        insert contentlink;
        
        
        
        TA_merchandisePrograms__c m = new TA_merchandisePrograms__c();
        m.name='MP';
        m.productId__c ='424D';
        //m.Country__c=cntry.id;
        List<TA_merchandisePrograms__c> ml = new List<TA_merchandisePrograms__c>();
        ml.add(m);
        
        
        List<TA_Cls_Web_calculateQuote.Request> reqList = new List<TA_Cls_Web_calculateQuote.Request>();
        TA_Cls_Web_calculateQuote.Request reqst = new TA_Cls_Web_calculateQuote.Request();
        reqst.BalloonPayment='100'; 
        reqst.currMerchandisingvalue='100';
        reqst.CommencementDate=null;
        reqst.CustomerRate='5.2';
        reqst.EPP_ESC='0'; 
        reqst.ExpirationDate='2015-11-02';
        reqst.isNegative=true;
        //reqst.products=equiplist;
        reqst.products = new List<TA_Products__c>();
        reqst.products.add(PR1);
        reqst.NewTransactionState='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';
        reqst.Option=null;
        reqst.PhysicalDamageInsurance='100%'; 
        reqst.QuoteDate=null;
        reqst.QuoteStandardRate='5.2'; 
        reqst.ResidualValue=null;
        reqst.RiskRating=null;
        reqst.SkipMonthsInterest='5,6'; 
        reqst.SkipMonthsPayment='5,6'; 
        reqst.Tax1='0'; 
        reqst.Tax2='100%'; 
        reqst.Tax3='100%';  
        reqst.TermInMonths='24'; 
        reqst.TransactionAmount=null; 
        reqst.TransactionStartDate=null; 
        reqst.additionalCosts='0'; 
        reqst.additionalFees='0'; 
        reqst.dealerDiscount='100'; 
        reqst.dealerNotes='Test'; 
        reqst.dealerSpecificAdditionalCosts='100%';
        reqst.dealerSpecificAdditionalFees='100%'; 
        reqst.dealerSpecificNonFinanceableCosts='100%'; 
        reqst.dealerSpecificNonFinanceableFees='100%'; 
        reqst.dealerSpecificTax1='100%';
        reqst.dealerSpecificTax2='100%';
        reqst.dealerSpecificTax3='100%';
        reqst.downPayment='0%'; 
        reqst.gracePeriod ='30';
        reqst.isEdited=false; 
        reqst.iseditedCustomerRate=false; 
        reqst.iseditedDiscount=false; 
        reqst.iseditedstandardRate=false;  
        reqst.iseditedBalloonPayment=false;
        reqst.iseditedOption=false;
        reqst.merchandisePrograms=ml; 
        reqst.nonFinanceableCosts='100%';
        reqst.nonFinanceableFees='100%'; 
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
        
        Test.startTest();
        
        Test.stopTest();
        
        String xmlReqToSuperTrump ;
        System.runAs(user){
            TA_Cls_Web_SuperTrumpUtil cls =new TA_Cls_Web_SuperTrumpUtil();
            try{ Map <String, String> xmlReqToSuperTrumpReq  =  TA_Cls_Web_SuperTrumpUtil.getxmlRes(reqst);
                xmlReqToSuperTrump = xmlReqToSuperTrumpReq.get('Success');}catch(exception e){}
        }
        String s= TA_Cls_GenericUtility.convertTwoDecimalPt('0');
        String s1= TA_Cls_GenericUtility.convertTwoDecimalPt('100.002');
        
        String superTrumpXMLResponse = IST.SuperTRUMPWebServices.ProcessXML(xmlReqToSuperTrump); 
        try{
            TA_Cls_Web_SuperTrumpUtil.parseSuperTrumpXMLResponse(superTrumpXMLResponse,null);
            
        }catch(exception e){}
        
        
        
        Xmlstreamwriter xmlW = new Xmlstreamwriter();
        xmlW.writeStartDocument('utf-8','1.0');  
        TA_MerchandiseProgram__c m12 = new TA_MerchandiseProgram__c();
        m12.name='Test';
        m12.Country__c=cntry.id;
        insert m12;
        list <TA_Products__c> P =new list <TA_Products__c> ();
        p.add(PR1);
        reqst.products=p;
        
        TA_Cls_GenericUtility.addSubsidiesTagstoXML(xmlW,PR1 , reqst,1,m12);  
    }
   
    public static testmethod void testMethod1(){
        CP_testData.addPortalManagerOverageIDForTests();
        //loaddata();
        List<TA_Country__c> cntryList= new List<TA_Country__c>();
                
        TA_Cls_Web_SuperTrumpUtil.usrCntry = cntry.Name;
        Map<String,String> mapRType = TA_Cls_GenericUtility.getRTypesBySobjName('TA_QuoteSetting__c');
        TA_QuoteSetting__c quoteInSetting = new TA_QuoteSetting__c();
        quoteInSetting.RecordTypeId = mapRType.get('TA_RT_Quote_Input_Record_Type');
        quoteInSetting.Database_Field__c = 'Term';
        quoteInSetting.English_field_Name__c = 'Down Payment';
        quoteInSetting.Field_Type__c = 'Free Form-Amount';
        quoteInSetting.Default_value__c = '12';
        quoteInSetting.Country_Field__c = cntry.id;
        insert quoteInSetting;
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
        
        IST__SuperTRUMP_Template__c suprTemp= new IST__SuperTRUMP_Template__c();
        suprTemp.CurrencyIsoCode='USD';
        suprTemp.isActive__c = TRUE;
        suprTemp.Name =  'QuoteTypes';
        insert suprTemp;
        
        
        ContentVersion cvlist = new Contentversion(); 
        cvlist.Title = 'test'; 
        cvlist.PathOnClient = 'test'; 
        cvlist.VersionData = EncodingUtil.base64Decode('Unit Test Attachment Body'); 
        insert cvlist;
        
        ContentDocumentLink contentlink = new ContentDocumentLink();
        contentlink.contentdocumentid=[select contentdocumentid from contentversion where id =: cvlist.id].contentdocumentid;
        contentlink.ShareType = 'I';
        contentlink.Visibility = 'AllUsers'; 
        contentlink.LinkedEntityId= suprTemp.id;
        insert contentlink;
        
        
        quoteInSetting = new TA_QuoteSetting__c();
        quoteInSetting.RecordTypeId = mapRType.get('TA_RT_Quote_Input_Record_Type');
        quoteInSetting.Database_Field__c = 'JPCTaxAmount';
        quoteInSetting.English_field_Name__c = 'Down Payment';
        quoteInSetting.Field_Type__c = 'Free Form-Amount';
        quoteInSetting.Default_value__c = '12';
        quoteInSetting.Country_Field__c = cntry.id;
        insert quoteInSetting;
        
        suprTemp= new IST__SuperTRUMP_Template__c();
        suprTemp.CurrencyIsoCode='USD';
        suprTemp.isActive__c = TRUE;
        suprTemp.Name =  'Loan';
        insert suprTemp;
        
 
        
        ContentVersion cvlist1 = new Contentversion(); 
        cvlist1.Title = 'test'; 
        cvlist1.PathOnClient = 'test'; 
        cvlist1.VersionData = EncodingUtil.base64Decode('Unit Test Attachment Body'); 
        insert cvlist1;
        
        ContentDocumentLink contentlink1 = new ContentDocumentLink();
        contentlink1.contentdocumentid=[select contentdocumentid from contentversion where id =: cvlist.id].contentdocumentid;
        contentlink1.ShareType = 'I';
        contentlink1.Visibility = 'AllUsers'; 
        contentlink1.LinkedEntityId= suprTemp.id;
        insert contentlink1;
        
        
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
        reqst.PhysicalDamageInsurance='100%'; 
        reqst.QuoteDate=null;
        reqst.QuoteStandardRate='5'; 
        reqst.ResidualValue=null;
        reqst.RiskRating=null;
        reqst.SkipMonthsInterest='5,6'; 
        reqst.SkipMonthsPayment='5,6'; 
        reqst.Tax1='0'; 
        reqst.Tax2='100%'; 
        reqst.Tax3='100%';  
        reqst.TermInMonths='24'; 
        reqst.TransactionAmount=null; 
        reqst.TransactionStartDate=null; 
        reqst.additionalCosts='0'; 
        reqst.additionalFees='0'; 
        reqst.dealerDiscount='100'; 
        reqst.dealerNotes='Test'; 
        reqst.dealerSpecificAdditionalCosts='100%';
        reqst.dealerSpecificAdditionalFees='100%'; 
        reqst.dealerSpecificNonFinanceableCosts='100%'; 
        reqst.dealerSpecificNonFinanceableFees='100%'; 
        reqst.dealerSpecificTax1='100%';
        reqst.dealerSpecificTax2='100%';
        reqst.dealerSpecificTax3='100%';
        reqst.downPayment='0%'; 
        reqst.gracePeriod ='30';
        reqst.isEdited=false; 
        reqst.iseditedCustomerRate=false; 
        reqst.iseditedDiscount=false; 
        reqst.iseditedstandardRate=false;  
        reqst.iseditedBalloonPayment=false;
        reqst.iseditedOption=false;
        //reqst.merchandisePrograms=null; 
        reqst.nonFinanceableCosts='100%';
        reqst.nonFinanceableFees='100%'; 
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
        System.assertEquals(TA_Cls_GenericUtility.getCountry(myCountry),myCountry);
        TA_Cls_Web_SuperTrumpUtil cls =new TA_Cls_Web_SuperTrumpUtil();
        try{
            Map <String, String> xmlReqToSuperTrumpReq  =  TA_Cls_Web_SuperTrumpUtil.getxmlRes(reqst);
            String xmlReqToSuperTrump = xmlReqToSuperTrumpReq.get('Success');
            
            
            String superTrumpXMLResponse = IST.SuperTRUMPWebServices.ProcessXML(xmlReqToSuperTrump); 
            
            TA_Cls_Web_SuperTrumpUtil.parseSuperTrumpXMLResponse(superTrumpXMLResponse,null);
            TA_MerchandiseProgram__c merchandisePrg = new TA_MerchandiseProgram__c();
            TA_Cls_Web_SuperTrumpUtil.getxmlResOnEditCustomerRate(reqst,merchandisePrg);
            TA_Cls_Web_SuperTrumpUtil.getxmlResOnEditStdRate(reqst,merchandisePrg);
            TA_Cls_Web_SuperTrumpUtil.getxmlResOnEditDiscount(reqst,merchandisePrg);
            TA_Cls_GenericUtility.calcDownPayment(reqst,Decimal.valueOf('1000'),0);
            reqst.iseditedBalloonPayment = true;
            reqst.isEdited= true;
            TA_Cls_Web_SuperTrumpUtil.getxmlResOnEditCustomerRate(reqst,merchandisePrg);
            TA_Cls_Web_SuperTrumpUtil.usrCntry='JAPAN';
            TA_Cls_Web_SuperTrumpUtil.getxmlResOnEditCustomerRate(reqst,merchandisePrg);
            
        }catch(exception e){}
    }
    
    public static testmethod void testMethod5(){
        CP_testData.addPortalManagerOverageIDForTests();
        //loaddata();
        List<TA_Country__c> cntryList= new List<TA_Country__c>();
         
        // TA_Cls_Web_SuperTrumpUtil.tmp='Loan';      
        TA_Cls_Web_SuperTrumpUtil.usrCntry = cntry.Name;
        Map<String,String> mapRType = TA_Cls_GenericUtility.getRTypesBySobjName('TA_QuoteSetting__c');
        TA_QuoteSetting__c quoteInSetting = new TA_QuoteSetting__c();
        quoteInSetting.RecordTypeId = mapRType.get('TA_RT_Quote_Input_Record_Type');
        quoteInSetting.Database_Field__c = 'Term';
        quoteInSetting.English_field_Name__c = 'Down Payment';
        quoteInSetting.Field_Type__c = 'Free Form-Amount';
        quoteInSetting.Default_value__c = '12';
        quoteInSetting.Country_Field__c = cntry.id;
        insert quoteInSetting;
        
        TA_QuoteSetting__c quoteInSettingProd = new TA_QuoteSetting__c();
        quoteInSettingProd.RecordTypeId = mapRType.get('TA_RT_Financial_Product_Record_Type');
        quoteInSettingProd.Database_Field__c = 'Loan';
        
        quoteInSettingProd.English_field_Name__c = 'Loan';
        
        quoteInSettingProd.Country_Field__c = cntry.id;
        insert quoteInSettingProd;
        
        
        
        
        
        TA_QuoteSetting__c quoteInSetting11 = new TA_QuoteSetting__c();
        quoteInSetting11.RecordTypeId = mapRType.get('TA_RT_Term_Rate_Record_Type');
        quoteInSetting11.Database_Field__c = 'TATerm';
        quoteInSetting11.Partnership_Level__c ='Diamond';
        quoteInSetting11.Min_Term__c = 1;
        quoteInSetting11.Max_Term__c = 24;
        quoteInSetting11.Equipment_Quote_Type__c ='All';
        quoteInSetting11.English_field_Name__c = 'Down Payment';
        quoteInSetting11.Field_Type__c = 'Free Form-Amount';
        quoteInSetting11.Default_value__c = '12';
        quoteInSetting11.Country_Field__c = cntry.id;
        insert quoteInSetting11;
        
        TA_Quotesetting_Config__c c1 = new TA_Quotesetting_Config__c();
        c1.Max_Downpay__c='99%';
        c1.Financial_Products__c='Loan';
        c1.quotecurrency__c ='USD';
        c1.DefaultSetting__c=true;
        c1.Rate__c='4%';
        c1.Min_Downpay__c='0%';
        c1.MaxTerm__c =72;
        c1.Quotesetting__c =quoteInSetting11.id;
        insert c1;
        
        
        TA_Quotesetting_Config__c c11 = new TA_Quotesetting_Config__c();
        c11.Financial_Products__c='Loan';
        c11.quotecurrency__c ='USD';
        c11.DefaultSetting__c=false;
        c11.Max_Downpay__c='100%';
        c11.Quotesetting__c =quoteInSetting11.id;
        c11.Rate__c='4%';
        c11.Min_Downpay__c='99%';
        c11.MaxTerm__c =72;
        insert c11;
        
        TA_QuoteTranslation__c t = new TA_QuoteTranslation__c ();
        t.Quotesetting__c =quoteInSetting11.id;
        t.translated_Value__c ='Payment ';
        t.English_Field_Name__c ='Payment Frequency';
        insert t;
        
        TA_Products__c  PR1 = new TA_Products__c();
        PR1 .Name='Test';            
        PR1 .family__c='NCE';
        PR1.ResidualAmount__c ='12-1000,24-2000';
        PR1 .model__c='424D';
        PR1 .year__c='2015';
        PR1 .quantity__c=100;
        PR1 .salePrice__c=5000;
        PR1 .status__c='Waiting';
        PR1 .productId__c='product1';
        insert PR1 ;
        List<TA_QuoteSetting__c> qtStngsList1= new List<TA_QuoteSetting__c>();
        TA_QuoteSetting__c quoteInSetting6 = new TA_QuoteSetting__c(Country_Field__c = cntry.id,
                                                                    RecordTypeId = mapRType.get('TA_RT_Quote_Input_Record_Type'),
                                                                    Database_Field__c = 'CNCTaxAmount',
                                                                    English_field_Name__c = 'CNCTaxAmount',
                                                                    Field_Type__c = 'Other',IncludeinAPRcalculation__c = true,Include_in_Payment__c = 'Last',
                                                                    Default_value__c = '1%'   );
        
        qtStngsList1.add(quoteInSetting6);
        insert qtStngsList1;   
        
        
        IST__SuperTRUMP_Template__c suprTemp= new IST__SuperTRUMP_Template__c();
        suprTemp.CurrencyIsoCode='USD';
        suprTemp.isActive__c = TRUE;
        suprTemp.Name =  'QuoteTypes';
        insert suprTemp;
       
        
        
        ContentVersion cvlist = new Contentversion(); 
        cvlist.Title = 'test'; 
        cvlist.PathOnClient = 'test'; 
        cvlist.VersionData = EncodingUtil.base64Decode('Unit Test Attachment Body'); 
        insert cvlist;
        
        ContentDocumentLink contentlink = new ContentDocumentLink();
        contentlink.contentdocumentid=[select contentdocumentid from contentversion where id =: cvlist.id].contentdocumentid;
        contentlink.ShareType = 'I';
        contentlink.Visibility = 'AllUsers'; 
        contentlink.LinkedEntityId= suprTemp.id;
        insert contentlink;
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
        reqst.PhysicalDamageInsurance='100%'; 
        reqst.QuoteDate=null;
        reqst.QuoteStandardRate='5.2'; 
        reqst.ResidualValue=null;
        reqst.RiskRating=null;
        reqst.SkipMonthsInterest='5,6'; 
        reqst.SkipMonthsPayment='5,6'; 
        reqst.Tax1='0'; 
        reqst.Tax2='100%'; 
        reqst.Tax3='100%';  
        reqst.TermInMonths='24'; 
        reqst.TransactionAmount=null; 
        reqst.TransactionStartDate=null; 
        reqst.additionalCosts='0'; 
        reqst.additionalFees='0'; 
        reqst.dealerDiscount='100'; 
        reqst.dealerNotes='Test'; 
        reqst.dealerSpecificAdditionalCosts='100%';
        reqst.dealerSpecificAdditionalFees='100%'; 
        reqst.dealerSpecificNonFinanceableCosts='100%'; 
        reqst.dealerSpecificNonFinanceableFees='100%'; 
        reqst.dealerSpecificTax1='100%';
        reqst.dealerSpecificTax2='100%';
        reqst.dealerSpecificTax3='100%';
        reqst.downPayment='0%'; 
        reqst.gracePeriod ='30';
        reqst.isEdited=false; 
        reqst.iseditedCustomerRate=false; 
        reqst.iseditedDiscount=false; 
        reqst.iseditedstandardRate=false;  
        reqst.iseditedBalloonPayment=false;
        reqst.iseditedOption=false;
        
        reqst.nonFinanceableCosts='100';
        reqst.NonFinancedTax1='100';
        reqst.NonFinancedTax2='100';
        reqst.NonFinancedFee2='100';
        reqst.nonFinanceableFees='100'; 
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
        
        
        TA_merchandisePrograms__c m = new TA_merchandisePrograms__c();
        m.name='MP';
        m.productId__c ='424D';
        List<TA_merchandisePrograms__c> ml = new List<TA_merchandisePrograms__c>();
        ml.add(m);
        
        //reqst.merchandisePrograms=ml;
        
        reqList .add(reqst);
        System.assertEquals(TA_Cls_GenericUtility.getCountry(myCountry),myCountry);
        
        TA_Cls_Web_SuperTrumpUtil cls =new TA_Cls_Web_SuperTrumpUtil();
        mapRType = TA_Cls_GenericUtility.getRTypesBySobjName('TA_QuoteSetting__c');
        cls =new TA_Cls_Web_SuperTrumpUtil();
        
        
        List<TA_QuoteSetting__c> qtStngsList = new List<TA_QuoteSetting__c>();
        quoteInSetting = new TA_QuoteSetting__c(Country_Field__c = cntry.id,
                                                RecordTypeId = mapRType.get('TA_RT_Quote_Input_Record_Type'),
                                                Database_Field__c = 'NonFinanceableFees',
                                                English_field_Name__c = 'NonFinanceableFees',
                                                Field_Type__c = 'Other',IncludeinAPRcalculation__c = true,Include_in_Payment__c = 'Last',
                                                Default_value__c = '75'   );
        TA_QuoteSetting__c quoteInSetting1 = new TA_QuoteSetting__c(Country_Field__c = cntry.id,
                                                                    RecordTypeId = mapRType.get('TA_RT_Quote_Input_Record_Type'),
                                                                    Database_Field__c = 'NonFinanceableCosts',
                                                                    English_field_Name__c = 'NonFinanceableCosts',
                                                                    Field_Type__c = 'Other',IncludeinAPRcalculation__c = true,Include_in_Payment__c = 'Last',
                                                                    Default_value__c = '175'   );
        TA_QuoteSetting__c quoteInSetting2 = new TA_QuoteSetting__c(Country_Field__c = cntry.id,
                                                                    RecordTypeId = mapRType.get('TA_RT_Quote_Input_Record_Type'),
                                                                    Database_Field__c = 'NonFinancedTax1',
                                                                    English_field_Name__c = 'NonFinancedTax1',
                                                                    Field_Type__c = 'Other',IncludeinAPRcalculation__c = true,Include_in_Payment__c = 'Last',
                                                                    Default_value__c = '175'   );
        TA_QuoteSetting__c quoteInSetting3 = new TA_QuoteSetting__c(Country_Field__c = cntry.id,
                                                                    RecordTypeId = mapRType.get('TA_RT_Quote_Input_Record_Type'),
                                                                    Database_Field__c = 'NonFinancedTax2',
                                                                    English_field_Name__c = 'NonFinancedTax2',
                                                                    Field_Type__c = 'Other',IncludeinAPRcalculation__c = true,Include_in_Payment__c = 'Last',
                                                                    Default_value__c = '175'   );
        TA_QuoteSetting__c quoteInSetting4 = new TA_QuoteSetting__c(Country_Field__c = cntry.id,
                                                                    RecordTypeId = mapRType.get('TA_RT_Quote_Input_Record_Type'),
                                                                    Database_Field__c = 'NonFinancedFee2',
                                                                    English_field_Name__c = 'NonFinancedFee2',
                                                                    Field_Type__c = 'Other',IncludeinAPRcalculation__c = true,Include_in_Payment__c = 'Last',
                                                                    Default_value__c = '175'   );
        TA_QuoteSetting__c quoteInSetting5 = new TA_QuoteSetting__c(Country_Field__c = cntry.id,
                                                                    RecordTypeId = mapRType.get('TA_RT_Quote_Input_Record_Type'),
                                                                    Database_Field__c = 'TermSpecificCharges',
                                                                    English_field_Name__c = 'TermSpecificCharges',
                                                                    Field_Type__c = 'Other',IncludeinAPRcalculation__c = true,Include_in_Payment__c = 'Last',
                                                                    Default_value__c = '1%'   );                                         
        
        qtStngsList.add(quoteInSetting);
        qtStngsList.add(quoteInSetting1);
        qtStngsList.add(quoteInSetting2);
        qtStngsList.add(quoteInSetting3);
        qtStngsList.add(quoteInSetting4);
        qtStngsList.add(quoteInSetting5);
        
        insert qtStngsList;   
        
        Map<Id,TA_QuoteSetting__c>   nonFinanceFeeMap1 = new Map<Id,TA_QuoteSetting__c>([SELECT id,Default_Value__c,Database_Field__c,IncludeinAPRcalculation__c,
                                                                                         Include_in_Payment__c from TA_QuoteSetting__c  WHERE Country_Field__r.Name =: cntry.name AND (Database_Field__c in ('NonFinanceableFees' ,
                                                                                                                                                                                                             'NonFinanceableCosts',
                                                                                                                                                                                                             'QuoteOptions',
                                                                                                                                                                                                             'QuoteResidualValue',
                                                                                                                                                                                                             'JPCTaxAmount',
                                                                                                                                                                                                             'NonFinanceableCosts',
                                                                                                                                                                                                             'NonFinancedTax1',
                                                                                                                                                                                                             'NonFinancedTax2',
                                                                                                                                                                                                             'NonFinancedFee2',
                                                                                                                                                                                                             'TermSpecificCharges' )) ] );
        
        TA_Cls_Web_SuperTrumpUtil.nonFinanceFeeMap = nonFinanceFeeMap1;
        
        try{
            Map <String, String> xmlReqToSuperTrumpReq  =  TA_Cls_Web_SuperTrumpUtil.getxmlRes(reqst);
            String xmlReqToSuperTrump = xmlReqToSuperTrumpReq.get('Success');
            
            
            String superTrumpXMLResponse = IST.SuperTRUMPWebServices.ProcessXML(xmlReqToSuperTrump); 
            
            String s1='<Response><Result>success</Result><Message/><SUPERTRUMP><TRANSACTION><PassThruData><QuoteTypes>Loan</QuoteTypes><PaymentTimings>Advance</PaymentTimings><StandardRate>4.000%</StandardRate></PassThruData><Assets count="1"><Asset index="0"><CQSAssetData><Totalfinancedamount>112080000</Totalfinancedamount><ZeroInterestPaymentAmount>1868000</ZeroInterestPaymentAmount><ZeroInterestSubsidyAmount>10311237.0901369</ZeroInterestSubsidyAmount></CQSAssetData></Asset></Assets><Assets count="2"><Asset index="1"><CQSAssetData><Totalfinancedamount>112080000</Totalfinancedamount><ZeroInterestPaymentAmount>1868000</ZeroInterestPaymentAmount><ZeroInterestSubsidyAmount>10311237.090137</ZeroInterestSubsidyAmount></CQSAssetData></Asset></Assets><CqsData><BasePayment>4114532.47567225</BasePayment><WeeklyEquiv>949507.4943859</WeeklyEquiv><HourlyEquiv>23737.6873596476</HourlyEquiv><MiddleEastFlatRate>0</MiddleEastFlatRate><MiddleEastFlatCustomerRate>0.020264051160185</MiddleEastFlatCustomerRate><MiddleEastReducingRate>0.04</MiddleEastReducingRate><AnnualFlatRate>0.020264051160185</AnnualFlatRate><TotalInterestRate>0.10132025580092</TotalInterestRate><TotalInterestPaid>22711948.5403351</TotalInterestPaid><CISOverPayment>0.046871948540335</CISOverPayment><BlendedCustomerRate>0.040000000003272</BlendedCustomerRate><FENumPmts>60</FENumPmts></CqsData><TermInMonths>60</TermInMonths><Fees count="6"><Fee index="0"><Description>CTAX</Description><Amount>16000000</Amount><FeeDate>2018-03-08</FeeDate><IsAnExpense>true</IsAnExpense><IsLesseeObligation>true</IsLesseeObligation><KeptAsAPercent>false</KeptAsAPercent><PercentOfTotalCost>0.08</PercentOfTotalCost></Fee><Fee index="1"><Description>EPP/ESC</Description><Amount>0</Amount><FeeDate>2018-03-08</FeeDate><IsAnExpense>false</IsAnExpense><IsLesseeObligation>true</IsLesseeObligation><KeptAsAPercent>false</KeptAsAPercent><PercentOfTotalCost>0</PercentOfTotalCost></Fee><Fee index="2"><Description>Physical Damage Insurance</Description><Amount>8160000</Amount><FeeDate>2018-03-08</FeeDate><IsAnExpense>false</IsAnExpense><IsLesseeObligation>true</IsLesseeObligation><KeptAsAPercent>false</KeptAsAPercent><PercentOfTotalCost>0.0408</PercentOfTotalCost></Fee><Fee index="3"><Description>Tax 2</Description><Amount>0</Amount><FeeDate>2018-03-08</FeeDate><IsAnExpense>true</IsAnExpense><IsLesseeObligation>true</IsLesseeObligation><KeptAsAPercent>false</KeptAsAPercent><PercentOfTotalCost>0</PercentOfTotalCost></Fee><Fee index="4"><Description>Additional Fees</Description><Amount>0</Amount><FeeDate>2018-03-08</FeeDate><IsAnExpense>false</IsAnExpense><IsLesseeObligation>true</IsLesseeObligation><KeptAsAPercent>false</KeptAsAPercent><PercentOfTotalCost>0</PercentOfTotalCost></Fee><Fee index="5"><Description>Additional Costs</Description><Amount>0</Amount><FeeDate>2018-03-08</FeeDate><IsAnExpense>true</IsAnExpense><IsLesseeObligation>false</IsLesseeObligation><KeptAsAPercent>false</KeptAsAPercent><PercentOfTotalCost>0</PercentOfTotalCost></Fee></Fees><Yields index="*" count="6"><Yield Name="UK APR"><NPT>0.093078694012683</NPT></Yield></Yields><Subsidies count="2"><Subsidy index="0"><AssociationIndex>0</AssociationIndex><CQSSubsidyData><ProgramName>Dealer Subsidy</ProgramName><ManufMax>0</ManufMax><DealerMax>0</DealerMax><CFSCMax>0</CFSCMax><Other1Max>0</Other1Max><ManufAmt>0</ManufAmt><DealerAmt>-0.00043412978852512</DealerAmt><CFSCAmt>0</CFSCAmt><Other1Amt>0</Other1Amt><Adjustable>true</Adjustable><ManufPct>0</ManufPct><DealerPct>-0.0000000000038733921174618</DealerPct><CFSCPct>0</CFSCPct><Other1Pct>0</Other1Pct></CQSSubsidyData></Subsidy><Subsidy index="1"><AssociationIndex>1</AssociationIndex><CQSSubsidyData><ProgramName>Dealer Subsidy</ProgramName><ManufMax>0</ManufMax><DealerMax>0</DealerMax><CFSCMax>0</CFSCMax><Other1Max>0</Other1Max><ManufAmt>0</ManufAmt><DealerAmt>-0.00043411869169543</DealerAmt><CFSCAmt>0</CFSCAmt><Other1Amt>0</Other1Amt><Adjustable>true</Adjustable><ManufPct>0</ManufPct><DealerPct>-0.0000000000038732931093454</DealerPct><CFSCPct>0</CFSCPct><Other1Pct>0</Other1Pct></CQSSubsidyData></Subsidy></Subsidies><TransactionState>TG9h</TransactionState><Rents count="2"><Rent index="0"><IsActive>true</IsActive><Description>NONE</Description><FedTaxMethod>Default</FedTaxMethod><StateTaxMethod>Default</StateTaxMethod><AutoFunding>Amount to finance</AutoFunding><SumOfFundings>112080000</SumOfFundings><FedTaxablePct>1</FedTaxablePct><StateTaxablePct>1</StateTaxablePct><DefaultBalancingFor>Payments</DefaultBalancingFor><DefaultBalancingHow>Proportional</DefaultBalancingHow><SkipMethod>Zero</SkipMethod><SkipPaymentAmount>0</SkipPaymentAmount><UseFundingsAndRate>true</UseFundingsAndRate><StepwiseEOMTreatment>false</StepwiseEOMTreatment><NoTaxEffect>false</NoTaxEffect><AssociationIndex>0</AssociationIndex><AdjustOnTarget>true</AdjustOnTarget><AdjustWhileEditingCost>true</AdjustWhileEditingCost><AdjustWhileTargetingCost>false</AdjustWhileTargetingCost><CompoundMonthly>false</CompoundMonthly><FirstStartAccrual>2018-03-08</FirstStartAccrual><AssociationMethod>Asset</AssociationMethod><IncludeinMLPPVwoballoon>false</IncludeinMLPPVwoballoon><IncludeinMLPPVballoononly>false</IncludeinMLPPVballoononly><ResidualAsFunding>Yes</ResidualAsFunding><AdvancePayment>0</AdvancePayment><StCreationID>0</StCreationID><Inflationfactor>0</Inflationfactor><PID>102</PID><FID>101</FID><IncludeEquityFeesinFundings>false</IncludeEquityFeesinFundings><SumOfPayments>123435974.270168</SumOfPayments><CashflowSteps><CashflowStep index="0"><EndAccrual>2018-03-08</EndAccrual><FirstPaymentDate>2018-03-08</FirstPaymentDate><Type>Funding</Type><Amount>-112080000</Amount><AmountLocked>false</AmountLocked><Balance>112080000</Balance><FEType>Funding</FEType></CashflowStep><CashflowStep index="1"><NumberOfPayments>60</NumberOfPayments><DaysInPeriod>30</DaysInPeriod><Periodicity>Monthly</Periodicity><StartAccrual>2018-03-08</StartAccrual><EndAccrual>2023-03-08</EndAccrual><FirstPaymentDate>2018-03-08</FirstPaymentDate><Type>Payment</Type><IsStub>false</IsStub><IsAdvance>true</IsAdvance><Rate>0.040000000001636</Rate><Amount>2057266.23783613</Amount><AmountLocked>false</AmountLocked><RateLocked>false</RateLocked><Balance>-0.0000000013969838619232</Balance><PaymentTiming>Advance</PaymentTiming><LeaseRateFactor>0.010286331189181</LeaseRateFactor><FEType>Payment</FEType></CashflowStep></CashflowSteps><YearWhen>Full-term</YearWhen><YearCalculated>360</YearCalculated><YearSkipWeekends>false</YearSkipWeekends><YearApplied>360</YearApplied><YearMove30th>true</YearMove30th><Structure>Level</Structure><StatisticalModePayment>2057266.23783613</StatisticalModePayment><AmortOverMonths>60</AmortOverMonths><UIName>NONE</UIName><Disabled>false</Disabled><DownPayment>0</DownPayment><NumberOfPayments>60</NumberOfPayments><Periodicity>Monthly</Periodicity><AvgPayment>2057266.23783613</AvgPayment></Rent><Rent index="1"><IsActive>true</IsActive><FedTaxMethod>Default</FedTaxMethod><StateTaxMethod>Default</StateTaxMethod><AutoFunding>Amount to finance</AutoFunding><SumOfFundings>112080000</SumOfFundings><FedTaxablePct>1</FedTaxablePct><StateTaxablePct>1</StateTaxablePct><DefaultBalancingFor>Payments</DefaultBalancingFor><DefaultBalancingHow>Proportional</DefaultBalancingHow><SkipMethod>Zero</SkipMethod><SkipPaymentAmount>0</SkipPaymentAmount><UseFundingsAndRate>true</UseFundingsAndRate><StepwiseEOMTreatment>false</StepwiseEOMTreatment><NoTaxEffect>false</NoTaxEffect><AssociationIndex>1</AssociationIndex><AdjustOnTarget>true</AdjustOnTarget><AdjustWhileEditingCost>true</AdjustWhileEditingCost><AdjustWhileTargetingCost>false</AdjustWhileTargetingCost><CompoundMonthly>false</CompoundMonthly><FirstStartAccrual>2018-03-08</FirstStartAccrual><AssociationMethod>Asset</AssociationMethod><IncludeinMLPPVwoballoon>false</IncludeinMLPPVwoballoon><IncludeinMLPPVballoononly>false</IncludeinMLPPVballoononly><ResidualAsFunding>Yes</ResidualAsFunding><AdvancePayment>0</AdvancePayment><StCreationID>0</StCreationID><Inflationfactor>0</Inflationfactor><PID>115</PID><FID>114</FID><IncludeEquityFeesinFundings>false</IncludeEquityFeesinFundings><SumOfPayments>123435974.270168</SumOfPayments><CashflowSteps><CashflowStep index="0"><EndAccrual>2018-03-08</EndAccrual><FirstPaymentDate>2018-03-08</FirstPaymentDate><Type>Funding</Type><Amount>-112080000</Amount><AmountLocked>false</AmountLocked><Balance>112080000</Balance><FEType>Funding</FEType></CashflowStep><CashflowStep index="1"><NumberOfPayments>60</NumberOfPayments><DaysInPeriod>30</DaysInPeriod><Periodicity>Monthly</Periodicity><StartAccrual>2018-03-08</StartAccrual><EndAccrual>2023-03-08</EndAccrual><FirstPaymentDate>2018-03-08</FirstPaymentDate><Type>Payment</Type><IsStub>false</IsStub><IsAdvance>true</IsAdvance><Rate>0.040000000001636</Rate><Amount>2057266.23783613</Amount><AmountLocked>false</AmountLocked><RateLocked>false</RateLocked><Balance>-0.000000014202669262886</Balance><PaymentTiming>Advance</PaymentTiming><LeaseRateFactor>0.010286331189181</LeaseRateFactor><FEType>Payment</FEType></CashflowStep></CashflowSteps><YearWhen>Full-term</YearWhen><YearCalculated>360</YearCalculated><YearSkipWeekends>false</YearSkipWeekends><YearApplied>360</YearApplied><YearMove30th>true</YearMove30th><Structure>Level</Structure><StatisticalModePayment>2057266.23783613</StatisticalModePayment><AmortOverMonths>60</AmortOverMonths><UIName>Rents #2</UIName><Disabled>false</Disabled><DownPayment>0</DownPayment><NumberOfPayments>60</NumberOfPayments><Periodicity>Monthly</Periodicity><AvgPayment>2057266.23783613</AvgPayment></Rent></Rents><Results><Stream query="yes" name="Rent"><Type>Activity</Type><Total>246871948.540335</Total><Amounts><Amount date="2018-03-08">4114532.47567225</Amount><Amount date="2018-04-08">4114532.47567225</Amount><Amount date="2018-05-08">4114532.47567225</Amount><Amount date="2018-06-08">4114532.47567225</Amount><Amount date="2018-07-08">4114532.47567225</Amount><Amount date="2018-08-08">4114532.47567225</Amount><Amount date="2018-09-08">4114532.47567225</Amount><Amount date="2018-10-08">4114532.47567225</Amount><Amount date="2018-11-08">4114532.47567225</Amount><Amount date="2018-12-08">4114532.47567225</Amount><Amount date="2019-01-08">4114532.47567225</Amount><Amount date="2019-02-08">4114532.47567225</Amount><Amount date="2019-03-08">4114532.47567225</Amount><Amount date="2019-04-08">4114532.47567225</Amount><Amount date="2019-05-08">4114532.47567225</Amount><Amount date="2019-06-08">4114532.47567225</Amount><Amount date="2019-07-08">4114532.47567225</Amount><Amount date="2019-08-08">4114532.47567225</Amount><Amount date="2019-09-08">4114532.47567225</Amount><Amount date="2019-10-08">4114532.47567225</Amount><Amount date="2019-11-08">4114532.47567225</Amount><Amount date="2019-12-08">4114532.47567225</Amount><Amount date="2020-01-08">4114532.47567225</Amount><Amount date="2020-02-08">4114532.47567225</Amount><Amount date="2020-03-08">4114532.47567225</Amount><Amount date="2020-04-08">4114532.47567225</Amount><Amount date="2020-05-08">4114532.47567225</Amount><Amount date="2020-06-08">4114532.47567225</Amount><Amount date="2020-07-08">4114532.47567225</Amount><Amount date="2020-08-08">4114532.47567225</Amount><Amount date="2020-09-08">4114532.47567225</Amount><Amount date="2020-10-08">4114532.47567225</Amount><Amount date="2020-11-08">4114532.47567225</Amount><Amount date="2020-12-08">4114532.47567225</Amount><Amount date="2021-01-08">4114532.47567225</Amount><Amount date="2021-02-08">4114532.47567225</Amount><Amount date="2021-03-08">4114532.47567225</Amount><Amount date="2021-04-08">4114532.47567225</Amount><Amount date="2021-05-08">4114532.47567225</Amount><Amount date="2021-06-08">4114532.47567225</Amount><Amount date="2021-07-08">4114532.47567225</Amount><Amount date="2021-08-08">4114532.47567225</Amount><Amount date="2021-09-08">4114532.47567225</Amount><Amount date="2021-10-08">4114532.47567225</Amount><Amount date="2021-11-08">4114532.47567225</Amount><Amount date="2021-12-08">4114532.47567225</Amount><Amount date="2022-01-08">4114532.47567225</Amount><Amount date="2022-02-08">4114532.47567225</Amount><Amount date="2022-03-08">4114532.47567225</Amount><Amount date="2022-04-08">4114532.47567225</Amount><Amount date="2022-05-08">4114532.47567225</Amount><Amount date="2022-06-08">4114532.47567225</Amount><Amount date="2022-07-08">4114532.47567225</Amount><Amount date="2022-08-08">4114532.47567225</Amount><Amount date="2022-09-08">4114532.47567225</Amount><Amount date="2022-10-08">4114532.47567225</Amount><Amount date="2022-11-08">4114532.47567225</Amount><Amount date="2022-12-08">4114532.47567225</Amount><Amount date="2023-01-08">4114532.47567225</Amount><Amount date="2023-02-08">4114532.47567225</Amount></Amounts></Stream><Stream query="yes" name="RoundedRentWithResidual"><Type>Activity</Type><Total>246871948.8</Total><Amounts><Amount date="2018-03-08">4114532.48</Amount><Amount date="2018-04-08">4114532.48</Amount><Amount date="2018-05-08">4114532.48</Amount><Amount date="2018-06-08">4114532.48</Amount><Amount date="2018-07-08">4114532.48</Amount><Amount date="2018-08-08">4114532.48</Amount><Amount date="2018-09-08">4114532.48</Amount><Amount date="2018-10-08">4114532.48</Amount><Amount date="2018-11-08">4114532.48</Amount><Amount date="2018-12-08">4114532.48</Amount><Amount date="2019-01-08">4114532.48</Amount><Amount date="2019-02-08">4114532.48</Amount><Amount date="2019-03-08">4114532.48</Amount><Amount date="2019-04-08">4114532.48</Amount><Amount date="2019-05-08">4114532.48</Amount><Amount date="2019-06-08">4114532.48</Amount><Amount date="2019-07-08">4114532.48</Amount><Amount date="2019-08-08">4114532.48</Amount><Amount date="2019-09-08">4114532.48</Amount><Amount date="2019-10-08">4114532.48</Amount><Amount date="2019-11-08">4114532.48</Amount><Amount date="2019-12-08">4114532.48</Amount><Amount date="2020-01-08">4114532.48</Amount><Amount date="2020-02-08">4114532.48</Amount><Amount date="2020-03-08">4114532.48</Amount><Amount date="2020-04-08">4114532.48</Amount><Amount date="2020-05-08">4114532.48</Amount><Amount date="2020-06-08">4114532.48</Amount><Amount date="2020-07-08">4114532.48</Amount><Amount date="2020-08-08">4114532.48</Amount><Amount date="2020-09-08">4114532.48</Amount><Amount date="2020-10-08">4114532.48</Amount><Amount date="2020-11-08">4114532.48</Amount><Amount date="2020-12-08">4114532.48</Amount><Amount date="2021-01-08">4114532.48</Amount><Amount date="2021-02-08">4114532.48</Amount><Amount date="2021-03-08">4114532.48</Amount><Amount date="2021-04-08">4114532.48</Amount><Amount date="2021-05-08">4114532.48</Amount><Amount date="2021-06-08">4114532.48</Amount><Amount date="2021-07-08">4114532.48</Amount><Amount date="2021-08-08">4114532.48</Amount><Amount date="2021-09-08">4114532.48</Amount><Amount date="2021-10-08">4114532.48</Amount><Amount date="2021-11-08">4114532.48</Amount><Amount date="2021-12-08">4114532.48</Amount><Amount date="2022-01-08">4114532.48</Amount><Amount date="2022-02-08">4114532.48</Amount><Amount date="2022-03-08">4114532.48</Amount><Amount date="2022-04-08">4114532.48</Amount><Amount date="2022-05-08">4114532.48</Amount><Amount date="2022-06-08">4114532.48</Amount><Amount date="2022-07-08">4114532.48</Amount><Amount date="2022-08-08">4114532.48</Amount><Amount date="2022-09-08">4114532.48</Amount><Amount date="2022-10-08">4114532.48</Amount><Amount date="2022-11-08">4114532.48</Amount><Amount date="2022-12-08">4114532.48</Amount><Amount date="2023-01-08">4114532.48</Amount><Amount date="2023-02-08">4114532.48</Amount></Amounts></Stream><Stream query="yes" admin="foo" name="Rent"><Type>Activity</Type><Total>246871948.540335</Total><Amounts><Amount date="2018-03-08">4114532.47567225</Amount><Amount date="2018-04-08">4114532.47567225</Amount><Amount date="2018-05-08">4114532.47567225</Amount><Amount date="2018-06-08">4114532.47567225</Amount><Amount date="2018-07-08">4114532.47567225</Amount><Amount date="2018-08-08">4114532.47567225</Amount><Amount date="2018-09-08">4114532.47567225</Amount><Amount date="2018-10-08">4114532.47567225</Amount><Amount date="2018-11-08">4114532.47567225</Amount><Amount date="2018-12-08">4114532.47567225</Amount><Amount date="2019-01-08">4114532.47567225</Amount><Amount date="2019-02-08">4114532.47567225</Amount><Amount date="2019-03-08">4114532.47567225</Amount><Amount date="2019-04-08">4114532.47567225</Amount><Amount date="2019-05-08">4114532.47567225</Amount><Amount date="2019-06-08">4114532.47567225</Amount><Amount date="2019-07-08">4114532.47567225</Amount><Amount date="2019-08-08">4114532.47567225</Amount><Amount date="2019-09-08">4114532.47567225</Amount><Amount date="2019-10-08">4114532.47567225</Amount><Amount date="2019-11-08">4114532.47567225</Amount><Amount date="2019-12-08">4114532.47567225</Amount><Amount date="2020-01-08">4114532.47567225</Amount><Amount date="2020-02-08">4114532.47567225</Amount><Amount date="2020-03-08">4114532.47567225</Amount><Amount date="2020-04-08">4114532.47567225</Amount><Amount date="2020-05-08">4114532.47567225</Amount><Amount date="2020-06-08">4114532.47567225</Amount><Amount date="2020-07-08">4114532.47567225</Amount><Amount date="2020-08-08">4114532.47567225</Amount><Amount date="2020-09-08">4114532.47567225</Amount><Amount date="2020-10-08">4114532.47567225</Amount><Amount date="2020-11-08">4114532.47567225</Amount><Amount date="2020-12-08">4114532.47567225</Amount><Amount date="2021-01-08">4114532.47567225</Amount><Amount date="2021-02-08">4114532.47567225</Amount><Amount date="2021-03-08">4114532.47567225</Amount><Amount date="2021-04-08">4114532.47567225</Amount><Amount date="2021-05-08">4114532.47567225</Amount><Amount date="2021-06-08">4114532.47567225</Amount><Amount date="2021-07-08">4114532.47567225</Amount><Amount date="2021-08-08">4114532.47567225</Amount><Amount date="2021-09-08">4114532.47567225</Amount><Amount date="2021-10-08">4114532.47567225</Amount><Amount date="2021-11-08">4114532.47567225</Amount><Amount date="2021-12-08">4114532.47567225</Amount><Amount date="2022-01-08">4114532.47567225</Amount><Amount date="2022-02-08">4114532.47567225</Amount><Amount date="2022-03-08">4114532.47567225</Amount><Amount date="2022-04-08">4114532.47567225</Amount><Amount date="2022-05-08">4114532.47567225</Amount><Amount date="2022-06-08">4114532.47567225</Amount><Amount date="2022-07-08">4114532.47567225</Amount><Amount date="2022-08-08">4114532.47567225</Amount><Amount date="2022-09-08">4114532.47567225</Amount><Amount date="2022-10-08">4114532.47567225</Amount><Amount date="2022-11-08">4114532.47567225</Amount><Amount date="2022-12-08">4114532.47567225</Amount><Amount date="2023-01-08">4114532.47567225</Amount><Amount date="2023-02-08">4114532.47567225</Amount></Amounts></Stream></Results></TRANSACTION></SUPERTRUMP></Response>'; 
                TA_Cls_Web_SuperTrumpUtil.parseSuperTrumpXMLResponse(s1,reqst);
                }catch(exception e){}
        reqst.isEdited=true; 
        reqst.SkipMonthsPayment = '1';
        try{
            Map <String, String> xmlReqToSuperTrumpReq  =  TA_Cls_Web_SuperTrumpUtil.getxmlRes(reqst);
            String Trump1 = xmlReqToSuperTrumpReq.get('Success');
        }catch(exception e){}
        
    }
    public static testmethod void testMethod2(){
        CP_testData.addPortalManagerOverageIDForTests();
        
        TA_Cls_Web_SuperTrumpUtil.usrCntry = 'US';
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
        
        IST__SuperTRUMP_Template__c suprTemp= new IST__SuperTRUMP_Template__c();
        suprTemp.CurrencyIsoCode='USD';
        suprTemp.isActive__c = TRUE;
        suprTemp.Name =  'QuoteTypes';
        insert suprTemp;
        Attachment attc = new Attachment();
        attc.ParentId = suprTemp.id;
        attc.body = blob.valueof('testing');
        attc.name ='test';
        insert attc;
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
        reqst.QuoteStandardRate='5.2%'; 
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
        reqst.dealerSpecificTax1='100%'; 
        reqst.dealerSpecificTax2='100%';
        reqst.dealerSpecificTax3='100%';
        reqst.downPayment='0%'; 
        reqst.gracePeriod ='30';
        reqst.isEdited=true; 
        reqst.iseditedCustomerRate=true; 
        reqst.iseditedDiscount=false; 
        reqst.iseditedstandardRate=false; 
        reqst.iseditedBalloonPayment=false;
        reqst.iseditedOption=false;
        //reqst.merchandisePrograms=null; 
        reqst.nonFinanceableCosts='75'; 
        reqst.nonFinanceableFees='175'; 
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
        System.assertEquals(TA_Cls_GenericUtility.getCountry(myCountry),myCountry);
        Map<String,String> mapRType = TA_Cls_GenericUtility.getRTypesBySobjName('TA_QuoteSetting__c');
        TA_Cls_Web_SuperTrumpUtil cls =new TA_Cls_Web_SuperTrumpUtil();
        
        
        List<TA_QuoteSetting__c> qtStngsList = new List<TA_QuoteSetting__c>();
        TA_QuoteSetting__c quoteInSetting = new TA_QuoteSetting__c(Country_Field__c = cntry.id,
                                                                   RecordTypeId = mapRType.get('TA_RT_Quote_Input_Record_Type'),
                                                                   Database_Field__c = 'NonFinanceableFees',
                                                                   English_field_Name__c = 'NonFinanceableFees',
                                                                   Field_Type__c = 'Other',IncludeinAPRcalculation__c = true,Include_in_Payment__c = 'Last',
                                                                   Default_value__c = '75'   );
        TA_QuoteSetting__c quoteInSetting1 = new TA_QuoteSetting__c(Country_Field__c = cntry.id,
                                                                    RecordTypeId = mapRType.get('TA_RT_Quote_Input_Record_Type'),
                                                                    Database_Field__c = 'NonFinanceableCosts',
                                                                    English_field_Name__c = 'NonFinanceableCosts',
                                                                    Field_Type__c = 'Other',IncludeinAPRcalculation__c = true,Include_in_Payment__c = 'Last',
                                                                    Default_value__c = '175'   );
        
        qtStngsList.add(quoteInSetting);
        qtStngsList.add(quoteInSetting1);
        insert qtStngsList;   
        
        Map<Id,TA_QuoteSetting__c>   nonFinanceFeeMap1 = new Map<Id,TA_QuoteSetting__c>([SELECT id,Default_Value__c,Database_Field__c,IncludeinAPRcalculation__c,
                                                                                         Include_in_Payment__c from TA_QuoteSetting__c  WHERE Country_Field__r.Name =: cntry.Name AND (Database_Field__c = 'NonFinanceableFees' OR 
                                                                                                                                                                                       Database_Field__c = 'NonFinanceableCosts')]);
        TA_Cls_Web_SuperTrumpUtil.nonFinanceFeeMap = nonFinanceFeeMap1;
        try{
            Map <String, String> xmlReqToSuperTrumpReq  =  TA_Cls_Web_SuperTrumpUtil.getxmlRes(reqst);
            String xmlReqToSuperTrump = xmlReqToSuperTrumpReq.get('Success');
        }catch(exception e){}
        
        reqst.isEdited=true; 
        reqst.iseditedstandardRate = true;
        try{
            Map <String, String> xmlReqToSuperTrumpReq  =  TA_Cls_Web_SuperTrumpUtil.getxmlRes(reqst);
            String xmlReqToSuperTrump1 = xmlReqToSuperTrumpReq.get('Success');
        }catch(exception e){}
        
        
    }
    public static testmethod void testMethod3(){
        CP_testData.addPortalManagerOverageIDForTests();
        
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
        
        IST__SuperTRUMP_Template__c suprTemp= new IST__SuperTRUMP_Template__c();
        suprTemp.CurrencyIsoCode='USD';
        suprTemp.isActive__c = TRUE;
        suprTemp.Name =  'QuoteTypes';
        insert suprTemp;
        Attachment attc = new Attachment();
        attc.ParentId = suprTemp.id;
        attc.body = blob.valueof('testing');
        attc.name ='test';
        insert attc;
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
        reqst.dealerSpecificAdditionalFees='100%';
        reqst.dealerSpecificNonFinanceableCosts='100%';
        reqst.dealerSpecificNonFinanceableFees='100%'; 
        reqst.dealerSpecificTax1=null; 
        reqst.dealerSpecificTax2=null; 
        reqst.dealerSpecificTax3=null; 
        reqst.downPayment='0%'; 
        reqst.gracePeriod ='30';
        reqst.isEdited=true; 
        reqst.iseditedCustomerRate=false; 
        reqst.iseditedDiscount=false; 
        reqst.iseditedstandardRate=true; 
        reqst.iseditedBalloonPayment=false;
        reqst.iseditedOption=false;
        //reqst.merchandisePrograms=null; 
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
        System.assertEquals(TA_Cls_GenericUtility.getCountry(myCountry),myCountry);
        Map<String,String> mapRType = TA_Cls_GenericUtility.getRTypesBySobjName('TA_QuoteSetting__c');
        TA_Cls_Web_SuperTrumpUtil cls =new TA_Cls_Web_SuperTrumpUtil();
        
        
        try{
            Map <String, String> xmlReqToSuperTrumpReq  =  TA_Cls_Web_SuperTrumpUtil.getxmlRes(reqst);
            String xmlReqToSuperTrump = xmlReqToSuperTrumpReq.get('Success');
        }catch(exception e){}
        
        
        
        
        TA_Cls_Web_SuperTrumpUtil cls1 = new TA_Cls_Web_SuperTrumpUtil();
        try{
            TA_Cls_Web_SuperTrumpUtil.calcMerchVariance(reqst,'test','99','test');
        }catch(Exception e){}
        TA_Cls_GenericUtility.convertToHundred('1000000');
        TA_Cls_Web_SuperTrumpUtil.convertPercTOAmt('1000','10','1');
        //TA_Cls_Web_SuperTrumpUtil.convertPercTOAmt('1000','1000000000','1');
        TA_Cls_Web_SuperTrumpUtil.convertPercTOAmt('100%','10','1');
        
        
    }
    public static testmethod void testMethod4(){
        CP_testData.addPortalManagerOverageIDForTests();
        
       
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
        
        IST__SuperTRUMP_Template__c suprTemp= new IST__SuperTRUMP_Template__c();
        suprTemp.CurrencyIsoCode='USD';
        suprTemp.isActive__c = TRUE;
        suprTemp.Name =  'QuoteTypes';
        insert suprTemp;
        Attachment attc = new Attachment();
        attc.ParentId = suprTemp.id;
        attc.body = blob.valueof('testing');
        attc.name ='test';
        insert attc;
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
        reqst.SkipMonthsPayment='JAN,APR'; 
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
        reqst.downPayment='10'; 
        reqst.gracePeriod ='30';
        reqst.isEdited=true; 
        reqst.iseditedCustomerRate=false; 
        reqst.iseditedDiscount=true; 
        reqst.iseditedstandardRate=false;  
        reqst.iseditedBalloonPayment=false;
        reqst.iseditedOption=false;
        //reqst.merchandisePrograms=null; 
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
        System.assertEquals(TA_Cls_GenericUtility.getCountry(myCountry),myCountry);
        Map<String,String> mapRType = TA_Cls_GenericUtility.getRTypesBySobjName('TA_QuoteSetting__c');
        TA_Cls_Web_SuperTrumpUtil cls =new TA_Cls_Web_SuperTrumpUtil();
        try{
            Map <String, String> xmlReqToSuperTrumpReq  =  TA_Cls_Web_SuperTrumpUtil.getxmlRes(reqst);
            String xmlReqToSuperTrump = xmlReqToSuperTrumpReq.get('Success');
        }catch(exception e){}
        
        
    } 
    
}