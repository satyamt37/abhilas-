@isTest
public class GC_OCA_CA_EIDFirstCallout_RespWrapTest {
  public static testmethod void testGC_OCA_CA_EIDFirstCallout_RespWrap(){
     GC_OCA_CA_EIDFirstCallout_RespWrap res = new GC_OCA_CA_EIDFirstCallout_RespWrap();
     res.transactionId = 'OCA-00012345';
     res.transactionKey = '0000000006628000000020009';
     res.interactiveQueryId = '1';
     GC_OCA_CA_EIDFirstCallout_RespWrap.cls_status class1 = new GC_OCA_CA_EIDFirstCallout_RespWrap.cls_status();
     class1.message = 'SUCCESS';
     class1.statusCode = '200';
     class1.subStatusCode = '200';
      res.status = class1;
     
     list<GC_OCA_CA_EIDFirstCallout_RespWrap.cls_questions> class2List = new List<GC_OCA_CA_EIDFirstCallout_RespWrap.cls_questions>();
     GC_OCA_CA_EIDFirstCallout_RespWrap.cls_questions class2 = new GC_OCA_CA_EIDFirstCallout_RespWrap.cls_questions();
     class2.answerSelected='';
     class2.questionId='1';
     class2.questionText='Your credit file indicates you may have a mortgage loan. Please choose the credit provider for this account from the following options.'; 
     res.questions = class2List;
     
     List<GC_OCA_CA_EIDFirstCallout_RespWrap.cls_answerChoice> class3List = new List<GC_OCA_CA_EIDFirstCallout_RespWrap.cls_answerChoice>();
     GC_OCA_CA_EIDFirstCallout_RespWrap.cls_answerChoice class3 = new GC_OCA_CA_EIDFirstCallout_RespWrap.cls_answerChoice();
      class3.answerId = '1';
      class3.correctAnswer = 'false';
      class3.answerText = 'BANK OF TOKYO';
      class3.selectedOption ='';
      class2.answerChoice = class3List;
      class3List.add(class3);
      
      //class2.answerChoice = new List<GC_OCA_CA_EIDFirstCallout_RespWrap.cls_answerChoice>(); 
      //class2.answerChoice.add(class3);
      
          
    String jsonStr = JSON.serialize(res);
    GC_OCA_CA_EIDFirstCallout_RespWrap.parse(jsonStr);
 }
}