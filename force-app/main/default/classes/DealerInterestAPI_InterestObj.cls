public class DealerInterestAPI_InterestObj {
    private static Time midnight = Time.newInstance(0, 0, 0, 0);
    
    public String assetStockNumber { get; set; }
    
    public Datetime startDate { get; set; }
    
    public String dealerCode { get; set; }

    public Submitter submittedBy { get; set; }
    
    public String EmailAddress {get; set;}

    public String comments { get; set; }
    
    public DealerInterestAPI_InterestObj() {
    }
    
    public DealerInterestAPI_InterestObj(Dealer_Interest__c interest) {
        this.dealerCode = interest.Dealer_Name__c;
        this.assetStockNumber = interest.Asset__r.Name;
        this.startDate = interest.Interest_Opened__c;
        this.submittedBy = new Submitter(interest.Submitted_By_Name__c,interest.Email_Address__c);
        this.comments = interest.Comments__c;
    }
    
    public class Submitter {
        public String Name { get; set; }
         public String EmailAddress {get; set;}
        
        public Submitter(
            String Name,
            String EmailAddress
        ) {
            this.Name = Name;
            this.EmailAddress = EmailAddress;
        }
    }
    
}