@isTest
private class GC_TileMenuControllerTest {

    @isTest
    static void testGetTiles_WithValidCountry() {
        Test.startTest();
        List<GC_TileMenuController.Tile> tiles = GC_TileMenuController.getTiles('US', 'en');
        Test.stopTest();
        
        System.assertNotEquals(null, tiles, 'Tiles list should not be null');
        // Verify that all tiles are active and belong to the specified country
        for (GC_TileMenuController.Tile tile : tiles) {
            System.assertNotEquals(null, tile.id, 'Tile id should not be null');
            System.assertEquals('US', tile.country, 'Tile country should match');
        }
    }

    @isTest
    static void testGetTiles_WithNullCountry() {
        Test.startTest();
        List<GC_TileMenuController.Tile> tiles = GC_TileMenuController.getTiles(null, 'en');
        Test.stopTest();
        
        System.assertNotEquals(null, tiles, 'Tiles list should not be null');
        System.assertEquals(0, tiles.size(), 'Tiles list should be empty when country is null');
    }

    @isTest
    static void testGetTiles_WithBlankCountry() {
        Test.startTest();
        List<GC_TileMenuController.Tile> tiles = GC_TileMenuController.getTiles('', 'en');
        Test.stopTest();
        
        System.assertNotEquals(null, tiles, 'Tiles list should not be null');
        System.assertEquals(0, tiles.size(), 'Tiles list should be empty when country is blank');
    }

    @isTest
    static void testGetTiles_WithNullLanguage() {
        Test.startTest();
        List<GC_TileMenuController.Tile> tiles = GC_TileMenuController.getTiles('US', null);
        Test.stopTest();
        
        System.assertNotEquals(null, tiles, 'Tiles list should not be null');
        // When language is null, it should default to 'en' and return tiles
        // This test verifies the method doesn't throw an exception
    }

    @isTest
    static void testGetTiles_WithBlankLanguage() {
        Test.startTest();
        List<GC_TileMenuController.Tile> tiles = GC_TileMenuController.getTiles('US', '');
        Test.stopTest();
        
        System.assertNotEquals(null, tiles, 'Tiles list should not be null');
        // When language is blank, it should default to 'en' and return tiles
        // This test verifies the method doesn't throw an exception
    }

    @isTest
    static void testGetTiles_WithSpecificLanguage() {
        Test.startTest();
        List<GC_TileMenuController.Tile> tiles = GC_TileMenuController.getTiles('US', 'es');
        Test.stopTest();
        
        System.assertNotEquals(null, tiles, 'Tiles list should not be null');
        // Verify tiles are returned for the specific language
    }

    @isTest
    static void testGetTiles_MaxThreeTiles() {
        Test.startTest();
        List<GC_TileMenuController.Tile> tiles = GC_TileMenuController.getTiles('US', 'en');
        Test.stopTest();
        
        System.assertNotEquals(null, tiles, 'Tiles list should not be null');
        System.assert(tiles.size() <= 3, 'Should return maximum of 3 tiles');
    }

    @isTest
    static void testGetTiles_TileProperties() {
        Test.startTest();
        List<GC_TileMenuController.Tile> tiles = GC_TileMenuController.getTiles('US', 'en');
        Test.stopTest();
        
        if (tiles.size() > 0) {
            GC_TileMenuController.Tile firstTile = tiles[0];
            // Verify that tile properties are properly populated
            System.assertNotEquals(null, firstTile.id, 'Tile id should not be null');
            // Other properties may be null depending on metadata configuration
        }
    }

    @isTest
    static void testGetTiles_NonExistentCountry() {
        Test.startTest();
        List<GC_TileMenuController.Tile> tiles = GC_TileMenuController.getTiles('XX', 'en');
        Test.stopTest();
        
        System.assertNotEquals(null, tiles, 'Tiles list should not be null');
        // Should return empty list for non-existent country
        System.assertEquals(0, tiles.size(), 'Should return empty list for non-existent country');
    }
}