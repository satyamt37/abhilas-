/*
*********************************************************
Apex Class Name    : GC_OCA_PaperAppLocaleChoicesTest
Created Date       : May 27, 2025
@description       : Test class for GC_OCA_PaperAppLocaleChoices. Also covers GC_OCA_GenericChoice.
@author            : Karl Houseknecht
Modification Log:
Ver   Date         Author                               Modification
1.0   05-27-2025   Karl Houseknecht                     Initial Version
*********************************************************
*/
@isTest
public class GC_OCA_PaperAppLocaleChoicesTest {

    @testSetup
    public static void setup(){
        //create TA_Country__c records for both Paper App enabled and not enabled countries
        TA_Country__c us = new TA_Country__c(Name = 'United States', Country_Code__c = 'US', GP_Available_Language_Codes__c = 'en_US', Enable_Paper_App__c = true);
        TA_Country__c ca = new TA_Country__c(Name = 'Canada', Country_Code__c = 'CA', GP_Available_Language_Codes__c = 'en_CA;fr_CA', Enable_Paper_App__c = true);
        TA_Country__c au = new TA_Country__c(Name = 'Australia', Country_Code__c = 'AU', GP_Available_Language_Codes__c = 'en_AU', Enable_Paper_App__c = true);
        TA_Country__c mx = new TA_Country__c(Name = 'Mexico', Country_Code__c = 'MX', GP_Available_Language_Codes__c = 'es_MX', Enable_Paper_App__c = false);
        
        List<TA_Country__c> countries = new List<TA_Country__c>();
        countries.add(us);
        countries.add(ca);
        countries.add(au);
        countries.add(mx);
        insert countries;
    }
    
    @isTest
    public static void getChoices(){
        test.startTest();
        List<GC_OCA_PaperAppLocaleChoices.LocaleOutput> output = GC_OCA_PaperAppLocaleChoices.getChoices();
        test.stopTest();
		
        List<GC_OCA_GenericChoice> choices = output[0].localeChoices;
        
        Map<string, GC_OCA_GenericChoice> resultMap = new Map<string, GC_OCA_GenericChoice>();
        for(GC_OCA_GenericChoice choice : choices){
            resultMap.put(choice.value, choice);
        }
        
        system.assertEquals(4, choices.size(), 'Should be 4 choices');
        system.assert(!resultMap.containsKey('es_MX'), 'Spanish (MX) should not be a choice');
        system.assertEquals('English (US)', resultMap.get('en_US').label, 'The label should have the country name replaced with country code');
        system.assert(resultMap.containsKey('en_US'), 'English (US) should be a choice');
        system.assert(resultMap.containsKey('en_CA'), 'English (CA) should be a choice');
        system.assert(resultMap.containsKey('fr_CA'), 'French (CA) should be a choice');
        system.assert(resultMap.containsKey('en_AU'), 'English (AU) should be a choice');
    }
    
}