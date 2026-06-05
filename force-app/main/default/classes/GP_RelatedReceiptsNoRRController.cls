public with sharing class GP_RelatedReceiptsNoRRController extends GP_Pagination {

 public List < GP_CustomerLibRelatedreceipts.RelatedReceiptsList > relatedReceipts {
  get;
  set;
 }
 public List < vsDecimalOpenItem > decimalrelatedReceiptsList {
  get;
  set;
 }
 public List < vsDecimalOpenItem > dateFilterList {
  get;
  set;
 }
 public list < vsDecimalOpenItem > relatedReceiptsPages {
  get;
  set;
 }
 public string invoiceNum {
  get;
  set;
 }
 public boolean isError {
  get;
  set;
 }
 public String renderAs {
  get;
  set;
 }
 public string errMessage {
  get;
  set;
 }
 public string currencyCode {
  get;
  set;
 }
 public string date_format {
  get;
  set;
 }
 public string number_format {
  get;
  set;
 }
 public TA_Country__c settings {
  get;
  set;
 }
 public boolean isMobileDetect {
  get;
  set;
 }
 public Boolean hideReceiptColumn {
    get;
    set;
  }

 Case proxyObject;
 Date startDate;
 Date endDate;

 public Case getProxyObject() {
  if (proxyObject == null) proxyObject = new Case();
  return proxyObject;
 }

 public void dateFilter() {
  if (proxyObject.Start_Date__c > proxyObject.End_Date__c) {
   ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning, system.Label.GP_Start_Date_must_be_less_than_End_Date));
  } else if (proxyObject.Start_Date__c == null || proxyObject.End_Date__c == null) {
   ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning, system.Label.GP_Please_enter_both_a_Start_Date_and_an_End_Date));
  } else {
   startDate = proxyObject.Start_Date__c;
   endDate = proxyObject.End_Date__c;
   page_num = null;
   getrelatedReceiptsPages();
  }
 }

 public void clearDateFilter() {
  page_num = '1';
  page_size = page_size_select;
  startDate = null;
  endDate = null;
  proxyObject.Start_Date__c = null;
  proxyObject.End_Date__c = null;
  dateFilterList = null;
  getrelatedReceiptsPages();
 }

 public GP_RelatedReceiptsNoRRController() {
  renderAs = ApexPages.currentPage().getParameters().get('renderAs');
  isMobileDetect = GP_Utility.detectDevice();
  contractId = ApexPages.currentPage().getParameters().get('contractId');
  contractId = String.escapeSingleQuotes(contractId);
  if (contractId != null) {
   contract = Database.query('select Account__r.Name,source__c, branch__c,Branch_Code__c, name, HOV_Invoices__c, currencyisocode, Active_Assets__c from contract_c__c where id = \'' + contractId + '\'');
  }
     //SP ALM3016
     //string country = GP_Utility.getCountryBySource(contract.source__c, contract.Country_Code__c);
     string country = contract.source__c.substring(0, 2);
     if(country == 'UK'){
         country = 'GB';
     }
     //SP Changes end.
  settings = GC_Utility.getCountrySettings();
  hideReceiptColumn = settings.GC_CEA_PayHistoryView__c;
  //date_format = settings.GP_Date_Format__c;
    date_format = GP_Utility.getDualDateFormat();

  number_format = GP_Utility.getCurrencyFormat(contract.currencyIsoCode, settings.GP_Currency_Format__c);
  System.debug('number_format:' + number_format);
  string availInvoices = contract.HOV_Invoices__c; //Keep track of invoices we should link to PDF
  relatedReceipts = getrelatedReceiptsHistory(contract);
  string contractCountry = contract.Source__c;
  //here we convert the relatedReceipts into a list with decimal 
  //values (instead of string) for currency for standard formatting for pages     
  decimalrelatedReceiptsList = new List < vsDecimalOpenItem > ();
  if (relatedReceipts != null) {
   if(settings.GC_CEA_PayHistoryView__c){
            // Group by dueDate and streamGroupName (Item)
            Map<String, List<GP_CustomerLibRelatedreceipts.RelatedReceiptsList>> groupedReceipts = new Map<String, List<GP_CustomerLibRelatedreceipts.RelatedReceiptsList>>();
            for (GP_CustomerLibRelatedreceipts.RelatedReceiptsList oid : relatedReceipts) {
                String groupKey;
                if (UserInfo.getLocale().startsWithIgnoreCase('en_')) {
                    groupKey = oid.dueDate + '|' + oid.streamGroupNameEnglish;
                } else {
                    groupKey = oid.dueDate + '|' + oid.streamGroupNameLocal;
                }
                if (!groupedReceipts.containsKey(groupKey)) {
                    groupedReceipts.put(groupKey, new List<GP_CustomerLibRelatedreceipts.RelatedReceiptsList>());
                }
                groupedReceipts.get(groupKey).add(oid);
            }
            
            // Process grouped receipts
            for (String key : groupedReceipts.keySet()) {
                List<GP_CustomerLibRelatedreceipts.RelatedReceiptsList> groupRelatedReceipts = groupedReceipts.get(key);
                if (!groupRelatedReceipts.isEmpty()) {
                    // Sum applied amounts
                    Decimal summedAmount = 0;
                    for (GP_CustomerLibRelatedreceipts.RelatedReceiptsList oid : groupRelatedReceipts) {
                        if (String.isNotBlank(oid.appliedAmount)) {
                            summedAmount += Decimal.valueOf(oid.appliedAmount);
                        }
                    }
                    
                    String summedAmountString = summedAmount.setScale(2).toPlainString();
                    
                    // Use the first item for other fields
                    GP_CustomerLibRelatedreceipts.RelatedReceiptsList firstOid = groupRelatedReceipts[0];
                    if (UserInfo.getLocale().startsWithIgnoreCase('en_')) {
                        decimalrelatedReceiptsList.add(new vsDecimalOpenItem( 
                            firstOid.receiptNumber, 
                            firstOid.dueDate, 
                            summedAmountString, 
                            firstOid.receiptDate, 
                            firstOid.receiptStatus, 
                            firstOid.paymentMethod, 
                            firstOid.streamGroupNameEnglish, 
                            settings
                        ));
                    } else {
                        decimalrelatedReceiptsList.add(new vsDecimalOpenItem( 
                            firstOid.receiptNumber, 
                            firstOid.dueDate, 
                            summedAmountString, 
                            firstOid.receiptDate, 
                            firstOid.receiptStatus, 
                            firstOid.paymentMethodLocal, 
                            firstOid.streamGroupNameLocal, 
                            settings
                        ));
                    }
                }
            }
      }
      else{
   for (GP_CustomerLibRelatedreceipts.RelatedReceiptsList oid: relatedReceipts) {
    if (UserInfo.getLocale().startsWithIgnoreCase('en_')) {
     decimalrelatedReceiptsList.add(new vsDecimalOpenItem(oid.receiptNumber, oid.dueDate, oid.appliedAmount, oid.receiptDate, oid.receiptStatus, oid.paymentMethod, oid.streamGroupNameEnglish, settings));
    } else {
     decimalrelatedReceiptsList.add(new vsDecimalOpenItem(oid.receiptNumber, oid.dueDate, oid.appliedAmount, oid.receiptDate, oid.receiptStatus, oid.paymentMethodLocal, oid.streamGroupNameLocal, settings));
    }

   }}
   getrelatedReceiptsPages();
  }
  if (contractId != null) {
   contract = Database.query('select Account__r.Name,source__c, branch__c,Branch_Code__c, name, currencyisocode, Active_Assets__c from contract_c__c where id = \'' + contractId + '\'');
  }
  if (renderAs == 'PDF') {
   renderPdf();
  }
 }

 public List < GP_CustomerLibRelatedreceipts.RelatedReceiptsList > getrelatedReceiptsHistory(Contract_c__c contract) {
  GP_CustomerLibEbsCustomerservice.EBS_CustomerServiceExport_EBS_CustomerServiceHttpPort service = new GP_CustomerLibEbsCustomerservice.EBS_CustomerServiceExport_EBS_CustomerServiceHttpPort();
  service.timeout_x = 60000;

  GP_CustomerLibRelatedreceipts.RelatedReceiptsRequest request = new GP_CustomerLibRelatedreceipts.RelatedReceiptsRequest();
  System.debug('contract.Name:' + contract.Name);
  request.contractNumber = contract.Name;
  //request.contractNumber = '835-700430124';


  GP_CustomerLibRelatedreceipts.RelatedReceiptsResponse response = service.getRelatedReceipts(request);

  System.debug('response:' + response);
  System.debug('response:' + response.RelatedReceiptsList);

  if (response == null || response.RelatedReceiptsList == null) {
   //isError = true;
   return null;
  }

  currencyCode = contract.CurrencyIsoCode;

  return response.RelatedReceiptsList;
 }

 public void getrelatedReceiptsPages() {
  System.debug('I am in getrelatedReceiptsPages');
  dateFilterList = new List < vsDecimalOpenItem > ();
  relatedReceiptsPages = new List < vsDecimalOpenItem > ();
  if (relatedReceipts != null) {
   List < vsDecimalOpenItem > workingList = new List < vsDecimalOpenItem > ();
   workingList.addAll(decimalrelatedReceiptsList);
   String tmpCol = ApexPages.currentPage().getParameters().get('srtColumn');
   String tmpDir = ApexPages.currentPage().getParameters().get('srtDir');
   system.debug('the tmpCol' + ' ' + tmpCol + ' ' + 'the tmpDir' + ' ' + tmpDir);
   if (tmpCol != null && tmpDir != null && (tmpCol != sortExpression || tmpDir != sortDirection)) {
    sortExpression = tmpCol;
    sortDirection = tmpDir;
    system.debug('SORT expr ' + sortExpression + ' dir ' + sortDirection);
    sortList(workingList, sortExpression, sortDirection);
    system.debug('working list ' + workingList.size() + ' ' + workingList);
   } else if (sortExpression != null && sortDirection != null) {
    system.debug('SORT expr ' + sortExpression + ' dir ' + sortDirection);
    sortList(workingList, sortExpression, sortDirection);
    system.debug('working list ' + workingList.size() + ' ' + workingList);
   }
   if (workingList.size() > 0) {
    if (startDate != null && endDate != null) {
     for (vsDecimalOpenItem OI: workingList) {
      //if(OI.dueDatex!=null){
      if ((OI.receiptDatex == null) || (OI.receiptDatex >= startDate && OI.receiptDatex <= endDate)) {
       dateFilterList.add(OI);
      }
      //}
     }
     if (dateFilterList.size() == 0) {
      total = 0;
     } else {
      total = dateFilterList.size();
      //for(integer i=0;i<=(end_num-start_num);i++){
      //    relatedReceiptsPages.add(dateFilterList[i+((page-1)*page_lim)]);                      
      //}
      for (vsDecimalOpenItem xp: dateFilterList) {
       relatedReceiptsPages.add(xp);
      }
     }
    } else {
     total = workingList.size();
     //for(integer i=0;i<=(end_num-start_num)&&i<total;i++){
     //    relatedReceiptsPages.add(workingList[i+((page-1)*page_lim)]);
     //    //system.debug('the open items pages worked' + ' ' + relatedReceiptsPages);                     
     //} 
     for (vsDecimalOpenItem xp: workingList) {
      relatedReceiptsPages.add(xp);
     }
    }
   }
  }
  system.debug('the open items ' + ' ' + relatedReceiptsPages + ' ' + relatedReceiptsPages.size());
 }

 public static void sortList(List < vsDecimalOpenItem > items, String sortField, String order) {
  List < vsDecimalOpenItem > resultList = new List < vsDecimalOpenItem > ();

  //Create a map that can be used for sorting
  Map < object, List < vsDecimalOpenItem >> objectMap = new Map < object, List < vsDecimalOpenItem >> ();

  if (sortField == 'invAmount' || sortField == 'paymentAmount') {
   for (vsDecimalOpenItem ob: items) {
    if (objectMap.get(ob.getValDecimal(sortField)) == null) { // For non Sobject use obj.ProperyName
     objectMap.put(ob.getValDecimal(sortField), new List < vsDecimalOpenItem > ());
    }
    objectMap.get(ob.getValDecimal(sortField)).add(ob);
   }
  } else if (sortField == 'dueDate' || sortField == 'postDate') {
   for (vsDecimalOpenItem ob: items) {
    if (objectMap.get(ob.getValDate(sortField)) == null) { // For non Sobject use obj.ProperyName
     objectMap.put(ob.getValDate(sortField), new List < vsDecimalOpenItem > ());
    }
    objectMap.get(ob.getValDate(sortField)).add(ob);
   }
  } else if (sortField == 'invNbr' || sortField == 'checkNbr') {
   for (vsDecimalOpenItem ob: items) {
    if (objectMap.get(ob.getValInteger(sortField)) == null) { // For non Sobject use obj.ProperyName
     objectMap.put(ob.getValInteger(sortField), new List < vsDecimalOpenItem > ());
    }
    objectMap.get(ob.getValInteger(sortField)).add(ob);
   }
  } else {
   for (vsDecimalOpenItem ob: items) {
    if (objectMap.get(ob.getValString(sortField)) == null) { // For non Sobject use obj.ProperyName
     objectMap.put(ob.getValString(sortField), new List < vsDecimalOpenItem > ());
    }
    objectMap.get(ob.getValString(sortField)).add(ob);
   }
  }
  //Sort the keys
  List < object > keys = new List < object > (objectMap.keySet());
  keys.sort();

  for (object key: keys) {
   resultList.addAll(objectMap.get(key));
  }

  //Apply the sorted values to the source list
  items.clear();
  
  
  if (order.toLowerCase() == 'asc') {
   for (vsDecimalOpenItem ob: resultList) {
    items.add(ob);
   }
  } else if (order.toLowerCase() == 'desc') {
   for (integer i = resultList.size() - 1; i >= 0; i--) {
    items.add(resultList[i]);
   }
  }
 }

 public void runQuery() {
  System.debug('the page size selected at runquery' + ' ' + 'page_size_select: ' + page_size_select);
  recalculatePage();
  getrelatedReceiptsPages();
 }

 //This method is invoked when clicking on Print View button. Sets page size and displays all invoices on PDF page.
 public void renderPdf() {
  system.debug('you got here');
  page_size = string.valueOf(decimalrelatedReceiptsList.size()); //Set page size to total payHistory size, so that all invoices displayed in PDF view.
  system.debug('you also got here');
  page_num = '1'; //Set page number to first page, so that all payHistory from first page till last page is displayed in PDF view.
  //getPayHistoryPages();

  String paramStartDate = ApexPages.currentPage().getParameters().get('startDate');
  String paramEndDate = ApexPages.currentPage().getParameters().get('endDate');

  system.debug('start date is:' + paramStartDate);
  system.debug('end date is:' + paramEndDate);

  if (paramStartDate == null || paramEndDate == null) {
   getrelatedReceiptsPages();
  } else {
   startDate = date.parse(paramStartDate);
   endDate = date.parse(paramEndDate);
   page_num = '1';
   getrelatedReceiptsPages();
  }


 }

 public PageReference printPDF() {

  renderAs = 'PDF';
  PageReference result = ApexPages.currentPage();
  result.getParameters().put('renderAs', 'PDF');
  if (startDate != null) {
   result.getParameters().put('startDate', startDate.format());
  }
  if (endDate != null) {
   result.getParameters().put('endDate', endDate.format());
  }
  result.setRedirect(true);

  return result;
 }

 //used to get list with correct formatting for dollar amounts
 public class vsDecimalOpenItem {
 
  public String receiptNumberx {
            get;
            set;
  }
  public Date dueDatex {
   get;
   set;
  }
  public String dueDateText {
    get;
    set;
   }
  public Decimal appliedAmountx {
   get;
   set;
  }
  public string appliedAmountText{
    get;
    set;
  }
  public Date receiptDatex {
   get;
   set;
  }
  public String receiptDateText {
    get;
    set;
   }
  public String receiptStatusx {
   get;
   set;
  }
  public String paymentMethodx {
   get;
   set;
  }
 
  public String invoicelinetypex {
   get;
   set;
  }


  @TestVisible private vsDecimalOpenItem(String receiptNumber, String dueDate, String appliedAmount, String receiptDate, String receiptStatus, String paymentMethod, String invoicelinetype, TA_Country__c settings) {
   if (dueDate != null && dueDate != ''){
    dueDatex = Date.ValueOf(dueDate);
    dueDateText = DateTime.valueof(dueDate + ' 00:00:00').format(settings.GP_Date_Format__c);
   }
    
      if (receiptNumber != null && receiptNumber != '') {
       receiptNumberx =  String.ValueOf(receiptNumber);
    } 
      
        System.debug('receiptNumberx receiptNumberxreceiptNumberxreceiptNumberxreceiptNumberxreceiptNumberxreceiptNumberxreceiptNumberx' + ' ' + receiptNumberx);

   if (appliedAmount != null && appliedAmount != '') {
    appliedAmountx = Decimal.ValueOf(appliedAmount);
    appliedAmountText = (Decimal.ValueOf(appliedAmount).setscale(2) + 0.001).format();
    appliedAmountText = appliedAmountText.substring(0, appliedAmountText.length()-1);
   }

   if (receiptDate != null && receiptDate != '') {
    receiptDatex = Date.ValueOf(receiptDate);
    receiptDateText = DateTime.valueof(receiptDate + ' 00:00:00').format(settings.GP_Date_Format__c);
   }
   receiptStatusx = receiptStatus;
   paymentMethodx = paymentMethod;
   invoicelinetypex = invoicelinetype;
  }

  public String getValString(String label) {
   if (label == 'receiptStatus') {
    return receiptStatusx;
   }
   if (label == 'paymentMethod') {
    return paymentMethodx;
   }
   
   if (label == 'invoicelinetype') {
    return invoicelinetypex;
   }

   return null;
  }
  public Date getValDate(String label) {
   if (label == 'dueDate') {
    return dueDatex;
   } else if (label == 'receiptDate') {
    return receiptDatex;
   }
   return null;
  }

  public Decimal getValDecimal(String label) {
   if (label == 'appliedAmount') {
    return appliedAmountx;
   }
   return null;
  }

  public Integer getValInteger(String label) {
   return null;
  }
 }
}