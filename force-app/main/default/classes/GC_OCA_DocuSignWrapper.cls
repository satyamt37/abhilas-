/*<!--
- @author  Spandana Shekar
- @date    06/30/2024
-
- @description Wrapper Class for the docusign request body
- 
- @log
- =======================================================================================
- Date           Developer                         Description    
- =======================================================================================
-   
-->*/

public class GC_OCA_DocuSignWrapper {
public data data;
    
    public class data{
        public envelopeSummary envelopeSummary; 
    }
    public class envelopeSummary{
        public customFields customFields;
    }
    public class customFields{
        public List<textCustomFields> textCustomFields;
    }
    public class textCustomFields{
        public String name;
        public String value;
    }
}