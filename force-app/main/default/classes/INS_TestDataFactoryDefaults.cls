/**===============================================================================
* @name: INS_TestDataFactoryDefaults
* @author: Toluwani Aina-Badejo
* @date: 3rd October 2025
* @description: Container class for per-SObject default value providers.
*               Each nested class implements INS_TestDataFactory.FieldDefaults
*               and provides predefined default field values for test records.
*
* Usage Notes:
*   Add one nested class per SObject type that needs defaults in tests.
*   The factory will automatically detect and use these providers.
*
* Example:
*   public class AccountDefaults implements INS_TestDataFactory.FieldDefaults {
*       public Map<Schema.SObjectField, Object> getFieldDefaults() {
*           return new Map<Schema.SObjectField, Object> {
*               Account.Name => 'Test Account'
*           };
*       }
*   }
*
* Date  Modified   Modified By            Description of the update
  03 Oct 2025      Toluwani Aina-Badejo   Created
==================================================================================*/

@IsTest
public class INS_TestDataFactoryDefaults {
    
    /**
* @description Provides default field values for Account records in tests.
*              Includes standard defaults for fields such as RecordTypeId and Name
*              to ensure test accounts are properly configured for common scenarios.
*/
    public class AccountDefaults implements INS_TestDataFactory.FieldDefaults {
        public Map<Schema.SObjectField, Object> getFieldDefaults() {
            return new Map<Schema.SObjectField, Object> {
                Account.RecordTypeId => INS_Utils.getRecordTypeId('Account', 'Customer_Account_Type'),
                Account.Name => 'Test Account',
                Account.Customer_Classification__c => 'Sole Trader',
                Account.Source__c => 'US',
                Account.Account_Country__c => 'US'
                // Add only fields that are universally required for all Account scenarios
                // All other fields should be set in specific test classes
            };
        }
    } // End of AccountDefaults class
    
    /**
* @description Provides default field values for Contact records in tests.
*              Includes standard defaults for fields such as RecordTypeId and LastName
*              to ensure test contacts are properly configured for common scenarios.
*/
    public class ContactDefaults implements INS_TestDataFactory.FieldDefaults {
        public Map<Schema.SObjectField, Object> getFieldDefaults() {
            return new Map<Schema.SObjectField, Object> {
                Contact.RecordTypeId => INS_Utils.getRecordTypeId('Contact', 'Standard_Contact_Record_Type'),
                Contact.FirstName => 'Test',
                Contact.LastName => 'Contact',
                Contact.Email => 'instestcontact@test.com'
                // Add only fields that are universally required for all Contact scenarios
                // All other fields should be set in specific test classes
            };
        }
    } // End of ContactDefaults class
    
    /**
* @description Provides default field values for Claim records in tests.
*              Includes standard defaults for fields such as Name
*              to ensure test claims are properly configured for common scenarios.
*/
    public class ClaimDefaults implements INS_TestDataFactory.FieldDefaults {
        public Map<Schema.SObjectField, Object> getFieldDefaults() {
            return new Map<Schema.SObjectField, Object> {
                Claim.Name => 'Test Claim'
                // Add only fields that are universally required for all Claim scenarios
                // All other fields should be set in specific test classes
            };
        }
    } // End of ClaimDefaults class
    
    /**
* @description Provides default field values for ClaimItem records in tests.
*              Includes standard defaults for fields such as Name
*              to ensure test claim items are properly configured for common scenarios.
*/
    public class ClaimItemDefaults implements INS_TestDataFactory.FieldDefaults {
        public Map<Schema.SObjectField, Object> getFieldDefaults() {
            return new Map<Schema.SObjectField, Object> {
                ClaimItem.Name => 'Test Claim Item'
                // Add only fields that are universally required for all Claim Item scenarios
                // All other fields should be set in specific test classes
            };
        }
    } // End of ClaimItemDefaults class
    
    /**
* @description Provides default field values for ClaimCoverage records in tests.
*              Includes standard defaults for fields such as Name and InternalReserveMode
*              to ensure test claim coverages are properly configured for common scenarios.
*/
    public class ClaimCoverageDefaults implements INS_TestDataFactory.FieldDefaults {
        public Map<Schema.SObjectField, Object> getFieldDefaults() {
            return new Map<Schema.SObjectField, Object> {
                ClaimCoverage.Name => 'Test Claim Coverage',
                ClaimCoverage.InternalReserveMode => 'CoverageReserve'
                // Add only fields that are universally required for all Claim Coverage scenarios
                // All other fields should be set in specific test classes
            };
        }
    } // End of ClaimCoverageDefaults class
    
    /**
* @description Provides default field values for CE Claim records in tests.
*              Includes standard defaults for fields such as RecordTypeId and Name
*              to ensure test CE claims are properly configured for common scenarios.
*/
    public class CEClaimDefaults implements INS_TestDataFactory.FieldDefaults {
        public Map<Schema.SObjectField, Object> getFieldDefaults() {
            String ceClaimRecordTypeDeveloperName = 
                INS_Application_Defaults__mdt.getInstance('INS_CE_CLM_Rec_Type_Dev_Name')?.INS_Short_Text_Value__c?.trim();
            
            return new Map<Schema.SObjectField, Object> {
                Claim.RecordTypeId => INS_Utils.getRecordTypeId('Claim', ceClaimRecordTypeDeveloperName),
                Claim.Name => 'Test Claim',
                Claim.Status => 'Claims Intake',
                Claim.INS_Dealer_Code__c => '000',
                Claim.ReportDate => Date.today()
                // Add only fields that are universally required for all CE Claim scenarios
                // All other fields should be set in specific test classes
            };
        }
    } // End of CEClaimDefaults class
    
    /**
* @description Provides default field values for EPP Claim records in tests.
*              Includes standard defaults for fields such as RecordTypeId and Name
*              to ensure test EPP claims are properly configured for common scenarios.
*/
    public class EPPClaimDefaults implements INS_TestDataFactory.FieldDefaults {
        public Map<Schema.SObjectField, Object> getFieldDefaults() {
            String eppClaimRecordTypeDeveloperName = 
                INS_Application_Defaults__mdt.getInstance('INS_EPP_CLM_Rec_Type_Dev_Name')?.INS_Short_Text_Value__c?.trim();
            
            return new Map<Schema.SObjectField, Object> {
                Claim.RecordTypeId => INS_Utils.getRecordTypeId('Claim', eppClaimRecordTypeDeveloperName),
                Claim.Name => 'Test Claim',
                Claim.Status => 'New',
                Claim.INS_Dealer_Code__c => '000',
                Claim.ReportDate => Date.today()
                // Add only fields that are universally required for all EPP Claim scenarios
                // All other fields should be set in specific test classes
            };
        }
    } // End of EPPClaimDefaults class
    
    /**
* @description Provides default field values for InsurancePolicy records in tests.
*              Includes standard defaults for fields such as Name and PolicyName
*              to ensure test policy records are properly configured for common scenarios.
*/
    public class InsurancePolicyDefaults implements INS_TestDataFactory.FieldDefaults {
        public Map<Schema.SObjectField, Object> getFieldDefaults() {
            Date today = Date.today();
            Date effectiveDate = today.addMonths(-1);
            Date expirationDate = effectiveDate.addMonths(12);
            
            return new Map<Schema.SObjectField, Object> {
                InsurancePolicy.Name => 'PO-' + String.valueOf(Math.abs(Crypto.getRandomInteger())),
                InsurancePolicy.PolicyName => 'Test Policy',
                InsurancePolicy.EffectiveDate => effectiveDate,
                InsurancePolicy.ExpirationDate => expirationDate
                // Add only fields that are universally required for all Insurance Policy scenarios
                // All other fields should be set in specific test classes
            };
        }
    } // End of InsurancePolicyDefaults class
    
    /**
* @description Provides default field values for InsurancePolicyAsset records in tests.
*              Includes standard defaults for fields such as Name
*              to ensure test policy asset records are properly configured for common scenarios.
*/
    public class InsurancePolicyAssetDefaults implements INS_TestDataFactory.FieldDefaults {
        public Map<Schema.SObjectField, Object> getFieldDefaults() {
            return new Map<Schema.SObjectField, Object> {
                InsurancePolicyAsset.AssetName => 'Asset-0001'
                // Add only fields that are universally required for all Insurance Policy Asset scenarios
                // All other fields should be set in specific test classes
            };
        }
    } // End of InsurancePolicyAssetDefaults class
    
    /**
* @description Provides default field values for InsurancePolicyCoverage records in tests.
*              Includes standard defaults for fields such as Name
*              to ensure test policy coverage records are properly configured for common scenarios.
*/
    public class InsurancePolicyCoverageDefaults implements INS_TestDataFactory.FieldDefaults {
        public Map<Schema.SObjectField, Object> getFieldDefaults() {
            return new Map<Schema.SObjectField, Object> {
                InsurancePolicyCoverage.CoverageName => 'Test Coverage'
                // Add only fields that are universally required for all Insurance Policy Coverage scenarios
                // All other fields should be set in specific test classes
            };
        }
    } // End of InsurancePolicyCoverageDefaults class
    
    /**
* @description Provides default field values for System Administrator user records in tests.
*              Sets up standard admin profile, role, and required fields for test users.
*/
    public class AdminUserDefaults implements INS_TestDataFactory.FieldDefaults {
        public Map<Schema.SObjectField, Object> getFieldDefaults() {
            // Retrieve the System Administrator profile details
            Profile adminProfile = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
            
            return new Map<Schema.SObjectField, Object> {
                User.Email => 'instestadmin@company.org',
                User.Username => 'instestadmin@company.org',
                User.FirstName => 'Admin',
                User.LastName => 'User',
                User.Alias => 'admtest',
                User.ProfileId => adminProfile.Id,
                User.LocaleSidKey => 'en_US',
                User.LanguageLocaleKey => 'en_US',
                User.TimeZoneSidKey => 'America/Chicago',
                User.EmailEncodingKey => 'UTF-8',
                User.IsActive => true,
                User.FederationIdentifier => 'instestadmin'
            };
        }
    } // End of AdminUserDefaults class
}