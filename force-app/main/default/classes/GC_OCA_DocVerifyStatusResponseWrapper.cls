public class GC_OCA_DocVerifyStatusResponseWrapper {
		
   public String transactionId { get; set; }
    public String consumerId { get; set; }
    public String referenceTransactionId { get; set; }
    public List<Detail> details { get; set; }
    public DocumentDetails documentDetails { get; set; }
    public Status status { get; set; }
    public AdditionalErrorDetails additionalErrorDetails { get; set; }

    public class Detail {
        public String key { get; set; }
        public String value { get; set; }
    }

    public class DocumentDetails {
       
       	public String docNumber { get; set; }
        public String issuer { get; set; }
        public String issueDate { get; set; }
        public String expirationDate { get; set; }
        public String firstname { get; set; }
        public String middleName { get; set; }
        public String lastname { get; set; }
        public String addressLine1 { get; set; }
        public String city { get; set; }
        public String state { get; set; }
        public String zip { get; set; }
        public String dateOfBirth { get; set; }
        public String sex { get; set; }
        public String eyeColor { get; set; }
        public String height { get; set; }
        public String weight { get; set; }
        public String endorsements { get; set; }
        public String restrictions { get; set; }
        public String docType { get; set; }
    }

    public class Status {
        
        public String statusCode { get; set; }
        public String message { get; set; }
        public String severity { get; set; }
        public String msg { get; set; }// Aishwarya added as part of story : 79945
    }
    //Aishwarya added as part of story : 79945
    public class AdditionalErrorDetails {
        
        public String errorType { get; set; }
    }
    
}