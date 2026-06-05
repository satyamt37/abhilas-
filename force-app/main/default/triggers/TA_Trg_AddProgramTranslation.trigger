/******
@@ Name : TA_Trg_AddProgramTranslation
@@ Description : Trigger to Prevent Entry of Duplicate Program Translation Records with the combination of Merchandise Program and Language
@@ Author : Infosys Limited 
******/

trigger TA_Trg_AddProgramTranslation on TA_ProgramTranslation__c (before insert,before update) {


Set<Id> merchandiseProgramList = new Set<Id>();
List<String> languageList = new List<String>();

for(TA_ProgramTranslation__c prgTrans : Trigger.New) {
     merchandiseProgramList.add(prgTrans.Offer__c);
     languageList.add(prgTrans.Language__c);
}

  List<TA_ProgramTranslation__c> availableProgramTranslations = [select Id,Name,Offer__c,Language__c from TA_ProgramTranslation__c where Offer__c =: merchandiseProgramList and Language__c = : languageList  ];
System.debug('***already existing list'+availableProgramTranslations );
      if(Trigger.isInsert) {
           for(TA_ProgramTranslation__c pgr : Trigger.New) {
              if(!availableProgramTranslations.isEmpty()){
                   pgr.addError('Already Program Translation exists for the specified Merchandise Program and Language');
              
              }
           }

   
      }

     if(Trigger.isUpdate) {
         for(TA_ProgramTranslation__c pgr : Trigger.New) {
           if(Trigger.OldMap.get(pgr.Id).Offer__c != pgr.Offer__c || Trigger.OldMap.get(pgr.Id).Language__c != pgr.Language__c ) {
               if(!availableProgramTranslations.isEmpty()){
                   pgr.addError('Already Program Translation exists for the specified Merchandise Program and Language');

               
               }    
           
           }
         
         
         } 
       
     }





}