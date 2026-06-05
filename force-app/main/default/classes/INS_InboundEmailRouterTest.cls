/**================================================================================
* @name: INS_InboundEmailRouterTest
* @author: Toluwani Aina-Badejo
* @date: 10th June 2025
* @description: Test class for INS_EmailService and INS_InboundEmailRouter classes.
*
* Date  Modified   Modified By            Description of the update
  10 Jun 2025      Toluwani Aina-Badejo   Created
===================================================================================*/

@IsTest
public class INS_InboundEmailRouterTest {
    
    /**
* @description Tests the behavior of the handleInboundEmail method in the INS_EmailService class when a valid Apex handler class name is provided.
*/ 
    @IsTest
    private static void handleInboundEmailTestWithValidClassName() {
        // Create test inbound email
        Messaging.InboundEmail email = new Messaging.InboundEmail();
        email.subject = 'Test Subject';
        email.fromAddress = 'testcontact@test.com';
        email.fromName = 'Test Contact';
        email.toAddresses = new List<String>{'emailservice@test.com'};
        email.htmlBody = '<html><body><b>Test Email</b></body></html>';
        email.plainTextBody = 'Test Email';
        
        // Create a new instance of Messaging.InboundEnvelope for processing
        Messaging.InboundEnvelope envelope = new Messaging.InboundEnvelope();
        
        // Start the test context
        Test.startTest();
        
        // Execute handleInboundEmail method with a valid Apex handler class Name
        INS_InboundEmailRouter.testHandlerClassName = 'INS_CE_InboundEmailHandler';
        INS_EmailService emailService = new INS_EmailService();
        Messaging.InboundEmailResult result = emailService.handleInboundEmail(email, envelope);
        
        // End the test context
        Test.stopTest();
        
        // Perform an assertion to ensure that the result confirms successful processing when a valid Apex handler class name is provided
        Assert.areEqual(true, result.success, 'The result returned should confirm successful processing when a valid Apex handler class name is provided.');
    } // End of handleInboundEmailTestWithValidClassName method
    
    /**
* @description Tests the behavior of the handleInboundEmail method in the INS_EmailService class
*              with an Apex class that does not implement the INS_InboundEmailHandler.
*/ 
    @IsTest
    private static void handleInboundEmailTestWithInvalidClassName() {
        // Create test inbound email
        Messaging.InboundEmail email = new Messaging.InboundEmail();
        email.subject = 'Test Subject';
        email.fromAddress = 'testcontact@test.com';
        email.fromName = 'Test Contact';
        email.toAddresses = new List<String>{'emailservice@test.com'};
        email.htmlBody = '<html><body><b>Test Email</b></body></html>';
        email.plainTextBody = 'Test Email';
        
        // Create a new instance of Messaging.InboundEnvelope for processing
        Messaging.InboundEnvelope envelope = new Messaging.InboundEnvelope();
        
        // Start the test context
        Test.startTest();
        
        // Execute handleInboundEmail method with an Apex class that does not implement the INS_InboundEmailHandler
        INS_InboundEmailRouter.testHandlerClassName = 'INS_RemoteActionHandler';
        INS_EmailService emailService = new INS_EmailService();
        Messaging.InboundEmailResult result = emailService.handleInboundEmail(email, envelope);
        
        // End the test context
        Test.stopTest();
        
        // Perform an assertion to ensure that the result confirms successful processing when an invalid Apex handler class name is provided
        Assert.areEqual(true, result.success, 'The result returned should confirm successful processing when an invalid Apex handler class name is provided.');
    } // End of handleInboundEmailTestWithInvalidClassName method
    
    /**
* @description Tests the behavior of the handleInboundEmail method in the INS_EmailService class with malformed email input.
*/ 
    @IsTest
    private static void handleInboundEmailExceptionTest() {
        // Create a test inbound email with intentionally invalid data
        Messaging.InboundEmail email = new Messaging.InboundEmail();
        email.subject = null;
        email.fromAddress = 'test';
        email.fromName = null;
        email.toAddresses = new List<String>{'test'};
        
        // Create a new instance of Messaging.InboundEnvelope for processing
        Messaging.InboundEnvelope envelope = new Messaging.InboundEnvelope();
        
        // Start the test context
        Test.startTest();
        
        // Execute handleInboundEmail method with malformed email input
        INS_InboundEmailRouter.testHandlerClassName = 'INS_CE_InboundEmailHandler';
        INS_EmailService emailService = new INS_EmailService();
        Messaging.InboundEmailResult result = emailService.handleInboundEmail(email, envelope);
        
        // End the test context
        Test.stopTest();
        
        // Perform an assertion to ensure that the result confirms successful processing when a malformed email input is provided
        Assert.areEqual(true, result.success, 'The result returned should confirm successful processing when a malformed email input is provided.');
    } // End of handleInboundEmailExceptionTest method
    
    /**
* @description Tests the behavior of the all methods in the INS_InboundEmailRouter class when null input(s) are provided.
*/ 
    @IsTest
    private static void inboundEmailRouterMethodsTestWithNullInputs() {
        // Execute routeEmail method with null input
        INS_InboundEmailRouter router = new INS_InboundEmailRouter();
        router.routeEmail(null, null);
        
        // Execute getHandlerMapping method with null input
        router.getHandlerMapping(null);
        
        // Execute getHandler method with null input
        INS_InboundEmailHandler handler = router.getHandler(null);
        
        // Perform an assertion to ensure that the result is null for a null input
        Assert.areEqual(null, handler, 'The returned result should be null for a null input.');
    } // End of inboundEmailRouterMethodsTestWithNullInputs method
    
    /**
* @description Tests the behavior of the getHandler method in the INS_InboundEmailRouter class when an invalid Apex handler class name is provided.
*/
    @IsTest
    private static void getHandlerTestWithInvalidClassName() {
        // Execute getHandler method with an invalid Apex handler class name
        INS_InboundEmailRouter router = new INS_InboundEmailRouter();
        INS_InboundEmailHandler handler = router.getHandler('INVALID');
        
        // Perform an assertion to ensure that the result is null when an invalid Apex handler class name is provided
        Assert.areEqual(null, handler, 'The returned result should be null when an invalid Apex handler class name is provided.');
    } // End of getHandlerTestWithInvalidClassName method
}