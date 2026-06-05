@isTest(seeAllData=false)
public class GP_ReportsAdmin_UT{

    static testMethod void testMethod1() {                         
               ApexPages.currentPage().getHeaders().put('USER-AGENT','Android');
              Test.startTest();
              GP_ReportsAdmin obj = new GP_ReportsAdmin();
              obj.searchText='test';
              obj.selectedregion='US';
              obj.pfrendertype='test';
              obj.cprendertype='test';
              obj.fd7rendertype='test';
              obj.fdrendertype='test';
              obj.dgnrendertype='test';
              obj.dfsrendertype='test';
              obj.pfregion='US';
              obj.cpregion='US';
              obj.fd7region='US';
              obj.fdregion='US';
              obj.dgnregion='US';
                  
             
              obj.gopendingfunding();
              obj.gocreditpending();
              obj.gofundingdetail7();
              obj.gofundingdetail();
              obj.godocnotgennotfound();
              obj.gofundingdetailsummary();
              obj.getDealerRegions();
              obj.getDealerRegionsForPF();
                  
            Test.stopTest();
            System.assertNotEquals(obj, null);
      
      }
 }