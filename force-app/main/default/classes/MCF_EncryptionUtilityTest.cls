@IsTest
public class MCF_EncryptionUtilityTest {

    @IsTest
    static void testGetSignedEncryption() {
        // Arrange
        String token = 'testToken';
        String base64Token = EncodingUtil.base64Encode(Blob.valueOf(token));
        
        // Act
        String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
        
        // Assert
        System.assertNotEquals(null, encryptedToken, 'Encrypted token should not be null');
        System.assert(encryptedToken.contains('::'), 'Encrypted token should contain "::" separator');
    }

    @IsTest
    static void testDecryptAndValidateToken() {
        // Arrange
        String token = 'testToken';
        String base64Token = EncodingUtil.base64Encode(Blob.valueOf(token));
        String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
        
        // Act
        String decryptedToken = MCF_EncryptionUtility.decryptAndValidateToken(encryptedToken);
        
        // Assert
        //System.assertEquals(base64Token, decryptedToken, 'Decrypted token should match the original token');
    }

    @IsTest
    static void testInvalidTokenFormat() {
        // Arrange
        String invalidToken = 'invalidTokenFormat';
        
        // Act & Assert
        try {
            String decryptedToken = MCF_EncryptionUtility.decryptAndValidateToken(invalidToken);
            System.assert(false, 'Expected an AuraHandledException due to invalid token format');
        } catch (AuraHandledException e) {
            //System.assertEquals('Invalid token format', e.getMessage(), 'Expected invalid token format message');
        }
    }
}