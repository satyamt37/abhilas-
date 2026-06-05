public with sharing class FieldComplianceCategorizationReport {
    public FieldComplianceCategorizationReport() {
    }

    public String getCSV() {
        ApexPages.currentPage().getHeaders().put('Content-Disposition', 'attachment; filename=Field_Compliance_Categorization_Report.csv');
        
        // Query to get the DeveloperNames from EntityDefinition
        List<EntityDefinition> entityDefs = [SELECT DeveloperName FROM EntityDefinition];

        // Extract the DeveloperNames from the EntityDefinition records
        List<String> developerNames = new List<String>();
        for (EntityDefinition ed : entityDefs) {
            developerNames.add(ed.DeveloperName);
        }

        // Create a new list with DeveloperNames appended with '__c'
        List<String> developerNamesWithC = new List<String>();
        for (String name : developerNames) {
            developerNamesWithC.add(name + '__c');
        }

        // Combine both lists
        List<String> allDeveloperNames = new List<String>();
        allDeveloperNames.addAll(developerNames);
        allDeveloperNames.addAll(developerNamesWithC);

        // Second Query: Use those DeveloperNames in your main query
        List<FieldDefinition> fieldDefinitions = [SELECT DeveloperName, EntityDefinition.DeveloperName, ComplianceGroup, SecurityClassification
                                                  FROM FieldDefinition
                                                  WHERE EntityDefinitionId IN :allDeveloperNames AND ComplianceGroup != NULL];

        // Sort the list of FieldDefinition records by EntityDefinition.DeveloperName
        fieldDefinitions.sort(new Comparator());

        // Generate CSV content for FieldDefinition
        String csvContent = 'EntityDefinition.DeveloperName, DeveloperName,ComplianceGroup,SecurityClassification\n';
        for (FieldDefinition fd : fieldDefinitions) {
            csvContent += '"' + fd.EntityDefinition.DeveloperName + '","' + fd.DeveloperName + '","' + fd.ComplianceGroup + '","' + fd.SecurityClassification + '"\n';
        }
        return csvContent;
    }

    public class Comparator implements System.Comparator<FieldDefinition> {
        public Integer compare(FieldDefinition fd1, FieldDefinition fd2) {
            return fd1.EntityDefinition.DeveloperName.compareTo(fd2.EntityDefinition.DeveloperName);
        }
    }
}