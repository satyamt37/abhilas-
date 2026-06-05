/*
 * This is for VAT Schedule 
*/
public with sharing class GC_VATScheduleDisplayFileController {
    
    public String fileId {get;set;} 
    
    public GC_VATScheduleDisplayFileController(){
        String pageParam =  String.escapeSingleQuotes(ApexPages.currentPage().getParameters().get('ids'));

        fileId = pageParam;
        system.debug('**fileId**'+fileId);
    }
       
    public pageReference displayFile(){
        list<sObject> accCheck = AccessControllUtil.AccessCheck(fileId);
        if(accCheck.size() > 0){
            PageReference filePage = new PageReference('/servlet/servlet.FileDownload?file='+fileId+'&type=pdf');
            return filePage;
        }else {
            System.debug('Access check : Insufficient Access');
        }

        return null;
    }    
}