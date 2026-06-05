global virtual with sharing class GP_Pagination {

 public Id contractId {
  get;
  set;
 }
 public Contract_c__c contract {
  get;
  set;
 }

 // for sorting
 public String sortExpression {
  get;
  set;
 }
 public String sortDirection {
  get;
  set;
 }

 public list < Account > accounts {
  get;
  set;
 }

 public list < String > accountIds {
  get;
  set;
 }

 public GP_Pagination() {
  this('');
 }

 public GP_Pagination(String additionalParametersForContract) {
   try {
       system.debug('---p1-->'+Limits.getQueries());    
    if (GP_Utility.isLeaseLoanPage()) {
     string param = ApexPages.CurrentPage().getParameters().get('contractId');
     System.debug('param:' + param);
     if (String.isNotBlank(param)) {
      //Verify that the param is a valid ID
      integer contCount = [select count() from Contract_c__c where id = : param];
      if (contCount > 0) {
       contractId = param;
      } else {
       contractId = GP_Utility.getFallBackContract();
      }
system.debug('---p2-->'+Limits.getQueries());   
     } else { //If someone knocks off the URL, pick the last contract viewed
      contractId = GP_Utility.getFallBackContract();
     }

     if (contractId != null) {
      contract = Database.query('select ' + additionalParametersForContract + ' Country_Code__c, source__c, branch__c, Branch_Code__c, name, HOV_Invoices__c, currencyIsoCode,Account__c from contract_c__c where id = \'' + contractId + '\'');
     }
    }
 system.debug('--p3--->'+Limits.getQueries());  
   } catch (Exception e) {
    string error = 'Pagination Constructor2: ' + e.getMessage() + ' Trace: ' + e.getStackTraceString();
    system.debug('Error: ' + error);
    GP_Utility.sendEmail(error);
   }

  }
  //FIXME - code above is replicated here from GP_ContractController
  //for PayHistory.page - issue with extending 
  //9/6/2012  LO
 public Integer page_lim {
  get {
   return integer.valueOf(page_size);
  }
  set;
 }

 public Integer total {
  get {
   if (total == null) {
    total = 0;
   }
   return total;
  }
  set;
 }

 public String page_num {
  get {
   if (page_num == null) {
    page_num = '1';
   }
   //System.debug('The Page Number is: ' + page_num);
   return page_num;
  }
  set;
 }

 public Integer page {
  get {
   page = integer.valueOf(page_num);
   return page;
  }
  set;
 }

 public List < SelectOption > page_sizes {
  get {
   if (page_sizes == null) {
    page_sizes = new List < SelectOption > ();
    page_sizes.add(new SelectOption('10', system.Label.view + ' 10 ' + system.Label.per_page));
    page_sizes.add(new SelectOption('20', system.Label.view + ' 20 ' + system.Label.per_page));
    page_sizes.add(new SelectOption('50', system.Label.view + ' 50 ' + system.Label.per_page));
   }
   return page_sizes;
  }
  set;
 }


 public String page_size_select {
  get {
   if (page_size_select == null) {
    page_size_select = '10';
   }
   return page_size_select;
  }
  set;
 }
 public String page_size {
  get {
   Integer ps = 10;
   if (page_size == null) {
    String strurl = ApexPages.currentPage().getUrl();
    if (strurl.toLowerCase().contains('gp_home')) {
     ps = 5;
    }
    if (ps > total) {
     ps = total;
    }
    return String.valueOf(ps);
   }
   return page_size;
  }
  set;
 }

 public Integer start_num {
  get {
   start_num = ((page - 1) * page_lim) + 1;
   if (total == 0) {
    start_num = 0;
   }
   return start_num;
  }
  set;
 }

 public Integer end_num {
  get {
   end_num = page * page_lim;
   if (total < end_num) {
    end_num = total;
   }
   return end_num;
  }
  set;
 }

 public Integer lastPage {
  get {
   Integer pageInt = integer.valueOf(page_size);
   if (pageInt > 0) {
    return total / pageInt + ((math.mod(total, pageInt) > 0) ? 1 : 0);
   }
   return 0;
  }
  set;
 }

 public List < pageLinkInfo > pageLinks {
  get {
   pageLinks = new List < pageLinkInfo > ();
   if (total == 0) {
    return pageLinks;
   }
   // add jump to start
   if (page - 2 > 1) {
    pageLinks.add(new pageLinkInfo('«', '1'));
   }
   // add previous 2 page values
   for (Integer i = page - 2; i < page; i++) {
    if (i > 0) {
     pageLinks.add(new pageLinkInfo(i));
    }
   }
   // add current page value (unlinked)
   pageLinks.add(new pageLinkInfo(page, false));

   // add next 2 page values
   Integer curr;
   for (curr = page + 1; curr <= lastPage && curr < page + 3; curr++) {
    pageLinks.add(new pageLinkInfo(curr));
   }
   // add jump to end
   if (page + 3 <= lastPage) {
    pageLinks.add(new pageLinkInfo('»', string.valueOf(lastPage)));
   }
   return pageLinks;
  }
  set;
 }

 global class pageLinkInfo {
  public String label {
   get;
   set;
  }
  public String value {
   get;
   set;
  }
  public Boolean link {
   get;
   set;
  }

  public pageLinkInfo(String newLabel, String newValue) {
   label = newLabel;
   value = newValue;
   link = true;
  }
  public pageLinkInfo(Integer entry) {
   String pageEntry = string.valueOf(entry);
   label = pageEntry;
   value = pageEntry;
   link = true;
  }
  public pageLinkInfo(Integer entry, Boolean newLink) {
   String pageEntry = string.valueOf(entry);
   label = pageEntry;
   value = pageEntry;
   link = newLink;
  }
 }


 public void recalculatePage() {
  if ((page_size_select != null && page_size != page_size_select)) {
   page_size = page_size_select;
   page_num = '1';
  }
 }

 //FIXME - check soap sort
 public void doSort() {
  String tmpCol = ApexPages.currentPage().getParameters().get('srtColumn');
  String tmpDir = ApexPages.currentPage().getParameters().get('srtDir');
  if (tmpCol != null && tmpDir != null && (tmpCol != sortExpression || tmpDir != sortDirection)) {
   sortExpression = tmpCol;
   sortDirection = tmpDir;
  }
 }
}