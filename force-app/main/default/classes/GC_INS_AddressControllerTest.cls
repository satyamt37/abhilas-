@IsTest 
private with sharing class GC_INS_AddressControllerTest {
    @testSetup 
    static void datasetup() {
        TA_Country__c us = new TA_Country__c();
        us.name = 'US';
        us.country_code__c = 'US';
        insert us;
        State_or_Territory__c pa = new State_or_Territory__c();
        pa.name = 'Pennsylvania';
        pa.Abbreviation__c = 'PA';
        pa.country__c = us.id;
        State_or_Territory__c nsw = new State_or_Territory__c();
        nsw.name = 'Arizona';
        nsw.Abbreviation__c = 'AZ';
        nsw.country__c = us.id;
        list<State_or_Territory__c> stateList = new list<State_or_Territory__c>();
        stateList.add(nsw);
        stateList.add(pa);
        insert stateList;
        GC_TestUtil.createGPProperties();
    }

    @isTest
    static void testCountryList() {
        User testUser = GC_INS_TestUtility.generateTestUserForCountry('US');
        List<GC_INS_RequestModels.SelectOption> deductibleOptions;
        Test.startTest();
        System.runAs(testUser){
            deductibleOptions = GC_INS_AddressController.getCountryList();
        }
        Test.stopTest();
        Assert.isNotNull(deductibleOptions, 'Should get country list');
    }

    @isTest
    static void testCountryListException() {
        User testUser = GC_INS_TestUtility.generateTestUserForCountry('US');
        GC_INS_AddressController.throwException = true;
        List<GC_INS_RequestModels.SelectOption> deductibleOptions;
        Test.startTest();
        System.runAs(testUser){
            try{
                deductibleOptions = GC_INS_AddressController.getCountryList();
            } catch(Exception e){
                deductibleOptions = null;
            }
        }
        Test.stopTest();
        Assert.isNull(deductibleOptions, 'Should throw an exception');
    }
    
    @isTest
    static void testGetStateList() {
        User testUser = GC_INS_TestUtility.generateTestUserForCountry('US');
        List<GC_INS_RequestModels.SelectOption> stateOptions1;
        List<GC_INS_RequestModels.SelectOption> stateOptions2;
        Test.startTest();
        System.runAs(testUser){
            stateOptions1 = GC_INS_AddressController.getStateList(GC_INS_TestUtility.testCountry);
            stateOptions2 = GC_INS_AddressController.getStateLocationList();
        }
        Test.stopTest();
        Assert.isNotNull(stateOptions1, 'State list should be returned');
        Assert.isNotNull(stateOptions2, 'State Location should be returned');
        Assert.isNotNull(stateOptions1[0].label, 'option shloud be populated');
        Assert.isNotNull(stateOptions1[0].value, 'option shloud be populated');
        Assert.isNotNull(stateOptions2[0].label, 'option shloud be populated');
        Assert.isNotNull(stateOptions2[0].value, 'option shloud be populated');
    }

    @isTest
    static void testGetStateListException() {
        User testUser = GC_INS_TestUtility.generateTestUserForCountry('US');
        GC_INS_AddressController.throwException = true;
        List<GC_INS_RequestModels.SelectOption> stateOptions;
        Test.startTest();
        System.runAs(testUser){
            try{
                stateOptions = GC_INS_AddressController.getStateList(GC_INS_TestUtility.testCountry);
            } catch(Exception e){
                stateOptions = null;
            }
        }
        Test.stopTest();
        Assert.isNull(stateOptions, 'should throw an exception');
    }

    
    @isTest
    static void testGetStateLocationListException() {
        User testUser = GC_INS_TestUtility.generateTestUserForCountry('US');
        GC_INS_AddressController.throwException = true;
        List<GC_INS_RequestModels.SelectOption> stateOptions;
        Test.startTest();
        System.runAs(testUser){
            try{
                stateOptions = GC_INS_AddressController.getStateLocationList();
            } catch(Exception e){
                stateOptions = null;
            }
        }
        Test.stopTest();
        Assert.isNull(stateOptions, 'should throw an exception');
    }

    @IsTest
    static void testcreateCaseForAddressChangeRequestBadIds(){
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.buildTestRequest();
        String badAccId = String.valueOf(wrapper.acc.Id).replaceFirst('001', '005');
        String badReqId = String.valueOf(wrapper.request.Id).replaceFirst('a5r', '001');
        String result;
        Test.startTest();
        System.runAs(wrapper.testDealer){
            try{
                result = GC_INS_AddressController.createCaseForAddressChangeRequest((Id)badAccId, '', (Id)badReqId);
            } catch(Exception e){
                result = 'exception';
            }
        }
        Test.stopTest();
        Assert.areEqual('exception', result.toLowerCase());
    }
    
    @IsTest
    static void testcreateCaseForAddressChangeRequestBadGroupName(){
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.buildTestRequest();
        GC_INS_AddressController.testDirectCEInsuranceGroup = 'Fake_Group_Name_For_Sure';
        String result;
        Test.startTest();
        System.runAs(wrapper.testDealer){
            try{
                result = GC_INS_AddressController.createCaseForAddressChangeRequest(wrapper.acc.Id, '', wrapper.request.Id);
            } catch(Exception e){
                result = 'exception';
            }
        }
        Test.stopTest();
        Assert.areEqual('exception', result.toLowerCase());
    }
    
    @IsTest
    static void testcreateCaseForAddressChangeRequest(){
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.buildTestRequest();
        String result;
        Test.startTest();
        System.runAs(wrapper.testDealer){
            result = GC_INS_AddressController.createCaseForAddressChangeRequest(wrapper.acc.Id, '', wrapper.request.Id);
        }
        Test.stopTest();
        Assert.areEqual('success', result.toLowerCase());
    }
}