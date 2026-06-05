public with sharing class GC_CVA_SOC_Wrapper {
    public class authResultWrapper{
        public boolean isError;
        public string result;
    }
    public class serviceIntervalWrapper{
        public serviceIntervalResponse socResult;
        public boolean isError;
        public string status;
    }
    public class serviceOption{
        public boolean isPM;
        public integer firstInterval;
        public string descriptionShort;
        public list<associatedMedia> associatedMedias;
    }
    public class serviceIntervalResponse{
        public string Message;//new change
        public list<serviceOption> serviceOptions;
    }
    public class associatedMedia{
        public string mediaid;
        public media media;
    }
    public class media{
        public string language;
        public list<pdfLink> pdflinks;
    }
    public class pdflink{
        public string link;
    }
}