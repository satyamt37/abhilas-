public class GC_OCA_BusinessVerifyResponseWrapper {
    public tinValidationResult tinValidationResult{get;set;}
    public commercialBusinessVerificationReport commercialBusinessVerificationReport{get;set;}
    public String customerReferenceNumber{get;set;}
    public String identityNumberEIN{get;set;}
    public String correlationId{get;set;}
    public status status{get;set;}
    public String transactionId{get;set;}

    public class commercialBusinessVerificationReport{
        public businessIdentityInformation businessIdentityInformation{get;set;}
        public String verificationStatus{get;set;}
        public String errorDescription{get;set;}
        public businessRegistration businessRegistration{get;set;}
        public String errorCode{get;set;}
    }
    public class businessRegistration{
        public String corporateStatus{get;set;}
        //Added as part of User Story#79860
        public String registrationNumber{get;set;}
        public String incorporationState{get;set;}
    }

    public class businessIdentityInformation{
        public List<names> names { get; set; }
    }
    public class tinValidationResult{
        public String errorCode{get;set;}
        public String errorDescription{get;set;}
        public Integer score{get;set;}
    }
    public class status{
        public String statusCode{get;set;}
        public String severity{get;set;}
        public String message{get;set;}
    }
    public class names{
        public String sicDesc{get;set;}
        public String sicCode{get;set;}
        public String legalBusinessName{get;set;}
    }
   
   

}