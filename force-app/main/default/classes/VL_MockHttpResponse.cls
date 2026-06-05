global class VL_MockHttpResponse implements HttpCalloutMock {
	global static final String GETSTATUS_RESPONSE = '<assetSecurityStatus xmlns="http://www.trimble.com/v2/SecuritySvc" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><equipmentInfo xmlns=""><serialNumber__c>28299006RN</serialNumber__c><make>CAT</make><currentStatus timestamp="2011-08-13T01:29:32">AssetOn</currentStatus><currentHours timestamp="2011-08-13T01:29:32">1604.10000</currentHours><currentLocation timestamp="2011-08-13T01:29:32"><latitude>39.898788452148438</latitude><longitude>-105.11276245117187</longitude><validity>V</validity></currentLocation><deviceType>Series522</deviceType></equipmentInfo><securityStatus xmlns=""><currentTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>TamperResistanceLevel1</level><source>OffBoardOfficeSystemVL</source></currentTamperLevel><pendingTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>TamperResistanceLevel1</level><source>OffBoardOfficeSystemVL</source></pendingTamperLevel><configuredTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>TamperResistanceLevel1</level><source>OffBoardOfficeSystemVL</source></configuredTamperLevel><currentStartMode timestamp="2011-08-03T17:17:19.9329968Z"><startMode>Derated</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></currentStartMode><pendingStartMode timestamp="2011-08-03T17:17:19.9329968Z"><startMode>Derated</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></pendingStartMode><configuredStartMode timestamp="2011-08-13T01:29:34.8490496Z"><startMode>NormalOperation</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></configuredStartMode><securityMode>TamperResistanceOnly</securityMode></securityStatus></assetSecurityStatus>';
	global static final String GETSTATUSOTHER_RESPONSE = '<assetSecurityStatus xmlns="http://www.trimble.com/v2/SecuritySvc" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><equipmentInfo xmlns=""><serialNumber__c>28299006RN</serialNumber__c><make>CAT</make><currentStatus timestamp="2011-08-13T01:29:32">AssetOn</currentStatus><currentHours timestamp="2011-08-13T01:29:32">1604.10000</currentHours><currentLocation timestamp="2011-08-13T01:29:32"><latitude>39.898788452148438</latitude><longitude>-105.11276245117187</longitude><validity>V</validity></currentLocation><deviceType>Series522</deviceType></equipmentInfo><securityStatus xmlns=""><currentTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>Off</level><source>OffBoardOfficeSystemVL</source></currentTamperLevel><pendingTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>Off</level><source>OffBoardOfficeSystemVL</source></pendingTamperLevel><configuredTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>Off</level><source>OffBoardOfficeSystemVL</source></configuredTamperLevel><pendingStartMode timestamp="2011-08-03T17:17:19.9329968Z"><startMode>Derated</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></pendingStartMode><configuredStartMode timestamp="2011-08-13T01:29:34.8490496Z"><startMode>NormalOperation</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></configuredStartMode><securityMode>TamperResistanceOnly</securityMode></securityStatus></assetSecurityStatus>';

	public String response;
	public Integer statusCode;

	global VL_MockHttpResponse(){
		response = GETSTATUS_RESPONSE;
		statusCode = 200;
	}

	global VL_MockHttpResponse(String responseVal, Integer responseStatusCode){
		this.response = responseVal;
		this.statusCode = responseStatusCode;
	}

	global HTTPResponse respond(HTTPRequest req) {
		// Optionally, only send a mock response for a specific endpoint
		// and method.

		// Create a fake response
		HttpResponse res = new HttpResponse();
		res.setHeader('Content-Type', 'application/json');
		res.setBody(response);
		res.setStatusCode(statusCode);
		return res;

	}
}