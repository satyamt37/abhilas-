public  class GC_OCA_OppLetterQueryUtil {
  
        public static String DEFAULT_DATE_FORMAT = 'MM/dd/yyyy';
        public static String FIRST = 'first';
       // public static String TRUE_1 = 'True';
        //public static String FALSE_1 = 'False';
        private static final string SignedAgreementNameCATHIRDLink = 'CA Signed Financial Disclosure';

        public SFWSSFrequestOppletter.OpportunityLetterRequestType populateToClass(string selectedLetterType,id ocaId,id Qtid, List<QuoteLineItem> QIList,SB_Ref_Table__c refClass, 
                                                                                   Opportunity_Letter__c OpportunityLetter){
            return populateToClass(selectedLetterType,ocaId,Qtid,QIList,refClass,OpportunityLetter,'');
        }

        public SFWSSFrequestOppletter.OpportunityLetterRequestType populateToClass(string selectedLetterType,id ocaId,id Qtid, List<QuoteLineItem> QIList,
                                                                                   SB_Ref_Table__c refClass, Opportunity_Letter__c OpportunityLetter,String methodName)
            {
                SFWSSFrequestOppletter.OpportunityLetterRequestType requestdata = new SFWSSFrequestOppletter.OpportunityLetterRequestType();
             
                requestdata.Letter = PopulateLetterdata(refClass,ocaId,methodName);
              
                if(selectedLetterType.contains('OCA')){  
                    Online_Credit_Application__c  oca = GC_OnlineCreditAppController.getOCAById(ocaId);  
                    //Online_Credit_Application__c oca = QueryOCAData(OppId);            
                    string parentType = 'Online_Credit_Application__c';
                    list<string> parentId = new list<string>();
                    parentId.add(oca.Id);
                    requestdata.OCA = new SFWSSFrequestOppletter.OCA();
                    requestdata.OCA.PrimaryApplicant = new SFWSSFrequestOppletter.PrimaryApplicant();
                    Online_Credit_Application_Owner__c primeOwner = new Online_Credit_Application_Owner__c();
                    if (oca.Are_you_oca_owner__c == true){
                        primeOwner = getPrimeOwner(oca.Id);
                        parentType = 'OCA_Related_Party__c';
                        parentId.clear();
                        parentId.add(primeOwner.Id);
                    }
                    Map<Id, Signed_Agreement__c> sagMap = getTerms (parentId, parentType);
                    Signed_Agreement__c sag = new Signed_Agreement__c();
                    requestdata.OCA = populateOCAinfo (oca);    
                    system.debug('coming here point 0');        
                    if (oca.Are_you_oca_owner__c == true){
                        system.debug('coming here point 1');
                        requestdata.OCA.PrimaryApplicant = populatePrimeApplicantFromOwner(primeOwner);
                        sag = sagMap.get(primeOwner.Id);
                    }else{

                        requestdata.OCA.PrimaryApplicant = populatePrimeApplicantFromContact(oca.Business_Contact__r,ocaId);
                        sag = sagMap.get(oca.Id);
                    }
        
                    System.debug('MyObject' + sag);
        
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
        
                        for (Online_Credit_Application_Owner__c c: coAppList){
                            boolean shouldProcess = true;
        
                            if(c.Is_Primary__c == true){
                                shouldProcess = false;
                            } 
        
                            if (c.isJointAppCoapp__c == false && GC_Utility.isDealerPortalUser() == true){
                                shouldProcess = false;
                            }
        
                            if(shouldProcess==true){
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
                     
                    }
                }
                if (Qtid != null){
                    Quote Quo = QueryQuoteData (Qtid,refclass);
                    requestdata.Quote = new SFWSSFrequestOppletter.Quote();
                    requestdata.Quote = PopulateQuoteinfo(Quo);
                }       
                
                system.debug('MKR : we are good here line 14');
               
                if (QIList!= null && QIList.size()>0){
                    requestdata.Quote.QuoteLineItems = new SFWSSFrequestOppletter.QuoteLineItems();
                    requestdata.Quote.QuoteLineItems.QuoteLineItem = this.BuildQLIs(QIList,refclass, Qtid);
                }        
                system.debug('MKR :we are not good when comes here lne 15');
                //requestdata.
                
                      return requestdata;
        
            }
        
        
            public SFWSSFrequestOppletter.Quote PopulateQuoteinfo(Quote Quo)
            { 
                SFWSSFrequestOppletter.Quote result = new SFWSSFrequestOppletter.Quote();
                result.ProductName = Quo.Product__r.name;
                result.Pfamily= Quo.Product__r.Family;
                result.CVASerialNo = Quo.CVA_Serial_Number__c;
                return result;
            }
            public SFWSSFrequestOppletter.Letter PopulateLetterdata(SB_Ref_Table__c letterinfo,id ocaId, String methodName)
            { 
                SFWSSFrequestOppletter.Letter result = new SFWSSFrequestOppletter.Letter();
                result.RequestId = '' + System.currentTimeMillis();
                result.CountryCode = letterinfo.Country_Code__c; 
                result.CompanyCode = letterinfo.Company_Code__c;
                result.LetterCode = letterinfo.Letter_Code__c;
                if(result.LetterCode == 'USCUSTVALUEAGRNEPPEX') {
                result.StartHours = letterinfo.Start_Hours__c; // Added for ALM 3167 by Avinash
                }
                result.LetterDescription = letterinfo.Letter_Description__c;
                System.debug('you are in Populate letterdata Request id is');
                system.debug(result.RequestId);
                Online_Credit_Application__c oca =  GC_OnlineCreditAppController.getOCAById(ocaId);
              // added by ankita for 1st and 2nd call 
             
                    if(oca.Financial_Disclosure__c == false && methodName == FIRST){
                        result.LOOKUP_IVORY = True;
                    }else{
                        result.LOOKUP_IVORY = False;
                    }
            system.debug( 'result.LOOKUP_IVORY' +  result.LOOKUP_IVORY);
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
            
            public list<SFWSSFrequestOppletter.QuoteLineItem> BuildQLIs (List<QuoteLineItem> Qlilist , SB_Ref_Table__c refclass, id Qtid)
            { 
                list<SFWSSFrequestOppletter.QuoteLineItem> result = new list<SFWSSFrequestOppletter.QuoteLineItem>();
                try{
                
                List<QuoteLineItem> ListofQLIs = this.QueryQLIsData( Qlilist ,  refclass,  Qtid);
                for (QuoteLineItem QLI : ListofQLIs)
                {
                    SFWSSFrequestOppletter.QuoteLineItem QLIrecord = PopulateQueryQLIsData(QLI);
                    result.add(QLIrecord); 
                    system.debug('Kranthi suprer QuoteLineItem record is +' + result);
                }
                }
                         catch(Exception e)
                {
                    system.debug('Kranthi you got error : something went wrong in BuildQLIs');
                    System.debug(e.getMessage());
                    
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
                list<Online_Credit_Application__c> tempOCA = [select toLabel(Product_Family__c) from Online_Credit_Application__c where id =:oca.Id];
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
                result.Industry = oca.Account__r.OCA_Industry__c;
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
              //  result.CreditLimit= oca.Credit_Amount__c;
                result.CreditLimit= GC_OCA_TermsAndConditionsController.getCreditAmount(oca);
                result.BillingPreference= oca.Billing_Preference__c;
                result.AuthorizedUserName= oca.Additional_Authorized_User_Name__c;
                result.DescriptionOfBusiness= oca.Account__r.Description;
                result.IsPORequired= oca.PO_Required__c;
                result.BusinessPhoneNumber= oca.Business_Phone__c;
                result.PriorBankruptcy= oca.Prior_Bankruptcy__c;
                result.BankruptcyDescription= oca.Bankruptcy_Description__c;
                if(oca.OCA_Submitted_Date__c !=null){ 
                result.SubmittedDate= getDateFormatted(oca.OCA_Submitted_Date__c);
                }
                //result.SubmittedDate= oca.OCA_Submitted_Date__c.format();
                //result.MachinePurpose 
              system.debug('>>>>submitted date'+ result.SubmittedDate);
                //added by ankita for new integration calculation (1st call) 19549;
                // result.USE_PRICING_FLOW = TRUE;
                // result.USER_ESIGN_COMPLETE = FALSE;
                if(oca.Financial_Disclosure__c == true){
                result.APR = oca.APR_responseTag__c;
                result.EstFinCharge = oca.EstFinCharge_responseTag__c;
                result.EstTotalPay = oca.EstTotalPay_ResponseTag__c;
                result.Term = oca.Term_ResponseTag__c;
                result.CreditLimit= GC_OCA_TermsAndConditionsController.getCreditAmount(oca);
                }
                result.MergeDocumentsFlag = oca.Sent_to_eDocs_for_eSignature__c;//need to send true for customer pdf
              //  system.debug( 'result.APR' +  result.APR + 'oca.APR_responseTag__c' + oca.APR_responseTag__c);
              //  system.debug( 'result.EstFinCharge' +  result.EstFinCharge + 'oca.EstFinCharge_responseTag__c' + oca.EstFinCharge_responseTag__c);
              //  system.debug( 'result.EstTotalPay' +  result.EstTotalPay + 'oca.EstTotalPay_ResponseTag__c' + oca.EstTotalPay_ResponseTag__c);
              //  system.debug( 'result.Term' +  result.Term + 'oca.Term_ResponseTag__c'+ oca.Term_ResponseTag__c );
              //  system.debug( ' result.CreditLimit ' +   result.CreditLimit + 'oca.Credit_Amount__c' + oca.Credit_Amount__c);
                return result;
            }
        
            public static string getDateFormatted(Date input){
                system.debug('input'+input);
                string theDate = '';
                string st = ('00' + input.month());
                theDate = st.right(2);
                st = ('00' + input.day());
                theDate = theDate + '/' + st.right(2);
                st = ('0000' + input.year());
                theDate = theDate + '/' + st.right(4);
        
                System.debug(theDate);
                return theDate;
            }
            
            public SFWSSFrequestOppletter.PrimaryApplicant populatePrimeApplicantFromOwner (Online_Credit_Application_Owner__c owner)
            {
                SFWSSFrequestOppletter.PrimaryApplicant result = new SFWSSFrequestOppletter.PrimaryApplicant();
                system.debug('coming here point 2');
                result.ApplicantType = owner.Co_Applicant_Type__c;
                System.debug('>>>>>> owner.IP Address' + owner.PrimaryApp_IP_Address__c);
                System.debug('>>>>>> owner.IP Address' + owner.Drivers_License_State__c);
                result.PrimaryAppDateSigned = owner.PrimaryApp_Date_Signed__c +'';
                result.PrimaryAppIP = owner.PrimaryApp_IP_Address__c;
                
                result.FirstName = owner.Contact__r.FirstName;
                result.LastName = owner.Contact__r.LastName;
                result.Email = owner.Contact__r.email;
                if (owner.Is_this_a_mobile_phone__c == 'Yes'){
                    result.MobilePhone = owner.Contact__r.MobilePhone;
                }else{
                    result.MobilePhone = owner.Contact__r.Phone;
                }
                result.OwnershipPercentage = string.valueof(owner.of_Ownership__c);
                result.DOB = owner.Date_of_Birth__c;
                result.IsHomeOwner = owner.Are_you_a_Homeowner__c;
                result.DriversLicense = owner.Drivers_Licence_Number__c;
                result.DlState = owner.Drivers_License_State__c;
                result.Address = owner.Contact__r.MailingStreet;
                result.Country = owner.Contact__r.MailingCountry;
                result.City = owner.Contact__r.MailingCity;
                result.State = owner.Contact__r.MailingState;
                result.PostalCode = owner.Contact__r.MailingPostalCode;
                result.Title = owner.contact__r.title;
                result.MiddleName = owner.Contact__r.Middle_Name__c;
                System.debug('>>>>>> owner.Is_this_a_mobile_phone__c' + owner.Is_this_a_mobile_phone__c);
                result.IsMobile = owner.Is_this_a_mobile_phone__c;
                // need to check this. commented currently
                result.SocialSecurityNumber= owner.Social_Security_Number__c;
                result.HasPreviousAddress = owner.Have_you_resided_at_this_address_for_3__c;
                result.PreviousAddress = owner.Previous_Home_Street__c;
                result.PreviousCity = owner.Previous_Home_City__c;
                result.PreviousState = owner.Previous_Home_State__c;
                result.PreviousCountry = owner.Previous_Home_Country__c;
                result.PreviousPostalCode = owner.Previous_Home_Postal_Code__c;
                result.SocialSecurityNumber = owner.Social_Security_Number__c;
               // result.ApplicantSerialNum = owner.Applicant_Serial_Number__c;
              //  result.Occupation = owner.Occupation__c;
                //added by ankita for adding signed disclosure field val
               
                result.ApplicantSignedDisclosure = owner.Signed_Disclosure__c;
                //  System.debug('>>>>>> owner.Is_this_a_mobile_phone__c' + owner.Is_Primary__c+'val '+result.applicantSignedDisclousre);
                return result;
            }
            
            public SFWSSFrequestOppletter.PrimaryApplicant populatePrimeApplicantFromContact (Contact businessContact,Id ocaId)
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
                
                 Online_Credit_Application_Owner__c primeOwner = new Online_Credit_Application_Owner__c();
                 primeOwner = getPrimeOwner(ocaId);
                result.ApplicantSignedDisclosure = primeOwner.Signed_Disclosure__c;
                system.debug('at line 317'+result.ApplicantSignedDisclosure);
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
        
                return result;
            }
            
            ////querying required data
           /* public opportunity QueryOppData (id Oppid)
            {
                opportunity opp =   [select id,Dealer__r.name,CloseDate,Country__c,CVA_Reference_Number__c,Machine_Description__c,Account.CVA_City_Tax__c,
                                     Account.CVA_County_Tax__c,Account.CVA_State_Tax__c,Account.Name,Account.Phone,Account.Contact_Email__c,
                                     Account.BillingStreet,Account.BillingCity,Account.BillingState,Account.BillingPostalCode,Dealer__r.Dealer_Code_del__c,
                                     Dealer__r.BillingStreet,Dealer__r.BillingCity,Dealer__r.BillingState,Dealer__r.BillingPostalCode,Dealer__r.Account_Country__c from opportunity where id=:Oppid ];  
                return opp;
            }
            
            public Online_Credit_Application__c QueryOcaData (id Oppid)
            {
                Online_Credit_Application__c oca =  [select id, name from Online_Credit_Application__c where opportunity__c =: Oppid];  
                oca = GC_OnlineCreditAppController.getOCAById(oca.Id);
                return oca;
            }*/
            
            public Online_Credit_Application_Owner__c getPrimeOwner (id ocaId){
                Online_Credit_Application_Owner__c primeOwner = new Online_Credit_Application_Owner__c();
                list<Online_Credit_Application_Owner__c> primeOwnerList = new list<Online_Credit_Application_Owner__c>();
                primeOwnerList = GC_OnlineCreditAppController.queryOwnerList (ocaId, false);
                
                if (primeOwnerList.size() > 0){
                    primeOwner = primeOwnerList[0];
                }
                return primeOwner;
            }
            
            public list<Online_Credit_Application_Owner__c> getCoAppList (id ocaId){        
                list<Online_Credit_Application_Owner__c> coAppList = new list<Online_Credit_Application_Owner__c>();
                coAppList = GC_OnlineCreditAppController.queryOwnerList (ocaId, false);        
                return coAppList;
            }
            
            public Map<Id,Signed_Agreement__c> getTerms (list<id> parentId, string parentType){
                list<Signed_Agreement__c> sag = new list<Signed_Agreement__c>();
                map<Id, Signed_Agreement__c> result = new map<id, Signed_Agreement__c>();
                string query = 'select id, Dealer_Agreement__c, createddate, Signed_Name__c, Online_Credit_Application__c, OCA_Related_Party__c from Signed_Agreement__c where ';
                query = query + parentType + ' IN: parentId';
                sag = database.query(query);
                for (Signed_Agreement__c s: sag){
                    if (parentType == 'Online_Credit_Application__c'){
                        result.put(s.Online_Credit_Application__c, s);
                    }else{
                        result.put(s.OCA_Related_Party__c, s);
                    }
                    
                }
                return result;
            }
            
            
            public Quote QueryQuoteData(id Qtid ,SB_Ref_Table__c refclass )
            { 
                Quote result = new Quote();
                try{
                string Quotequery = ' select id , Product__r.name ,Product__r.Family,CVA_Serial_Number__c,OpportunityId from Quote';
                string wherecondition = ' ';
                if (refclass.Class__c == '7')
                { 
                 wherecondition =  ' where id = :Qtid ' ; 
                }
              
                    Quotequery = Quotequery + wherecondition;
                result =  Database.query(Quotequery);
                    
                    system.debug(' Quotequery result is  ' + result);
            }
                 catch(Exception e)
                {
                    system.debug('you got error : something went wrong in Queryquotedata');
                    System.debug(e.getMessage());
                    
                }
                return result ; 
            }
            public List<QuoteLineItem> QueryQLIsData ( List<QuoteLineItem> Qlilist , SB_Ref_Table__c refclass, id Qtid  )
            {
                List<QuoteLineItem> result = new List<QuoteLineItem>();
                 try{ 
                     system.debug('ref class = ' + refclass.Class__c);
                      //SP 2901
                      string QLIquery = 'select id ,Terms__c ,Hours__c  ,PrevMainParts__c,UnitPrice,Digital__c, EPP__c,Product2id from Quotelineitem';
                     string wherecondition = ' ';
                     if (refclass.Class__c == '7'){ 
                         wherecondition =  ' where id IN:Qlilist ';
                         
                     }
                      else {
                          wherecondition = ' where Quoteid =:Qtid' ; 
                              }
                     QLIquery = QLIquery + wherecondition;
                     result = Database.query(QLIquery);
                     system.debug('QueryQLIsData is ' + QLIquery );
                     system.debug('QueryQLIsData result is ' + result );
            }   
                catch(Exception e)
                {
                    system.debug('Kranthi you got error : something went wrong in queryQLIsdata');
                    System.debug(e.getMessage());
                    
                }
                        
                        return result;
            }

//         public static boolean getSignDisclosureRecord(String ocaId){
//         try{
//         list<Online_Credit_Application_Owner__c> primeOwner = new list<Online_Credit_Application_Owner__c>();
//        // List<Online_Credit_Application_Owner__c> ocaOwner = GC_OnlineCreditAppController.getOwnersByOCAId(ocaId);
//         primeOwner = [select id, Signed__c, Online_Credit_Application__c from Online_Credit_Application_Owner__c where Online_Credit_Application__c =: ocaId and is_Primary__c = true WITH SECURITY_ENFORCED];
//       //   System.Debug(' ocaOwner 549'+primeOwner);
//         List<Signed_Agreement__c> sag = new List<Signed_Agreement__c>();
//         if(primeOwner.size()>0){
//           sag = [SELECT Id  FROM Signed_Agreement__c 
//                                             WHERE OCA_Related_Party__c =:primeOwner[0].Id WITH SECURITY_ENFORCED];
//         // System.Debug(' sag 556'+sag);
//                }
//         //added by ankita to check pdf from oca object if isprimary is false 
//         else {
//          sag = [SELECT id from Signed_Agreement__c where Online_Credit_Application__c =:ocaId WITH SECURITY_ENFORCED]; 
//        //    System.Debug(' sag 560'+sag);
//       }
//         //List<Attachment> attachment = [SELECT Id,Name FROM attachment WHERE (ParentId =: sag[0].Id) AND (Name =: SignedAgreementCAFirstLink) AND (Name =: SignedAgreementNameCASecondLink)];
//         List<Attachment> attachment = [SELECT Id,Name FROM attachment WHERE (ParentId =: sag[0].Id) WITH SECURITY_ENFORCED];
//         // System.Debug(' attachment 554'+attachment.size());
//         system.debug('check the sts 497'+attachment.size());
//         String signedDisclosure;
//         if(attachment.size()>0){
//             for (attachment att : attachment) {
//                 // System.debug('attachment 558'+att);
//                 // System.debug('attachment Name'+att.Name);
//                 if (att.Name.contains(SignedAgreementNameCATHIRDLink)){
//                     system.debug('check the sts 504');
//                     signedDisclosure = SignedAgreementNameCATHIRDLink;
//                 }
//             }
//         }
//         system.debug('check the sts 507'+signedDisclosure);
//         if(!string.isBlank(signedDisclosure)){
//             return true;

//         }
//         system.debug('check the sts 511');
           
            
//         }
    
//     catch(Exception e){
//         system.debug(e.getMessage());
//         system.debug('Error at '+e.getMessage()+' at line '+e.getStackTraceString()); 
//     }
//     return false;
// }
    }