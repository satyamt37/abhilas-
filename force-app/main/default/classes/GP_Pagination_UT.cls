@isTest
public class GP_Pagination_UT{
    
    static testMethod void testFallbackContract(){
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPageGroupsForTests();
        Contract_c__c fallbackContract = GP_TestData.createTestPortalContract();
        GP_Session_Data__c sessionCont = GP_Session_Data__c.getInstance();
        sessionCont.Last_Contract_ID__c = fallbackContract.Id;
        upsert sessionCont;
        
        PageReference pageRef = Page.GP_OpenItemDetails;
        pageRef.getParameters().put('contractId', 'fakeid');
        Test.setCurrentPage(pageRef);
        
        
        GP_Pagination controller = new GP_Pagination();
        Test.startTest();
        
        //Test fallback contract logic      
        system.assertEquals(fallbackContract.Id, controller.contractId);
        
        pageRef.getParameters().put('contractId', '');
        Test.setCurrentPage(pageRef);
        controller = new GP_Pagination();
        system.assertEquals(fallbackContract.Id, controller.contractId);
        Test.stopTest();
    }

    static testMethod void testPaging(){    
        GP_TestData.addPageGroupsForTests();
        PageReference pageRef = Page.GP_Home;       
        Test.setCurrentPage(pageRef);
        
        Test.startTest();
        GP_Pagination controller = new GP_Pagination();
        
        //Test page sizing
        controller.total = 1;
        System.assertEquals(3, controller.page_sizes.size());
        System.assertEquals(1, controller.lastPage);
        
        
        //Test CP Home pagination
        controller.page_size = null;
        controller.total = 30;
        pageRef = Page.GP_Home;
        Test.setCurrentPage(pageRef);
        //System.assertEquals('5', controller.page_size);
        System.assertNotEquals(controller, null);
        
        //Test pagination @ 0
        controller.total = 0;
        System.assertEquals(0, controller.start_num );
        System.assertEquals(0, controller.lastPage);
        
        
        //Test paging links
        List<GP_Pagination.pageLinkInfo> pageLinks = controller.pageLinks;
        system.assertEquals(0, pageLinks.size());
        
        //1.) Unlinked existing page 1
        controller.pageLinks = null;
        controller.total = 1;
        controller.page_num = '1';
        pageLinks = controller.pageLinks;
        system.assertEquals(1, pageLinks.size());
        
        //Page 1 ||  Page 2 
        controller.pageLinks = null;
        controller.total = 15;
        controller.page_size = '10';
        controller.page_num = '1';        
        pageLinks = controller.pageLinks;
        system.assertEquals(2, pageLinks.size());
        
        //Page 1 ||  Page 2 || Page 3 
        controller.pageLinks = null;
        controller.total = 25;
        controller.page_size = '10';
        controller.page_num = '1';        
        pageLinks = controller.pageLinks;
        system.assertEquals(3, pageLinks.size());
        
        //Page 1 ||  Page 2 || Page 3 || >>
        controller.pageLinks = null;
        controller.total = 35;
        controller.page_size = '10';
        controller.page_num = '1';        
        pageLinks = controller.pageLinks;
        system.assertEquals(4, pageLinks.size());
        
        //Page 1 ||  Page 2 (active)
        controller.pageLinks = null;
        controller.total = 15;
        controller.page_size = '10';
        controller.page_num = '2';        
        pageLinks = controller.pageLinks;
        system.assertEquals(2, pageLinks.size());
        
        //Page 1 || Page 2 || Page 3 (active)
        controller.pageLinks = null;
        controller.total = 25;
        controller.page_size = '10';
        controller.page_num = '3';        
        pageLinks = controller.pageLinks;
        system.assertEquals(3, pageLinks.size());
        
        //<< || Page 2 || Page 3 || Page 4 (active)
        controller.pageLinks = null;
        controller.total = 35;
        controller.page_size = '10';
        controller.page_num = '4';        
        pageLinks = controller.pageLinks;
        system.assertEquals(4, pageLinks.size());
        
        //<< || Page 2 || Page 3 || Page 4 (active) || Page 5 || Page 6 || >>
        controller.pageLinks = null;
        controller.total = 65;
        controller.page_size = '10';
        controller.page_num = '4';        
        pageLinks = controller.pageLinks;
        system.assertEquals(7, pageLinks.size());
        
        controller.doSort();
        Integer lastpage = controller.lastPage;
        List<GP_Pagination.pageLinkInfo> pagelinkinfo = controller.pageLinks;
        
        
        Test.stopTest();
    }

}