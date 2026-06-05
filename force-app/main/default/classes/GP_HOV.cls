public with sharing class GP_HOV {
    public class IndexDetailsType {
        public GP_HOV.DOCUMENT DOCUMENT;
        private String[] DOCUMENT_type_info = new String[]{'DOCUMENT','http://SalesForceToHOV','DOCUMENT','1','1','false'};
        private String[] apex_schema_type_info = new String[]{'http://SalesForceToHOV','false','false'};
        private String[] field_order_type_info = new String[]{'DOCUMENT'};
    }
    public class FieldType {
        public String FILENAME;
        public String NAME;
        public String VALUE;
        public String PAGES;
        public String LINE;
        private String[] FILENAME_type_info = new String[]{'FILENAME','http://www.w3.org/2001/XMLSchema','string','1','1','false'};
        private String[] NAME_type_info = new String[]{'NAME','http://www.w3.org/2001/XMLSchema','string','1','1','false'};
        private String[] VALUE_type_info = new String[]{'VALUE','http://www.w3.org/2001/XMLSchema','string','1','1','false'};
        private String[] PAGES_type_info = new String[]{'PAGES','http://www.w3.org/2001/XMLSchema','string','1','1','false'};
        private String[] LINE_att_info = new String[]{'LINE'};
        private String[] apex_schema_type_info = new String[]{'http://SalesForceToHOV','false','false'};
        private String[] field_order_type_info = new String[]{'FILENAME','NAME','VALUE','PAGES'};
    }
    public class Query {
        public String RptID;
        public boolean isFCC;
        public String ProfitCode;
        public String Database;
        public String QueryXML;
        private String[] RptID_type_info = new String[]{'RptID','http://www.w3.org/2001/XMLSchema','string','1','1','false'};
        private String[] ProfitCode_type_info = new String[]{'ProfitCode','http://www.w3.org/2001/XMLSchema','string','1','1','false'};
        private String[] Database_type_info = new String[]{'Database','http://www.w3.org/2001/XMLSchema','string','1','1','false'};
        private String[] isFCC_type_info = new String[]{'isFCC','http://www.w3.org/2001/XMLSchema','string','1','1','false'};
        private String[] QueryXML_type_info = new String[]{'QueryXML','http://www.w3.org/2001/XMLSchema','string','1','1','false'};
        private String[] apex_schema_type_info = new String[]{'http://SalesForceToHOV','false','false'};
        private String[] field_order_type_info = new String[]{'RptID','ProfitCode','Database','QueryXML', 'isFCC'};
    }/*
    public class ShortResult {
        public String StatusXML;
        public String ResultXML;
        private String[] StatusXML_type_info = new String[]{'StatusXML','http://www.w3.org/2001/XMLSchema','string','1','1','false'};
        private String[] ResultXML_type_info = new String[]{'ResultXML','http://www.w3.org/2001/XMLSchema','string','1','1','false'};
        private String[] apex_schema_type_info = new String[]{'http://SalesForceToHOV','false','false'};
        private String[] field_order_type_info = new String[]{'StatusXML','ResultXML'};
    }*/
    public class DOCUMENT {
        public GP_HOV.FieldType[] FIELD;
        private String[] FIELD_type_info = new String[]{'FIELD','http://SalesForceToHOV','FieldType','1','-1','false'};
        private String[] apex_schema_type_info = new String[]{'http://SalesForceToHOV','false','false'};
        private String[] field_order_type_info = new String[]{'FIELD'};
    }
    public class MASSEXTRACT {
        public GP_HOV.DOCUMENT[] DOCUMENT;
        private String[] DOCUMENT_type_info = new String[]{'DOCUMENT','http://SalesForceToHOV','DOCUMENT','1','-1','false'};
        private String[] apex_schema_type_info = new String[]{'http://SalesForceToHOV','false','false'};
        private String[] field_order_type_info = new String[]{'DOCUMENT'};
    }
    public class DocumentListType {
        public GP_HOV.MASSEXTRACT MASSEXTRACT;
        private String[] MASSEXTRACT_type_info = new String[]{'MASSEXTRACT','http://SalesForceToHOV','MASSEXTRACT','1','1','false'};
        private String[] apex_schema_type_info = new String[]{'http://SalesForceToHOV','false','false'};
        private String[] field_order_type_info = new String[]{'MASSEXTRACT'};
    }/*
    public class BatchDetails {
        public String IndexFile;
        public String ZipFileAttachment;
        private String[] IndexFile_type_info = new String[]{'IndexFile','http://www.w3.org/2001/XMLSchema','base64Binary','1','1','false'};
        private String[] ZipFileAttachment_type_info = new String[]{'ZipFileAttachment','http://www.w3.org/2001/XMLSchema','base64Binary','1','1','false'};
        private String[] apex_schema_type_info = new String[]{'http://SalesForceToHOV','false','false'};
        private String[] field_order_type_info = new String[]{'IndexFile','ZipFileAttachment'};
    }*/
    public class FileAttachment {
        public String FileName;
        public GP_HOV.AttachmentType Attachment;
        private String[] FileName_type_info = new String[]{'FileName','http://www.w3.org/2001/XMLSchema','string','1','1','false'};
        private String[] Attachment_type_info = new String[]{'Attachment','http://SalesForceToHOV','AttachmentType','1','1','false'};
        private String[] apex_schema_type_info = new String[]{'http://SalesForceToHOV','false','false'};
        private String[] field_order_type_info = new String[]{'FileName','Attachment'};
    }/*
    public class UploadResult {
        public String Response;
        public Boolean Success;
        private String[] Response_type_info = new String[]{'Response','http://www.w3.org/2001/XMLSchema','string','1','1','false'};
        private String[] Success_type_info = new String[]{'Success','http://www.w3.org/2001/XMLSchema','boolean','1','1','false'};
        private String[] apex_schema_type_info = new String[]{'http://SalesForceToHOV','false','false'};
        private String[] field_order_type_info = new String[]{'Response','Success'};
    }*/
    public class UserInfo {
        public String user_x;
        public String pass;
        private String[] user_x_type_info = new String[]{'user','http://www.w3.org/2001/XMLSchema','string','1','1','false'};
        private String[] pass_type_info = new String[]{'pass','http://www.w3.org/2001/XMLSchema','string','1','1','false'};
        private String[] apex_schema_type_info = new String[]{'http://SalesForceToHOV','false','false'};
        private String[] field_order_type_info = new String[]{'user_x','pass'};
    }
    public class DocumentType {
        public GP_HOV.IndexDetailsType IndexDetails;
        public GP_HOV.FileAttachment[] FileAttachmentList;
        private String[] IndexDetails_type_info = new String[]{'IndexDetails','http://SalesForceToHOV','IndexDetailsType','1','1','false'};
        private String[] FileAttachmentList_type_info = new String[]{'FileAttachmentList','http://SalesForceToHOV','FileAttachment','0','-1','false'};
        private String[] apex_schema_type_info = new String[]{'http://SalesForceToHOV','false','false'};
        private String[] field_order_type_info = new String[]{'IndexDetails','FileAttachmentList'};
    }
    public class Results {
        public String ResponseXML;
        public String StatusXML;
        public GP_HOV.DocumentListType DocumentList;
        public GP_HOV.FileAttachment DocumentListAsFile;
        public GP_HOV.DocumentType[] Documents;
        private String[] ResponseXML_type_info = new String[]{'ResponseXML','http://www.w3.org/2001/XMLSchema','string','1','1','false'};
        private String[] StatusXML_type_info = new String[]{'StatusXML','http://www.w3.org/2001/XMLSchema','string','1','1','false'};
        private String[] DocumentList_type_info = new String[]{'DocumentList','http://SalesForceToHOV','DocumentListType','1','1','false'};
        private String[] DocumentListAsFile_type_info = new String[]{'DocumentListAsFile','http://SalesForceToHOV','FileAttachment','1','1','false'};
        private String[] Documents_type_info = new String[]{'Documents','http://SalesForceToHOV','DocumentType','0','-1','false'};
        private String[] apex_schema_type_info = new String[]{'http://SalesForceToHOV','false','false'};
        private String[] field_order_type_info = new String[]{'ResponseXML','StatusXML','DocumentList','DocumentListAsFile','Documents'};
    }
    public class AttachmentType {
        public GP_HOV_Include.Include Include;
        public String PDFData;
        private String[] Include_type_info = new String[]{'Include','http://www.w3.org/2004/08/xop/include','Include','1','1','false'};
        private String[] PDFData_type_info = new String[]{'PDFData','http://www.w3.org/2001/XMLSchema','string','1','1','false'};
        private String[] apex_schema_type_info = new String[]{'http://SalesForceToHOV','false','false'};
        private String[] field_order_type_info = new String[]{'Include','PDFData'};
    }
}