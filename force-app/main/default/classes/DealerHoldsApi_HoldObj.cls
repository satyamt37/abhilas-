public class DealerHoldsApi_HoldObj {
    private static Time midnight = Time.newInstance(0, 0, 0, 0);
    
    public String assetStockNumber { get; set; }
    public String dealerCode { get; set; }
    
    public Datetime startDate { get; set; }
    public Datetime endDate { get; set; }

    public Submitter submittedBy { get; set; }
    public OnBehalfOf onBehalfOf { get; set; }

    public Boolean assetSold { get; set; }
    public String comments { get; set; }

    public DealerHoldsApi_HoldObj() {
    }

    public DealerHoldsApi_HoldObj(Dealer_Hold__c hold) {
        this.assetStockNumber = hold.Asset__r.Name;
        this.dealerCode = hold.Dealer_Code__c;
		
        if (
            hold.Hold_Starts__c == null &&
            hold.Start_Hold_Date__c != null
        ) {
            this.startDate = Datetime.newInstance(
                hold.Start_Hold_Date__c,
                midnight
            );
        } else {
            this.startDate = hold.Hold_Starts__c;
        }
        
        if (
            hold.Hold_Ends__c == null &&
            hold.Hold_Expires_date__c != null
        ) {
            this.endDate = DateTime.newInstance(
                hold.Hold_Expires_date__c,
                midnight
            );
        } else {
            this.endDate = hold.Hold_Ends__c;
        }

        this.submittedBy = new Submitter(
            hold.Submitted_By_Username__c,
            hold.Submitted_By_Email__c,
            hold.Submitted_By_First_Name__c,
            hold.Submitted_By_Last_Name__c
        );
        this.onBehalfOf = new OnBehalfOf(
            hold.Requested_By__c,
            hold.Email_Address__c,
            hold.On_Behalf_Of_Name__c
        );

        this.assetSold = hold.Send_Sold_Email__c;
        this.comments = hold.Comments__c;
    }

    public class Submitter {
        public String username { get; set; }
        public String emailAddress { get; set; }
        
        public String firstName { get; set; }
        public String lastName { get; set; }

        public Submitter(
            String username,
            String emailAddress,
            String firstName,
            String lastName
        ) {
            this.username = username;
            this.emailAddress = emailAddress;
            this.firstName = firstName;
            this.lastName = lastName;
        }
    }

    public class OnBehalfOf {
        public String name { get; set; }
        public String emailAddress { get; set; }
        public String username {get; set;}
        public OnBehalfOf(
            String name,
            String emailAddress,
            String username
        ) {
            this.name = name;
            this.emailAddress = emailAddress;
        	this.username = username;
        }
    }
}