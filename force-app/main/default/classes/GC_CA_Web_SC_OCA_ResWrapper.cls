public with sharing class GC_CA_Web_SC_OCA_ResWrapper{
    
    public identifiers identifiers{get;set;}
    public application application{get;set;}
    public class individualCardInformation{
        public String accountId{get;set;}
        public String creditLimit{get;set;}
        public String productCode{get;set;}
        public String customerType{get;set;}
    }
    public class identifiers{
        public String applicationId{get;set;}
    }
    public class corporateCardInformation{
        public String cardNumber{get;set;}
        public String productCode{get;set;}
        public String cardExpiry{get;set;}
        public String companyId{get;set;}
        public String creditLimit{get;set;}
        public String accountId{get;set;}
    }
    public class application{
        public corporateCardInformation corporateCardInformation{get;set;}
        public list<individualCardInformation> individualCardInformation{get;set;}
        public String queue{get;set;}
        public String currentStatus{get;set;}
    }
    
}