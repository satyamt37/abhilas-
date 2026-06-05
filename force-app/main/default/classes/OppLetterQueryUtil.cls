public without sharing class OppLetterQueryUtil {
 
    public static String DEFAULT_DATE_FORMAT = 'MM/dd/yyyy';
    public static final List<String> totalOwner = new List<String>{
        'Owner1','Owner2','Owner3','Owner4'
    };
    public static String CAT_TCS = 'Cat TCS';
    //public SFWSSFrequestOppletter.OpportunityLetterRequestType getXMLRequest(string selectedLetterType, id Oppid,id Qtid, List<QuoteLineItem> QItemswraper,LetterReference refClass, Opportunity_Letter__c OpportunityLetter)
    private LetterReference LetterRefClass =  new LetterReference();
	public SFWSSFrequestOppletter.OpportunityLetterRequestType populateToClass(string selectedLetterType, id Oppid,id Qtid, List<QuoteLineItem> QIList,SObject refClass, Opportunity_Letter__c OpportunityLetter){
		return populateToClass(selectedLetterType, Oppid, Qtid, QIList, new LetterReference(refClass), OpportunityLetter);
	}
    public SFWSSFrequestOppletter.OpportunityLetterRequestType populateToClass(string selectedLetterType, id Oppid,id Qtid, List<QuoteLineItem> QIList,LetterReference refClass, Opportunity_Letter__c OpportunityLetter)
        {
            SFWSSFrequestOppletter.OpportunityLetterRequestType requestdata = new SFWSSFrequestOppletter.OpportunityLetterRequestType();
            //requestdata.Quote Qts = new requestdata.quote 
            LetterRefClass = refclass;
            requestdata.Letter = PopulateLetterdata(refClass);
            //system.debug('Opp id = ' + Oppid);
            Opportunity opp = QueryOppData (Oppid);
            requestdata.Opportunity = populateOpportunityinfo(opp); 
            if(selectedLetterType.contains('OCA')){
                Online_Credit_Application__c oca = QueryOCAData(OppId);            
                string parentType = 'Online_Credit_Application__c';
                list<string> parentId = new list<string>();
                parentId.add(oca.Id);
                requestdata.OCA = new SFWSSFrequestOppletter.OCA();
                requestdata.OCA.PrimaryApplicant = new SFWSSFrequestOppletter.PrimaryApplicant();
                Online_Credit_Application_Owner__c primeOwner = new Online_Credit_Application_Owner__c();
                if (oca.Are_you_oca_owner__c == true || (oca.Mexico_Business_type__c == true)){
                    primeOwner = getPrimeOwner(oca.Id);
                  //  if(oca.Mexico_Business_type__c == true && oca.Are_you_oca_owner__c == true){
                    if((oca.Mexico_Business_type__c == true && oca.Are_you_oca_owner__c == true)||(oca.Mexico_Business_type__c == false && oca.Are_you_oca_owner__c == true)){
                    parentType = 'OCA_Related_Party__c';
                    parentId.clear();
                  
                    parentId.add(primeOwner.Id);
                    }  
                }
                //system.debug('@@@parentId is' + parentId);
                  //  system.debug('@@@parentType is' + parentType);
                Map<Id, Signed_Agreement__c> sagMap = getTerms (parentId, parentType);
                //system.debug('sagMap = ' + sagMap);
                Signed_Agreement__c sag = new Signed_Agreement__c();
                requestdata.OCA = populateOCAinfo (oca);            
                if (oca.Are_you_oca_owner__c == true || oca.Mexico_Business_type__c == true){
                    requestdata.OCA.PrimaryApplicant = populatePrimeApplicantFromOwner(primeOwner,oca);
                    if(oca.Mexico_Business_type__c == true && oca.Are_you_oca_owner__c == false){
                        sag = sagMap.get(oca.Id);
                    }else{
                    sag = sagMap.get(primeOwner.Id);
                  }
                }else{
                     
                    requestdata.OCA.PrimaryApplicant = populatePrimeApplicantFromContact(oca.Business_Contact__r);
                    sag = sagMap.get(oca.Id);
                }
    
                //System.debug('MyObject' + sag);
    
                if (sag != null){
                    requestdata.OCA.CatTermId = sag.Dealer_Agreement__c;
                    requestdata.OCA.SignDate = string.valueof(sag.CreatedDate);
                    requestdata.OCA.SignedName = sag.Signed_Name__c;
                }
                list<Online_Credit_Application_Owner__c> coAppList = getCoAppList(oca.Id);
                if (coAppList.size()>0){
                    list<string> coAppIds = new list<string>();
                    for (Online_Credit_Application_Owner__c o: coAppList){
                        coAppIds.add(o.Id);
                    }
                    Map<Id, Signed_Agreement__c> coAppSagMap = getTerms (coAppIds, 'OCA_Related_Party__c');
                    requestdata.OCA.CoApplicants = new SFWSSFrequestOppletter.CoApplicants();
                    requestData.OCA.CoApplicants.CoApplicant = new list<SFWSSFrequestOppletter.CoApplicant>();
                     //System.debug('MyObject' + oca.Mexico_Business_type__c);
                    for (Online_Credit_Application_Owner__c c: coAppList){
                        boolean shouldProcess = true;
    
                        if(c.Is_Primary__c == true){
                            shouldProcess = false;
                        } 
    
                        if (c.isJointAppCoapp__c == false && GC_Utility.isDealerPortalUser() == true){
                            shouldProcess = false;
                        }
           
                        if(shouldProcess==true &&  oca.Mexico_Business_type__c == false){
                            SFWSSFrequestOppletter.CoApplicant coApp = new SFWSSFrequestOppletter.CoApplicant();                       
                            coApp = populateCoApplicant (c);
                            Signed_Agreement__c coappSag = coAppSagMap.get(c.Id);
                            if (coappSag != null){
                                coApp.CatTermId = coappSag.Dealer_Agreement__c;
                                coApp.SignDate = string.valueof(coappSag.CreatedDate);
                                coApp.SignedName = coappSag.Signed_Name__c;
                            }
                            
                            requestData.OCA.CoApplicants.CoApplicant.add(coApp);                                                                
                        }        
                    }
                    //requestData.OCA.CoApplicants.CoApplicant = populateCoApplicant
                }

                //US104281: Adding Directors as part of OCA Wrapper
                List<SFWSSFrequestOppletter.Director> directorList = buildDirectorList(oca.Id);
                if (directorList.size() > 0){
                    SFWSSFrequestOppletter.Directors directors = new SFWSSFrequestOppletter.Directors();
                    directors.Director = directorList;
                    requestData.OCA.Directors = directors;
                }

                if(oca.Mexico_Business_type__c == true){
                    list<Online_Credit_Application_Owner__c> ownerList = getOwnerList(oca.Id);
                    requestData.OCA.OCARelatedParty = new SFWSSFrequestOppletter.OCARelatedParty(); 
                   requestdata.OCA.OCARelatedParty.ResourceProvider = new SFWSSFrequestOppletter.ResourceProvider();
                   requestdata.OCA.OCARelatedParty.RealProprietor = new SFWSSFrequestOppletter.RealProprietor();
                   requestData.OCA.OCARelatedParty.Owners = new SFWSSFrequestOppletter.Owners();
                    requestdata.OCA.OCARelatedParty.Owners.Owner = new list<SFWSSFrequestOppletter.Owner>();
                    if(ownerList.size()>0){
                      
                        for(Online_Credit_Application_Owner__c oList:ownerList)   {
                         if(oList.Related_Party_Type__c != '' && oList.Related_Party_Type__c =='Resource Provider')  {
                    
                            // SFWSSFrequestOppletter.ResourceProvider resourceProvider = new SFWSSFrequestOppletter.ResourceProvider();
                             requestdata.OCA.OCARelatedParty.ResourceProvider = populateResourceProvider(oList);
    
                            // requestData.OCA.OCARelatedParty.ResourceProvider.add(resourceProvider);
                          }
                        else if(oList.Related_Party_Type__c != ''&& oList.Related_Party_Type__c =='Real Propreitator'){
                  
                         requestdata.OCA.OCARelatedParty.RealProprietor = populateRealProprietor(oList);
    
                         }
                    else  if(totalOwner.contains(oList.Related_Party_Type__c) && !oList.Is_Primary__c ){
                        
                         SFWSSFrequestOppletter.Owner owner = new SFWSSFrequestOppletter.Owner();
                         Owner = populateOwner(oList);
                         //system.debug('Owner 112'+Owner);
                         requestData.OCA.OCARelatedParty.Owners.Owner.add(Owner);
                      }
                  
                    }
                  }
                 }
                }    
            // CVA Non-Financed Quote Letter logic
            if(refclass.Name.contains('CVA Non-Financed')){
                requestdata.Opportunity = updateRequestOpportunityForCvaQuote(requestdata.Opportunity, opp);
            } else if (Qtid != null){
                Quote Quo = QueryQuoteData (Oppid, Qtid,refclass);
                requestdata.Quote = new SFWSSFrequestOppletter.Quote();
                requestdata.Quote = PopulateQuoteinfo(Quo);
            }       
            
            //system.debug('MKR : we are good here line 14');
            //requestdata.Quote = new SFWSSFrequestOppletter.Quote();
            if (QIList!= null && QIList.size()>0){
                requestdata.Quote.QuoteLineItems = new SFWSSFrequestOppletter.QuoteLineItems();
                requestdata.Quote.QuoteLineItems.QuoteLineItem = this.BuildQLIs(QIList,refclass, Qtid,oppid);
            }        
            //system.debug('MKR :we are not good when comes here lne 15');
            //requestdata.
            
                  return requestdata;
    
        }
    
        public SFWSSFrequestOppletter.Opportunity populateOpportunityinfo(opportunity Opp)
        {
            
            SFWSSFrequestOppletter.Opportunity result = NEW SFWSSFrequestOppletter.Opportunity();
            //system.debug('you are in populate opportunity method');
            //system.debug(opp.Account.Name);
            result.OppAccName = opp.Account.Name;
			
			List<String> cvaLCRecord = new List<String>();
            if(opp.Customer_Docs__c!=null){
				cvaLCRecord = opp.Customer_Docs__c.split(',');
			} else {
				try{
					for(GC_CVA_Docusign_Document__mdt record : [
						SELECT Id, Letter_Code__c, Sort__c
						FROM GC_CVA_Docusign_Document__mdt WHERE Active__c = true with USER_MODE
						ORDER BY Sort__c 
					]){
						cvaLCRecord.add(record.Letter_Code__c);
					}
				} catch(Exception e){
					// metadata is missing
				}
			}
            SFWSSFrequestOppletter.CVALetterCodes cvaLCs = new SFWSSFrequestOppletter.CVALetterCodes();
            SFWSSFrequestOppletter.CVALetterCode[] listofCVALC = new List < SFWSSFrequestOppletter.CVALetterCode > ();
            for (String o: cvaLCRecord) {
				SFWSSFrequestOppletter.CVALetterCode lcItem = new SFWSSFrequestOppletter.CVALetterCode();
                lcItem.DocumentList = o;
				listofCVALC.add(lcItem);
            }
            
            cvaLCs.CVALetterCode = listofCVALC;
            result.CVALetterCodes=cvaLCs; 
			
            result.OppAccCVACityTax = ConverterUtil.toString(opp.Account.CVA_City_Tax__c);
            result.OppAccCVACountyTax= ConverterUtil.toString(opp.Account.CVA_County_Tax__c);
            result.OppAccCVAStateTax= ConverterUtil.toString(opp.Account.CVA_State_Tax__c);
            result.OppDealer= opp.Dealer__r.name;
            result.OppCVARefNo= opp.CVA_Reference_Number__c;
            result.OppMachineDesc= opp.Machine_Description__c;
            result.OppAccPhone= opp.Account.Phone;
            result.OppContactEmail= opp.Account.Contact_Email__c;
            result.OppAccBillingAddr= opp.Account.BillingStreet;
            result.OppAccBillingCity= opp.Account.BillingCity;
            result.OppAccBillingState= opp.Account.BillingState;
            result.OppAccBillingPostalCode= opp.Account.BillingPostalCode;
            result.OppCountry= opp.Country__c;
            result.OppDealerCode= opp.Dealer__r.Dealer_Code_del__c;
            result.OppDealerBillingAddr= opp.Dealer__r.BillingStreet;
            result.OppDealerBillingCity = opp.Dealer__r.BillingCity;
            result.OppDealerBillingState = opp.Dealer__r.BillingState;
            result.OppDealerBillingPostalCode = opp.Dealer__r.BillingPostalCode;
            result.OppDealerCountry= opp.Dealer__r.Account_Country__c ;
            result.OppCloseDate = ConverterUtil.toString(opp.CloseDate,DEFAULT_DATE_FORMAT);
            result.SF2SFDealerName = opp.Dealer__r.Name;
            result.TotalSalesPrice = ConverterUtil.toString(opp.Total_Purchase_Price__c);
            result.ContactMobile = opp.CVA_Contact_Mobile__c;
            result.ContactEmail = opp.CVA_Contact_Email__c;
            result.RenewalOptOut = opp.Renewal_Opt_Out__c;
            return result; 
            
            
        }
        public SFWSSFrequestOppletter.Quote PopulateQuoteinfo(Quote Quo)
        { 
            SFWSSFrequestOppletter.Quote result = new SFWSSFrequestOppletter.Quote();
            result.ProductName = Quo.Product__r.name;
            result.Pfamily= Quo.Product__r.Family;
            result.CVASerialNo = Quo.CVA_Serial_Number__c;
            return result;
        }

		public SFWSSFrequestOppletter.Letter PopulateLetterdata(SObject letterinfo)
        { 
			return PopulateLetterdata(new LetterReference(letterinfo));
		}

        public SFWSSFrequestOppletter.Letter PopulateLetterdata(LetterReference letterinfo)
        { 
            SFWSSFrequestOppletter.Letter result = new SFWSSFrequestOppletter.Letter();
            result.RequestId = '' + System.currentTimeMillis();
            result.CountryCode = letterinfo.Country_Code; 
            result.CompanyCode = letterinfo.Company_Code;
            result.LetterCode = letterinfo.Letter_Code;
            if(result.LetterCode == 'USCUSTVALUEAGRNEPPEX') {
            result.StartHours = letterinfo.Start_Hours; // Added for ALM 3167 by Avinash
            }
            result.LetterDescription = letterinfo.Letter_Description;
            //System.debug('you are in Populate letterdata Request id is');
            //system.debug(result.RequestId);
            return result;
                
        
        }
        public SFWSSFrequestOppletter.QuoteLineItem PopulateQueryQLIsData(QuoteLineItem QLI)
        {
            SFWSSFrequestOppletter.QuoteLineItem result = new SFWSSFrequestOppletter.QuoteLineItem();
            result.Terms = QLI.Terms__c;
            result.Hours = QLI.Hours__c ;
            result.PrevMainParts = QLI.PrevMainParts__c;
            result.UnitPrice = ConverterUtil.toString(QLI.UnitPrice);
            //SP 2901
           // result.EPP = QLI.EPP__c;
          //  result.Digital = QLI.Digital__c;
            return result;
            
        }

		public list<SFWSSFrequestOppletter.QuoteLineItem> BuildQLIs (List<QuoteLineItem> Qlilist , SObject refclass, id Qtid , id oppid )
        { 
			return BuildQLIs(Qlilist, new LetterReference(refclass), Qtid, oppid);
		}
        
        public list<SFWSSFrequestOppletter.QuoteLineItem> BuildQLIs (List<QuoteLineItem> Qlilist , LetterReference refclass, id Qtid , id oppid )
        { 
            list<SFWSSFrequestOppletter.QuoteLineItem> result = new list<SFWSSFrequestOppletter.QuoteLineItem>();
            try{
            
            List<QuoteLineItem> ListofQLIs = this.QueryQLIsData( Qlilist ,  refclass,  Qtid ,  oppid);
            for (QuoteLineItem QLI : ListofQLIs)
            {
                SFWSSFrequestOppletter.QuoteLineItem QLIrecord = PopulateQueryQLIsData(QLI);
                result.add(QLIrecord); 
                //system.debug('Kranthi suprer QuoteLineItem record is +' + result);
            }
            }
                     catch(Exception e)
            {
                //system.debug('Kranthi you got error : something went wrong in BuildQLIs');
                //System.debug(e.getMessage());
                
            }
            
            return result;
        
        }
        
        public SFWSSFrequestOppletter.OCA populateOCAinfo(Online_Credit_Application__c oca)
        {
            SFWSSFrequestOppletter.OCA result = new SFWSSFrequestOppletter.OCA();
            result.BusinessType = oca.Business_Type__c;
            //result.EquipmentType = oca.Product__r.Name;
            if (oca.Product_Price__c != null){
                result.Price = String.valueOf(oca.Product_Price__c);
            }
            result.NewUsed = oca.Used_or_New__c;
            list<Online_Credit_Application__c> tempOCA = [select toLabel(Product_Family__c) from Online_Credit_Application__c where id =:oca.Id  WITH USER_MODE];
            if (tempOCA.size()>0){
                result.EquipmentType = tempOCA[0].Product_Family__c;
            }        
            result.BillingStreet = oca.Account__r.BillingStreet;
            result.BillingCity = oca.Account__r.BillingCity;
            result.BillingCountry = oca.Account__r.BillingCountry;
            result.BillingState = oca.Account__r.BillingState;
            result.BillingPostal = oca.Account__r.BillingPostalCode;
            result.ShippingStreet = oca.Account__r.ShippingStreet;
            result.ShippingCity = oca.Account__r.ShippingCity;
            result.ShippingCountry = oca.Account__r.ShippingCountry;
            result.ShippingState = oca.Account__r.ShippingState;
            result.ShippingPostal = oca.Account__r.ShippingPostalCode;
            result.BusinessName = oca.Account__r.Name;
            result.FederalTaxId = oca.Federal_Tax_ID_Number__c;
            result.ACN = oca.ACN__c;
            result.AuthorizedUserName2 = oca.Additional_Authorized_User_Name_2__c;
            result.NeedMoreAdditionalUser = oca.Need_more_Authorized_Users__c;
            result.Industry = oca.Account__r.OCA_Industry__c;
            result.CICCode = oca.Account__r.CIC_Code__c;
            result.SubCICCode = oca.Account__r.Sub_CIC_Code__c;
            if(oca.Account__r.Cust_Business_Start_Date__c != null){
                result.BusinessStartDate = String.valueOf(oca.Account__r.Cust_Business_Start_Date__c);
            }        
            //result.CatTermId = sag.Dealer_Agreement__c;
            //result.SignDate = string.valueof(sag.CreatedDate);
            //result.SignedName = sag.Signed_Name__c;
            //result.BusinessActivity = ;
            //result.PrimarySector = ;
            result.DoingBusinessAs = oca.Account__r.Cust_DBA__c;
            result.MachineOperator = oca.Machine_Operator__c;
            result.DealerName = oca.Dealer_Name__r.Name;
            result.OcaName = oca.Name;
            result.ModelNumber = oca.Product__r.Name;
            result.TotalRevenue = oca.Total_Revenues_Turnover__c;
            result.WorkOnHand = string.valueof(oca.Work_On_Hand_Information__c);
            result.MachinePurpose = oca.What_is_the_machine_to_be_used_for__c;
            // Fiields for US Cat Cards
            result.IsJointApp= oca.isJointApp__c;
            result.DealerTermsAccepted =  oca.Dealer_Terms_Accepted__c;
            result.CreditLimit= oca.Credit_Amount__c;
            result.BillingPreference= oca.Billing_Preference__c;
            result.AuthorizedUserName= oca.Additional_Authorized_User_Name__c;
            result.DescriptionOfBusiness= oca.Account__r.Description;
            result.IsPORequired= oca.PO_Required__c;
            result.BusinessPhoneNumber= oca.Business_Phone__c;
            result.PriorBankruptcy= oca.Prior_Bankruptcy__c;
            result.BankruptcyDescription= oca.Bankruptcy_Description__c;
            result.ReasonForCatCard = oca.Reason_for_Cat_Card__c;
            result.CostOfRental = oca.Rental_Rebuild_Repair_Price__c;
            result.BusinessPurposeDeclarationAgreement = oca.Business_Purpose_Declaration_Agreement__c; //71917
            result.CaterpillarDealer = 'Yes';
            if(oca.OCA_Submitted_Date__c !=null){ 
            result.SubmittedDate= getDateFormatted(oca.OCA_Submitted_Date__c);
            }
            result.FiscalCode = oca.Fiscal_Code__c;
            //added for the userStory 20793 and US: 42897
                result.GrossAnnualRevenue= oca.Gross_Annual_Revenue__c;
                result.CatCardPromoCode= oca.Cat_Card_Promo_Code__c;
                result.DualNumberOfEmployees = oca.Dual_Number_of_Employees__c;
                result.NumberOfYearInBusiness = oca.Years_of_Experience__c;

            if(oca.Mexico_Business_type__c == true){
                //system.debug('mailing value'+oca.Account__r.ShippingStreet);
            if(oca.Account__r.ShippingStreet !='' && oca.Account__r.ShippingStreet != null ){
                //   system.debug('mailing value'+owner.contact__r.MailingStreet);
                   list<String> fieldValuesList =  (oca.Account__r.ShippingStreet).split(';');
                  
                   if(fieldValuesList.size() > 0 && fieldValuesList[0] != null) {
                   result.ShippingStreet = fieldValuesList[0];
               }
               if(fieldValuesList.size() > 1 && fieldValuesList[1] != null) {
                   result.ShippingExternalNumber = fieldValuesList[1];
               }
               if(fieldValuesList.size() > 2 && fieldValuesList[2] != null) {
                   result.ShippingInternalNumber = fieldValuesList[2];}
                if(fieldValuesList.size() > 3 && fieldValuesList[3] != null) {
                   result.ShippingNeighbourhood = fieldValuesList[3];
               }
            }
            //system.debug('mailing value'+oca.Account__r.BillingStreet);
            if(oca.Account__r.BillingStreet !='' && oca.Account__r.BillingStreet != null ){
                //   system.debug('mailing value'+owner.contact__r.MailingStreet);
                   list<String> fieldValuesList =  (oca.Account__r.BillingStreet).split(';');
                  
                   if(fieldValuesList.size() > 0 && fieldValuesList[0] != null) {
                   result.BillingStreet = fieldValuesList[0];
               }
               if(fieldValuesList.size() > 1 && fieldValuesList[1] != null) {
                   result.BillingExternalNumber = fieldValuesList[1];
               }
               if(fieldValuesList.size() > 2 && fieldValuesList[2] != null) {
                   result.BillingInternalNumber = fieldValuesList[2];}
                if(fieldValuesList.size() > 3 && fieldValuesList[3] != null) {
                   result.BillingNeighbourhood = fieldValuesList[3];
               }
            }
            result.AutoLoan = oca.Auto_loan_in_the_last_two_years__c;
            result.MortageLoan = oca.Mortgage_Loan__c;
            result.FourDigit = oca.Last_Four_Digits__c;
            result.OneOrMoreCreditCard = oca.Have_one_or_more_credit_cards__c;
            result.PoliticallyExposed = oca.Politically_Exposed__c;
            result.NameOnThirdParty = oca.Third_Party_Name__c;
            result.UserActingInOwnName = oca.User_acting_in_own_name__c;
          }
            else{
                result.ShippingStreet = oca.Account__r.ShippingStreet;
                result.BillingStreet = oca.Account__r.BillingStreet;

            }
            
            //result.SubmittedDate= oca.OCA_Submitted_Date__c.format();
            //result.MachinePurpose 
            result.MergeDocumentsFlag = oca.Sent_to_eDocs_for_eSignature__c;
          //system.debug('>>>>submitted date'+ result.SubmittedDate);
            return result;
        }
    
        public static string getDateFormatted(Date input){
            //system.debug('input'+input);
            string theDate = '';
            string st = ('00' + input.month());
            theDate = st.right(2);
            st = ('00' + input.day());
            theDate = theDate + '/' + st.right(2);
            st = ('0000' + input.year());
            theDate = theDate + '/' + st.right(4);
    
            //System.debug(theDate);
            return theDate;
        }
        
        public SFWSSFrequestOppletter.PrimaryApplicant populatePrimeApplicantFromOwner (Online_Credit_Application_Owner__c owner,Online_Credit_Application__c oca)
        {
            SFWSSFrequestOppletter.PrimaryApplicant result = new SFWSSFrequestOppletter.PrimaryApplicant();
            result.ApplicantType = owner.Co_Applicant_Type__c;
            //Added IP and DateSigned  as part of UserStyory # 85028
            //result.PrimaryAppDateSigned = owner.PrimaryApp_Date_Signed__c != null ? owner.PrimaryApp_Date_Signed__c.format() : '';
            result.PrimaryAppDateSigned = owner.PrimaryApp_Date_Signed__c != null ? owner.PrimaryApp_Date_Signed__c.format('MM/dd/yyyy HH:mm:ss','America/Chicago') : '';
            result.PrimaryAppIP = owner.PrimaryApp_IP_Address__c;
            
            result.AreYouOwner = oca.Are_you_oca_owner__c;
            result.FirstName = owner.Contact__r.FirstName;
            result.LastName = owner.Contact__r.LastName;
            result.SecondLastName = owner.Second_Last_Name__c;
            result.MiddleName = owner.Contact__r.Middle_Name__c;
            result.Email = owner.Contact__r.email;
            result.Gender = owner.Gender__c;

            if (owner.Is_this_a_mobile_phone__c == 'Yes'){
                result.MobilePhone = owner.Contact__r.MobilePhone;
            }else{
                result.MobilePhone = owner.Contact__r.Phone;
            }
            result.CountryCode = owner.Contact__r.Mobile_Country_Code__c;
            result.OwnershipPercentage = string.valueof(owner.of_Ownership__c);
            result.DOB = owner.Date_of_Birth__c;
            result.IsHomeOwner = owner.Are_you_a_Homeowner__c;
            result.DriversLicense = owner.Drivers_Licence_Number__c;
            result.DriversLicenseCardNumber = owner.Drivers_License_Card_Number__c; //71917
            result.DlState = owner.Drivers_License_State__c;
            result.Address = owner.Contact__r.MailingStreet;
            result.Country = owner.Contact__r.MailingCountry;
            result.City = owner.Contact__r.MailingCity;
            result.State = owner.Contact__r.MailingState;
            result.PostalCode = owner.Contact__r.MailingPostalCode;
            result.Title = owner.contact__r.title;
            result.MiddleName = owner.Contact__r.Middle_Name__c;
            //System.debug('>>>>>> owner.Is_this_a_mobile_phone__c' + owner.Is_this_a_mobile_phone__c);
            result.IsMobile = owner.Is_this_a_mobile_phone__c;
            // need to check this. commented currently
            result.SocialSecurityNumber= owner.Social_Security_Number__c;
            result.HasPreviousAddress = owner.Have_you_resided_at_this_address_for_3__c;
            result.PreviousAddress = owner.Previous_Home_Street__c;
            result.PreviousCity = owner.Previous_Home_City__c;
            result.PreviousState = owner.Previous_Home_State__c;
            result.PreviousCountry = owner.Previous_Home_Country__c;
            result.PreviousPostalCode = owner.Previous_Home_Postal_Code__c;
            // result.SocialSecurityNumber = owner.Social_Security_Number__c;
            result.RFC = oca.Federal_Tax_ID_Number__c;
            result.Curp = owner.Social_Security_Number__c;
            result.CountryOfBirth = owner.Country_of_Birth__c;
            result.StateOfBirth = owner.State_of_Birth__c;
            result.Nationality = owner.Nationality__c;
            result.Occupation = owner.Occupation__c;
            result.ApplicantSerialNum = owner.Applicant_Serial_Number__c;
            result.PoliticallyExposed = owner.Politically_Exposed__c;

            return result;
        }
        
        public SFWSSFrequestOppletter.PrimaryApplicant populatePrimeApplicantFromContact (Contact businessContact)
        {
            SFWSSFrequestOppletter.PrimaryApplicant result = new SFWSSFrequestOppletter.PrimaryApplicant();
            //result.ApplicantType = ;
            result.FirstName = businessContact.FirstName;
            result.LastName = businessContact.LastName;
            result.Email = businessContact.Email;
            if(businessContact.MobilePhone != null){
                result.MobilePhone = businessContact.MobilePhone;
            }
            if(businessContact.Phone != null && result.MobilePhone == null){
                result.MobilePhone = businessContact.Phone;
            }
            result.MiddleName = businessContact.Middle_Name__c;
            //result.OwnershipPercentage = ;
            //result.DOB = ;
            //result.IsHomeOwner = ;
            //result.DriversLicense = ;
            //result.DlState = ;
            result.Title = businessContact.title;
            result.Address = businessContact.MailingStreet;
            result.Country = businessContact.MailingCountry;
            result.City = businessContact.MailingCity;
            result.State = businessContact.MailingState;
            result.PostalCode = businessContact.MailingPostalCode;
            
            return result;
        }
        public SFWSSFrequestOppletter.CoApplicant populateCoApplicant (Online_Credit_Application_Owner__c coapp)
        {
            SFWSSFrequestOppletter.CoApplicant result = new  SFWSSFrequestOppletter.CoApplicant();
            if (coapp.Co_Applicant_Type__c != 'Business'){
                result.Name = coapp.First_Name__c;
                if (coApp.Middle_Name__c != '' && coApp.Middle_Name__c != null){
                    result.Name = result.Name + ' ' + coApp.Middle_Name__c;
                }
                result.Name =  result.Name + ' ' + coapp.Last_Name__c;
            }else{
                result.name = coapp.Business_Name__c;
            }
            result.OwnershipPercentage = string.valueof(coapp.of_Ownership__c);
            result.Type_x = coapp.Co_Applicant_Type__c;
            result.Email = coapp.Business_Email__c;
            if(coapp.Is_this_a_mobile_phone__c == 'Yes'){
                result.Phone = coapp.Contact__r.MobilePhone;
            }else{        
                result.Phone = coapp.Contact__r.Phone;
            }
            result.DOB = coapp.Date_of_Birth__c;
            result.Address = coapp.contact__r.MailingStreet;
            result.Country = coapp.contact__r.MailingCountry;
            result.City = coapp.contact__r.MailingCity;
            result.State = coapp.contact__r.MailingState;
            result.PostalCode = coapp.contact__r.MailingPostalCode;
            result.IsHomeOwner = coapp.Are_you_a_Homeowner__c;
            result.IsMobile = coapp.Is_this_a_mobile_phone__c;
            result.HasPreviousAddress = coapp.Have_you_resided_at_this_address_for_3__c;
            result.PreviousAddress = coapp.Previous_Home_Street__c;
            result.PreviousCity = coapp.Previous_Home_City__c;
            result.PreviousState = coapp.Previous_Home_State__c;
            result.PreviousCountry = coapp.Previous_Home_Country__c;
            result.PreviousPostalCode = coapp.Previous_Home_Postal_Code__c;
            result.DlState = coapp.Drivers_License_State__c;
            result.DriversLicense = coapp.Drivers_Licence_Number__c;
            result.SocialSecurityNumber = coapp.Social_Security_Number__c;
            result.DriversLicenseCardNumber = coapp.Drivers_License_Card_Number__c; //71917
            return result;
        }

        //US104281: Adding Directors as part of OCA Wrapper
        public list<SFWSSFrequestOppletter.Director> buildDirectorList (Id OcaId)
        { 
            list<SFWSSFrequestOppletter.Director> result = new list<SFWSSFrequestOppletter.Director>();
            List<Director__c> listOfDirectors = queryDirectorsData(OcaId);
            for (Director__c director : listOfDirectors)
            {
                result.add(populateDirector(director)); 
            }
            return result;
        }

        //US104281: Adding Directors as part of OCA Wrapper
        public  SFWSSFrequestOppletter.Director populateDirector(Director__c director){
            SFWSSFrequestOppletter.Director result = new  SFWSSFrequestOppletter.Director();
            result.FirstName = director.FirstName__c;
            result.LastName = director.LastName__c;
            return result;
        }

        public SFWSSFrequestOppletter.Owner populateOwner(Online_Credit_Application_Owner__c owner){
            SFWSSFrequestOppletter.Owner result = new  SFWSSFrequestOppletter.Owner();
            result.FirstName = owner.Contact__r.FirstName;
            result.MiddleName = owner.Contact__r.Middle_Name__c;
            result.LastName = owner.Contact__r.LastName;
            result.SecondLastName = owner.Second_Last_Name__c;
            result.OwnershipPercentage = owner.of_Ownership__c;
            result.PoliticallyExposed = owner.Politically_Exposed__c;
            result.RFC = owner.Individual_Tax_Id__c;
            
            return result; 
        }
        public SFWSSFrequestOppletter.ResourceProvider populateResourceProvider (Online_Credit_Application_Owner__c owner)
        {
            SFWSSFrequestOppletter.ResourceProvider result = new  SFWSSFrequestOppletter.ResourceProvider();
            result.FirstName = owner.Contact__r.FirstName;
            result.MiddleName = owner.Contact__r.Middle_Name__c;
            result.LastName = owner.Contact__r.LastName;
            result.SecondLastName = owner.Second_Last_Name__c;
            result.RFC = owner.Individual_Tax_Id__c;
          //  result.Curf = owner.National_ID_Passport__c;
            result.CountryOfBirth = owner.country_of_birth__c; 
            result.StateOfBirth = owner.State_of_Birth__c;
            result.Nationality = owner.Nationality__c;
            result.Gender = owner.Gender__c;
            result.Occupation = owner.Occupation__c;

            //system.debug('mailing value'+result.Occupation);
          //  result.MailingAddress = 'jfhhd';
            if(owner.contact__r.MailingStreet !='' && owner.contact__r.MailingStreet != null ){
             //   system.debug('mailing value'+owner.contact__r.MailingStreet);
                list<String> fieldValuesList =  (owner.contact__r.MailingStreet).split(';');
               
                if(fieldValuesList.size() > 0 && fieldValuesList[0] != null) {
                result.MailingAddress = fieldValuesList[0];
            }
            if(fieldValuesList.size() > 1 && fieldValuesList[1] != null) {
                result.ExternalNumber = fieldValuesList[1];
            }
            if(fieldValuesList.size() > 2 && fieldValuesList[2] != null) {
                result.InternalNumber = fieldValuesList[2];}
             if(fieldValuesList.size() > 3 && fieldValuesList[3] != null) {
                result.Neighbourhood = fieldValuesList[3];
            }
         }
           // result.InternalNumber = fieldValuesList[1];
          //  result.Neighbourhood = fieldValuesList[2];
            result.MailingCity = owner.Contact__r.MailingCity;
            result.MailingState = owner.Contact__r.MailingState;
            result.MailingPostalCode = owner.Contact__r.MailingPostalCode;
            result.MailingCountry = owner.Contact__r.MailingCountry;
            result.NationalId = owner.National_ID_Passport__c;
            result.PoliticallyExposed = owner.Politically_Exposed__c;
            result.CountryCode = owner.Contact__r.Mobile_Country_Code__c;
            result.Phone = owner.Contact__r.Phone;
            result.Nationality = owner.Nationality__c;
             result.ApplicantSerialNum = owner.Applicant_Serial_Number__c;
             result.DOB = owner.Date_of_Birth__c;
             result.Email = owner.contact__r.Email;

          return result;
           
        }
        public SFWSSFrequestOppletter.RealProprietor populateRealProprietor (Online_Credit_Application_Owner__c owner)
        {
            SFWSSFrequestOppletter.RealProprietor  result = new  SFWSSFrequestOppletter.RealProprietor ();
            result.FirstName = owner.Contact__r.FirstName;
            result.MiddleName = owner.Contact__r.Middle_Name__c;
            result.LastName = owner.Contact__r.LastName;
            result.SecondLastName = owner.Second_Last_Name__c;
         //   result.RFC = owner.Individual_Tax_Id__c;
            result.CountryOfBirth = owner.country_of_birth__c; 
            result.StateOfBirth = owner.State_of_Birth__c;
            result.Nationality = owner.Nationality__c;
            result.Gender = owner.Gender__c;
            //system.debug('mailing value'+owner.contact__r.MailingAddress);
            if(owner.contact__r.MailingStreet !='' && owner.contact__r.MailingStreet != null ){
              //  system.debug('mailing value'+owner.contact__r.MailingStreet);
                list<String> fieldValuesList =  (owner.contact__r.MailingStreet).split(';');
               
                if(fieldValuesList.size() > 0 && fieldValuesList[1] != null) {
                result.MailingAddress = fieldValuesList[0];
            }
            if(fieldValuesList.size() > 1 && fieldValuesList[1] != null) {
                result.ExternalNumber = fieldValuesList[1];
            }
            if(fieldValuesList.size() > 2 && fieldValuesList[1] != null) {
                result.InternalNumber = fieldValuesList[2];}
             if(fieldValuesList.size() > 3 && fieldValuesList[1] != null) {
                result.Neighbourhood = fieldValuesList[3];
            }
        }
        //    // result.InternalNumber = fieldValuesList[1];
        //   //  result.Neighbourhood = fieldValuesList[2];
            result.MailingCity = owner.Contact__r.MailingCity;
            result.MailingState = owner.Contact__r.MailingState;
            result.MailingPostalCode = owner.Contact__r.MailingPostalCode;

            result.MailingCountry =owner.Contact__r.MailingCountry;
            result.NationalId = owner.National_ID_Passport__c;
            result.PoliticallyExposed = owner.Politically_Exposed__c;
            result.CountryCode = owner.Contact__r.Mobile_Country_Code__c;
            result.Phone = owner.Contact__r.Phone;
            result.Nationality = owner.Nationality__c;
    
            return result;
        }
        
        //querying required data
        public opportunity QueryOppData (id Oppid)
        {
            string secOppId = String.escapeSingleQuotes(Oppid);
            opportunity opp =   [select id,Dealer__r.name,CloseDate,Country__c,CVA_Reference_Number__c,Machine_Description__c,AccountId, Account.CVA_City_Tax__c,
                                 CVA_Contact_First_Name__c, CVA_Contact_Last_Name__c, CVA_Contact_2_First_Name__c, CVA_Contact_2_Last_Name__c, CVA_Contact_3_First_Name__c, CVA_Contact_3_Last_Name__c, 
                                 CVA_Contact_1_Signor__c, CVA_Contact_2_Signor__c, CVA_Contact_3_Signor__c, Account.RecordType.DeveloperName, Account.ShippingStreet, Account.ShippingCity, 
                                 Account.ShippingState, Account.ShippingPostalCode, Quote_Expiration_Date__c, Account.Account_Ship_To_Address1__c, Account.Account_Ship_To_Address2__c, 
                                 Account.Account_Ship_To_City__c, Account.Account_Ship_To_State_Province__c, Account.Account_Ship_To_Zip_Postal_Code__c, Account.RecordType.Name, Account.Account_Country__c,
                                 Account.Account_Ship_To_Country__c, Account.CVA_County_Tax__c,Account.CVA_State_Tax__c,Account.Name,Account.Phone,Account.Contact_Email__c, Account.SOURCE__c, 
                                 Account.BillingStreet,Account.BillingCity,Account.BillingState,Account.BillingPostalCode,Dealer__r.Dealer_Code_del__c,Total_Purchase_Price__c, CVA_Contact_Email__c, CVA_Contact_Mobile__c,
                                 CVA_Contact_2_Email__c, CVA_Contact_2_Phone__c, CVA_Contact_3_Email__c, CVA_Contact_3_Phone__c, 
                                 Dealer__r.BillingStreet,Dealer__r.BillingCity,Dealer__r.BillingState,Dealer__r.BillingPostalCode,Dealer__r.Account_Country__c,
                                 Amount, CVA_Tax_Sum__c, CVA_Value_Sum__c, CVA_Value_Plus_Tax__c, Renewal_Opt_Out__c, CVA_Ship_To_Address_1__c, CVA_Ship_To_Address_2__c, CVA_Ship_To_City__c,
                                 CVA_Ship_To_State_Province__c, CVA_Ship_To_Postal_Code__c,Customer_Docs__c from opportunity where id=:secOppId];  
             return opp;
        }
        
        public Online_Credit_Application__c QueryOcaData (id Oppid)
        {
            Online_Credit_Application__c oca =  [select id,name from Online_Credit_Application__c where opportunity__c =: Oppid  WITH USER_MODE];  
            oca = GC_OnlineCreditAppController.getOCAById(oca.Id);
            return oca;
        }
        
        public Online_Credit_Application_Owner__c getPrimeOwner (id ocaId){
            Online_Credit_Application_Owner__c primeOwner = new Online_Credit_Application_Owner__c();
            list<Online_Credit_Application_Owner__c> primeOwnerList = new list<Online_Credit_Application_Owner__c>();
           // primeOwnerList = GC_OnlineCreditAppController.queryOwnerList (ocaId, false);
            primeOwnerList = getUpdatedOwnerLists(ocaId, false);
            if (primeOwnerList.size() > 0){
                primeOwner = primeOwnerList[0];
            }
            return primeOwner;
        }

        //US104281: Adding Directors as part of OCA Wrapper
        public static List<Director__c> queryDirectorsData(Id ocaId) {
            return [SELECT Id, FirstName__c, LastName__c, Online_Credit_Application__c
                    FROM Director__c
                    WHERE Online_Credit_Application__c = :ocaId];
        }

    
        private static List<Online_Credit_Application_Owner__c> getUpdatedOwnerLists(Id ocaId, boolean isPrimary){
            //GC_OCA_Primary_Applicant owner query list
            //US_71917 : Added Drivers_License_Card_Number__c
            list<Online_Credit_Application_Owner__c> result = new list<Online_Credit_Application_Owner__c>();
            string query = 'SELECT Id, Name, Online_Credit_Application__c, Submitter_has_Owner_Information__c, Middle_Name__c, ';
            query = query + 'of_Ownership__c,Second_Last_Name__c,Is_this_a_mobile_phone__c, Are_you_a_Homeowner__c, Have_you_resided_at_this_address_for_3__c, Annual_Income__c, Home_Owner__c, Date_of_Birth__c, Net_Worth__c, Social_Security_Number__c,';
            query = query + 'Drivers_Licence_Number__c, Drivers_License_Card_Number__c, Drivers_License_Country__c, Drivers_License_State__c,Country_of_Birth__c,Gender__c,';
            query = query + 'Mortgage__c,Nationality__c,Position_of_Occupation__c,Previous_Home_City__c,Previous_Home_Country__c,PrimaryApp_Date_Signed__c,PrimaryApp_IP_Address__c,';
            query = query + 'Previous_Home_Postal_Code__c,Previous_Home_State__c,Previous_Home_Street__c,Property_Value__c,State_of_Birth__c,';
            query = query + 'Total_Net_Personal_Assets__c, Total_Net_Personal_Liabilities__c, Signed__c, Net_Income__c,Occupation__c,Applicant_Serial_Number__c,';
            query = query + 'Contact__c, Contact__r.Name, Contact__r.FirstName, Contact__r.LastName,Contact__r.Second_Last_Name__c, Contact__r.Middle_Name__c, Contact__r.Email,';
            query = query + 'Contact__r.Phone, Contact__r.MailingCountry, Contact__r.MailingStreet, Contact__r.MailingCity,Individual_Tax_Id__c, Contact__r.Title,';
            query = query + 'Contact__r.MailingState, Contact__r.MailingPostalCode, Contact__r.Years_As_Owner__c, is_Primary__c,contact__r.Mobile_Country_Code__c, contact__r.mobilePhone, ';
            query = query + 'recordtype.Name, Business_Email__c, Business_Name__c, Co_Signer_Type__c, Co_Applicant_Type__c, First_Name__c, Last_Name__c,Related_Party_Type__c,National_ID_Passport__c, ';
            query = query + 'Primary_Applicant_Name__c,Signed_Disclosure__c,ID_Check_Complete__c,Clear_ID_eID_Number__c,Politically_Exposed__c, User_Locale__c, ToLabel(Co_Applicant_Type__c) coAppLabel, isJointAppCoapp__c ';
            query = query + 'FROM Online_Credit_Application_Owner__c ';
            query = query + 'WHERE Online_Credit_Application__c = ';
            query = query + '\''+   String.escapeSingleQuotes(ocaId) +'\'';
            if (isPrimary){
                query = query + ' and is_Primary__c = true';
            }
            query = query + '  order by is_Primary__c desc, Co_Applicant_Type__c asc';
            if (isPrimary){
                query = query + ' limit 1';
            }
            
            // Removing the User_mode as it is masking the data to eDocs
            result = database.query(query);
            return result;
       }    
        
        public list<Online_Credit_Application_Owner__c> getCoAppList (id ocaId){        
            list<Online_Credit_Application_Owner__c> coAppList = new list<Online_Credit_Application_Owner__c>();
            coAppList = getUpdatedOwnerLists(ocaId, false);        
            return coAppList;
        }
        public list<Online_Credit_Application_Owner__c> getOwnerList (id ocaId){        
            list<Online_Credit_Application_Owner__c> getOwnerList = new list<Online_Credit_Application_Owner__c>();
            getOwnerList = GC_OnlineCreditAppController.queryOwnerList (ocaId,false);        
            return getOwnerList;
        }
        public Map<Id,Signed_Agreement__c> getTerms (list<id> parentId, string parentType){
            list<Signed_Agreement__c> sag = new list<Signed_Agreement__c>();
            map<Id, Signed_Agreement__c> result = new map<id, Signed_Agreement__c>();
            string query = 'select id,Name,Dealer_Agreement__c, createddate, Signed_Name__c, Online_Credit_Application__c, OCA_Related_Party__c from Signed_Agreement__c where ';
            query = query + parentType + ' IN: parentId';
            sag = database.query(query);// External/guest user doesn't have access to terms and agreement.In the above query,Dealer_Agreement__c is a lookup to this obj. Hence ignoring the user_mode.
            for (Signed_Agreement__c s: sag){
                if (parentType == 'Online_Credit_Application__c' && s.Name == CAT_TCS){ // Updated by Harshdeep to Fix Customer PDF Signature issue
                    result.put(s.Online_Credit_Application__c, s);
                    //system.debug('@@@signedname is' + s.Signed_Name__c);
                    //system.debug('@@@signeddate is' + s.createddate);
                }else if(parentType == 'OCA_Related_Party__c' && s.Name == CAT_TCS){
                    result.put(s.OCA_Related_Party__c, s);
                    //system.debug('@@@signedname is' + s.Signed_Name__c);
                    //system.debug('@@@signeddate is' + s.createddate);
                }
                
            }
            return result;
        }
        
		public Quote QueryQuoteData(id Oppid, id Qtid ,SObject refclass ){ 
			return QueryQuoteData(Oppid, Qtid, new LetterReference(refclass));
		}
        
        public Quote QueryQuoteData(id Oppid, id Qtid ,LetterReference refclass ){ 
            Quote result = new Quote();
            try{
                string Quotequery = ' select id, Product__r.name, Product__r.Family, CVA_Serial_Number__c, OpportunityId from Quote';
                string wherecondition = ' ';
                if (refclass.ClassName == '7'){ 
                    wherecondition =  ' where id = \'' + String.escapeSingleQuotes(Qtid) + '\''; 
                } else {
                    wherecondition = ' where OpportunityId = \'' + String.escapeSingleQuotes(Oppid) + '\''; // May return multiple Quotes 
                }
                Quotequery = Quotequery + wherecondition;
                result =  Database.query(Quotequery);
                //system.debug('Kranthi :super Quotequery is  ' + Quotequery);
                //system.debug('Kranthi :super Quotequery result is  ' + result);
                
            } catch(Exception e) {
                //system.debug('Kranthi you got error : something went wrong in Queryquotedata');
                //System.debug(e.getMessage());
            }
            
            return result ; 
        }

		public List<QuoteLineItem> QueryQLIsData ( List<QuoteLineItem> Qlilist , SObject refclass, id Qtid , id oppid )
        {
			return QueryQLIsData(Qlilist, new LetterReference(refclass), Qtid, oppid);
		}
        
        public List<QuoteLineItem> QueryQLIsData ( List<QuoteLineItem> Qlilist , LetterReference refclass, id Qtid , id oppid )
        {
            List<QuoteLineItem> result = new List<QuoteLineItem>();
             try{ 
                 //system.debug('ref class = ' + refclass.ClassName);
                  //SP 2901
                  string QLIquery = 'select id ,Terms__c ,Hours__c  ,PrevMainParts__c,UnitPrice,Digital__c, EPP__c,Product2id from Quotelineitem';
                 string wherecondition = ' ';
                 if (refclass.ClassName == '7'){ 
                     wherecondition =  ' where id IN:Qlilist ';
                     
                 }
                  else {
                      wherecondition = ' where Quoteid = \'' + String.escapeSingleQuotes(Qtid) + '\'';
                          }
                 QLIquery = QLIquery + wherecondition;
                 result = Database.query(QLIquery);
                 //system.debug('Kranthi super QueryQLIsData is ' + QLIquery );
                 //system.debug('Kranthi super QueryQLIsData result is ' + result );
        }   
            catch(Exception e)
            {
                //system.debug('Kranthi you got error : something went wrong in queryQLIsdata'); 
                //System.debug(e.getMessage());
                
            }
                    
                    return result;
        }
        
        public SFWSSFrequestOppletter.Opportunity updateRequestOpportunityForCvaQuote(SFWSSFrequestOppletter.Opportunity requestOpportunity, Opportunity opp){
            //system.debug('Account record type'+opp.Account.RecordType.DeveloperName);
            
          /*if (opp.Account.RecordType.Name.contains('Prospect')){
                requestOpportunity.OppCountry = opp.Account.Account_Country__c;
            }else{
                requestOpportunity.OppCountry = opp.Account.Account_Ship_To_Country__c;
            }
			if(opp.Account.RecordType.DeveloperName==FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE){
                //  use shipping address info for 'Unison Customer' accounts 
                String address = opp.CVA_Ship_To_Address_1__c;
                if(address!=null && opp.CVA_Ship_To_Address_2__c!=null){
                    address += ' ' + opp.CVA_Ship_To_Address_2__c;
                }
                requestOpportunity.OppAccBillingAddr = address;
                requestOpportunity.OppAccBillingCity = opp.CVA_Ship_To_City__c;
                requestOpportunity.OppAccBillingState = opp.CVA_Ship_To_State_Province__c;
                requestOpportunity.OppAccBillingPostalCode = opp.CVA_Ship_To_Postal_Code__c;
            }*/
            //US 56751
            if (opp.Account.RecordType.Name.contains('Prospect')){
                requestOpportunity.OppAccBillingAddr = opp.Account.BillingStreet;
                requestOpportunity.OppAccBillingCity = opp.Account.BillingCity;
                requestOpportunity.OppAccBillingState = opp.Account.BillingState;
                requestOpportunity.OppAccBillingPostalCode = opp.Account.BillingPostalCode;
                requestOpportunity.OppCountry = opp.Account.Account_Country__c;
            }
            else if(opp.Account.RecordType.DeveloperName==FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE)
            {
                requestOpportunity.OppAccBillingAddr= opp.Account.Account_Ship_To_Address1__c;
                requestOpportunity.OppAccBillingCity= opp.Account.Account_Ship_To_City__c;
                requestOpportunity.OppAccBillingState= opp.Account.Account_Ship_To_State_Province__c;
                requestOpportunity.OppAccBillingPostalCode= opp.Account.Account_Ship_To_Zip_Postal_Code__c;
                requestOpportunity.OppCountry= opp.Account.Account_Ship_To_Country__c;
            }
            // set the contact
            if (opp.CVA_Contact_1_Signor__c == true && opp.CVA_Contact_First_Name__c != null && opp.CVA_Contact_Last_Name__c != null){
                requestOpportunity.ContactName = opp.CVA_Contact_First_Name__c + ' ' + opp.CVA_Contact_Last_Name__c;
                requestOpportunity.ContactName = requestOpportunity.ContactName.trim();
            } else if (opp.CVA_Contact_2_Signor__c == true && opp.CVA_Contact_2_First_Name__c != null && opp.CVA_Contact_2_Last_Name__c != null){
                requestOpportunity.ContactName = opp.CVA_Contact_2_First_Name__c + ' ' + opp.CVA_Contact_2_Last_Name__c;
                requestOpportunity.ContactName = requestOpportunity.ContactName.trim();
            } else if (opp.CVA_Contact_3_Signor__c == true && opp.CVA_Contact_3_First_Name__c != null && opp.CVA_Contact_3_Last_Name__c != null){
                requestOpportunity.ContactName = opp.CVA_Contact_3_First_Name__c + ' ' + opp.CVA_Contact_3_Last_Name__c;
                requestOpportunity.ContactName = requestOpportunity.ContactName.trim();
            }
            // set the expiration date
            requestOpportunity.CvaExpirationDate = ConverterUtil.toString(opp.Quote_Expiration_Date__c,DEFAULT_DATE_FORMAT);
            // populate CVAQuotes
            requestOpportunity.CVAQuotes = getCvaQuotes(opp.Id);
            requestOpportunity.CvaTotalValue = ConverterUtil.toString(opp.CVA_Value_Sum__c);
            requestOpportunity.CvaTotalTax = ConverterUtil.toString(opp.CVA_Tax_Sum__c);
            requestOpportunity.TotalPurchasePrice = ConverterUtil.toString(opp.CVA_Value_Plus_Tax__c);
            requestOpportunity.TotalAmount = ConverterUtil.toString(opp.Amount);

			CvaMaintenanceInfo maint = getCvaMaintenanceContactInfo(opp);
			requestOpportunity.MaintenanceName = maint.MaintenanceName;
			requestOpportunity.MaintenanceEmail = maint.MaintenanceEmail;
			requestOpportunity.MaintenancePhone = maint.MaintenancePhone;

            return requestOpportunity;
        }

		public CvaMaintenanceInfo getCvaMaintenanceContactInfo(Opportunity opp){
			CvaMaintenanceInfo maint = new CvaMaintenanceInfo();
			Boolean hasMaintContact = false;
			if(opp.Account.RecordType.DeveloperName==FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE){
				String maintType = '';
				List<String> maintTypes = new List<String>{
					maintType,
					''
				};
				Contact latestContact;
				Contact latestMaintContact;
				for(Contact con : [
					SELECT Id, FirstName, LastName, Contact_Type__c, Email, Phone, MobilePhone, CreatedDate
					FROM Contact 
					WHERE AccountId = :opp.AccountId AND Contact_Type__c IN :maintTypes WITH USER_MODE
					ORDER BY CreatedDate DESC
				]){
					if(latestContact==null){
						latestContact = con;
					}
					if(con.Contact_Type__c==maintType && latestMaintContact==null){
						latestMaintContact = con;
					}
					if(latestMaintContact!=null){
						break;
					}
				}
				if(latestMaintContact!=null){
					latestContact = latestMaintContact;
				}
				if(latestContact!=null){
					maint.MaintenanceName = (latestContact.FirstName + ' ' + latestContact.LastName).trim();
					maint.MaintenanceEmail = latestContact.Email;
					maint.MaintenancePhone = (latestContact.MobilePhone!=null) ? latestContact.MobilePhone : ((
						latestContact.Phone!=null) ? latestContact.Phone : null);
					hasMaintContact = true;
				}
			}
			if(!hasMaintContact){
				maint.MaintenanceName = (opp.CVA_Contact_First_Name__c + ' ' + opp.CVA_Contact_Last_Name__c).trim();
				maint.MaintenanceEmail = opp.CVA_Contact_Email__c;
				maint.MaintenancePhone = opp.CVA_Contact_Mobile__c;
			}
			return maint;
		}

		public inherited sharing class CvaMaintenanceInfo{
			public String MaintenanceName {get;set;}
			public String MaintenanceEmail {get;set;}
			public String MaintenancePhone {get;set;}
		}
    
        public SFWSSFrequestOppletter.CVAQuotes getCvaQuotes(Id oppId){
            SFWSSFrequestOppletter.CVAQuotes requestQuotes = new SFWSSFrequestOppletter.CVAQuotes();
            requestQuotes.CVAQuote = new List<SFWSSFrequestOppletter.CVAQuote>();
            Map<Id, Quote> quoteMap = new Map<Id, Quote>(
                [SELECT Id, Name, CVA_Serial_Number__c, CVA_Quote_Product__c  FROM Quote WHERE OpportunityId = :oppId]
            );
            //list<Quote>
            //system.debug('asdfasdf ' +quoteMap.keySet());
            Map<Id, List<SFWSSFrequestOppletter.QuoteOffer>> cvaOffers = getCvaQuoteOffers(quoteMap.keySet());
            //System.debug('line num 598 ===>' + cvaOffers);
            for(Id quoteId : quoteMap.keySet()){
                Quote quot = quoteMap.get(quoteId);
                SFWSSFrequestOppletter.CVAQuote cvaQuote = new SFWSSFrequestOppletter.CVAQuote();
                cvaQuote.CVASerialNo = quot.CVA_Serial_Number__c;
                cvaQuote.ModelNumber = quot.CVA_Quote_Product__c;
                cvaQuote.QuoteOffers = new SFWSSFrequestOppletter.QuoteOffers();
                cvaQuote.QuoteOffers.QuoteOffer = cvaOffers.get(quoteId);
                requestQuotes.CVAQuote.add(cvaQuote);
                //System.debug('line 608===>' + cvaQuote);
            }

            //system.debug(requestQuotes.CVAQuote);

            //System.debug('line 613'+ requestQuotes.cvaQuote);
            return requestQuotes;
        }
    
        public Map<Id, List<SFWSSFrequestOppletter.QuoteOffer>> getCvaQuoteOffers(Set<Id> quoteIds){
             Map<Id, List<SFWSSFrequestOppletter.QuoteOffer>> cvaOffers = new Map<Id, List<SFWSSFrequestOppletter.QuoteOffer>>();
            Map<Id, List<SFWSSFrequestOppletter.QuoteOffer>> cvaOffersToReturn = new Map<Id, List<SFWSSFrequestOppletter.QuoteOffer>>();
                
            for(Id qId : quoteIds){
              cvaOffers.put(qId, new List<SFWSSFrequestOppletter.QuoteOffer>());
             }
            // CVA_Discounts_Applied__c is added to query
            string offerquery = 'SELECT Id, Quote__r.CVA_Serial_Number__c,Quote__r.CVA_Quote_Product__c, Quote__c, Quote__r.OpportunityId, CVA_Description__c, CVA_Customer_Cost__c, CVA_Discounts_Applied__c, CVA_Value__c, CVA_Customer_Sales_Tax__c,CVA_Offer_Accepted__c FROM CVA_Quote_Offer__c Where';
             if (LetterRefClass.ClassName == '2'){

                offerquery = offerquery + ' CVA_Offer_Accepted__c = true and ';
            }
            offerquery = offerquery+ ' Quote__c IN :quoteIds ORDER BY CVA_Customer_Cost__c';
            list<CVA_Quote_Offer__c> cvaOfferList = database.query(offerquery);
            /*for(CVA_Quote_Offer__c cvaOffer : [
                SELECT Id, Quote__c, CVA_Description__c, CVA_Customer_Cost__c, CVA_Value__c, CVA_Customer_Sales_Tax__c, CVA_Offer_Accepted__c
                FROM CVA_Quote_Offer__c
                WHERE Quote__c IN :quoteIds
                ])*/


            for(CVA_Quote_Offer__c cvaOffer : cvaOfferList){
                SFWSSFrequestOppletter.QuoteOffer offer = new SFWSSFrequestOppletter.QuoteOffer();
                offer.SerialNo = cvaOffer.Quote__r.CVA_Serial_Number__c;
                offer.Model = cvaOffer.Quote__r.CVA_Quote_Product__c;
                offer.Description = cvaOffer.CVA_Description__c;
                offer.ValuedAt = ConverterUtil.toString(cvaOffer.CVA_Value__c);
               /* Decimal yourCost = cvaOffer.CVA_Customer_Cost__c;
                Decimal yourTax = cvaOffer.CVA_Customer_Sales_Tax__c;
                if(yourCost==null){
                    yourCost = 0;
                }
                if(yourTax==null){
                    yourTax = 0;
                }
                if(yourCost>0){
                    offer.YourCost = ConverterUtil.toString(yourCost + yourTax);    
                } else {
                    offer.YourCost = '0.00';
                }*/
                if (cvaOffer.CVA_Offer_Accepted__c){
                    offer.accepted = 'TRUE';
                }else{
                    offer.accepted = 'FALSE';
                }

                offer.CvaTax = ConverterUtil.toString(cvaOffer.CVA_Customer_Sales_Tax__c);
                offer.CvaCustomerCost = ConverterUtil.toString(cvaOffer.CVA_Customer_Cost__c);
                offer.CvaDiscountsApplied = ConverterUtil.toString(cvaOffer.CVA_Discounts_Applied__c);
                List<SFWSSFrequestOppletter.QuoteOffer> offers = cvaOffers.get(cvaOffer.Quote__c);
                offers.add(offer);
                cvaOffers.put(cvaOffer.Quote__c, offers);            
            }
            if (LetterRefClass.ClassName == '1'){
                for(Id qId : cvaOffers.keySet()){
                    if(cvaOffers.get(qId)!=null && !cvaOffers.get(qId).isEmpty()){
                        List<SFWSSFrequestOppletter.QuoteOffer> offers = new List<SFWSSFrequestOppletter.QuoteOffer>();
                        SFWSSFrequestOppletter.QuoteOffer acceptedOffer;
                        for(SFWSSFrequestOppletter.QuoteOffer offer : cvaOffers.get(qId)){
                            if(offer.Accepted=='TRUE' && acceptedOffer==null){
                                acceptedOffer = offer;
                                break;
                            }
                        }
                        if(acceptedOffer!=null){
                            offers.add(acceptedOffer);
                            cvaOffers.put(qId, offers);
                        }
                    }
                }
            }
             return cvaOffers;
 }


		public inherited sharing class LetterReference {
			public string Name{get;set;}
			public string Label{get;set;}
			public string Buyout_Type{get;set;}
			public string ClassName{get;set;}
			public string Company_Code{get;set;}
			public string Country_Code{get;set;}
			public boolean Is_Audit{get;set;}
			public boolean Is_Monthy_Audit{get;set;}
			public boolean Is_Repo{get;set;}
			public string Language{get;set;}
			public string Letter_Code{get;set;}
			public string Letter_Description{get;set;}
			public string Manual_Fields{get;set;}
			public string ObjectName{get;set;}
			public string Start_Hours{get;set;}

			public LetterReference(){}

			public LetterReference(SObject refclass){
				Map<String, Object> mappedFields = new Map<String, Object>();
                String objType;
                if(refclass!=null) {
					mappedFields = refclass.getPopulatedFieldsAsMap();
                    objType = refclass.getSObjectType().getDescribe().getName();
				}
				//System.debug('objType=' + objType);
				if(objType=='SB_Ref_Table__c'){
					this.Name = (String) mappedFields.get('Name');
				} else if(objType=='Letter_Reference_Table__mdt'){
					this.Name = (String) mappedFields.get('MasterLabel');
                } else {
                    this.Name = '';
				}
				//System.debug('Name=' + this.Name);
				this.Buyout_Type = (String) mappedFields.get('Buyout_Type__c');
				this.ClassName = (String) mappedFields.get('Class__c');
				this.Company_Code = (String) mappedFields.get('Company_Code__c');
				this.Country_Code = (String) mappedFields.get('Country_Code__c');
				this.Is_Audit = (Boolean) mappedFields.get('Is_Audit__c');
				this.Is_Monthy_Audit = (Boolean) mappedFields.get('Is_Monthly_Audit__c');
				this.Is_Repo = (Boolean) mappedFields.get('Is_Repo__c');
				this.Language = (String) mappedFields.get('Language__c');
				this.Letter_Code = (String) mappedFields.get('Letter_Code__c');
				this.Letter_Description = (String) mappedFields.get('Letter_Description__c');
				this.Manual_Fields = (String) mappedFields.get('Manual_Fields__c');
				this.ObjectName = (String) mappedFields.get('Object__c');
				this.Start_Hours = (String) mappedFields.get('Start_Hours__c');
			}
		}
    }