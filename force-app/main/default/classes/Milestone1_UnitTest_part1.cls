@isTest
private class Milestone1_UnitTest_part1 {/*
    public static final String COLOR_COMPLETE = '#333333';
    public static final String COLOR_LATE = '#ee3322';
    public static final String COLOR_FUTURE = '#666666';
    public static final String COLOR_CURRENT = '#2299bb';
    
    static testMethod void testMilestone1_Calendar_Item() {
        test.startTest();
        Milestone1_Calendar_Item calItem = new Milestone1_Calendar_Item('ABCDEFG', 'UNIT TEST', Date.today(), Milestone1_Calendar_Item.PROJECT_TYPE);
        test.stopTest();
        system.assertEquals('UNIT TEST', calItem.name);
        system.assertEquals('ABCDEFG', calItem.aid);
        system.assertEquals(Date.today(), calItem.theDate);
    }

    static testMethod void testConstantler() {

        Milestone1_Constants mconst = new Milestone1_Constants();
        System.assertEquals(Milestone1_Constants.TEST3, 'Github1'); // test
        System.assertEquals(Milestone1_Constants.XML_VERSION, '1.0');
        System.assertEquals(Milestone1_Constants.XML_EXPORT_VERSION_VAL, '1.0');
        System.assertEquals(Milestone1_Constants.XML_EXPORT_VERSION, 'exportVersion');
        System.assertEquals(Milestone1_Constants.XML_EXPORT, 'export');
        System.assertEquals(Milestone1_Constants.XML_META, 'meta');
        System.assertEquals(Milestone1_Constants.XML_ID, 'id');
        System.assertEquals(Milestone1_Constants.XML_NAME, 'name');
        System.assertEquals(Milestone1_Constants.XML_EXPORT_PACKAGE, 'exportPackage');
        System.assertEquals(Milestone1_Constants.XML_EXPORT_PACKAGE_VAL, 'Milestone1_Project_Export');
        System.assertEquals(Milestone1_Constants.XML_EXPORT_AUTHOR, 'exportAuthor');
        System.assertEquals(Milestone1_Constants.XML_EXPORT_AUTHOR_EMAIL, 'exportAuthorEmail');
        System.assertEquals(Milestone1_Constants.XML_EXPORT_ORG, 'exportOrganization');
        System.assertEquals(Milestone1_Constants.XML_EXPORT_DATE, 'exportCreateDate');
        System.assertEquals(Milestone1_Constants.OBJ_NAME_PROJECT, 'Milestone1_Project__c');
        System.assertEquals(Milestone1_Constants.OBJ_NAME_MILESTONE, 'Milestone1_Milestone__c');
        System.assertEquals(Milestone1_Constants.OBJ_NAME_SUB_MILESTONE, 'SubMilestone1_Milestone__c');
        System.assertEquals(Milestone1_Constants.OBJ_NAME_LOG, 'Milestone1_Log__c');
        System.assertEquals(Milestone1_Constants.OBJ_NAME_TASK, 'Milestone1_Task__c');
        System.assertEquals(Milestone1_Constants.OJB_NAME_EXPENSE, 'Milestone1_Expense__c');
        System.assertEquals(Milestone1_Constants.OBJ_NAME_TIME, 'Milestone1_Time__c');
    }
    static testMethod void testConstantExp() {

        Milestone1_Move_Exception       mconst = new Milestone1_Move_Exception ();
        System.assertEquals(Milestone1_Move_Exception.ERROR_MILESTONE_ALREADY_ASSIGNED_PROJECT, system.label.Milestone1_MilestoneYouAreAttempting); // test
        System.assertEquals(Milestone1_Move_Exception.ERROR_TASK_ALREADY_ASSIGNED_MILESTONE     ,system.label.Milestone1_TaskYouAreAttempting );
        System.assertEquals(Milestone1_Move_Exception.ERROR_MILESTONE_COMPLETE      ,system.label.Milestone1_MilestoneIsComplete);
        System.assertEquals(Milestone1_Move_Exception.ERROR_MILESTONE_HAS_SUCCESSORS        ,system.label.Milestone1_TopLevelMilestoneHasSuccessors);
        System.assertEquals(Milestone1_Move_Exception.ERROR_MILESTONE_HAS_PREDECESSOR       , system.label.Milestone1_TopLevelMilestoneHasPredecessor);
    }
    
    public static testmethod void testMilestoneBatchDelete() {
        // Create a project with milestones
        Milestone1_Project__c project = Milestone1_Test_Utility.sampleProject('My Test Project');
        List < Milestone1_Milestone__c > mList = new List < Milestone1_Milestone__c > ();
        
        insert project;
        
        for (Integer i = 0; i < 200; i++) {
            mList.add(Milestone1_Test_Utility.sampleMilestone(project.Id, null, 'My Test Milestone ' + i));
        }
        
        insert mList;
        
        Test.StartTest();
        Database.executeBatch(new Milestone1_Milestone_Batch_Delete(mList));
        Test.StopTest();

        // Test records were deleted
        Integer milestonesCount = [SELECT count() FROM Milestone1_Milestone__c WHERE Project__c = : project.Id];
        
        System.assertEquals(0, milestonesCount);
    }

        @isTest(SeeAllData='true')
    static void testGetSettings() {
        Document document;
        
        document = new Document();
        document.Body = Blob.valueOf('Some Text');
        document.ContentType = 'application/pdf';
        document.DeveloperName = 'my_document';
        document.IsPublic = true;
        document.Name = 'Starter Project (LPM1)';
        document.FolderId = UserInfo.getUserId();
        //document.FolderId = [select id from folder Where Name like '%fpd%' limit 1].id;
        insert document;
        
        Milestone1_GettingStartedController cont = new Milestone1_GettingStartedController();
        Milestone1_Settings__c settings = cont.getInitialSettingsWithoutSave();
        cont.setupStandardSettings();
        System.assert(settings.Report_Id_Blocked_Tasks_by_Project__c != null);
        System.assert(settings.Report_Id_My_tasks_by_project__c != null);
        System.assert(settings.Report_Id_Overdue_Tasks_by_Project__c != null);
        System.assert(settings.Report_Id_Task_Status_By_Project__c != null);
        System.assert(settings.Report_Id_Open_Task_Status_by_Project__c != null);
        System.assert(settings.Report_Id_Project_Milestone_Open_Task__c != null);
        System.assert(settings.Report_Id_My_Tasks_By_Project_Milesto__c != null);
        System.assert(settings.Report_Id_My_Tasks_By_Priority_Project__c != null);
        System.assert(settings.Report_Id_My_Blocked_Tasks__c != null);
        System.assert(settings.Report_Id_My_Late_Tasks__c != null);
        
        System.assert(!settings.Auto_Follow_Complete_Task__c);
        System.assert(!settings.Auto_Follow_Task__c);
        System.assert(!settings.Auto_Unfollow_Reassignment__c);
    }
    
    static testMethod void testMilestoneException() {
        Test.startTest();
        Milestone1_Exception cont = new Milestone1_Exception();
        Test.stopTest();
    }


    static testMethod void testGettingStartedProject() {
    
    Document doc = new Document();
    doc.body =  Blob.valueOf('<?xml version="1.0" encoding="UTF-8"?><export><meta><exportPackage>Milestone1_Project_Export</exportPackage><exportAuthor>Reid+Carlberg</exportAuthor><exportOrganization>Milestones+PM+-+Force.com+Labs</exportOrganization><exportCreateDate>2011-01-12+20%3A06%3A45</exportCreateDate><exportVersion>1.0</exportVersion></meta><Milestone1_Project__c><Id>a04A0000005qjwkIAA</Id><Total_Hours_Budget__c>10.00</Total_Hours_Budget__c><Total_Expense_Budget__c>10.00</Total_Expense_Budget__c><Status__c>Active</Status__c><Description__c>The+sample+project+contains+milestones+and+tasks+designed+to+help+you+understand+how+to+get+the+most+out+of+Milestones+PM.</Description__c><Name>HOWTO%3A+Get+Started+with+Milestones+PM</Name><Milestone1_Milestone__c><Id>a02A0000002r62MIAQ</Id><Description__c>These+are+the+basic+tasks+required+to+get+started+with+this+project+management+app.</Description__c><Hours_Budget__c>1.00</Hours_Budget__c><Name>1.+Basic+App+Install</Name><Milestone1_Task__c><Id>a06A0000006cQvSIAU</Id><Name>2.+Complete+post+install+activies+on+the+%22Getting+Started%22+page</Name></Milestone1_Task__c><Milestone1_Task__c><Id>a06A0000006cQvcIAE</Id><Name>3.+View+project+summary+page.</Name></Milestone1_Task__c><Milestone1_Task__c><Id>a06A0000006cQvIIAU</Id><Name>1.+Install+from+the+AppExchange</Name></Milestone1_Task__c></Milestone1_Milestone__c><Milestone1_Milestone__c><Id>a02A0000002r62RIAQ</Id><Hours_Budget__c>5.00</Hours_Budget__c><Name>3.+Getting+to+Know+the+App</Name><Milestone1_Task__c><Id>a06A0000007ftiOIAQ</Id><Description__c>Export+import+is+fairly+simple.++Create+a+project+and+from+the+project+detail+page+you+can+click+on+%22Export+Template%22.++This+will+create+a+shareable+XML+file.++You+can+email+this+file+to+other+Milestones+PM+users%2C+save+it+in+your+My+Documents+folder%2C+or+share+with+the+Force.com+Labs+users+by+emailing+it+to+labs%40salesforce.com.%0D%0A%0D%0AWhat+is+exported%3F++Milestones+PM+exports+a+template.++It+does+not+include+any+information+that+would+be+particular+to+a+given+instance+of+the+template.++For+example%2C+it+does+not+export+project+dates%2C+task+assignments+or+complete+settings.%0D%0A%0D%0ANote+that+each+exported+file+includes+a+short+metadata+header+that+indicates+who+exported+the+file%2C+the+org+that+it+was+exported+from%2C+and+the+date+it+was+created.%0D%0A%0D%0ANote%3A+you+can+easily+remove+the+%22Export+Template%22+button+and+the+%22Import+Template%22+tab+for+any+profiles+that+should+not+do+either.++You+can+also+easily+disable+access+to+the+Apex+classes+that+enable+these+features.</Description__c><Name>6.+How+does+export+%2F+import+work%3F</Name></Milestone1_Task__c><Milestone1_Task__c><Id>a06A0000007ftkBIAQ</Id><Description__c>Milestones+PM+includes+several+dynamically+generated+graphs.++These+are+delivered+by+Google+Charts.++All+Google+Charts+are+delivered+using+the+%22http%22+protocol+instead+of+the+%22https%22+protocol.++You+will+see+this+on+the+Summary+page%2C+the+Project+detail+page+and+the+Milestone+detail+page.%0D%0A%0D%0ASince+Google+Charts+uses+only+http+and+not+https%2C+Internet+Explorer+will+pop+up+an+error+message+indicating+that+a+page+has+insecure+content.++You+can+decline+to+view+it%2C+at+which+point+you+will+not+see+the+graphs+on+those+pages.++You+can+also+remove+these+from+the+page+layouts+%28although+not+the+Summary+page%29.%0D%0A%0D%0ANote+that+salesforce.com%27s+AppExchange+security+team+has+reviewed+these+graphs+and+is+comfortable+with+including+them+in+this+app.</Description__c><Name>7.+Understanding+Internet+Explorer%27s+Insecure+Content+Warning</Name></Milestone1_Task__c><Milestone1_Task__c><Id>a06A0000006cR3oIAE</Id><Description__c>A+task+is+blocked+when+a+user+needs+help+completing+a+task.++Blocked+tasks+show+up+on+the+dashboard.++Any+task+flagged+as+blocked+must+also+include+an+explanation.</Description__c><Name>5.+What%27s+a+Blocked+Task%3F</Name></Milestone1_Task__c><Milestone1_Task__c><Id>a06A0000006cQwuIAE</Id><Description__c>The+project+summary+page+shows+all+a+snapshot+of+all+your+active+projects.</Description__c><Name>1.+View+Project+Summary+Page</Name><Estimated_Hours__c>2.00</Estimated_Hours__c></Milestone1_Task__c><Milestone1_Task__c><Id>a06A0000006cR4MIAU</Id><Description__c>1.+This+project+management+app+includes+several+key+objects+to+help+you+track+your+projects.%0D%0A%0D%0AProjects+--+These+are+the+highest+level+object.%0D%0AMilestones+--+Steps+toward+completing+a+project.%0D%0ATask+--+What+needs+to+be+done+within+a+milestone.%0D%0ATime+--+The+amount+of+time+spent+completing+a+task.%0D%0AExpenses+--+Expenses+incurred+while+completing+a+task.%0D%0ALog+--+Decisions+made+while+completing+a+project.</Description__c><Name>2.+Understand+the+data+model.</Name></Milestone1_Task__c><Milestone1_Task__c><Id>a06A0000006cR4WIAU</Id><Description__c>Milestones+are+a+great+way+to+track+work.++Milestones+can+either+have+tasks+or+one+generation+of+child+milestones.++Information+from+milestones+rolls+up+to+the+project.</Description__c><Name>3.+More+About+Milestones</Name></Milestone1_Task__c><Milestone1_Task__c><Id>a06A0000006cR4bIAE</Id><Description__c>Tasks+belong+to+a+milestone+and+can+be+assigned+to+anyone.++Use+the+priority+field+to+help+users+understand+the+most+important+thing+they+should+work+on.</Description__c><Name>4.+More+About+Tasks</Name></Milestone1_Task__c></Milestone1_Milestone__c><Milestone1_Milestone__c><Id>a02A0000002r62oIAA</Id><Name>4.+Wrap+Up</Name><Milestone1_Task__c><Id>a06A0000005NsWCIA0</Id><Name>3.+Create+A+Custom+Profile</Name></Milestone1_Task__c><Milestone1_Task__c><Id>a06A0000005OA7IIAW</Id><Description__c>Visit%3A+Setup+%3E+Create+%3E+Apps%0D%0AEdit+the+Project+Mgmt+App.+%0D%0ASet+the+default+tab+to+%22Summary%22.%0D%0ARemove+the+%22Getting+Started%22+tab.</Description__c><Name>5.+Change+Your+App+Tab+Defaults</Name><Estimated_Hours__c>1.00</Estimated_Hours__c><Estimated_Expense__c>500.00</Estimated_Expense__c></Milestone1_Task__c><Milestone1_Task__c><Id>a06A0000005NsWHIA0</Id><Name>4.+Adjust+Your+Sharing+Settings</Name></Milestone1_Task__c><Milestone1_Task__c><Id>a06A0000006cR55IAE</Id><Description__c>You+can+easily+make+this+app+more+efficient+by+completing+a+few+post+install+configuration+steps.</Description__c><Name>1.+Complete+Post+Install+Activities</Name></Milestone1_Task__c><Milestone1_Task__c><Id>a06A0000006cR5UIAU</Id><Description__c>You+might+also+want+to+customize+your+settings.++You+can+do+this+under+the+setup+menu.++Navigate+to+Setup+%3E+Develop+%3E+Custom+Settings%2C+and+then+click+on+Manage+next+to+the+Milestone1+Settings+object.</Description__c><Name>2.+Customize+Your+Settings</Name><Estimated_Hours__c>5.00</Estimated_Hours__c></Milestone1_Task__c></Milestone1_Milestone__c><Milestone1_Milestone__c><Id>a02A0000003E5XdIAK</Id><Description__c>Items+you+must+do+manually+once+you+have+completed+initial+install.</Description__c><Name>2.+Manual+Configuration+%28Optional%29</Name><Milestone1_Task__c><Id>a06A0000005NsJGIA0</Id><Description__c>Adding+an+email+service+helps+you+create+tasks+using+regular+email.%0D%0A%0D%0A1.+Setup+%3E+Develop+%3E+Email+Services+%3E+New+Email+Service%0D%0A2.+Email+Service+Name+can+be+anything+you+like.+%0D%0A3.+ApexClass+should+be+Milestone1_Email_Handler.%0D%0A4.+Accept+Attachments+should+be+%22All%22.++Email+attachments+will+become+attachments+on+your+task.%0D%0A5.+Ignore+other+settings+and+click+on+%22Save+and+New+Email+Address.%22%0D%0A6.+Remove+the+%22Accept+email+from%22+setting.++%0D%0A7.+Be+sure+%22Active%22+is+checked.%0D%0A8.+Click+on+Save.%0D%0A9.+On+the+results+page+you+will+see+an+email+address+that+looks+something+like+%22milestonetest%406d20p2xmz5xfquqmbguuftme.in.salesforce.com%22%0D%0A10.+Activate+your+email+service+by+clicking+the+%22Activate%22+button.</Description__c><Name>2.+Email+Integration</Name></Milestone1_Task__c><Milestone1_Task__c><Id>a06A0000005NsMhIAK</Id><Description__c>Add+the+%22Add+a+Task%22+home+page+component+to+your+default+layout.%0D%0A%0D%0ASetup+%3E+Customize+%3E+Home+%3E+Home+Page+Layouts%0D%0A%0D%0AThen%2C+activate+it+so+that+it+shows+on+all+pages.%0D%0A%0D%0ASetup+%3E+Customize+%3E+User+Interface+%3E+Show+Custom+Sidebar+Components+on+All+Pages</Description__c><Name>1.+Home+Page+Component+-+One+Line+Install</Name><Estimated_Hours__c>1.00</Estimated_Hours__c><Estimated_Expense__c>5.00</Estimated_Expense__c></Milestone1_Task__c><Milestone1_Task__c><Id>a06A0000005NsOnIAK</Id><Description__c>Email+integration+can+be+used+to+assign+a+task+to+yourself+or+someone+else.%0D%0A%0D%0ASubject+follows+the+same+pattern+as+the+One+Line+Add+a+Task+feature.++Simple+enter+the+alias%2C+followed+by+three+hyphens%2C+and+then+the+task+name.%0D%0A%0D%0AThe+body+of+your+task+will+be+entered+into+the+description+field.%0D%0A%0D%0AAttachments+will+become+task+attachments.%0D%0A%0D%0AThe+Email+service+will+assign+the+task+to+the+first+matching+email+address+it+finds+on+the+%22to%22+line.++If+no+match+is+found%2C+the+email+will+be+returned+to+you.%0D%0A%0D%0AThe+address+you+created+with+the+email+service+goes+into+the+CC+line.%0D%0A%0D%0AWhen+someone+replies+all+to+a+message+that+is+already+a+task%2C+the+reply+will+become+a+note+on+the+task.</Description__c><Name>4.+Note+on+email+integration.</Name></Milestone1_Task__c><Milestone1_Task__c><Id>a06A0000005NsOGIA0</Id><Description__c>A+key+portion+of+the+app+is+Project+Status+Snapshot.++This+is+delivered+as+an+analytic+snapshot+that+you+will+need+to+schedule.%0D%0A%0D%0ASetup+%3E+Data+Management+%3E+Analytic+Snapshots.%0D%0A%0D%0ASchedule+the+%22Project+Status+Analytic+Snapshot%22+at+a+time+convenient+for+you.</Description__c><Name>5.+Analytic+Snapshots</Name></Milestone1_Task__c><Milestone1_Task__c><Id>a06A0000005NsOJIA0</Id><Description__c>Creating+a+task+via+the+Add+A+Task+home+page+component+is+simple.++Be+sure+to+create+a+unique+Milestone+alias+for+your+components.++Next%2C+use+the+single+line+entry+following+a+pattern+of+%22alias---your+task%22.++That%27s+the+alias+followed+by+three+hyphens+and+then+the+task.</Description__c><Name>3.+Note+on+the+Home+Page+Component</Name><Estimated_Hours__c>1.00</Estimated_Hours__c><Estimated_Expense__c>2.00</Estimated_Expense__c></Milestone1_Task__c><Milestone1_Task__c><Id>a06A0000007fa2LIAQ</Id><Description__c>Reports+and+Dashboards+will+depend+on+data+you+enter.++You+can+use+the+reports+included+with+this+app+as+a+foundation+to+build+on+top+of.</Description__c><Name>7.+Report+and+Dashboard+Configuration</Name></Milestone1_Task__c><Milestone1_Task__c><Id>a06A0000007fbR0IAI</Id><Description__c>Configure+your+Chatter+Settings+for+Milestones+objects.++You+might+want+to+track+field+update+settings+for+Task+fields+such+as+Stage+and+Class.</Description__c><Name>8.+Update+Your+Chatter+Settings</Name></Milestone1_Task__c><Milestone1_Task__c><Id>a06A0000007fbP9IAI</Id><Description__c>Tasks+contains+three+picklists+you+will+want+to+customize%3A+priority%2C+stage+and+class.%0D%0A%0D%0APriority+communicates+where+this+task+stands+compared+to+it%27s+peers.%0D%0A%0D%0AStage+indicates+where+this+task+stands+in+your+internal+process.++Is+it+reviewed+and+approved+for+work%3F++Is+it+ready+to+be+reviewed+before+completion%3F%0D%0A%0D%0AClass+denotes+what+type+of+task+this+is.++For+example%2C+if+you+were+building+a+house%2C+it+might+be+a+design+related+task+or+a+construction+related+task.</Description__c><Name>6.+Task+Picklist+Configuration</Name></Milestone1_Task__c></Milestone1_Milestone__c><Milestone1_Milestone__c><Id>a02A0000003j3Y6IAI</Id><Name>Step+5</Name></Milestone1_Milestone__c></Milestone1_Project__c></export>');
    doc.ContentType = 'text/xml';
    doc.DeveloperName = 'Starter_Project_LPM1a2';
    doc.IsPublic = true;
    doc.Name = 'Starter Project (LPM1)';
    doc.FolderId = [select id from folder where name = 'Milestones PM Folder'].id;
    insert doc;
    
    Test.startTest();
    Milestone1_GettingStartedController cont = new Milestone1_GettingStartedController();
    Milestone1_Project__c project = cont.handleGettingStartedProjectInitialization();
    //System.assert(project != null);
    Test.stopTest();
    
    }
    
    static testMethod void testTruncateString() {
        String example = 'NEW DESCRIPTION 1234567890 ABCDEFGHIJKLMNOPQRSTUVWXYZ THIS IS LONG DESCRIPTION GREATER THAN 80 CHARACTER LIMIT FOR NAME TEST TRUNCATING';
        String nameString = Milestone1_General_Utility.processTaskName(example);
        system.AssertEquals('NEW DESCRIPTION 1234567890 ABCDEFGHIJKLMNOPQRSTUVWXYZ THIS IS LONG...', nameString);
    }
    
    static testMethod void testTriggerUtility() {
        List < Milestone1_Expense__c > recs = new List < Milestone1_Expense__c > {
            new Milestone1_Expense__c()
        };
        Milestone1_Expense_Trigger_Utility.handleExpenseBeforeTrigger(recs);
        for (Milestone1_Expense__c rec: recs) {
            System.assertEquals(UserInfo.getUserId(), rec.Incurred_By__c);
            System.assertEquals(Date.today(), rec.Date_Incurred__c);
        }
    }
    
    public static testmethod void testMilestoneBatchUpdate() {
        // Create a project with milestones
        Milestone1_Project__c project = Milestone1_Test_Utility.sampleProject('My Project');
        List < Milestone1_Milestone__c > mList = new List < Milestone1_Milestone__c > ();

        insert project;

        for (Integer i = 0; i < 200; i++) {
            mList.add(Milestone1_Test_Utility.sampleMilestone(project.Id, null, 'My Test Milestone ' + i));
        }
        insert mList;
        
        // Extract milestones Ids and run in batch
        Set < Id > idSet = new Set < Id > ();
        for (Milestone1_Milestone__c m: mList) {
            idSet.add(m.Id);
        }
        
        Test.StartTest();
        Database.executeBatch(new Milestone1_Milestone_Batch_Update(idSet));
        
        Test.StopTest();
        
        // Test records were updated
        List < Milestone1_Milestone__c > result = [SELECT Id, LastModifiedDate, CreatedDate FROM Milestone1_Milestone__c WHERE Project__c = : project.Id];
        idSet.clear();
        for (Milestone1_Milestone__c m: result) {
            if (m.LastModifiedDate > m.CreatedDate) {
                idSet.add(m.Id);
            }
        }

        System.AssertEquals(200, idSet.size());
    }
    
    static testMethod void testController() {

        Milestone1_Project__c proj = Milestone1_Test_Utility.sampleProject('Basic Sample For Test' + DateTime.now().getTime());
        insert proj;
        ApexPages.StandardController stc = new ApexPages.StandardController(proj);
        Milestone1_Charts_Gantt_Helper cont = new Milestone1_Charts_Gantt_Helper(stc);
        System.assert(cont.myId != null);
    }
    
    static testMethod void TestProjectJson() {
        Milestone1_Project__c p1 = Milestone1_Test_Utility.sampleProjectActive('Json');
        insert p1;
        Milestone1_Milestone__c m1 = Milestone1_Test_Utility.sampleMilestone(p1);
        insert m1;
        Milestone1_Charts_GanttController cls = new Milestone1_Charts_GanttController();
        cls.mytarget = p1.id;
        String ret = cls.getProjectGanttJson();
        
        System.assert(ret.indexOf('ganttData') > -1);
        System.assert(ret.indexOf(m1.Name) > -1);
        //RSC 2011-05-09 bad test -- fails when there is an interesting dateformat.
        //System.assert(ret.indexOf(Date.today().format().substring(5)) > -1); // Test today's
        String testDateString = 'new Date(' + m1.Kickoff__c.year() + ',' + (m1.Kickoff__c.month() - 1) + ',' + m1.Kickoff__c.day() + ')';
        System.assert(ret.indexOf(testDateString) > -1, 'expected: ' + testDateString + ': in: ' + ret);
        m1.Complete__c = true;
        update m1;
        
        Milestone1_Milestone__c m2 = Milestone1_Test_Utility.sampleMilestone(p1);
        m2.Deadline__c = Date.today() - 1;
        insert m2;
        
        Milestone1_Milestone__c m3 = Milestone1_Test_Utility.sampleMilestone(p1);
        m3.Kickoff__c = Date.today() + 1;
        insert m3;
        
        ret = cls.getProjectGanttJson();
        System.assert(ret.indexOf(COLOR_COMPLETE) > -1);
        System.assert(ret.indexOf(COLOR_LATE) > -1);
        System.assert(ret.indexOf(COLOR_FUTURE) > -1);
    }

    static testMethod void TestMilestoneJson() {
        Milestone1_Project__c p1 = Milestone1_Test_Utility.sampleProjectActive('Json');
        insert p1;
        
        Milestone1_Milestone__c m2 = Milestone1_Test_Utility.sampleMilestone(p1);
        m2.Deadline__c = Date.today() - 1;
        insert m2;
        
        Milestone1_Task__c t1 = Milestone1_Test_Utility.sampleTask(m2.Id);
        insert t1;
        
        Milestone1_Charts_GanttController cls = new Milestone1_Charts_GanttController();
        cls.mytarget = m2.Id;
        String ret = cls.getProjectGanttJson();
        
        System.debug(LoggingLevel.Info, '12345:' + ret);
        
        System.assert(ret.indexOf(COLOR_FUTURE) > -1);
    }
    
    static testMethod void TestMilestoneTaskTrigger() {
        
        User u1 = Milestone1_Test_Utility.createSFUser();
        User u2 = Milestone1_Test_Utility.createSFUser();
        system.runAs(u1){   
        
            Milestone1_Project__c p1 = Milestone1_Test_Utility.sampleProjectActive('Trigger');
            insert p1;
            
            Milestone1_Milestone__c m2 = Milestone1_Test_Utility.sampleMilestone(p1);
            m2.Deadline__c = Date.today() - 1;
            m2.Kickoff__c = system.today();
            insert m2;
            
            test.startTest();
            Milestone1_Task__c t1 = Milestone1_Test_Utility.sampleTask(m2.Id);
            t1.Start_Date__c = null;
            t1.Due_Date__c = system.today();
            insert t1;
            
            Milestone1_Task__c t2 = Milestone1_Test_Utility.sampleTask(m2.Id,t1.Id, system.today()+1, system.today()+3);
            insert t2;
            
            t1.Due_Date__c = system.today() + 2;
            update t1;
            
            t1.Assigned_To__c = u2.Id;
            update t1;
            
            t1.Assigned_To__c = null;
            update t1;
            
            t1.Complete__c = false;
            t1.Due_Date__c = system.today() -3;
            
            update t1;
            system.assertequals(m2.Deadline__c, Date.today()-1);
            test.stopTest();
        }
    }
    
    static testMethod void TestMilestoneTaskTriggerWithSettings() {
        
        User u1 = Milestone1_Test_Utility.createSFUser();
        User u2 = Milestone1_Test_Utility.createSFUser();
        Milestone1_Settings__c m1 = Milestone1_Test_Utility.createDefaultCustomChatterSettings(true);
        system.runAs(u1){   
        
            Milestone1_Project__c p1 = Milestone1_Test_Utility.sampleProjectActive('Trigger');
            insert p1;
            
            Milestone1_Milestone__c m2 = Milestone1_Test_Utility.sampleMilestone(p1);
            m2.Deadline__c = Date.today() - 1;
            m2.Kickoff__c = system.today();
            insert m2;
            
            test.startTest();
            Milestone1_Task__c t1 = Milestone1_Test_Utility.sampleTask(m2.Id);
            t1.Start_Date__c = null;
            t1.Due_Date__c = system.today();
            insert t1;
            
            system.assertequals(m2.Deadline__c, Date.today()-1);
            test.stopTest();
        }
    }
    
    static testMethod void TestMilestoneTrigger() {
        
        User u1 = Milestone1_Test_Utility.createSFUser();
        // *** 08/20/19 Chetts1 ALM 2613 - Unison Standard User (Sales & Service) Profile name change
        String ProfileName;
        ProfileName = system.label.OEBS_Standard_Users;
        u1.profileId = [select Id from Profile where Name = :ProfileName].Id; //Name = 'Unison Standard User (Sales & Service)'].Id;
        //User u2 = Milestone1_Test_Utility.createSFUser();
        //Milestone1_Settings__c m1 = Milestone1_Test_Utility.createDefaultCustomChatterSettings(true);
        update u1;
        system.runAs(u1){   
        
            Milestone1_Project__c p1 = Milestone1_Test_Utility.sampleProjectActive('Trigger');
            insert p1;
            
            test.startTest();
            
            Milestone1_Milestone__c m1 = Milestone1_Test_Utility.sampleMilestone(p1);
            m1.Deadline__c = Date.today() +3;
            m1.Kickoff__c = system.today();
            insert m1;
            system.debug ('m1 deadline = '+ m1.Deadline__c + ' m1 kickoff = ' + m1.Kickoff__c);
            Milestone1_Milestone__c m2 = Milestone1_Test_Utility.sampleMilestone(p1.Id, m1.Id, 'milestone2');
            m2.Deadline__c = Date.today() +4;
            m2.Kickoff__c = system.today();
            insert m2;
            system.debug ('m2 deadline = '+ m2.Deadline__c + ' m2 kickoff = ' + m2.Kickoff__c);
            Milestone1_Task__c t1 = Milestone1_Test_Utility.sampleTask(m1.Id);
            t1.Start_Date__c = system.today();
            t1.Due_Date__c = system.today() -2;
            insert t1;
            
            Milestone1_Task__c t2 = Milestone1_Test_Utility.sampleTask(m2.Id);
            t1.Start_Date__c = system.today();
            t1.Due_Date__c = system.today() -2;
            insert t2;
            
            system.debug ('t1 start date = '+ t1.Start_Date__c + ' t1 due date = ' + t1.Due_Date__c);
            m1.Deadline__c = Date.today()+2;
            update m1;  
            
            system.assertequals(system.today()+2, m1.Deadline__c);
            system.debug ('After update: ');
            system.debug ('m1 deadline = '+ m1.Deadline__c + ' m1 kickoff = ' + m1.Kickoff__c);
            system.debug ('m2 deadline = '+ m2.Deadline__c + ' m2 kickoff = ' + m2.Kickoff__c);
            system.debug ('t1 start date = '+ t1.Start_Date__c + ' t1 due date = ' + t1.Due_Date__c);
            
            m2.kickoff__c = system.today()+1;
            m2.Deadline__c = Date.today()+1;
            update m2;
            system.debug ('m2 deadline = '+ m2.Deadline__c + ' m2 kickoff = ' + m2.Kickoff__c);
            
            boolean permission = Milestone1_Milestone_Trigger_Utility.milestonePermissions('Account');
            system.debug('permission = ' + permission);
            
            test.stopTest();
        }
    }
*/}