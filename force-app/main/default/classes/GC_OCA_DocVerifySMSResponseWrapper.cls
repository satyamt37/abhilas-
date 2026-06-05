public class GC_OCA_DocVerifySMSResponseWrapper {
	
 public String transactionId { get; set; }
    public String consumerId { get; set; }
    public String referenceTransactionId { get; set; }
    public Result result { get; set; }
    public Status status { get; set; }

    public class Result {
        public String message { get; set; }
    }

    public class Status {
        public String statusCode { get; set; }
        public String message { get; set; }
        public String severity { get; set; }
    }
}