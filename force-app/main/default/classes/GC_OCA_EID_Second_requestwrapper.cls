public  class GC_OCA_EID_Second_requestwrapper {
      public String transactionId;
        public String transactionKey;
        public String interactiveQueryId;
        public String inquiryId;
        public String authenticationId;
        public List<Answers> answers;  
       
    public class Answers {
        public String questionId;
        public String answerId;
    }
    

    public static GC_OCA_EID_Second_requestwrapper parseResponse(String json) {
        return (GC_OCA_EID_Second_requestwrapper) System.JSON.deserialize(json, GC_OCA_EID_Second_requestwrapper.class);
        // system.debug('parseresponse');
    }
}