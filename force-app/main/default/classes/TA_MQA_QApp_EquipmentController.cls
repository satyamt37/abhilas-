public with sharing class TA_MQA_QApp_EquipmentController {
	@AuraEnabled
	public static TA_Cls_Web_searchProduct.Response searchProductList(String inputSearch) {
		TA_Cls_Web_searchProduct.Request req = new TA_Cls_Web_searchProduct.Request();
		req.searchString = inputSearch;

		TA_Cls_Web_searchProduct.Response result = new TA_Cls_Web_searchProduct.Response();
        try{
            List<TA_Cls_Web_searchProduct.Response> responseResult = TA_Cls_Web_searchProduct.searchProducts(new List<TA_Cls_Web_searchProduct.Request>{req});
            if(responseResult != null && responseResult.size() > 0){
                result = responseResult[0];
            }
        } catch(Exception e){
            System.debug(e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
        

		return result;
	}

	@AuraEnabled
	public static TA_Cls_Web_getMerchandisePrograms.Response getMerchandisePrograms(List<TA_Products__c> equipmentDetails, String country, String startDate, String endDate) {
		TA_Cls_Web_getMerchandisePrograms.Request req = new TA_Cls_Web_getMerchandisePrograms.Request();
		req.country = country;
		req.startDate = startDate;
		req.endDate = endDate;
		req.equipmentDetails = equipmentDetails;

		TA_Cls_Web_getMerchandisePrograms.Response result = new TA_Cls_Web_getMerchandisePrograms.Response();
        try{
            List<TA_Cls_Web_getMerchandisePrograms.Response> responseResult = TA_Cls_Web_getMerchandisePrograms.getMerchandisePrograms(new List<TA_Cls_Web_getMerchandisePrograms.Request>{req});
            if(responseResult != null && responseResult.size() > 0){
                result = responseResult[0];
            }
        } catch(Exception e){
            System.debug(e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }

		return result;
	}

	@AuraEnabled
	public static TA_Cls_getVMTConfig.Response getVMTConfig(String model) {
		List<TA_Cls_getVMTConfig.Response> response = new List<TA_Cls_getVMTConfig.Response>();
		TA_Cls_getVMTConfig.Request request = new TA_Cls_getVMTConfig.Request();

		try {
			request.model = model;
			response = TA_Cls_getVMTConfig.getVMTConfig(new List<TA_Cls_getVMTConfig.Request>{
					request
			});
			if (response.size() > 0) {
				return response[0];
			}
		}
		catch (Exception e) {
			System.debug('Error Message: ' + e.getMessage());
			//System.debug('Stack Trace: ' + e.getStackTraceString());
			throw new AuraHandledException(e.getMessage());
		}

		return null;
	}
 
	@AuraEnabled
	public static TA_Cls_VMTResidualService.Response getResiduals(TA_Products__c equipmentProduct, String quoteCurrency) {
        system.debug('###@@@###'+ equipmentProduct);
        
		try {
			TA_Cls_VMTResidualService.VMTRequest request = new TA_Cls_VMTResidualService.VMTRequest();
			request.dealerName = null;
			request.dealerCode = null;
			request.reqCountry = GC_Utility.currentUserCountry;
			request.reqCurrency = quoteCurrency;
			request.requestAssetModel = equipmentProduct.model__c;
			request.requestAssetSerialNumber = equipmentProduct.VMT_AssetSerialNumber__c;
			request.requestAssetVIN = equipmentProduct.VMT_AssetVinNumber__c;
			request.requestAssetCurrentUsage = equipmentProduct.VMT_CurrentUsage__c;
			request.requestAssetStatus = equipmentProduct.status__c;
			request.requestAssetYearMade = equipmentProduct.status__c == 'New' ? String.valueOf(System.today().year()) : equipmentProduct.year__c;
			request.requestAssetCost = String.valueOf(equipmentProduct.salePrice__c);
			request.requestAssetApplication = equipmentProduct.VMT_Application__c;
			request.requestAssetQuantity = String.valueOf(equipmentProduct.quantity__c);
			request.requestUsageAmt = equipmentProduct.VMT_UsageAmount__c;
			
            List<String> vmtConfig = String.isNotBlank(equipmentProduct.VMT_Config__c) ? equipmentProduct.VMT_Config__c.split(';') : new List<String>();
            List<String> astTool =String.isNotBlank(equipmentProduct.VMT_AssetTool__c) ? equipmentProduct.VMT_AssetTool__c.split(';') : new List<String>();
            for(String s:astTool)
            {
                vmtConfig.add(s);
            }
            request.requestVMTConfig = vmtConfig;//vmtConfig.addAll(astTool); 
			System.debug(JSON.serialize(request));

			List<TA_Cls_VMTResidualService.Response> responses = TA_Cls_VMTResidualService.getResidual(new List<TA_Cls_VMTResidualService.VMTRequest>{
					request
			});

			if (responses.size() > 0) {
				System.debug(JSON.serialize(responses[0]));
				return responses[0];
			}
		}
		catch (Exception e) {
			System.debug('Error Message: ' + e.getMessage());
			System.debug('Stack Trace: ' + e.getStackTraceString());
			throw new AuraHandledException(e.getMessage());
		}
		return null;
	}
    //ALM3215 SP
    @AuraEnabled
	public static String getMaxEquipmentsize() {
     return [SELECT Value__c FROM MQA_Settings__mdt WHERE MasterLabel = 'MQA_MaxEquipmentlength'].Value__c;
    }
    
    
}