/**
 *  Created By      :   Rajesh Meda
 *  Created Date    :   23-JUL-2024
 *  Description     :   Test class for GC_Date_Utility.
 *******************************************************************************/
@isTest
public with sharing class GC_Date_Utility_Test {
    @isTest
    Static void testGetTodaysDateByCountry() {
        String country = 'US';
        Date todayDate = GC_Date_Utility.getTodaysDateByCountry(country);
        System.assertEquals(Date.today(), todayDate);
    }
}