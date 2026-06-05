/**
 * @author Perficient Inc.
 * @date 4/10/2025
 * @description Wrapper Class for the Docusign REST resource request body
 */

public with sharing class GC_INS_DocusignWrapper {
    public data data;
    public String event;

    public class data{
        public envelopeSummary envelopeSummary; 
     
    }

    public class envelopeSummary{
        public recipients recipients;
        public String status;
        public customFields customFields;
    }
    public class customFields{
        public List<textCustomFields> textCustomFields;
    }
    public class textCustomFields{
        public String name;
        public String value;
    }

    public class recipients {
        public List<signers> signers;
    }

    public class signers {
        public tabs tabs;
    }

    public class tabs {
        public List<radioGroupTabs> radioGroupTabs;
    }

    public class radioGroupTabs {
        public String groupName;
        public List<radios> radios;
    }

    public class radios {
        public String value;
        public String selected;
    }
}