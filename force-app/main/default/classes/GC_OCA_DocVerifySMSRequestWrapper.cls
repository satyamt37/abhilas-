public class GC_OCA_DocVerifySMSRequestWrapper {
    
	public String transactionId { get; set; }
    public String tenantId { get; set; }
    public String applicationId { get; set; }
    public String consumerId { get; set; }
    public String referenceTransactionId { get; set; }
    public Identity identity { get; set; }

    public class Identity {
        public Contact contact { get; set; }
    }

    public class Contact {
        public String countryCode { get; set; }
        public String phone { get; set; }
    }

    
}