/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an organization are executed whenever Apex code is deployed
 * to a production organization to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production organization. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the organization size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */

/**
 * Updated on 24th Oct 2017 by Raghavendra Nag
 * As part of Security Project, improvement of assertions in test classes
 */

@isTest
private class CompetitorStructreTest {

    static testMethod void myUnitTest() {
        CompetitorStructure testClass = new CompetitorStructure();
        Account testParentAccount = new Account(Name = 'TestParent');
        insert testParentAccount;
        
        Account testChildAccount = new Account(Name = 'TestChild', ParentId = testParentAccount.Id);
        insert testChildAccount;
        PageReference ref = new PageReference ('/apex/CompetitorHierarchyPage?Id=' + testChildAccount.Id);
		Test.setCurrentPageReference(ref);
		Test.startTest();
        testClass.getObjectStructure();
		/*testClass.asm = testClass.getObjectStructure();*/
        // Included by Raghavendra - Improvement of assertions
        System.assert(testClass.asm.size()!=0, 'List Not empty'+testClass.asm.size());
		Test.stopTest();
    }
}