@isTest
global with sharing class vmtServicesMock implements WebServiceMock {

 public String type;

 global vmtServicesMock(final String type) {
  this.type = type;
 }

 global void doInvoke(Object stub, Object request, Map < String, Object > response, String endpoint, String soapAction, String requestName,
  String responseNS, String responseName, String responseType) {

  if (type == 'CaseA')
   response.put('response_x', createVMTResponse());

  if (type == 'CaseB')
   response.put('response_x', createVMTFailure());

  if (type == 'CaseC')
   response.put('response_x', createVMTFailResp());

  if (type == 'CaseD')
   response.put('response_x', createVMTNoResp());

 }

 private vmtServices.RemarketingResponse createVMTNoResp() {
  vmtServices.RemarketingResponse rm = new vmtServices.RemarketingResponse();
  system.debug('@@@@@@@@@@@@@@@@@@@@@' + rm);
  vmtServices.Response_Status_element respCode = new vmtServices.Response_Status_element();
  respCode.Response_Code = 'VMT200002';
  respCode.Response_Message = 'Fail';
  rm.Response_Status = respCode;
  return rm;
 }


 private vmtServices.RemarketingResponse createVMTFailure() {
  vmtServices.RemarketingResponse rm = new vmtServices.RemarketingResponse();
  system.debug('@@@@@@@@@@@@@@@@@@@@@' + rm);

  return rm;

 }

 private vmtServices.RemarketingResponse createVMTFailResp() {
  vmtServices.RemarketingResponse rm = new vmtServices.RemarketingResponse();
  system.debug('@@@@@@@@@@@@@@@@@@@@@' + rm);
  vmtServices.Response_Status_element respCode = new vmtServices.Response_Status_element();
  respCode.Response_Code = 'VMT200001';
  respCode.Response_Message = 'Fail';
  rm.Response_Status = respCode;
  return rm;

 }

 private vmtServices.RemarketingResponse createVMTResponse() {
  vmtServices.RemarketingResponse rm = new vmtServices.RemarketingResponse();

  vmtServices.ResponseAssetDetails_element respDtls = new vmtServices.ResponseAssetDetails_element();
  vmtServices.Response_Status_element respCode = new vmtServices.Response_Status_element();
  respCode.Response_Code = 'VMT200000';
  respCode.Response_Message = 'Success';
  vmtServices.ResponseAsset_element[] respAsstEle = new List < vmtServices.ResponseAsset_element > ();
  respDtls.ResponseAsset = respAsstEle;
  vmtServices.Response_Status_element respStat = new vmtServices.Response_Status_element();
  respStat.Response_Code = 'VMT200000';
  respStat.Response_Message = 'Success';
  vmtServices.ResponseAsset_element[] respAsst = respDtls.ResponseAsset;
  vmtServices.ResponseAsset_element r = new vmtServices.ResponseAsset_element();
  vmtServices.AssetResponse_element[] AssetResponseLst = new List < vmtServices.AssetResponse_element > ();
  for (integer i = 1; i < 5; i++) {

   vmtServices.AssetResponse_element vmtResp = new vmtServices.AssetResponse_element();
   vmtResp.Term = Decimal.valueof(12 * i) + '';
   vmtResp.Amount = '1000';
   AssetResponseLst.add(vmtResp);
  }

  r.AssetResponse = AssetResponseLst;
  vmtServices.ResponseAsset_element[] responseAsset = new List < vmtServices.ResponseAsset_element > ();
  responseAsset.add(r);
  //respDtls.ResponseAsset = responseAsset;

  rm.Response_Status = respCode;
  rm.ResponseAssetDetails = respDtls;

  system.debug('@@@@@@@@@@@@@@@@@@@@@' + rm);

  return rm;
 }
}