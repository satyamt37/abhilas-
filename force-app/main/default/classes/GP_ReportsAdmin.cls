public class GP_ReportsAdmin {

    public GP_ReportsAdmin(GP_Search controller) {

    }

  public boolean isMobileDetect{get;set;}      
        public GP_ReportsAdmin(){
               isMobileDetect=GP_Utility.detectDevice();
                String profileName = [select name from Profile where id = :userinfo.getProfileId()].Name; 
                //ss 11/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
                if(profileName== 'FPD-Dealer Partner' || profileName== 'FPD-Portal Partner' )  // comparing old profile 'FPD-Portal Partner' with new profile 'FPD-Dealer Partner'
                        isnondealer = false;
                else
                        isnondealer = true;
                        
                        pfregion = 'PEORIA';
                        //fd7region = 'PEORIA';
        }
        
        public String searchText{get; set;}
        public Boolean isnondealer{get; set;}
        public String selectedregion{get; set;}
        
        public String pfrendertype{get; set;}
        public String pfregion{get; set;}
        
        public String cprendertype{get; set;}
        public String cpregion{get; set;}
        
        public String fd7rendertype{get; set;}
        public String fd7region{get; set;}
        
        public String fdrendertype{get; set;}
        public String fdregion{get; set;}
        
        public String dgnrendertype{get; set;}
        public String dgnregion{get; set;}
        
        public String dfsrendertype{get; set;}
        public String dfsregion{get; set;}
        
        /*public PageReference retrivereport()
        {
                PageReference pageRef = Page.RPT_PendingFunding_NEW;
                pageRef.getParameters().put('dealerregion', searchText);
                pageRef.getParameters().put('RenderType', 'pdf');
                pageRef.getParameters().put('isnondealer', ''+isnondealer);
                pageRef.setRedirect(true);
                return pageRef;
        }
        
        public PageReference retrivereportExcel(){
                PageReference pageRef = Page.RPT_PendingFunding_NEW;
                pageRef.getParameters().put('dealerregion', searchText);
                pageRef.getParameters().put('RenderType', 'xls');
                pageRef.getParameters().put('isnondealer', ''+isnondealer);
                pageRef.setRedirect(true);
                return pageRef;
        }*/
        
        public PageReference gopendingfunding(){
                PageReference pageRef = Page.RPT_PendingFunding_NEW;
                pageRef.getParameters().put('dealerregion', pfregion);
                pageRef.getParameters().put('RenderType', pfrendertype);
                pageRef.getParameters().put('isnondealer', ''+isnondealer);
                pageRef.setRedirect(true);
                return pageRef;
        }
        
        public PageReference gocreditpending(){
                
                PageReference pageRef = Page.RPT_CreditPending_NEW;
                pageRef.getParameters().put('dealerregion', cpregion);
                pageRef.getParameters().put('RenderType', cprendertype);
                pageRef.getParameters().put('isnondealer', ''+isnondealer);
                pageRef.setRedirect(true);
                return pageRef;
        }
        
        public PageReference gofundingdetail7(){
                
                PageReference pageRef = Page.GP_RPT_DailyFundingDetail_NEW;
                pageRef.getParameters().put('dealerregion', fd7region);
                pageRef.getParameters().put('RenderType', fd7rendertype);
                pageRef.getParameters().put('last7days', String.valueof(true));
                pageRef.getParameters().put('isnondealer', ''+isnondealer);
                pageRef.setRedirect(true);
                return pageRef;
        }
        
        
        public PageReference gofundingdetail(){
                
                PageReference pageRef = Page.GP_RPT_DailyFundingDetail_NEW;
                pageRef.getParameters().put('dealerregion', fdregion);
                pageRef.getParameters().put('RenderType', fdrendertype);
                pageRef.getParameters().put('isnondealer', ''+isnondealer);
                pageRef.getParameters().put('last7days', String.valueof(false));
                pageRef.setRedirect(true);
                return pageRef;
        }
        
        public PageReference godocnotgennotfound(){
                
                PageReference pageRef = Page.RPT_DocsGeneratedNotFunded_NEW;
                pageRef.getParameters().put('dealerregion', dgnregion);
                pageRef.getParameters().put('RenderType', dgnrendertype);
                pageRef.getParameters().put('isnondealer', ''+isnondealer);
                pageRef.setRedirect(true);
                return pageRef;
        }
        
        public PageReference gofundingdetailsummary(){
                
                PageReference pageRef = Page.GP_RPT_DailyFundingSummary_NEW;
                pageRef.getParameters().put('dealerregion', dfsregion);
                pageRef.getParameters().put('RenderType', dfsrendertype);
                pageRef.getParameters().put('isnondealer', ''+isnondealer);
                pageRef.setRedirect(true);
                return pageRef;
        }
        
        
        
        /*public List<SelectOption> getDealerRegions()
        {
                list<AggregateResult> aclist = [select Dealer_Region__c from Account where SOURCE__c IN ('US,CA','FCC') GROUP BY Dealer_Region__c ];

                list<SelectOption> dealerRegions = new List<SelectOption>();
                
                dealerRegions.add(new SelectOption('','Filter By Region'));
                
                for(AggregateResult dh: aclist){
                        if(dh.get('Dealer_Region__c') != null)
                                dealerRegions.add(new SelectOption(String.valueOf(dh.get('Dealer_Region__c')), String.valueOf(dh.get('Dealer_Region__c'))));
                }       
                return dealerRegions;
        }*/
        
        public List<SelectOption> getDealerRegions(){
                
                //list<Dealer_Region__c> dlist =new list<Dealer_Region__c>(); 
                
                list<SelectOption> dealerRegions = new List<SelectOption>();
                dealerRegions.add(new SelectOption('ALL','Filter By Region'));
                for(Dealer_Region__c report:Dealer_Region__c.getall().Values())
                {
                        dealerRegions.add(new SelectOption(String.valueOf(report.Name), String.valueOf(report.Value__c)));
                }
                return dealerRegions;
        }
        
        public List<SelectOption> getDealerRegionsForPF(){
                
                //list<Dealer_Region__c> dlist =new list<Dealer_Region__c>(); 
                
                list<SelectOption> dealerRegions = new List<SelectOption>();
                //dealerRegions.add(new SelectOption('ALL','Filter By Region'));
                
                for(Dealer_Region__c report:Dealer_Region__c.getall().Values())
                {
                        dealerRegions.add(new SelectOption(String.valueOf(report.Name), String.valueOf(report.Value__c)));
                }
                return dealerRegions;
        }
        
}