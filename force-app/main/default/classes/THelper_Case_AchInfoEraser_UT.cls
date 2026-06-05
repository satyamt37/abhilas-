/**
 * @description       : 
 * @author            : johanny.ramirez@perficient.com
 * @group             : 
 * @last modified on  : 10-13-2022
 * @last modified by  : johanny.ramirez@perficient.com
**/
@IsTest
public class THelper_Case_AchInfoEraser_UT {
    @IsTest
    public static void erase_achDetailsSetToBlank() {
        THelper_Case_AchInfoEraser.isClosing = QFilters.allowAll();

        List<Case> cases = new List<Case> {
            new Case(ACH_Details__c = 'test string')
        };

        THelper_Case_AchInfoEraser.erase(cases, null);
        System.assertEquals('', cases[0].ACH_Details__c);
    }

    @IsTest
    public static void erase_accountNumberNull_staysNull() {
        THelper_Case_AchInfoEraser.isClosing = QFilters.allowAll();

        List<Case> cases = new List<Case> {
            new Case(Bank_Account_Number__c = null)
        };

        THelper_Case_AchInfoEraser.erase(cases, null);
        System.assertEquals(null, cases[0].Bank_Account_Number__c);
    }

    @IsTest
    public static void erase_accountNumberLength4_setToAllXs() {
        THelper_Case_AchInfoEraser.isClosing = QFilters.allowAll();

        List<Case> cases = new List<Case> {
            new Case(Bank_Account_Number__c = '1234')
        };

        THelper_Case_AchInfoEraser.erase(cases, null);
        System.assertEquals('XXXX', cases[0].Bank_Account_Number__c);
    }

    @IsTest
    public static void erase_accountNumberGreaterThan4_setToXsExceptLast4() {
        THelper_Case_AchInfoEraser.isClosing = QFilters.allowAll();

        List<Case> cases = new List<Case> {
            new Case(Bank_Account_Number__c = '1234567890')
        };

        THelper_Case_AchInfoEraser.erase(cases, null);
        System.assertEquals('XXXXXX7890', cases[0].Bank_Account_Number__c);
    }
}