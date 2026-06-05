public class GC_OCA_DITKountRequestWrapper {
        public kount kount{get;set;}
        public String correlationId{get;set;}
        public String productId{get;set;}
        public String consumerId{get;set;}
        public String configId{get;set;}
        public String sessionId{get;set;}
        public String referenceId{get;set;}
        public String entityId{get;set;}
        public String applicationId{get;set;}
        public String aggregator{get;set;}
        public String tenantId{get;set;}
        public data data{get;set;}
        public String transactionId{get;set;}
        public routingControl routingControl { get; set; }
        public class phone{
                public Long phonenumber{get;set;}
            public String type{get;set;}
            public Integer area{get;set;}
            public Boolean isPrimary{get;set;}
            public String countryCode{get;set;}
    }
    public class name{
        public String secondLastName{get;set;}
        public String firstName{get;set;}
        public String middleName{get;set;}
        public String namePrefix{get;set;}
        public String lastName{get;set;}
        public String nameSuffix{get;set;}
    }
    public class kount{
        public account account{get;set;}
        public String accountCreationUrl{get;set;}
        public String channel{get;set;}
    }
    public class kba{
        public String authenticationId{get;set;}
        public Integer questionnaireId{get;set;}
        public list<questionAnswers> questionAnswers{get;set;}
    }
    public class questionAnswers{
        public Integer questionId{get;set;}
        public Integer answer{get;set;}
    }
    public class identity{
        public list<address> address{get;set;}
        public governmentId governmentId{get;set;}
        //public list<phone> phone{get;set;}
        public dateOfBirth dateOfBirth{get;set;}
        public list<email> email{get;set;}
        public name name{get;set;}
    }
    public class governmentId{
        public String value{get;set;}
        public String documentType{get;set;}
    }
    public class email{
        public String email{get;set;}
        public String emailType{get;set;}
    }
    public class dateOfBirth{
        public String year{get;set;}
        public String month{get;set;}
        public String day{get;set;}
    }
    public class data{
        public identity identity{get;set;}
        public kba kba{get;set;}
       // public list<additionalFields> additionalFields{get;set;}
        public String ipAddress{get;set;}
    }
    public class address{
        public String county{get;set;}
        public String city{get;set;}
        public String region{get;set;}
        public String addressLine2{get;set;}
        public String postalCode{get;set;}
        public String addressLine1{get;set;}
        public String postalIdentifier{get;set;}
        public String countryCode{get;set;}
        public Boolean isPrimary{get;set;}
        public String addressType{get;set;}
    }
   // public class additionalFields{
    //    public String key{get;set;}
     //   public String value{get;set;}
    public class account{
        public String id{get;set;}
        public String username{get;set;}
        public String type{get;set;}
        
    }
    public class routingControl{
        public Boolean skipKount{get;set;}
    }
}