({
  doInit: function (component, event, helper) {
    var questionlist = component.get('v.QuestionnaireResponse');
    	//console.log('event sts--' + questionlist.status.statusCode);
    if(questionlist.status.statusCode == '500')
    {
      	//console.log('event sts--ss' + questionlist.status.statusCode);
     	/// component.set('v.showEquiFaxModal', false);

    }
  },


  
  myAction: function (component, event, helper) {

    	//console.log('check the selection1123 ---' + JSON.stringify(event.target.value));
    var selectedaccId = event.target.value;
    	//console.log('event--' + selectedaccId);

    var questionAnswer = selectedaccId.split('-');
    	//console.log('questionAnswer ' + questionAnswer);
    var key = questionAnswer[0];
    var Value = questionAnswer[1];
    	//console.log('key i ii' + key);
    	//console.log('Value i ii' + Value);

    var questionlist = component.get('v.QuestionnaireResponse');

    for (const item in questionlist.questions) {
      if (questionlist.questions[item].questionId === key) {
        questionlist.questions[item].answerSelected = Value;
        	//console.log('check val--'+JSON.stringify( questionlist.questions[item]));
      }
    }

    	//console.log('check val selected--'+JSON.stringify( questionlist));

    component.set('v.questionAnswerData', questionlist);
    	// console.log('check val selected--'+component.get('v.questionAnswerData'));

  },



  hideEquiFaxPopup: function (component, event, helper) {
    var boolean = component.get('v.showEquiFaxModal');
    	//console.log("boolean= " + boolean);
    component.set('v.showEquiFaxModal', false);
  },



  submitAction: function (component, event, helper) {
    var questionlist = component.get('v.QuestionnaireResponse');
    	//console.log('check val selected--' + JSON.stringify(questionlist));
    for (const item in questionlist.questions) {
     	 //console.log("in for loop-- " + questionlist.questions[item].answerSelected);
      if (typeof (questionlist.questions[item].answerSelected) == 'undefined' ||
        questionlist.questions[item].answerSelected == null ||
        questionlist.questions[item].answerSelected == '') {
        	//console.log("in for loop 2");
        var resultsToast = $A.get("e.force:showToast");
        resultsToast.setParams({
          "type": "error",
          "mode": "pester",
          "title": $A.get("$Label.c.GC_OCA_Application_Title"),
          "message": $A.get("$Label.c.GC_OCA_Required_Field_Error_Message"),
          "duration": 5000
        });
        resultsToast.fire();
        return;
      }
    }
    var oca = component.get('v.ocaRegistration');
    	// console.log("oca= " + JSON.stringify(oca));
    	//console.log("oca= " + oca.Id);
    var dataStr = JSON.stringify(component.get('v.questionAnswerData'));
    	//console.log("List1123= " + dataStr);
    var getApplication = component.get("c.EIDSecondCallout");
    	//  console.log("getApplication = " + getApplication);
    getApplication.setParams({
      "ocaId": oca.Id,
      "questionlist": dataStr
    });

    	//console.log("getApplication " + getApplication);
    getApplication.setCallback(this, function (actionResult) {
      //  var state = actionResult.getState();
      //   var errors = actionResult.getError();
      var state = actionResult.getState();
	
      	//console.log("state " + state);
      var errors = actionResult.getError();
      	//console.log("errors= " + JSON.stringify(errors));

      if (state === "SUCCESS") {
        	//console.log('check success messages 11--'+component.get('v.showSuccessMsg')+'--'+component.get('v.showFailMsg') );

        var boolean = component.get('v.showEquiFaxModal');
        	//console.log("boolean= " + boolean);
        component.set('v.showEquiFaxModal', false);
        var response = actionResult.getReturnValue();

        	//console.log('check success messages11 --'+JSON.stringify(response) );
        component.set('v.showSuccessMsg', response.showSuccessMessage);
          component.set('v.showFailMsg', response.showFailMessage);
        
      }

    });

    $A.enqueueAction(getApplication);
  }

})