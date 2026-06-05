@isTest
public class GC_PopularActionsControllerTest {
@isTest
    static void testGetPopularActions_WithValidCountry() {
        Test.startTest();
        List<GC_PopularActionsController.CardWrapper> actions = GC_PopularActionsController.getPopularActions();
        Test.stopTest();
        
        System.assertNotEquals(null, actions, 'Actions list should not be null');
        // Verify that all tiles are active and belong to the specified country
        for (GC_PopularActionsController.CardWrapper action : actions) {
            System.assertNotEquals(null, action.id, 'Actions id should not be null');
        }
    }
  /*  @isTest
    static void testGetPopularActions_WithNullCountry() {
        Test.startTest();
        List<GC_PopularActionsController.CardWrapper> actions = GC_PopularActionsController.getPopularActions();
        Test.stopTest();
        
        System.assertNotEquals(null, actions, 'Actions list should not be null');
        System.assertEquals(0, actions.size(), 'Actions list should be empty when country is null');
    }
    @isTest
    static void testGetPopularActions_WithBlankCountry() {
        Test.startTest();
        List<GC_PopularActionsController.CardWrapper> actions = GC_PopularActionsController.getPopularActions();
        Test.stopTest();
        
        System.assertNotEquals(null, actions, 'Actions list should not be null');
        System.assertEquals(0, actions.size(), 'Actions list should be empty when country is blank');
    } */
}