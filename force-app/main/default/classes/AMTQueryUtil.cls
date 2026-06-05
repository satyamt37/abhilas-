public with sharing class AMTQueryUtil {

    public static String DEFAULT_DATE_FORMAT = 'MM/dd/yyyy';
    public static String DEFAULT_TIME_FORMAT = 'hh:mm';

    public class AMTNames
    {
        public String accountName {get; set;}
        public String accountAddress {get; set;}
        public String accountWebsite {get; set;}
        public String accountPhone {get; set;}
        public String Competitor1 {get; set;}
        public String Competitor2 {get; set;}
        public String TM_Name {get;set;}
        public String ExistingOpp1 {get; set;}
        public String ExistingOpp2 {get; set;}
        public String FinanceCompetitor {get; set;}
        public String MachineCompetitor {get; set;}
        public String IndustryCompetitor {get; set;}
        public String CurrencyISO {get; set;}
        public String RecordTypeName {get; set;}
        public String PrimaryDealerContact1 {get; set;}
        public String PrimaryDealerTitle1 {get; set;}
        public String PrimaryDealerEmail1 {get; set;}
        public String PrimaryDealerPhone1 {get; set;}
        public String PrimaryDealerContact2 {get; set;}
        public String PrimaryDealerTitle2 {get; set;}
        public String PrimaryDealerEmail2 {get; set;}
        public String PrimaryDealerPhone2 {get; set;}
        public String PrimaryDealerContact3 {get; set;}
        public String PrimaryDealerTitle3 {get; set;}
        public String PrimaryDealerEmail3 {get; set;}
        public String PrimaryDealerPhone3 {get; set;}
        public String PrimaryDealerContact4 {get; set;}
        public String PrimaryDealerTitle4 {get; set;}
        public String PrimaryDealerEmail4 {get; set;}
        public String PrimaryDealerPhone4 {get; set;}
        public String KeyDealerContact1 {get; set;}
        public String KeyDealerRole1 {get; set;}
        public String KeyDealerLocation1 {get; set;}
        public String KeyDealerContact2 {get; set;}
        public String KeyDealerRole2 {get; set;}
        public String KeyDealerLocation2 {get; set;}
        public String KeyDealerContact3 {get; set;}
        public String KeyDealerRole3 {get; set;}
        public String KeyDealerLocation3 {get; set;}
        public String KeyDealerContact4 {get; set;}
        public String KeyDealerRole4 {get; set;}
        public String KeyDealerLocation4 {get; set;}
        public String AE {get; set;}
        public String DealerPrincipal {get; set;}
        public String TPContactName1 {get; set;}
        public String TPContactEmail1 {get; set;}
        public String TPContactTitle1 {get; set;}
        public String TPContactName2 {get; set;}
        public String TPContactEmail2 {get; set;}
        public String TPContactTitle2 {get; set;}
        public String TPContactName3 {get; set;}
        public String TPContactEmail3 {get; set;}
        public String TPContactTitle3 {get; set;}
        public String TPContactName4 {get; set;}
        public String TPContactEmail4 {get; set;}
        public String TPContactTitle4 {get; set;}
        public String TPContactName5 {get; set;}
        public String TPContactEmail5 {get; set;}
        public String TPContactTitle5 {get; set;}
        public String CreatedBy {get; set;}
    }
    
    public class CPNames
    {
        public String accountName {get; set;}
        public String PSName {get; set;}
    }

    public AMTNames getAMTNames (Account_Mgmt__c acctMgmt)
    {
        AMTNames names = new AMTNames();
        //Account acct = [SELECT Name, Account_Manager__r.Name from Account where Id =: acctMgmt.Account__c];
        Account_Mgmt__c temp = [Select RecordType.Name, Account__r.Id, Account__r.Name, Account__r.Dealer_Main_Phone__c, Account__r.Website__c, 
                                    Account__r.BillingStreet, Account__r.BillingCity, Account__r.BillingState, Account__r.BillingCountry, Account__r.BillingPostalCode,
                                    Territory_Manager__r.Name, AV_Existing_Opportunity_1__r.Name, AV_Existing_Opportunity_2__r.Name, 
                                    Finance_Competitor__r.Name, Machine_Competitor__r.Name, Account__r.CurrencyIsoCode, Customer_s_Industry_Competitor__r.Name,
                                    Primary_Dealer_Contact_1__r.Name, Primary_Dealer_Contact_1__r.Title, Primary_Dealer_Contact_1__r.Email, Primary_Dealer_Contact_1__r.Phone,
                                    Primary_Dealer_Contact_2__r.Name, Primary_Dealer_Contact_2__r.Title, Primary_Dealer_Contact_2__r.Email, Primary_Dealer_Contact_2__r.Phone,
                                    Primary_Dealer_Contact_3__r.Name, Primary_Dealer_Contact_3__r.Title, Primary_Dealer_Contact_3__r.Email, Primary_Dealer_Contact_3__r.Phone,
                                    Primary_Dealer_Contact_4__r.Name, Primary_Dealer_Contact_4__r.Title, Primary_Dealer_Contact_4__r.Email, Primary_Dealer_Contact_4__r.Phone,
                                    Key_Dealer_Contact_1__r.Name, Key_Dealer_Contact_1__r.Role__c, Key_Dealer_Contact_2__r.Name, Key_Dealer_Contact_2__r.Role__c, 
                                    Key_Dealer_Contact_3__r.Name, Key_Dealer_Contact_3__r.Role__c, Key_Dealer_Contact_4__r.Name, Key_Dealer_Contact_4__r.Role__c,
                                    Key_Dealer_Contact_1__r.MailingStreet, Key_Dealer_Contact_1__r.MailingCity, Key_Dealer_Contact_1__r.MailingState, Key_Dealer_Contact_1__r.MailingCountry, Key_Dealer_Contact_1__r.MailingPostalCode, 
                                    Key_Dealer_Contact_2__r.MailingStreet, Key_Dealer_Contact_2__r.MailingCity, Key_Dealer_Contact_2__r.MailingState, Key_Dealer_Contact_2__r.MailingCountry, Key_Dealer_Contact_2__r.MailingPostalCode,
                                    Key_Dealer_Contact_3__r.MailingStreet, Key_Dealer_Contact_3__r.MailingCity, Key_Dealer_Contact_3__r.MailingState, Key_Dealer_Contact_3__r.MailingCountry, Key_Dealer_Contact_3__r.MailingPostalCode,
                                    Key_Dealer_Contact_4__r.MailingStreet, Key_Dealer_Contact_4__r.MailingCity, Key_Dealer_Contact_4__r.MailingState, Key_Dealer_Contact_4__r.MailingCountry, Key_Dealer_Contact_4__r.MailingPostalCode,
                                    AE__r.Name, Dealer_Principal__r.Name, CreatedBy.Name, Competitor1__r.Name, Competitor2__r.Name,
                                    TP_Contact_1__r.Name, TP_Contact_1__r.Title,TP_Contact_1__r.Email,
                                    TP_Contact_2__r.Name, TP_Contact_2__r.Title,TP_Contact_2__r.Email,
                                    TP_Contact_3__r.Name, TP_Contact_3__r.Title,TP_Contact_3__r.Email,
                                    TP_Contact_4__r.Name, TP_Contact_4__r.Title,TP_Contact_4__r.Email,
                                    TP_Contact_5__r.Name, TP_Contact_5__r.Title,TP_Contact_5__r.Email
                                from Account_Mgmt__c where Id =: acctMgmt.Id];
                                
        
        names.accountName = temp.Account__r.Name;
        string AcctID = temp.Account__r.Id;
        names.accountAddress = ConverterUtil.toString(temp.Account__r.BillingStreet, temp.Account__r.BillingCity, temp.Account__r.BillingState, temp.Account__r.BillingCountry,temp.Account__r.BillingPostalCode);
        names.accountPhone = temp.Account__r.Dealer_Main_Phone__c;
        names.accountWebsite = temp.Account__r.Website__c;
        names.TM_Name = temp.Territory_Manager__r.Name;
        names.ExistingOpp1 = temp.AV_Existing_Opportunity_1__r.Name;
        names.ExistingOpp2 = temp.AV_Existing_Opportunity_2__r.Name;
        names.FinanceCompetitor = temp.Finance_Competitor__r.Name;
        names.MachineCompetitor = temp.Machine_Competitor__r.Name;
        names.IndustryCompetitor = temp.Customer_s_Industry_Competitor__r.Name;
        names.CurrencyISO = temp.Account__r.CurrencyIsoCode;
        names.RecordTypeName = temp.RecordType.Name;
        names.KeyDealerContact1 = temp.Key_Dealer_Contact_1__r.Name;
        names.KeyDealerRole1 = temp.Key_Dealer_Contact_1__r.Role__c;
        names.KeyDealerContact2 = temp.Key_Dealer_Contact_2__r.Name;
        names.KeyDealerRole2 = temp.Key_Dealer_Contact_2__r.Role__c;
        names.KeyDealerContact3 = temp.Key_Dealer_Contact_3__r.Name;
        names.KeyDealerRole3 = temp.Key_Dealer_Contact_3__r.Role__c;
        names.KeyDealerContact4 = temp.Key_Dealer_Contact_4__r.Name;
        names.KeyDealerRole4 = temp.Key_Dealer_Contact_4__r.Role__c;
        names.PrimaryDealerContact1 = temp.Primary_Dealer_Contact_1__r.Name;
        names.PrimaryDealerTitle1 = temp.Primary_Dealer_Contact_1__r.Title;
        names.PrimaryDealerEmail1 = temp.Primary_Dealer_Contact_1__r.Email;
        names.PrimaryDealerPhone1 = temp.Primary_Dealer_Contact_1__r.Phone;
        names.PrimaryDealerContact2 = temp.Primary_Dealer_Contact_2__r.Name;
        names.PrimaryDealerTitle2 = temp.Primary_Dealer_Contact_2__r.Title;
        names.PrimaryDealerEmail2 = temp.Primary_Dealer_Contact_2__r.Email;
        names.PrimaryDealerPhone2 = temp.Primary_Dealer_Contact_2__r.Phone;
        names.PrimaryDealerContact3 = temp.Primary_Dealer_Contact_3__r.Name;
        names.PrimaryDealerTitle3 = temp.Primary_Dealer_Contact_3__r.Title;
        names.PrimaryDealerEmail3 = temp.Primary_Dealer_Contact_3__r.Email;
        names.PrimaryDealerPhone3 = temp.Primary_Dealer_Contact_3__r.Phone;
        names.PrimaryDealerContact4 = temp.Primary_Dealer_Contact_4__r.Name;
        names.PrimaryDealerTitle4 = temp.Primary_Dealer_Contact_4__r.Title;
        names.PrimaryDealerEmail4 = temp.Primary_Dealer_Contact_4__r.Email;
        names.PrimaryDealerPhone4 = temp.Primary_Dealer_Contact_4__r.Phone;
        names.KeyDealerLocation1 = ConverterUtil.toString(temp.Key_Dealer_Contact_1__r.MailingStreet, temp.Key_Dealer_Contact_1__r.MailingCity, temp.Key_Dealer_Contact_1__r.MailingState, temp.Key_Dealer_Contact_1__r.MailingCountry, temp.Key_Dealer_Contact_1__r.MailingPostalCode);
        names.KeyDealerLocation2 = ConverterUtil.toString(temp.Key_Dealer_Contact_2__r.MailingStreet, temp.Key_Dealer_Contact_2__r.MailingCity, temp.Key_Dealer_Contact_2__r.MailingState, temp.Key_Dealer_Contact_2__r.MailingCountry, temp.Key_Dealer_Contact_2__r.MailingPostalCode);
        names.KeyDealerLocation3 = ConverterUtil.toString(temp.Key_Dealer_Contact_3__r.MailingStreet, temp.Key_Dealer_Contact_3__r.MailingCity, temp.Key_Dealer_Contact_3__r.MailingState, temp.Key_Dealer_Contact_3__r.MailingCountry, temp.Key_Dealer_Contact_3__r.MailingPostalCode);
        names.KeyDealerLocation4 = ConverterUtil.toString(temp.Key_Dealer_Contact_4__r.MailingStreet, temp.Key_Dealer_Contact_4__r.MailingCity, temp.Key_Dealer_Contact_4__r.MailingState, temp.Key_Dealer_Contact_4__r.MailingCountry, temp.Key_Dealer_Contact_4__r.MailingPostalCode);
        names.AE = temp.AE__r.Name;
        names.DealerPrincipal = temp.Dealer_Principal__r.Name;
        names.TPContactName1 = temp.TP_Contact_1__r.Name;
        names.TPContactTitle1 = temp.TP_Contact_1__r.Title;
        names.TPContactEmail1 = temp.TP_Contact_1__r.Email;
        names.TPContactName2 = temp.TP_Contact_2__r.Name;
        names.TPContactTitle2 = temp.TP_Contact_2__r.Title;
        names.TPContactEmail2 = temp.TP_Contact_2__r.Email;
        names.TPContactName3 = temp.TP_Contact_3__r.Name;
        names.TPContactTitle3 = temp.TP_Contact_3__r.Title;
        names.TPContactEmail3 = temp.TP_Contact_3__r.Email;
        names.TPContactName4 = temp.TP_Contact_4__r.Name;
        names.TPContactTitle4 = temp.TP_Contact_4__r.Title;
        names.TPContactEmail4 = temp.TP_Contact_4__r.Email;
        names.TPContactName5 = temp.TP_Contact_5__r.Name;
        names.TPContactTitle5 = temp.TP_Contact_5__r.Title;
        names.TPContactEmail5 = temp.TP_Contact_5__r.Email;
        names.CreatedBy = temp.CreatedBy.Name;
        names.Competitor1 = temp.Competitor1__r.Name;
        names.Competitor2 = temp.Competitor2__r.Name;
        return names;
    }
    
    public CPNames getCPNames (Call_Plan__c callplan)
    {
        CPNames names = new CPNames();
        Call_Plan__c temp = [select Account__r.Name, CP_Primary_Stakeholder_Participant__r.Name, CP_Primary_Stakeholder_Participant__r.Title
                                from Call_Plan__c where Id =: callplan.Id];
        names.accountName = temp.Account__r.Name;
        names.PSName = temp.CP_Primary_Stakeholder_Participant__r.Name + ' / ' + temp.CP_Primary_Stakeholder_Participant__r.Title;
        return names;
    }
    
    public list<Dealer_Strategy__c> getDealerStrategy(Account_Mgmt__c acctMgmt)
    {
        list<Dealer_Strategy__c> result = new list<Dealer_Strategy__c>();
        try{
            result = [select Id, TP_Comments__c, TP_Dealer_Metrics__c, TP_Dealer_Strategies__c, TP_Follow_Up_Action_Items__c, TP_FPD_Aligned_Initiatives__c,
                        TP_FPD_Owner__c, TP_Industry__c, TP_Segment__c, TP_Status__c
                        from Dealer_Strategy__c where Account_Management_Tool__c =: acctMgmt.Id order by Name];
        }
        catch (Exception e)
        {
            System.debug(e.getMessage());
        }
        return result;
    }
    
    public list<ProcessInstance> getReview(Account_Mgmt__c acctMgmt)
    {
        list<ProcessInstance> result = new list<ProcessInstance>();
        try{
            result = [select Id, status, lastactor.name FROM ProcessInstance where TargetObjectId =: acctMgmt.Id  order by createddate desc];
        }
        catch (Exception e)
        {
            System.debug(e.getMessage());
        }
        return result;
    }
    
    public void populateReview(ProcessInstance review, salesforcerequestdocumentAmt.ManagerReview requestVO)
    {
        requestVO.ReviewBy = review.LastActor.Name;
    }   
    
    public void populateDS(Dealer_Strategy__c DS, salesforcerequestdocumentAmt.DealerStrategy requestVO)
    { 
        requestVO.TPActionItem = DS.TP_Follow_Up_Action_Items__c;
        requestVO.TPDealStg = DS.TP_Dealer_Strategies__c;
        requestVO.TPSegment = DS.TP_Segment__c;
        requestVO.TPAI = DS.TP_FPD_Aligned_Initiatives__c;
        requestVO.TPIndustry = DS.TP_Industry__c;
        requestVO.TPMetrics = DS.TP_Dealer_Metrics__c;
        requestVO.TPStatus = DS.TP_Status__c;
        requestVO.TPOwner = DS.TP_FPD_Owner__c;
        requestVO.TPComments = DS.TP_Comments__c;
    }

    public void populateAMT(Account_Mgmt__c acctMgmt, salesforcerequestdocumentAmt.AMT requestVO)
    { 
        AMTNames names = getAMTNames (acctMgmt);
        requestVO.ActiveAssets = ConverterUtil.toString(acctMgmt.Active_Assets_formula__c);
        requestVO.AdditionalInformation = acctMgmt.RS_Additional_Information__c;
        requestVO.AdditionalInformation2 = acctMgmt.RS_Additional_Information2__c;
        requestVO.CurrentFPDCustomer = acctMgmt.Current_FPD_Customer__c;
        requestVO.NewFinanceOpportunity = acctMgmt.New_Finance_Opportunity__c;
        requestVO.NewEnterpriseOpportunity = acctMgmt.New_Enterprise_Opportunity__c;
        requestVO.TypeofBusinessDescription = acctMgmt.Type_of_Business_Description__c;
        requestVO.CurrentDollarOutstanding = ConverterUtil.toString(acctMgmt.Current_Dollars_Outstanding_formula__c);
        requestVO.CustIndustryCompetitorNotListed = acctMgmt.Cust_Industry_Competitor_Not_Listed__c;
        requestVO.CustomersIndustryCompetitor = names.IndustryCompetitor;
        requestVO.ExOpp1CloseDate = ConverterUtil.toString(acctMgmt.Ex_Opp1_Close_Date_formula__c, DEFAULT_DATE_FORMAT);
        requestVO.ExOpp2CloseDate = ConverterUtil.toString(acctMgmt.Ex_Opp2_Close_Date_formula__c, DEFAULT_DATE_FORMAT);
        requestVO.ExOpp1Owner = acctMgmt.Ex_Opp1_Owner_formula__c;
        requestVO.ExOpp2Owner = acctMgmt.Ex_Opp2_Owner_formula__c;
        requestVO.ExOppty1Rev = ConverterUtil.toString(acctMgmt.Ex_Oppty1_Rev_formula__c);
        requestVO.ExOppty2Rev = ConverterUtil.toString(acctMgmt.Ex_Oppty2_Rev_formula__c);
        requestVO.Status = acctMgmt.Status_new__c;
        requestVO.OurAbilityTo = acctMgmt.AV_Our_ability_to__c;
        requestVO.RevM1 = ConverterUtil.toString(acctMgmt.AV_Rev_M1__c);
        requestVO.RevM2 = ConverterUtil.toString(acctMgmt.AV_Rev_M2__c);
        requestVO.ForecastedGrowth = ConverterUtil.toString(acctMgmt.Forecasted_Growth__c);
        requestVO.MarketShare = ConverterUtil.toString(acctMgmt.Market_Share__c);
        requestVO.NewBusinessVolume = ConverterUtil.toString(acctMgmt.New_Business_Volume__c);
        requestVO.OutstandingAmount = ConverterUtil.toString(acctMgmt.Outstanding_Amount__c);
        requestVO.ROE = ConverterUtil.toString(acctMgmt.ROE__c);
        requestVO.FiscalYear = acctMgmt.RS_Fiscal_Year__c;
        requestVO.SatRating1 = acctMgmt.RS_Sat_Rating1__c;
        requestVO.SatRating2 = acctMgmt.RS_Sat_Rating2__c;
        requestVO.TimeinBusiness = ConverterUtil.toString(acctMgmt.Time_in_Business__c);        
        requestVO.Tobedelivered = acctMgmt.AV_To_be_delivered__c; 
        requestVO.ExistingOpportunity1 = names.ExistingOpp1; 
        requestVO.ExistingOpportunity2 = names.ExistingOpp2;
        requestVO.Competitor1Caller = acctMgmt.Competitor_1_Caller__c; 
        requestVO.Competitor2Caller = acctMgmt.Competitor_2_Caller__c;
        requestVO.FinanceCompetitor = names.FinanceCompetitor;   
        requestVO.MachineCompetitor = names.MachineCompetitor;      
        requestVO.CustomerIssues = acctMgmt.Customer_Issues__c;   
        requestVO.CustomerSatisfaction = acctMgmt.Customer_Satisfaction__c;   
        requestVO.OpenContracts = ConverterUtil.toString(acctMgmt.Open_Contracts_formula__c); 
        requestVO.PartnerContact1 = acctMgmt.Partner_Contact_1__c;         
        requestVO.PartnerContact2 = acctMgmt.Partner_Contact_2__c;         
        requestVO.PartnerContact3 = acctMgmt.Partner_Contact_3__c;   
        requestVO.PartnerContact4 = acctMgmt.Partner_Contact_4__c;   
        requestVO.Partner1 = acctMgmt.Partner1__c;           
        requestVO.Partner2 = acctMgmt.Partner2__c;   
        requestVO.Partner3 = acctMgmt.Partner3__c;     
        requestVO.Partner4 = acctMgmt.Partner4__c;         
        requestVO.PastAccomplishments = acctMgmt.Past_Accomplishments__c;           
        requestVO.PayHistory = acctMgmt.Pay_History__c;   
        requestVO.Projects = acctMgmt.Projects__c;     
        requestVO.KeyInitiatives = acctMgmt.RS_Key_Initiatives__c;
        requestVO.AsMeasuredBy = acctMgmt.AV_As_measured_by__c; 
        requestVO.CoreComp1 = acctMgmt.AV_CoreComp1__c;         
        requestVO.CoreComp2 = acctMgmt.AV_CoreComp2__c;         
        requestVO.CoreComp3 = acctMgmt.AV_CoreComp3__c;   
        requestVO.CoreComp4 = acctMgmt.AV_CoreComp4__c;   
        requestVO.CoreComp5 = acctMgmt.AV_CoreComp5__c;  
        requestVO.CoreComp6 = acctMgmt.AV_CoreComp6__c;  
        requestVO.LastRelationshipAction1 = acctMgmt.RS_Last_Relationship_Action1__c;   
        requestVO.LastRelationshipAction2 = acctMgmt.RS_Last_Relationship_Action2__c;     
        requestVO.MilestoneDescription1 = acctMgmt.RS_Milestone_Description1__c;         
        requestVO.MilestoneDescription2 = acctMgmt.RS_Milestone_Description2__c;           
        requestVO.MilestoneDescription3 = acctMgmt.RS_Milestone_Description3__c;
        requestVO.MilestoneOwner1 = acctMgmt.RS_Milestone_Owner1__c;
        requestVO.MilestoneOwner2 = acctMgmt.RS_Milestone_Owner2__c;
        requestVO.MilestoneOwner3 = acctMgmt.RS_Milestone_Owner3__c;
        requestVO.NameTitle1 = acctMgmt.RS_Name_Title1__c;   
        requestVO.NameTitle2 = acctMgmt.RS_Name_Title2__c;     
        requestVO.PrimaryCoverage1 = acctMgmt.RS_Primary_Coverage1__c;         
        requestVO.PrimaryCoverage2 = acctMgmt.RS_Primary_Coverage2__c;           
        requestVO.SecondaryCoverage1 = acctMgmt.RS_Secondary_Coverage1__c;   
        requestVO.SecondaryCoverage2 = acctMgmt.RS_Secondary_Coverage2__c;     
        requestVO.ValueProp1 = acctMgmt.RS_Value_Prop1__c;     
        requestVO.ValueProp2 = acctMgmt.RS_Value_Prop2__c;   
        requestVO.FinanceCompetitorStrength = acctMgmt.Finance_Competitor_Strength__c;     
        requestVO.MachineCompetitorStrength = acctMgmt.Machine_Competitor_Strength__c;       
        requestVO.TypeofBusiness = acctMgmt.Type_of_Business_formula__c;
        requestVO.FinanceCompetitorWeakness = acctMgmt.Finance_Competitor_Weakness__c;     
        requestVO.MachineCompetitorWeakness = acctMgmt.Machine_Competitor_Weakness__c;      
        requestVO.Account = names.accountName;
        requestVO.AnnualProfits = ConverterUtil.toString(acctMgmt.Annual_Profits__c);
        requestVO.AnnualSales = ConverterUtil.toString(acctMgmt.Annual_Sales__c);
        requestVO.BestNextAction1 = acctMgmt.RS_Best_Next_Action1__c;
        requestVO.BestNextAction2 = acctMgmt.RS_Best_Next_Action2__c;
        requestVO.BestNextActionBNA1 = acctMgmt.RS_Best_Next_Action_BNA1__c;
        requestVO.BestNextActionBNA3 = acctMgmt.RS_Best_Next_Action_BNA3__c;
        requestVO.BestNextActionBNA5 = acctMgmt.RS_Best_Next_Action_BNA5__c;
        requestVO.BNAOwner1 = acctMgmt.RS_BNA_Owner1__c;
        requestVO.BNAOwner3 = acctMgmt.RS_BNA_Owner3__c;
        requestVO.BNAOwner5 = acctMgmt.RS_BNA_Owner5__c; 
        requestVO.CSF1 = acctMgmt.AV_CSF1__c;
        requestVO.CSF2 = acctMgmt.AV_CSF2__c;
        requestVO.CSF3 = acctMgmt.AV_CSF3__c;
        requestVO.CSF4 = acctMgmt.AV_CSF4__c;
        requestVO.CSF5 = acctMgmt.AV_CSF5__c;
        requestVO.CSF6 = acctMgmt.AV_CSF6__c;
        requestVO.AV_CurrentState = acctMgmt.AV_Current_State__c;
        requestVO.RS_CurrentState = acctMgmt.RS_Current_State__c;
        requestVO.AV_FutureState = acctMgmt.AV_Future_State__c;
        requestVO.RS_FutureState = acctMgmt.RS_Future_State__c;
        requestVO.KeyCompetitor1 = acctMgmt.AV_Key_Competitor1__c;
        requestVO.KeyCompetitor2 = acctMgmt.AV_Key_Competitor2__c;
        requestVO.KeyCompetitor3 = acctMgmt.AV_Key_Competitor3__c;
        requestVO.KeyCompetitor4 = acctMgmt.AV_Key_Competitor4__c;
        requestVO.KeyCompetitor5 = acctMgmt.AV_Key_Competitor5__c;
        requestVO.OpportunityOwner1 = acctMgmt.AV_Opportunity_Owner1__c;
        requestVO.OpportunityOwner2 = acctMgmt.AV_Opportunity_Owner2__c;
        requestVO.HelptoAccomplish = acctMgmt.AV_Help_to_Accomplish__c;
        requestVO.Role1 = acctMgmt.RS_Role1__c;
        requestVO.Role2 = acctMgmt.RS_Role2__c;      
        requestVO.TerritoryManager = names.TM_Name;
        requestVO.ExtraordinaryCustomerGoal = acctMgmt.Extraordinary_Customer_Goal__c;            
        requestVO.DueDate1 = ConverterUtil.toString(acctMgmt.RS_Due_Date1__c, DEFAULT_DATE_FORMAT);
        requestVO.DueDate2 = ConverterUtil.toString(acctMgmt.RS_Due_Date2__c, DEFAULT_DATE_FORMAT);
        requestVO.DueDate3 = ConverterUtil.toString(acctMgmt.RS_Due_Date3__c, DEFAULT_DATE_FORMAT);
        requestVO.DueDate5 = ConverterUtil.toString(acctMgmt.RS_Due_Date5__c, DEFAULT_DATE_FORMAT);
        requestVO.DueDate7 = ConverterUtil.toString(acctMgmt.RS_Due_Date7__c, DEFAULT_DATE_FORMAT);    
        requestVO.CloseDate1 = ConverterUtil.toString(acctMgmt.AV_Close_Date1__c, DEFAULT_DATE_FORMAT);
        requestVO.CloseDate2 = ConverterUtil.toString(acctMgmt.AV_Close_Date2__c, DEFAULT_DATE_FORMAT);      
        requestVO.APUpdated = ConverterUtil.toString(acctMgmt.AP_Updated__c, DEFAULT_DATE_FORMAT);
        requestVO.AV_CurrentStateAsOf = ConverterUtil.toString(acctMgmt.AV_Current_State_as_of__c, DEFAULT_DATE_FORMAT);
        requestVO.RS_CurrentStateAsOf = ConverterUtil.toString(acctMgmt.RS_Current_State_as_of__c, DEFAULT_DATE_FORMAT);
        requestVO.AV_FutureStateAsOf = ConverterUtil.toString(acctMgmt.Future_State_as_of__c, DEFAULT_DATE_FORMAT);
        requestVO.RS_FutureStateAsOf = ConverterUtil.toString(acctMgmt.RS_Future_State_as_of__c, DEFAULT_DATE_FORMAT);
        requestVO.LastFinancialStatement = ConverterUtil.toString(acctMgmt.Last_Financial_Statement__c, DEFAULT_DATE_FORMAT);
        requestVO.NextUpdate = ConverterUtil.toString(acctMgmt.Next_Update__c, DEFAULT_DATE_FORMAT);
        requestVO.TargetDate1 = ConverterUtil.toString(acctMgmt.RS_Target_Date1__c, DEFAULT_DATE_FORMAT);        
        requestVO.TargetDate2 = ConverterUtil.toString(acctMgmt.RS_Target_Date2__c, DEFAULT_DATE_FORMAT);
        requestVO.TargetDate3 = ConverterUtil.toString(acctMgmt.RS_Target_Date3__c, DEFAULT_DATE_FORMAT);
        requestVO.CurrencyISO = names.CurrencyISO;
        requestVO.FinanceCompetitorNotListed = acctMgmt.Finance_Competitor_Not_Listed__c;
        requestVO.MachineCompetitorNotListed = acctMgmt.Machine_Competitor_Not_Listed__c;
        requestVO.RecordType = names.RecordTypeName;
        requestVO.IndustryCompetitorStrength = acctMgmt.Industry_Competitor_Strength__c;
        requestVO.IndustryCompetitorWeakness = acctMgmt.Industry_Competitor_Weakness__c;
        requestVO.DocumentLanguage = acctMgmt.Document_Language__c;
        requestVO.AE = names.AE;
        requestVO.PrimaryDealerContact1 = names.PrimaryDealerContact1;
        requestVO.PrimaryDealerEmail1 = names.PrimaryDealerEmail1;
        requestVO.PrimaryDealerPhone1 = names.PrimaryDealerPhone1;
        requestVO.PrimaryDealerTitle1 = names.PrimaryDealerTitle1;
        requestVO.PrimaryDealerContact2 = names.PrimaryDealerContact2;
        requestVO.PrimaryDealerEmail2 = names.PrimaryDealerEmail2;
        requestVO.PrimaryDealerPhone2 = names.PrimaryDealerPhone2;
        requestVO.PrimaryDealerTitle2 = names.PrimaryDealerTitle2;
        requestVO.PrimaryDealerContact3 = names.PrimaryDealerContact3;
        requestVO.PrimaryDealerEmail3 = names.PrimaryDealerEmail3;
        requestVO.PrimaryDealerPhone3 = names.PrimaryDealerPhone3;
        requestVO.PrimaryDealerTitle3 = names.PrimaryDealerTitle3;
        requestVO.PrimaryDealerContact4 = names.PrimaryDealerContact4;
        requestVO.PrimaryDealerEmail4 = names.PrimaryDealerEmail4;
        requestVO.PrimaryDealerPhone4 = names.PrimaryDealerPhone4;
        requestVO.PrimaryDealerTitle4 = names.PrimaryDealerTitle4;
        requestVO.KeyDealerContact1 = names.KeyDealerContact1;
        requestVO.KeyDealerLocation1 = names.KeyDealerLocation1;
        requestVO.KeyDealerRole1 = names.KeyDealerRole1;
        requestVO.KeyDealerContact2 = names.KeyDealerContact2;
        requestVO.KeyDealerLocation2 = names.KeyDealerLocation2;
        requestVO.KeyDealerRole2 = names.KeyDealerRole2;
        requestVO.KeyDealerContact3 = names.KeyDealerContact3;
        requestVO.KeyDealerLocation3 = names.KeyDealerLocation3;
        requestVO.KeyDealerRole3 = names.KeyDealerRole3;
        requestVO.KeyDealerContact4 = names.KeyDealerContact4;
        requestVO.KeyDealerLocation4 = names.KeyDealerLocation4;
        requestVO.KeyDealerRole4 = names.KeyDealerRole4;
        requestVO.Branches = ConverterUtil.toString(acctMgmt.Branches__c);
        requestVO.DealerPrincipal = names.DealerPrincipal;
        requestVO.AccountAddress = names.accountAddress;
        requestVO.AccountPhone = names.accountPhone;
        requestVO.AccountWebsite = names.accountWebsite;
        requestVO.STU = ConverterUtil.toString(acctMgmt.STU_Formula__c);
        requestVO.GPW = ConverterUtil.toString(acctMgmt.GPW__c);
        requestVO.PODD = ConverterUtil.toString(acctMgmt.PODD__c);
        requestVO.PINS = ConverterUtil.toString(acctMgmt.PINS__c);
        requestVO.POPS = ConverterUtil.toString(acctMgmt.POPS__c);
        requestVO.DealerGoal = acctMgmt.Dealer_s_Strategic_Goals__c;
        requestVO.DealerStatus = acctMgmt.Dealer_s_Status_with_CFIS__c;
        requestVO.DealerSatisfaction = acctMgmt.Current_Dealer_Satisfaction_with_Product__c;
        requestVO.BiggestChallenges = acctMgmt.Biggest_Challenges__c;
        requestVO.BiggestOpportunity = acctMgmt.Biggest_Opportunities__c;
        requestVO.ProgramGPW = ConverterUtil.toString(acctMgmt.Program_GPW__c);
        requestVO.LossRatio = ConverterUtil.toString(acctMgmt.Loss_Ratio__c);
        requestVO.PastPODD = ConverterUtil.toString(acctMgmt.Prior_Year_PODD__c);
        requestVO.TPOwnerHistory = acctMgmt.TP_OwnerShip_History__c;
        requestVO.TPEstYr = acctMgmt.TP_Year_of_Establishment__c;
        requestVO.TPNewBranch = ConverterUtil.toString(acctMgmt.TP_New_Branches_Openings_this_Year__c);
        requestVO.TPIndustry1 = acctMgmt.TP_Ind_1__c;
        requestVO.TPSalesPercent1 = ConverterUtil.toString(acctMgmt.TP_Sales_Percent_1__c);
        requestVO.TPCompetitor11 = acctMgmt.TP_Ind_1_Comp_1__c;
        requestVO.TPCompetitor12 = acctMgmt.TP_Ind_1_Comp_2__c;
        requestVO.TPCompetitor13 = acctMgmt.TP_Ind_1_Comp_3__c;
        requestVO.TPIndustry2 = acctMgmt.TP_Ind_2__c;
        requestVO.TPSalesPercent2 = ConverterUtil.toString(acctMgmt.TP_Sales_Percent_2__c);
        requestVO.TPCompetitor21 = acctMgmt.TP_Ind_2_Comp_1__c;
        requestVO.TPCompetitor22 = acctMgmt.TP_Ind_2_Comp_2__c;
        requestVO.TPCompetitor23 = acctMgmt.TP_Ind_2_Comp_3__c;
        requestVO.TPIndustry3 = acctMgmt.TP_Ind_3__c;
        requestVO.TPSalesPercent3 = ConverterUtil.toString(acctMgmt.TP_Sales_Percent_3__c);
        requestVO.TPCompetitor31 = acctMgmt.TP_Ind_3_Comp_1__c;
        requestVO.TPCompetitor32 = acctMgmt.TP_Ind_3_Comp_2__c;
        requestVO.TPCompetitor33 = acctMgmt.TP_Ind_3_Comp_3__c;
        requestVO.TPIndustry4 = acctMgmt.TP_Ind_4__c;
        requestVO.TPSalesPercent4 = ConverterUtil.toString(acctMgmt.TP_Sales_Percent_4__c);
        requestVO.TPCompetitor41 = acctMgmt.TP_Ind_4_Comp_1__c;
        requestVO.TPCompetitor42 = acctMgmt.TP_Ind_4_Comp_2__c;
        requestVO.TPCompetitor43 = acctMgmt.TP_Ind_4_Comp_3__c;
        requestVO.TPIndustry5 = acctMgmt.TP_Ind_5__c;
        requestVO.TPSalesPercent5 = ConverterUtil.toString(acctMgmt.TP_Sales_Percent_5__c);
        requestVO.TPCompetitor51 = acctMgmt.TP_Ind_5_Comp_1__c;
        requestVO.TPCompetitor52 = acctMgmt.TP_Ind_5_Comp_2__c;
        requestVO.TPCompetitor53 = acctMgmt.TP_Ind_5_Comp_3__c;
        requestVO.TPDivision1 = acctMgmt.TP_Division_1__c;
        requestVO.TPDivision2 = acctMgmt.TP_Division_2__c;
        requestVO.TPDivision3 = acctMgmt.TP_Division_3__c;
        requestVO.TPDivision4 = acctMgmt.TP_Division_4__c;
        requestVO.TPDivision5 = acctMgmt.TP_Division_5__c;
        requestVO.TPSalesRep1 = ConverterUtil.toString(acctMgmt.TP_Num_Sales_Reps_1__c);
        requestVO.TPSalesRep2 = ConverterUtil.toString(acctMgmt.TP_Num_Sales_Reps_2__c);
        requestVO.TPSalesRep3 = ConverterUtil.toString(acctMgmt.TP_Num_Sales_Reps_3__c);
        requestVO.TPSalesRep4 = ConverterUtil.toString(acctMgmt.TP_Num_Sales_Reps_4__c);
        requestVO.TPSalesRep5 = ConverterUtil.toString(acctMgmt.TP_Num_Sales_Reps_5__c);
        requestVO.TPTopCustomer1 = acctMgmt.TP_Top_Customer_1__c;
        requestVO.TPTopCustomer2 = acctMgmt.TP_Top_Customer_2__c;
        requestVO.TPTopCustomer3 = acctMgmt.TP_Top_Customer_3__c;
        requestVO.TPTopCustomer4 = acctMgmt.TP_Top_Customer_4__c;
        requestVO.TPTopCustomer5 = acctMgmt.TP_Top_Customer_5__c;
        requestVO.TPStrategic1 = ConverterUtil.toString(acctMgmt.TP_Strategic_1__c);
        requestVO.TPStrategic2 = ConverterUtil.toString(acctMgmt.TP_Strategic_2__c);
        requestVO.TPStrategic3 = ConverterUtil.toString(acctMgmt.TP_Strategic_3__c);
        requestVO.TPStrategic4 = ConverterUtil.toString(acctMgmt.TP_Strategic_4__c);
        requestVO.TPStrategic5 = ConverterUtil.toString(acctMgmt.TP_Strategic_5__c);
        requestVO.TPConquest1 = acctMgmt.TP_Conquest_Prospect_Account_1__c;
        requestVO.TPConquest2 = acctMgmt.TP_Conquest_Prospect_Account_2__c;
        requestVO.TPConquest3 = acctMgmt.TP_Conquest_Prospect_Account_3__c;
        requestVO.TPConquest4 = acctMgmt.TP_Conquest_Prospect_Account_4__c;
        requestVO.TPConquest5 = acctMgmt.TP_Conquest_Prospect_Account_5__c;
        requestVO.TPContactName1 = names.TPContactName1;
        requestVO.TPContactEmail1 = names.TPContactEmail1;
        requestVO.TPContactTitle1 = names.TPContactTitle1;
        requestVO.TPContactName2 = names.TPContactName2;
        requestVO.TPContactEmail2 = names.TPContactEmail2;
        requestVO.TPContactTitle2 = names.TPContactTitle2;
        requestVO.TPContactName3 = names.TPContactName3;
        requestVO.TPContactEmail3 = names.TPContactEmail3;
        requestVO.TPContactTitle3 = names.TPContactTitle3;
        requestVO.TPContactName4 = names.TPContactName4;
        requestVO.TPContactEmail4 = names.TPContactEmail4;
        requestVO.TPContactTitle4 = names.TPContactTitle4;
        requestVO.TPContactName5 = names.TPContactName5;
        requestVO.TPContactEmail5 = names.TPContactEmail5;
        requestVO.TPContactTitle5 = names.TPContactTitle5;
        requestVO.TPWho1 = acctMgmt.TP_Who_To_Contact_Them_1__c;
        requestVO.TPWho2 = acctMgmt.TP_Who_To_Contact_Them_2__c;
        requestVO.TPWho3 = acctMgmt.TP_Who_To_Contact_Them_3__c;
        requestVO.TPWho4 = acctMgmt.TP_Who_To_Contact_Them_4__c;
        requestVO.TPWho5 = acctMgmt.TP_Who_To_Contact_Them_5__c;
        requestVO.TPPreYear = acctMgmt.TP_Prev_Year_Year__c;
        requestVO.TPPrePINS = ConverterUtil.toString(acctMgmt.TP_Prev_Year_PINS__c);
        requestVO.TPPrePOPS = ConverterUtil.toString(acctMgmt.TP_Prev_Year_POPS__c);
        requestVO.TPPrePODD = ConverterUtil.toString(acctMgmt.TP_Prev_Year_PODD__c);
        requestVO.TPPreInsPODD = ConverterUtil.toString(acctMgmt.TP_Prev_Year_Ins_PODD__c);
        requestVO.TPPreMNBV = ConverterUtil.toString(acctMgmt.TP_Prev_Year_Mining_NBV__c);
        requestVO.TPPrePNBV = ConverterUtil.toString(acctMgmt.TP_Prev_Year_Power_NBV__c);
        requestVO.TPBPYear = acctMgmt.TP_BP_Year__c;
        requestVO.TPBPPINS = ConverterUtil.toString(acctMgmt.TP_BP_PINS__c);
        requestVO.TPBPPOPS = ConverterUtil.toString(acctMgmt.TP_BP_POPS__c);
        requestVO.TPBPPODD = ConverterUtil.toString(acctMgmt.TP_BP_PODD__c);
        requestVO.TPBPInsPODD = ConverterUtil.toString(acctMgmt.TP_BP_Ins_PODD__c);
        requestVO.TPBPMNBV = ConverterUtil.toString(acctMgmt.TP_BP_Mining_NBV__c);
        requestVO.TPBPPNBV =ConverterUtil.toString( acctMgmt.TP_BP_Power_NBV__c);
        requestVO.TPYTDInsPODD = ConverterUtil.toString(acctMgmt.TP_YTD_Ins_PODD__c);
        requestVO.TPYTDMNBV = ConverterUtil.toString(acctMgmt.TP_YTD_Mining_NBV__c);
        requestVO.TPYTDPINS = ConverterUtil.toString(acctMgmt.TP_YTD_PINS__c);
        requestVO.TPYTDPNBV = ConverterUtil.toString(acctMgmt.TP_YTD_Power_NBV__c);
        requestVO.TPYTDPODD = ConverterUtil.toString(acctMgmt.TP_YTD_PODD__c);
        requestVO.TPYTDPOPS = ConverterUtil.toString(acctMgmt.TP_YTD_POPS__c);
        requestVO.TPYTDYear = acctMgmt.TP_YTD_Year__c;
        requestVO.TPY1InsPODD = ConverterUtil.toString(acctMgmt.TP_Year_1_Ins_PODD__c);
        requestVO.TPY1MNBV = ConverterUtil.toString(acctMgmt.TP_Year_1_Mining_NBV__c);
        requestVO.TPY1PINS = ConverterUtil.toString(acctMgmt.TP_Year_1_PINS__c);
        requestVO.TPY1PNBV = ConverterUtil.toString(acctMgmt.TP_Year_1_Power_NBV__c);
        requestVO.TPY1PODD = ConverterUtil.toString(acctMgmt.TP_Year_1_PODD__c);
        requestVO.TPY1POPS = ConverterUtil.toString(acctMgmt.TP_Year_1_POPS__c);
        requestVO.TPY1Year = acctMgmt.TP_Year_1_Year__c;
        requestVO.TPY2InsPODD = ConverterUtil.toString(acctMgmt.TP_Year_2_Ins_PODD__c);
        requestVO.TPY2MNBV = ConverterUtil.toString(acctMgmt.TP_Year_2_Mining_NBV__c);
        requestVO.TPY2PINS = ConverterUtil.toString(acctMgmt.TP_Year_2_PINS__c);
        requestVO.TPY2PNBV = ConverterUtil.toString(acctMgmt.TP_Year_2_Power_NBV__c);
        requestVO.TPY2PODD = ConverterUtil.toString(acctMgmt.TP_Year_2_PODD__c);
        requestVO.TPY2POPS = ConverterUtil.toString(acctMgmt.TP_Year_2_POPS__c);
        requestVO.TPY2Year = acctMgmt.TP_Year_2_Year__c;
        requestVO.TPY3InsPODD = ConverterUtil.toString(acctMgmt.TP_Year_3_Ins_PODD__c);
        requestVO.TPY3MNBV = ConverterUtil.toString(acctMgmt.TP_Year_3_Mining_NBV__c);
        requestVO.TPY3PINS = ConverterUtil.toString(acctMgmt.TP_Year_3_PINS__c);
        requestVO.TPY3PNBV = ConverterUtil.toString(acctMgmt.TP_Year_3_Power_NBV__c);
        requestVO.TPY3PODD = ConverterUtil.toString(acctMgmt.TP_Year_3_PODD__c);
        requestVO.TPY3POPS = ConverterUtil.toString(acctMgmt.TP_Year_3_POPS__c);
        requestVO.TPY3Year = acctMgmt.TP_Year_3_Year__c;
        requestVO.TPRevQ = acctMgmt.TP_Review_Quarter__c;
        requestVO.TPRevY = acctMgmt.TP_Review_Year__c;
        requestVO.TPAtt = acctMgmt.TP_Attendees__c;
        requestVO.CreatedBy = names.CreatedBy;
        requestVO.Competitor1 = names.Competitor1;
        requestVO.Strenght1 = acctMgmt.Strength1__c;
        requestVO.Weakness1 = acctMgmt.Weakness1__c;
        requestVO.Competitor2 = names.Competitor2;
        requestVO.Strenght2 = acctMgmt.Strength2__c;
        requestVO.Weakness2 = acctMgmt.Weakness2__c;
        requestVO.AVOpp1 = acctMgmt.AV_Opportunity_Name1__c;
        requestVO.AVGPWM1 = ConverterUtil.toString(acctMgmt.AV_GPW_M1__c);
        requestVO.AVOpp2 = acctMgmt.AV_Opportunity_Name2__c;
        requestVO.AVGPWM2 = ConverterUtil.toString(acctMgmt.AV_GPW_M2__c);
        requestVO.AVOpp3 = acctMgmt.AV_Opportunity_Name3__c;
        requestVO.AVGPWM3 = ConverterUtil.toString(acctMgmt.AV_GPW_M3__c);
        requestVO.CloseDate3 = ConverterUtil.toString(acctMgmt.AV_Close_Date3__c,DEFAULT_DATE_FORMAT);
        requestVO.OpportunityOwner3 = acctMgmt.AV_Opportunity_Owner3__c;
        requestVO.AccountPhone = names.accountPhone;
        requestVO.AccountWebsite = names.accountWebsite;
        requestVO.AVPODD1 = ConverterUtil.toString(acctMgmt.AV_PODD1__c);
        requestVO.AVPODD2 = ConverterUtil.toString(acctMgmt.AV_PODD2__c);
        requestVO.AVPODD3 = ConverterUtil.toString(acctMgmt.AV_PODD3__c);
        requestVO.PlanYear = acctMgmt.Account_Plan_Year__c;
        requestVO.Background = acctMgmt.Background__c;
        requestVO.CurrentYearCustomerGoals = acctMgmt.Current_Year_Customer_Goals__c;
        requestVO.FutureCustomerGoals = acctMgmt.Future_Customer_Goals__c;
        requestVO.CatFinancialRelationship = acctMgmt.Cat_Financial_Relationship__c;
        requestVO.CurrentNBV = ConverterUtil.toString(acctMgmt.Curr_Year_New_Business_Volume__c);
        requestVO.CurrentAftermarketNBV = ConverterUtil.toString(acctMgmt.Curr_Year_AFTMKT_NBV__c);
        requestVO.NBVTarget = ConverterUtil.toString(acctMgmt.Total_New_Business_Volume_Target__c);
        requestVO.NBVPerfVTarget = ConverterUtil.toString(acctMgmt.Total_NBV_Performance_v_Target__c);
        requestVO.NBVChange = ConverterUtil.toString(acctMgmt.Total_NBV_Year_on_Year_Change__c);
        requestVO.PreviousNBV = ConverterUtil.toString(acctMgmt.Prev_Year_New_Business_Volume__c);
        requestVO.PreviousAftermarketNBV = ConverterUtil.toString(acctMgmt.Prev_Year_AFTMKT_NBV__c);
        requestVO.AftermarketPerfVTarget = ConverterUtil.toString(acctMgmt.Aftermarket_performance_v_target__c);
        requestVO.AftermarketNBVTarget = ConverterUtil.toString(acctMgmt.Aftermarket_NBV_Target__c);
        requestVO.AftermarketNBVChange = ConverterUtil.toString(acctMgmt.Aftermarket_NBV_Year_on_Year_Change__c);


        requestVO.DealerStrategy = new list<salesforcerequestdocumentAmt.DealerStrategy>();
        requestVO.ManagerReview = new list<salesforcerequestdocumentAmt.ManagerReview>();
        
        list<Dealer_Strategy__c> allDS = this.getDealerStrategy(acctMgmt);
        list<ProcessInstance> allReview = this.getReview(acctMgmt);
        
        for (Dealer_Strategy__c d: allDS)
        {
            salesforcerequestdocumentAmt.DealerStrategy dVO = new salesforcerequestdocumentAmt.DealerStrategy();
            this.populateDS(d, dVO);
            requestVO.DealerStrategy.add(dVO);
        }
        
        for (ProcessInstance a: allReview)
        {
            salesforcerequestdocumentAmt.ManagerReview aVO = new salesforcerequestdocumentAmt.ManagerReview();
            this.populateReview(a, aVO);
            requestVO.ManagerReview.add(aVO);
        }
            
    }
    

    public void populateCallPlan(Call_Plan__c callplan, salesforcerequestdocumentSalesforcecall.SFCallPlanRequest requestVO)
    {
        CPNames names = getCPNames (callplan);
        requestVO.AccountName = names.accountName;
        requestVO.CallPurp = callplan.CP_Call_Purpose__c;
        requestVO.PrimStake = names.PSName;
        requestVO.Phone = callplan.CP_Phone_Number__c;
        requestVO.AddStake = callplan.CP_Additional_Stakeholder_Participant__c;
        requestVO.CatTeam = callplan.CP_Cat_Team_Participants__c;
        requestVO.MeetDate = ConverterUtil.toString(callplan.CP_Meeting_Date_Time__c, DEFAULT_DATE_FORMAT);
        requestVO.MeetTime = ConverterUtil.toString(callplan.CP_Meeting_Date_Time__c, DEFAULT_TIME_FORMAT);
        requestVO.MeetLoca = callplan.CP_Meeting_Location__c;
        requestVO.Open1 = callplan.CP_Opening1__c;
        requestVO.Open2 = callplan.CP_Opening2__c;
        requestVO.Open3 = callplan.CP_Opening3__c;
        requestVO.ValueDel1 = callplan.CP_Value_Deliverable1__c;
        requestVO.ValueDel2 = callplan.CP_Value_Deliverable2__c;
        requestVO.ValueDel3 = callplan.CP_Value_Deliverable3__c;
        requestVO.ValueDel4 = callplan.CP_Value_Deliverable4__c;
        requestVO.ValueDel5 = callplan.CP_Value_Deliverable5__c;
        requestVO.PrimObj1 = callplan.CP_Primary_Objective1__c;
        requestVO.PrimObj2 = callplan.CP_Primary_Objective2__c;
        requestVO.PrimObj3 = callplan.CP_Primary_Objective3__c;
        requestVO.PrimObj4 = callplan.CP_Primary_Objective4__c;
        requestVO.PrimObj5 = callplan.CP_Primary_Objective5__c;
        requestVO.GoodQues1 = callplan.CP_Good_Question1__c;
        requestVO.GoodQues2 = callplan.CP_Good_Question2__c;
        requestVO.GoodQues3 = callplan.CP_Good_Question3__c;
        requestVO.GoodQues4 = callplan.CP_Good_Question4__c;
        requestVO.BckObj1 = callplan.CP_Backup_Objective1__c;
        requestVO.BckObj2 = callplan.CP_Backup_Objective2__c;
        requestVO.BckObj3 = callplan.CP_Backup_Objective3__c;
        requestVO.BckObj4 = callplan.CP_Backup_Objective4__c;
        requestVO.NotesProm = callplan.CP_Notes_Promises__c;
    }
}