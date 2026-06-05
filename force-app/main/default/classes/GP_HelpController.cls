public with sharing class GP_HelpController {
 public boolean loggedIn {
  get;
  set;
 }
 public string pageLocale {
  get;
  set;
 }
 public boolean isMobileDetect {
  get;
  set;
 }
 public GP_HelpController() {
  isMobileDetect = GP_Utility.detectDevice();
  pageLocale = GP_Utility.getLocale();
  loggedIn = false;
  //only allow logged in users to see secure GP_Help content
  if (GP_Utility.isCustomerPortalUser() || GP_Utility.isDealerPortalUser() || GP_Utility.isInternalPortalUser()) {
   loggedIn = true;
  }
 }
}