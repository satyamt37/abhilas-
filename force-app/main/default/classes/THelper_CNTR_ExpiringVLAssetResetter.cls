/*
    Class added during Contract trigger modernization.
    Replaces Old ExpiringVLAssetResetter class.
    Logic is changed this class used to call different
    instances of iteself depending on if it was currently testing
    this was unnecessary and caused issues with the new framework.
    It was replaced with a simple check, and the class was fit into the new
    framework. 
    -Thomas McCoy 
*/

// Clear the control flag and tamper level for VisionLink
// assets when a VisionLink-enabled contract expires.
public with sharing class THelper_CNTR_ExpiringVLAssetResetter implements TriggerAction.AfterUpdate {

    public void afterUpdate(List<Contract_c__c> newList, List<Contract_c__c> oldList) 
    {
        System.debug('Contract Trigger Modernization -- THelper_CNTR_ExpiringVLAssetResetter');

        // List for non recursion records to still run for trigger. 
        List<Contract_c__c> nonRecList = new List<Contract_c__c>();

        // Recursion prevention (a little inefficient, but consistent between classes)
        for (Contract_c__c c : newList) {
            if(TriggerBase.idToNumberOfTimesSeenAfterUpdate.get(c.id) != 1) {
                System.debug('THelper_CNTR_ExpiringVLAssetResetter Recursion Record ' + c.id);
            } else {
                nonRecList.add(c);
            }
        }

        if(nonRecList.isEmpty()) return;

        List<Contract_c__c> newContracts = THelper_CNTR_Utilities.ignoreNewCvaContracts(nonRecList);

        Map<ID, Contract_c__c> oldMap = new Map<ID, Contract_c__c>(oldList);
        Map<ID, Contract_c__c> oldContractsById = THelper_CNTR_Utilities.ignoreOldCvaContracts(oldMap);

        reset(newContracts, oldContractsById);
    }

    @TestVisible
    private void reset(
        List<Contract_c__c> newContracts,
        Map<ID, Contract_c__c> oldContractsById
    ) {
        if (!shouldRun()) {
            System.debug(
                '"' + THelper_CNTR_ExpiringVLAssetResetter.class.toString() + '" ' +
                'has determined that it should not execute. Exiting ...'
            );

            return;
        }

        List<Asset__c> expiringVisionLinkAssets = 
            getChineseAssets(
            getVisionLinkAssets(
            getChineseContracts(
            getExpiringContracts(newContracts, oldContractsById)
        )));
        
        if (expiringVisionLinkAssets.isEmpty()) {
            System.debug('No expiring VisionLink assets found; exiting ...');
            return;
        } else {
            System.debug(
                expiringVisionLinkAssets.size() +
                ' expiring VisionLink asset(s) found. Resetting ...'
            );
        }

        for (Asset__c asset : expiringVisionLinkAssets) {
            asset.Tamper_Level__c = null;
            asset.Start_Mode__c = 'NormalOperation';
        }
        System.debug('Start Mode: ' + asset.Start_Mode__c + 'Tamper Level:  ' + asset.Tamper_Level__c);
        VL_SetBatch batch = buildBatch(expiringVisionLinkAssets);
        Database.executeBatch(batch, 5);
    }

    private Boolean shouldRun() {
        String environment = AdminUtility.getEnvironmentByUser();

        System.debug('Environment: ' + environment);
        System.debug(
            'Running in test mode? ' +
            (Test.isRunningTest() ? 'YES' : 'NO')
        );

        Boolean disabledByConfiguration =
            UtilityCRMService.isTriggerEnabled('VL_ContractExpired');
        System.debug(
            'Disabled by configuration? ' + (
                disabledByConfiguration
                    ? 'YES'
                    : 'NO'
            )
        );

        return
            !disabledByConfiguration && (
                Test.isRunningTest() ||
                environment == 'PROD'
            );
    }

    private List<Contract_c__c> getExpiringContracts(
        List<Contract_c__c> newContracts,
        Map<ID, Contract_c__c> oldContractsById
    ) {
        List<Contract_c__c> expiring = new List<Contract_c__c>();
        for (Contract_c__c newContract : newContracts) {
            Contract_c__c oldContract = oldContractsById.get(newContract.ID);
            if (
                newContract.Contract_Status__c == 'Expired' &&
                oldContract.Contract_Status__c != 'Expired'
            ) {
                expiring.add(newContract);
            }
        }

        return expiring;
    }

    private List<Contract_c__c> getChineseContracts(List<Contract_c__c> contracts) {
        List<Contract_c__c> results = new List<Contract_c__c>();
        for (Contract_c__c contract : contracts) {
            if (contract.Source__c == 'CN_CCFL_OU') {
                results.add(contract);
            }
        }

        return results;
    }

    private List<Asset__c> getVisionLinkAssets(List<Contract_c__c> contracts) {
        ID vlAssetRecordTypeId = VL_Utility.getVisionLinkRecordTypeId();

        return [
            SELECT
                Control_Flag__c,
                Current_Tamper_Level__c,
                ID,
                Name,
                RecordTypeID,
                SerialNumber__c,
                Source__c,
                Start_Mode__c,
                Pending_Start_Mode_Status__c,
                Pending_Tamper_Level_Status__c,
                Tamper_Level__c
            FROM Asset__c
            WHERE Contract_Number__c IN :contracts
            AND RecordTypeId = :vlAssetRecordTypeId
            AND Control_Flag__c != NULL
            WITH User_mode
        ];
    }

    private List<Asset__c> getChineseAssets(List<Asset__c> assets) {
        List<Asset__c> chinese = new List<Asset__c>();
        for (Asset__c asset : assets) {
            if (asset.Control_Flag__c == 'CCFL') {
                chinese.add(asset);
            }
        }

        return chinese;
    }

    private VL_SetBatch buildBatch(List<Asset__c> assets) {
        VL_SetBatch batch = new VL_SetBatch();
        batch.commandType = 'Expired';
        batch.assets = assets;

        if (Test.isRunningTest()) {
            batch.testClass = true;
            batch.testResCode = 200;
            batch.testResponse = mockServiceResponse;
        }

        return batch;
    }

    private static String mockServiceResponse = String.join(
        new List<String> {
            '<assetSecurityStatus xmlns="http://www.trimble.com/v2/SecuritySvc"',
            '    xmlns:xsd="http://www.w3.org/2001/XMLSchema"',
            '    xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">',
            '    <equipmentInfo xmlns="">',
            '        <serialNumber>28299006RN</serialNumber>',
            '        <make>CAT</make>',
            '        <currentStatus timestamp="2011-08-13T01:29:32">AssetOn</currentStatus>',
            '        <currentHours timestamp="2011-08-13T01:29:32">1604.10000</currentHours>',
            '        <currentLocation timestamp="2011-08-13T01:29:32">',
            '            <latitude>39.898788452148438</latitude>',
            '            <longitude>-105.11276245117187</longitude>',
            '            <validity>V</validity>',
            '        </currentLocation>',
            '        <deviceType>Series522</deviceType>',
            '    </equipmentInfo>',
            '    <securityStatus xmlns="">',
            '        <currentTamperLevel timestamp="2011-08-13T01:29:34.8490496Z">',
            '            <level>TamperResistanceLevel1</level>',
            '            <source>OffBoardOfficeSystemVL</source>',
            '        </currentTamperLevel>',
            '        <pendingTamperLevel timestamp="2011-08-13T01:29:34.8490496Z">',
            '            <level>TamperResistanceLevel1</level>',
            '            <source>OffBoardOfficeSystemVL</source>',
            '        </pendingTamperLevel>',
            '        <configuredTamperLevel timestamp="2011-08-13T01:29:34.8490496Z">',
            '            <level>TamperResistanceLevel1</level>',
            '            <source>OffBoardOfficeSystemVL</source>',
            '        </configuredTamperLevel>',
            '        <currentStartMode timestamp="2011-08-03T17:17:19.9329968Z">',
            '            <startMode>Derated</startMode>',
            '            <source>OffBoardOfficeSystemVL</source>',
            '            <reasonCode/>',
            '        </currentStartMode>',
            '        <pendingStartMode timestamp="2011-08-03T17:17:19.9329968Z">',
            '            <startMode>Derated</startMode>',
            '            <source>OffBoardOfficeSystemVL</source>',
            '            <reasonCode/>',
            '        </pendingStartMode>',
            '        <configuredStartMode timestamp="2011-08-13T01:29:34.8490496Z">',
            '            <startMode>NormalOperation</startMode>',
            '            <source>OffBoardOfficeSystemVL</source>',
            '            <reasonCode/>',
            '        </configuredStartMode>',
            '        <securityMode>TamperResistanceOnly</securityMode>',
            '    </securityStatus>',
            '</assetSecurityStatus>'
        },
        '\n'
    );
}