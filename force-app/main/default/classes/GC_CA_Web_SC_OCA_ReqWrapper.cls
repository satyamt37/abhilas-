public with sharing class GC_CA_Web_SC_OCA_ReqWrapper{
    
    public application application{get;set;}
    public companyInformation companyInformation{get;set;}
    public list<customerInformation> customerInformation{get;set;}
    public list<applicant> applicant{get;set;}
	//public list<balanceTransfer> balanceTransfer{get;set;}

    public GC_CA_Web_SC_OCA_ReqWrapper(){
        
    }
    
    public class userAttributes{
        public String sequenceNumber{get;set;}
        public list<users> users{get;set;}
        
        public userAttributes(){
            sequenceNumber = '01';
            users = new List<users>();
        }
    }
    
    public class users{
        public String userId{get;set;}
        public String value{get;set;}
        public String code{get;set;}
        
        public users(string userId, string value, string code){
            this.userId = userId;
            this.value = value;
            this.code = code;
        }
    }
    
    public class application{
        public String dataDisplayId{get;set;}
        public String strategyId{get;set;}
        public String processingModel{get;set;}
        public correspondenceAddressIds correspondenceAddressIds{get;set;}
        public String dateApplicationReceived{get;set;}    
        public list<userAttributes> userAttributes{get;set;}
        public String applicantSigned{get;set;}
        //public String miscprocessingModel{get;set;}
        //public autoPayment autoPayment{get;set;}        
        // public String mockApplication{get;set;}      
    }
    
    public class companyInformation{
        public String companyType{get;set;}
        public String invoiceBilling{get;set;}
        public String type{get;set;}
        public String cycle{get;set;}
        public String multipleProductCodesAllowed{get;set;}
        public totalBusinessReporting totalBusinessReporting{get;set;}
        public String billingType{get;set;}
        public String reissueLevel{get;set;}
        public String multipleClientProductCodesAllowed{get;set;}
        public String statement{get;set;}
        public String embossCompanyName{get;set;}
        public String defaultCompanyAddress{get;set;}
        public String currencyV{get;set;}
        public String ownership{get;set;}
        public authorizedContactInformation authorizedContactInformation{get;set;}
        public String PD{get;set;}
        public String CRR{get;set;}
        public String Classification{get;set;}
        public String codigoRazon1{get;set;}
        public String codigoRazon2{get;set;}
        public String codigoRazon3{get;set;}
        public String codigoRazon4{get;set;}
        //  public String companyId{get;set;}
        //  public String parentCompanyId{get;set;}   
        //  public String rewardsAtIndividualLevel{get;set;}
        //  public processingModel processingModel{get;set;}     
        //  public String participateInRewardsProgram{get;set;}
        //  public String postIndividualPayments{get;set;}
        //  public String standardIndustryCode{get;set;}       
        //  public String masterAccountCode{get;set;}
    }
    
    public class customerInformation{
        public String applicantId{get;set;}
        public account account{get;set;} 

    }
    
    public class applicant{
        // public list<checking> checking{get;set;}
        public String ssn{get;set;}
       // public String curf{get;set;}
        public String type{get;set;}
        public String emailAddress{get;set;}
        public String language{get;set;}
        public String requestedLimit{get;set;}
        public String dateOfBirth{get;set;}
        public phoneNumber phoneNumber{get;set;}
        public String deliveryType{get;set;}
        public String nationality{get;set;}
        public list<address> address{get;set;}
        public name name{get;set;}
        public income income{get;set;}
        public list<employer> employer{get;set;}
        public String relationship{get;set;}
        public String applicantId{get;set;}
        public String ownerPercent {get;set;}
        public Integer numberOfCards{get;set;}
        public userInfo userInfo{get;set;}
        public list<customerAttributes> customerAttributes{get;set;}
        // public list<income> income{get;set;}
       

    
    }

    public class customerAttributes{
        public String attributeId{get;set;}
        public String value{get;set;}     
    }

    //for Annual Income
    public class income{
        // public amount amount{get;set;}
        public list<amount> amount{get;set;}
        //public String currencyV {get;set;}       
    }

    public class userinfo{
        public list<userFive> userFive{get;set;}
        public list<userOne> userOne{get;set;}
    }
       // user five
    public class userFive{
        public string value{get;set;}
        public string code{get;set;}
    }
    public class userOne{
        public string value{get;set;}
        public string code{get;set;}
    }
    
    public class userData{
        public String id{get;set;}
        public String value{get;set;}

    }
    
    public class totalBusinessReporting{       
        public String reportingIndicator{get;set;}
        public String cycleIndicator{get;set;}
        public String defaultIndicator{get;set;}
        public String unitProcessingModel{get;set;}
      //  public list<levels> levels{get;set;} 
      
        public totalBusinessReporting(){
             reportingIndicator='';
             cycleIndicator='';
             defaultIndicator='';
             unitProcessingModel='NO';
        }
            
    }
    public class termsDisclosureInformation{
        public alternateDisclosure alternateDisclosure{get;set;}
        public String groupId{get;set;}
    }
    public class processingModel{
        public String bulkShipment{get;set;}
        public String statement{get;set;}
        public String groupAuthorization{get;set;}
        public String invoiceBilling{get;set;}
        public String statementSort{get;set;}
        public String productCode{get;set;}
        public String individualAuthorization{get;set;}
    }

    public class phoneNumber{
        public String cell{get;set;}
        public String home{get;set;}
        public String fax{get;set;}
    }

    public class payee{
        public address address{get;set;}
        public String accountNumber{get;set;}
        public String recipientName{get;set;}
    }
    public class ownerInformation{
        public String line1{get;set;}
        public String stateProvince{get;set;}
        public String dateOfBirth{get;set;}
        public String postalCode{get;set;}
        public String line3{get;set;}
        public String countryCode{get;set;}
        public String line2{get;set;}
        public String city{get;set;}
        public String nationality{get;set;}
        public String line4{get;set;}
    }
    public class name{
        public String middle{get;set;}
        public String last{get;set;}
        public String secondLastName{get;set;}//

     //   public String prefix{get;set;}
     //   public String suffix{get;set;}
        public String type{get;set;}
        public String first{get;set;}
        public String fullName{get;set;}
        public String nameOnCard{get;set;}
        
        public name(){
       //     prefix='';
       //     suffix='';
            first=' ';            
            middle=' ';
            last=' ';
            type='';
            fullName='';
            nameOnCard=' ';            
        }            
    }
    
    public class loyaltyRewards{
        public String isEnrolled{get;set;}
        public String overRideARQ{get;set;}
        public String rewardsProgramId2{get;set;}
        public String earnedAt{get;set;}
        public String rewardsProgramId1{get;set;}
    }
    public class levels{
        public String value{get;set;}
        public String id{get;set;}
    }
  
    public class employer{
       // public address address{get;set;}
        public String name{get;set;}
        public String nameOnCard{get;set;}
        public businessPhone businessPhone{get;set;}
        public String type{get;set;}
    }
    public class correspondenceAddressIds{
        public String statement{get;set;}
        public String card{get;set;}
        public String generalCorrespondence{get;set;}
    }
    public class checking{
        public String routingNumber{get;set;}
        public String type{get;set;}
        public String accountNumber{get;set;}
        public String financialInstitutionCountryCode{get;set;}
    }
    public class cashInformation{
        public String amount{get;set;}
        public String cashMethod{get;set;}
    }
    public class businessPhone{
        public String extension{get;set;}
        public String phoneNumber{get;set;}
    }
    public class balanceTransfer{
        public payee payee{get;set;}
        public String amount{get;set;}
    }
    public class autoPayment{
        public String misc{get;set;}
        public String processingModel{get;set;}
    }
    public class amount{
        public String value{get;set;}
        public String frequency{get;set;}
    }
    public class alternateDisclosure{
        public String groupId{get;set;}
    }
    public class address{
        public String city{get;set;}
        public String countryCode{get;set;}
        public String postalCode{get;set;}
        public String description{get;set;}
        public String stateProvince{get;set;}
        public String type{get;set;}
        public String overrideAddressValidation{get;set;}
        public String line1{get;set;}
        public String line4{get;set;}
        public String addressId{get;set;}
        public String contactName{get;set;}
        public String yearsAtAddress{get;set;}  
       // public String line3{get;set;}
       // public String county{get;set;}
       // public String line2{get;set;}     
    }
    
    public class accountAttributes{
        public String value{get;set;}
        public String attributeId{get;set;}
    }
    public class account{
        // public String owner{get;set;}
        public String accountType{get;set;}
        public String businessName{get;set;}
        public String clientProductCode{get;set;}       
        public totalBusinessReporting totalBusinessReporting{get;set;}
        public String productCode{get;set;}
        public String nameOnCard{get;set;}
        public correspondenceAddressIds correspondenceAddressIds{get;set;}
        public providerInformation providerInformation{get;set;}
        public String branch{get;set;}
        public String percentOwnership {get;set;}
        public String primaryStatus{get;set;} 
        public String occupation{get;set;} 
        public list<accountAttributes> accountAttributes{get;set;}
  
       /* 
        public ownerInformation ownerInformation{get;set;}
        public String userCode{get;set;}       
        public String primaryStatus{get;set;}    
        public String guarantorName{get;set;}
        public cashInformation cashInformation{get;set;}      
        public String tokenProcessingModel{get;set;}
        public list<accountAttributes> accountAttributes{get;set;}
        public String percentLiability{get;set;}
        public String acquisitionStrategyCode{get;set;}
        public String percentCash{get;set;}
        public list<userData> userData{get;set;}
        public termsDisclosureInformation termsDisclosureInformation{get;set;}
        public loyaltyRewards loyaltyRewards{get;set;}
         */     
    }
    public class providerInformation{
        public String id1{get;set;}
    }

    public class authorizedContactInformation{
        public String contactPhone3{get;set;}
    }

}