@isTest
public class GC_OCA_EID_Second_requestwrapperTest {
    public static testMethod void testGC_OCA_EID_Second_requestwrapper(){
        GC_OCA_EID_Second_requestwrapper res = new GC_OCA_EID_Second_requestwrapper();
        res.transactionId = 'OCA-00012345';
        res.transactionKey = '0000000006628000000020009';
        res.interactiveQueryId = '1';
        
         List< GC_OCA_EID_Second_requestwrapper.Answers> class1List = new List< GC_OCA_EID_Second_requestwrapper.Answers>();
         GC_OCA_EID_Second_requestwrapper.Answers class1 = new GC_OCA_EID_Second_requestwrapper.Answers();
         class1.questionId = '1';
         class1.answerId = '1';
         Class1List.add(class1);
         res.answers = class1List;
        
        
        String jsonStr = JSON.serialize(res);
        GC_OCA_EID_Second_requestwrapper.parseResponse(jsonStr);
            
    }

}