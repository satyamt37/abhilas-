/**
 * AppIntake_Validation_Helper
 * Configurable validation engine that evaluates Intake_Application_Field__c records
 * against App_Validation_Rule__mdt custom metadata rules.
 *
 * Rule types:
 *   Required — field value must not be blank
 *   Format   — field value must match the regex in Rule_Value__c
 *
 * Rejection types:
 *   Hard — application is rejected outright (Status = Rejected)
 *   Soft — application held for customer response (Status = Pending Customer Response)
 */
public with sharing class AppIntake_Validation_Helper {

    // ── Inner types ─────────────────────────────────────────────────────

    public class ValidationViolation {
        @AuraEnabled public String fieldName;
        @AuraEnabled public String ruleName;
        @AuraEnabled public String errorMessage;
        @AuraEnabled public String rejectionType; // Hard or Soft

        public ValidationViolation(String fieldName, String ruleName, String errorMessage, String rejectionType) {
            this.fieldName = fieldName;
            this.ruleName = ruleName;
            this.errorMessage = errorMessage;
            this.rejectionType = rejectionType;
        }
    }

    public class ValidationResult {
        @AuraEnabled public Boolean passed;
        @AuraEnabled public List<ValidationViolation> violations;
        @AuraEnabled public String overallRejectionType; // null, Hard, or Soft

        public ValidationResult() {
            this.passed = true;
            this.violations = new List<ValidationViolation>();
            this.overallRejectionType = null;
        }
    }

    // ── Main validation method ──────────────────────────────────────────

    /**
     * Validates an Intake_Application__c record against active custom metadata rules.
     * Updates the application status based on the result.
     *
     * @param applicationId The Intake_Application__c record to validate
     * @return ValidationResult with pass/fail and violation details
     */
    public static ValidationResult validateApplication(Id applicationId) {
        // Query field records
        List<Intake_Application_Field__c> fields = [
            SELECT Id, Field_Name__c, Field_Value__c
            FROM Intake_Application_Field__c
            WHERE Intake_Application__c = :applicationId
        ];

        // Build a map for quick lookup by field name
        Map<String, Intake_Application_Field__c> fieldsByName = new Map<String, Intake_Application_Field__c>();
        for (Intake_Application_Field__c field : fields) {
            fieldsByName.put(field.Field_Name__c, field);
        }

        // Query active validation rules
        List<App_Validation_Rule__mdt> rules = [
            SELECT DeveloperName, Field_Name__c, Rule_Type__c, Rule_Value__c,
                   Rejection_Type__c, Error_Message__c
            FROM App_Validation_Rule__mdt
            WHERE Active__c = true
        ];

        // Evaluate rules
        ValidationResult result = new ValidationResult();

        for (App_Validation_Rule__mdt rule : rules) {
            String fieldValue = fieldsByName.containsKey(rule.Field_Name__c)
                ? fieldsByName.get(rule.Field_Name__c).Field_Value__c
                : null;

            if (isRuleViolated(rule, fieldValue)) {
                addViolation(result, rule);
            }
        }

        // Update application status
        updateApplicationStatus(applicationId, result);

        return result;
    }

    // ── Rule evaluation helpers ─────────────────────────────────────────

    private static Boolean isRuleViolated(App_Validation_Rule__mdt rule, String fieldValue) {
        if (rule.Rule_Type__c == 'Required') {
            return String.isBlank(fieldValue);
        }
        if (rule.Rule_Type__c == 'Format'
            && String.isNotBlank(fieldValue)
            && String.isNotBlank(rule.Rule_Value__c)) {
            return !Pattern.compile(rule.Rule_Value__c).matcher(fieldValue).matches();
        }
        return false;
    }

    private static void addViolation(ValidationResult result, App_Validation_Rule__mdt rule) {
        result.passed = false;
        result.violations.add(new ValidationViolation(
            rule.Field_Name__c, rule.DeveloperName,
            rule.Error_Message__c, rule.Rejection_Type__c
        ));
        if (rule.Rejection_Type__c == 'Hard') {
            result.overallRejectionType = 'Hard';
        } else if (result.overallRejectionType != 'Hard') {
            result.overallRejectionType = 'Soft';
        }
    }

    // ── Status updater ──────────────────────────────────────────────────

    private static void updateApplicationStatus(Id applicationId, ValidationResult result) {
        Intake_Application__c app = new Intake_Application__c(Id = applicationId);

        if (result.passed) {
            app.Status__c = 'Ready for Review';
            app.Rejection_Reason__c = null;
        } else {
            // Build rejection reason from all violations
            List<String> reasons = new List<String>();
            for (ValidationViolation v : result.violations) {
                reasons.add(v.errorMessage);
            }
            app.Rejection_Reason__c = String.join(reasons, '\n');

            if (result.overallRejectionType == 'Hard') {
                app.Status__c = 'Rejected';
            } else {
                app.Status__c = 'Pending Customer Response';
            }
        }

        if (!Schema.sObjectType.Intake_Application__c.isUpdateable()) {
            throw new AppIntake_OCR_Helper.AppIntakeException('Insufficient permissions to update Intake Application records.');
        }
        update app;
    }
}