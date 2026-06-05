public class GC_OCA_BusinessVerifyRequestWrapper{
    public businessSubject businessSubject{get;set;}
    public list<principals> principals{get;set;}
    public permissiblePurpose permissiblePurpose{get;set;}
    public String customerReferenceNumber{get;set;}
    public preferences preferences{get;set;}
    public String transactionId{get;set;}
    
    public class principals{
        public list<emails> emails{get;set;}
        public list<identities> identities{get;set;}
        public list<phones> phones{get;set;}
        public list<addresses> addresses{get;set;}
        public personName personName{get;set;}
        public name name{get;set;}
    }
    public class preferences{
        public String includeTINValidation{get;set;}
        public String includeBusinessVerification{get;set;}
    }
    public class phones{
        public String type{get;set;}
        public String countryCode{get;set;}
        public String number_str{get;set;}
    }
    public class personName{
        public String middleName{get;set;}
        public String lastName{get;set;}
        public String firstName{get;set;}
        public String suffix{get;set;}
    }
    public class permissiblePurpose{
        public String pin{get;set;}
        public String value{get;set;}
    }
    public class name{
        public String businessName{get;set;}
    }
    public class identities{
        public String type{get;set;}
        public String identityNumber{get;set;}
    }
    public class emails{
        public String emailId{get;set;}
        public String type{get;set;}
    }
    public class businessSubject{
        public list<identities> identities{get;set;}
        public address address{get;set;}
        public String phoneNumber{get;set;}
        public name name{get;set;}
    }
    public class addresses{
        public String city{get;set;}
        public String postalCode{get;set;}
        public String extendedZip{get;set;}
        public String state{get;set;}
        public String countryCode{get;set;}
        public String addressLine1{get;set;}
    }
    public class address{
        public String countryCode{get;set;}
        public String state{get;set;}
        public String postalCode{get;set;}
        public String city{get;set;}
        public String extendedZip{get;set;}
        public String addressLine1{get;set;}
    }
}