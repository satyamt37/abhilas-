public with sharing class GC_CPC_CatCreditProgramSummary_Batch  implements Database.Batchable<sObject>, Database.Stateful, Schedulable {
    
    public static final Integer INTERVAL_IN_DAYS =30;
    public static final Date INTERVAL_STARTDATE =System.today();
    public static final Date INTERVAL_ENDDATE =System.today().addDays(INTERVAL_IN_DAYS);
    public static final Date DATE_FOR_TERMINATION_FOR_CAT_CREDIT =System.today();
    
    public static final Integer BATCH_SIZE =500;
    
    
    String cycleName; 
    
    public GC_CPC_CatCreditProgramSummary_Batch(String cycleName){
        this.cycleName = cycleName;
    }
    
    public void execute(SchedulableContext ctx){
        GC_CPC_CatCreditProgramSummary_Batch batch = new GC_CPC_CatCreditProgramSummary_Batch(this.cycleName);
        database.executeBatch(batch,BATCH_SIZE);
    }
    
    public Database.QueryLocator start(Database.BatchableContext bc){
        List<String> getCountry = new List<String>{};
            cycleName = String.escapeSingleQuotes(cycleName);
        List<String> sources = new List<String>();
        
        List<GC_CPC_Countries_Config__mdt> sourceMetadataLst = [SELECT Source__c FROM GC_CPC_Countries_Config__mdt 
                                                                  WHERE Cycle_1__c = :this.cycleName 
                                                                WITH USER_MODE];
        for(GC_CPC_Countries_Config__mdt sourceMdt : sourceMetadataLst) {
            if(sourceMdt.Source__c!=null){
                sources.add(String.escapeSingleQuotes(sourceMdt.Source__c.escapeHTML4()));
            }
            
        }
        
        //String query ='SELECT Id FROM CPC_Prepaid_Program__c WHERE Source__c IN : sources ';
        return Database.getQueryLocator([SELECT Id, CPC_Expiration_Date__c, Status__c FROM CPC_Prepaid_Program__c WHERE Source__c IN : sources]);
    }
    
    public void execute(Database.BatchableContext bc, List<CPC_Prepaid_Program__c> catCreditProgramList){
        Set<Id> programIds= new Set<Id>();
        for(CPC_Prepaid_Program__c prog :catCreditProgramList){
            programIds.add(prog.Id);
        }	

        List<CPC_Prepaid_Program__c> inactiveProgram = new List<CPC_Prepaid_Program__c>();
        // inactiveProgram =  [ SELECT Id, CPC_Expiration_Date__c, Status__c FROM CPC_Prepaid_Program__c];
        for(CPC_Prepaid_Program__c expired : catCreditProgramList){
            if(expired.Status__c != 'Inactive' && expired.CPC_Expiration_Date__c != null && expired.CPC_Expiration_Date__c < System.today()){
                expired.Status__c = 'Inactive';
                inactiveProgram.add(expired);               
            }
        }
        
        update inactiveProgram;  

        List<CPC_Prepaid_Program__c> programs = 
            [SELECT Id,
             (SELECT Id, CPC_Expiration_Date__c, CPC_Amount_Remaining__c, CPC_Amount_Issued__c, CPC_Amount_Spent__c, CPC_Status__c FROM Prepaid_Credits__r WHERE CPC_Status__c != 'Terminated')
             FROM CPC_Prepaid_Program__c WHERE Id IN :programIds WITH SECURITY_ENFORCED ];
        
        List<CPC_Prepaid_Program__c> programsToUpdate = new List<CPC_Prepaid_Program__c>();

        for(CPC_Prepaid_Program__c prog :programs){
            CPC_Prepaid_Program__c program =new CPC_Prepaid_Program__c();
            program.Id=prog.Id;
            program.CPC_Expiring_Soon_Count__c= 0;
            program.CPC_Expiring_Soon_Amount__c = 0;
            program.CPC_Total_Issued_Program_Amount__c= 0;
            program.CPC_Total_Spent_Program_Amount__c=0;
            if(prog.Prepaid_Credits__r!=null && !prog.Prepaid_Credits__r.isEmpty()){
                for(CPC_Prepaid_Credit__c credit :prog.Prepaid_Credits__r){
                    if(credit.CPC_Expiration_Date__c !=null && credit.CPC_Expiration_Date__c >= INTERVAL_STARTDATE && credit.CPC_Expiration_Date__c <= INTERVAL_ENDDATE){
                        if(credit.CPC_Status__c != null && credit.CPC_Status__c == 'Active'){
                        	program.CPC_Expiring_Soon_Count__c += 1;   
                        	program.CPC_Expiring_Soon_Amount__c += credit.CPC_Amount_Remaining__c !=null ? credit.CPC_Amount_Remaining__c: 0;
                         }
                    }
                    if(credit.CPC_Status__c != 'Terminated'){                     
                        program.CPC_Total_Issued_Program_Amount__c += credit.CPC_Amount_Issued__c !=null ? credit.CPC_Amount_Issued__c: 0;
                        program.CPC_Total_Spent_Program_Amount__c += credit.CPC_Amount_Spent__c !=null ? credit.CPC_Amount_Spent__c: 0;   
                    }
                }
            }
        
            programsToUpdate.add(program);
        
        }     
        
        update programsToUpdate;

    }
    
    public void finish(Database.BatchableContext bc){
        
    }
    
}