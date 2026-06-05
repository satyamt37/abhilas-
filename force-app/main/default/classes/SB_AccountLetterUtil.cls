public with sharing class SB_AccountLetterUtil {

    public static String DEFAULT_DATE_FORMAT = 'MM/dd/yyyy';
    private SB_AccountQueryUtil queryUtil = new SB_AccountQueryUtil();
    
    
    public salesforcerequestdocumentSfaccountreque.SFAccountRequest getXMLRequest(SB_Account_Letter__c acctLetter,  Letter_Reference_Table__mdt letterDetails, list <Asset__c> assetList,list<Contract_c__c> contractList)
    {
        system.debug('the acct letter type is: ' + acctLetter.Letter_Type__c);
        salesforcerequestdocumentSfaccountreque.SFAccountRequest result = new salesforcerequestdocumentSfaccountreque.SFAccountRequest();
        salesforcerequestdocumentSfaccountreque.SFLetters sfletter = new salesforcerequestdocumentSfaccountreque.SFLetters();
        salesforcerequestdocumentSfaccountreque.Letter letterClass = new salesforcerequestdocumentSfaccountreque.Letter();
        
        try  
        {
            
            String userid = UserInfo.getUserId();
            
            User currentUser = [select Name , Email , Phone from User where Id =: userid  WITH USER_MODE];
            
            queryUtil.populateToClass(acctLetter, letterDetails, sfletter, assetList,contractList);
			
            
            if (acctLetter.Audit_Date__c != null){
                letterClass.AuditDate = ConverterUtil.toString(acctLetter.Audit_Date__c, DEFAULT_DATE_FORMAT);
            }
            else{
            
                letterClass.AuditDate = ConverterUtil.toString(system.today(), DEFAULT_DATE_FORMAT);
            }
            letterClass.CompanyCode = letterDetails.Company_Code__c;
            letterClass.CountryCode = letterDetails.Country_Code__c;
            letterClass.LetterCode = letterDetails.Letter_Code__c;
            letterClass.LetterDescription = letterDetails.Letter_Description__c;
            letterClass.RequestId = '' + System.currentTimeMillis();
            if (currentUser.Phone!= null){letterClass.UserPhone = currentUser.Phone.replaceAll('[^0-9]', '');}//1673
            letterClass.Address1 = acctLetter.Address1__c;
            LetterClass.Address2 = acctLetter.Address2__c;
            LetterClass.CompanyName = acctLetter.Company_Name__c;
            LetterClass.AgencyName = acctLetter.Agency_Name__c; //1454 START
            LetterClass.RepossessionType = acctLetter.Repossession_Type__c;
            LetterClass.ActionTaken = acctLetter.Action_Taken__c;
            LetterClass.AdditionalComments = acctLetter.Additional_Comments__c;
            LetterClass.RepossessionCoordinator = acctLetter.Repossession_Coordinator__c;//1454 END
            letterClass.UserName = currentUser.Name;
            letterClass.UserEmail = currentUser.Email;
            letterClass.ContactName = acctLetter.Contact_Name__c ;
            letterClass.SLP = acctLetter.Select_Letter_Province__c ;//ALM2432_2433
            letterClass.Rent = ConverterUtil.toString(acctLetter.Rent__c);//2942
            letterClass.DealerThirdParty = acctLetter.Dealer_ThirdParty__c; //3109
            LetterClass.LeaseExtensionReturntoLessor = acctLetter.Lease_Extension_Return_to_Lessor__c; //3109
            letterClass.Datefield = ConverterUtil.toString(acctLetter.Date__c, DEFAULT_DATE_FORMAT);//3015 
            letterClass.Auditor = acctLetter.Auditor__c;   // MED 60063 Changes - SM
            letterClass.EstimatedPaymentDate = ConverterUtil.toString(acctLetter.Estimated_Payment_Date__c, DEFAULT_DATE_FORMAT);
            letterClass.LateChargeAmount = ConverterUtil.toString(acctLetter.Late_Charge_Amount__c);
            letterClass.ContactEmail = acctLetter.Contact_Email__c;
            letterClass.InvoiceNumber = ConverterUtil.toString(acctLetter.Invoice_Number__c); //52270
            letterClass.Details = acctLetter.Details__c; //52270
            letterClass.Amount = ConverterUtil.toString(acctLetter.Amount__c); //52270
            letterClass.TotalAmount = ConverterUtil.toString(acctLetter.Total_Amount__c); //52270
            letterClass.PaymentDate = ConverterUtil.toString(acctLetter.Payment_Date__c, DEFAULT_DATE_FORMAT); //52270
           	letterClass.Spese = ConverterUtil.toString(acctLetter.Spese__c);
            letterClass.ComReclRecImpag = acctLetter.Com_Recl_Rec_Impag__c;
            letterClass.CapitaleResiduoAllaDatade = ConverterUtil.toString(acctLetter.Capitale_residuo_alla_data_de__c);
            letterClass.Gestionesinistri = ConverterUtil.toString(acctLetter.Gestione_sinistri__c); // MED SV2 Changes
            letterClass.Intdimora = ConverterUtil.toString(acctLetter.Int_di_mora__c); // MED SV2 Changes
            letterClass.Premioassicurativoperannualitincor = ConverterUtil.toString(acctLetter.Premio_assicurativo_per_annualit_in_cor__c);
            letterClass.SpeseLegali = ConverterUtil.toString(acctLetter.Spese_Legali__c); // MED SV2 Changes
            letterClass.Vostriversamentiinacconto = ConverterUtil.toString(acctLetter.Vostri_versamenti_in_acconto__c); // MED SV2 Changes
            letterClass.PagamentoCompagniaassicurazioni = ConverterUtil.toString(acctLetter.Pagamento_Compagnia_assicurazioni__c);
            letterClass.CalculodeJuros = ConverterUtil.toString(acctLetter.C_lculo_de_Juros__c);// MED SV2 Changes
            letterClass.Comisindedevolucin = ConverterUtil.toString(acctLetter.Comisi_n_de_devoluci_n__c);// MED SV2 Changes
            letterClass.AsOfDate = ConverterUtil.toString(acctLetter.As_Of_Date__c, DEFAULT_DATE_FORMAT); // MED 60063 Changes - SM
            letterClass.QuotaInteressiFinanziariMaturatiDal = ConverterUtil.toString(acctLetter.Quota_interessi_finanziari_maturati_dal__c);
            letterClass.SignatureDate = ConverterUtil.toString(acctLetter.Signature_Date__c, DEFAULT_DATE_FORMAT); // US 63918 - SM - Add Security check
			letterClass.DueDate = ConverterUtil.toString(acctLetter.Due_Date__c, DEFAULT_DATE_FORMAT); //US 63918 - SM - Add Security check
            letterClass.LetterUsage = ''; //
            if(acctLetter.Letter_Type__c.contains('Burofax') && letterDetails.Letter_Code__c != 'ESLNBUROFAXLTR'){ // Burofax Letters 
                letterClass.LetterUsage = 'BUROFAX';
            }
            else
            {
                 letterClass.LetterUsage = '';
            } 
            sfletter.Letter = letterClass;
        
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }
        
        system.debug ('the class result you get is: ' + sfletter);
        
        result.SFLetters = sfletter;
        
        return result;  
    }
}