@isTest
global with sharing class GP_Customerlib_EBS_getAmortScheduleMock implements WebServiceMock {
 

public GP_Customerlib_EBS_getAmortSchedule.AmoritzationScheduleResponse getAmortTest1(){
    
        GP_Customerlib_EBS_getAmortSchedule.AmortizationScheduleRequestType oelement = new GP_Customerlib_EBS_getAmortSchedule.AmortizationScheduleRequestType();
        GP_Customerlib_EBS_getAmortSchedule.AmoritzationScheduleResponse oelem= new GP_Customerlib_EBS_getAmortSchedule.AmoritzationScheduleResponse();
        GP_Customerlib_EBS_getAmortSchedule.Letter titem  = new GP_Customerlib_EBS_getAmortSchedule.Letter();
        titem.RequestId = '123123123';
        titem.CountryCode ='AU';
        titem.CompanyCode='CFAL';
        titem.LetterCode='AUOAMAMORTLTR';
        titem.LetterDescription='AUOAMAMORTLTR';
        oelement.Letter = titem;
        oelement.ContractNumber = '0010-112465-100';
        oelement.System_x= 'OEBS';
        oelement.OperatingUnit='US_CSFL_OU';
        return oelem;
    }
    /*public GP_Customerlib_EBS_getAmortSchedule.ScheduleEntryType getAmortTest(){
        return null;
    }*/
    
    global void doInvoke(Object stub, Object request, Map<String, Object> response, String endpoint, String soapAction, String requestName, String responseNS,String responseName,String responseType) {
            system.debug('##The Request Name is: ' + requestName);
            if(requestName == 'AmortizationScheduleRequest'){
                 GP_Customerlib_EBS_getAmortSchedule.AmortizationScheduleRequestType req = (GP_Customerlib_EBS_getAmortSchedule.AmortizationScheduleRequestType ) request;  
                response.put('response_x', getAmortTest1());
            }
            
        }    
            
    
    }