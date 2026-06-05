public class GC_OCA_DITKountResponseWrapper { //
        public String transactionId{get;set;}
        public String sessionId{get;set;}
        public String deviceId{get;set;}
        public String correlationId{get;set;}
        public String timestamp{get;set;}
        public String kountDecision{get;set;}
        public String ditDecision{get;set;}
        public status status{get;set;}
    
    public class status{
        public String statusCode{get;set;}
        public String message{get;set;}
        public String severity{get;set;}
    }
}