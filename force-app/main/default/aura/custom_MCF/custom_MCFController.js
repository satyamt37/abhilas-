({    
    doInit: function (component, event, helper) {                 
        helper.updateFooterVisibilityExact(component);

        var action = component.get('c.getUserInfo');
        //action.setParams({  pageLocale : currentLocale });
        var device = $A.get("$Browser.formFactor");
        if(device == 'DESKTOP' && screen.width < 770 ){
            var mql = window.matchMedia("(orientation: portrait)");
                    if(mql.matches) {component.set("v.isIpadPotrait",false);
                    } else {  component.set("v.isIpadPotrait",true);
                    }
            window.addEventListener(
                "orientationchange", 
                $A.getCallback(function(event) {
                    var mql = window.matchMedia("(orientation: portrait)");
                    if(mql.matches) {
                        component.set("v.isIpadPotrait",true);
                    } else { 
                        component.set("v.isIpadPotrait",false);
                    }
                })
            );
        }
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                component.set('v.isGuestUser', response.getReturnValue().isGuestUser);
                component.set('v.isDealerUser', response.getReturnValue().isDealerUser);
                component.set('v.isInternalUser', response.getReturnValue().isInternalUser);
                component.set('v.isVendorUser', response.getReturnValue().isVendorUser);
            }
            else {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
                var countrySettingAction = component.get('c.isMessageCenterEnabled');
        countrySettingAction.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var resultData = response.getReturnValue();
                //console.log("Message Center: " + resultData); 
                component.set("v.enableMessageCenter", resultData);
            }
            else {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(countrySettingAction);

         
        
    },
  //<!--START of US-177847 By Pratyu--> 
  //first we are fetching method for unreadmailcount if its success then we will display the response for total unread count via css on UI 
   doInits:function(component,event,helper){
        //console.log('inside doLoad method');
        var action= component.get("c.getUnReadMailCount");
        action.setCallback(this,function(response){
           // console.log('inside response ============');
           var state = response.getState();
            if(state === "SUCCESS"){
                //console.log("response ==========="+response.getReturnValue());
                component.set("v.unReadMailCount",response.getReturnValue());
            }else{
                console.log("Error ::"+JSON.stringify(response.error));
            }
        });
        $A.enqueueAction(action);
    },
    //<!--END of US-177847 By Pratyu-->
    
    handleRouteChange: function (component, event, helper) {
        var currentPage = _GCUtility.getCurrentPage();
        helper.updateFooterVisibilityExact(component);
        //console.log('currentPage' + currentPage);
        switch (currentPage) {
                // Home page
            case '':   
                helper.removeStyling();
                // MCF UI: princmr - Apply active styling to Home logo header nav
                let inactiveDivs = document.querySelectorAll("li");
                let inactiveLiDivs = document.querySelectorAll("li");
                
                if (inactiveDivs.length > 0){ 
                    inactiveDivs[0].classList.add("active");
                }
                
                if (inactiveLiDivs.length > 0){ 
                    inactiveLiDivs[0].classList.add("active");
                }
                
                break;
            case 'gc-contracts':
            case 'contract-c':
            case 'gc-buyout':
            case 'gc-makeapayment':
            case 'gc-payment-history':
            case 'gc-invoicedetails':
            case 'gc-invoice':
            case 'gc-invoiceletter':
            case 'gc-amortization':
            case 'gc-taxinformation':
            case 'gc-documents':
            case 'gc-openitemdetails':
            case 'gc-add-bank-account':
            case 'gc-manage-bank-accounts':  
                helper.removeStyling();
                // MCF UI: princmr - Apply active styling to Contracts header nav
                let inactiveDivsCon = document.querySelector('[data-menu-item-link="/gc-contracts"]');
                var liActive = inactiveDivsCon.closest("li");
                
                if (inactiveDivsCon) { 
                    inactiveDivsCon.classList.add("active");
                }
                
                if (liActive) {
                    liActive.classList.add("active");
                }
                break;
            case 'gc-ca-ccapromotional':
                 helper.removeStyling();
                // MCF UI: princmr - Apply active styling to Contracts header nav
                let inactiveDivsCatCard = document.querySelector('[data-menu-item-link="/gc-ca-ccapromotional"]');
                var liActive = inactiveDivsCatCard.closest("li");

                if (inactiveDivsCatCard) { 
                    inactiveDivsCatCard.classList.add("active");
                }
                
                if (liActive) {
                    liActive.classList.add("active");
                }
                break;
                
                 /* case 'gc-ca-RRSummary':
                    helper.removeStyling();
                   // MCF UI: princmr - Apply active styling to Contracts header nav
                   //let inactiveDivsRRSummary = document.querySelector('[data-menu-item-link="/gc-ca-RRSummary"]');
                   let inactiveDivsRRSummary = document.querySelector('[data-menu-item-link="/gc-ca-ccapromotional"]');

                   var liActive = inactiveDivsRRSummary.closest("li");
   
                   if (inactiveDivsRRSummary) { 
                    inactiveDivsRRSummary.classList.add("active");
                   }
                   
                   if (liActive) {
                       liActive.classList.add("active");
                   }
                   break;*/
                
            case 'gc-ca-makepayment':
            case 'gc-ca-ccasummary':
            case 'gc-ca-transactions':
            case 'gc-ca-paymenthistory':
            case 'gc-ca-statementsbill':
            case 'gc-ca-authorizations':
            case 'gc-ca-invoicebillcopies':
            case 'gc-ca-list-cca':
            case 'gc-ca-managebankaccounts':
            case 'gc-ca-editbankaccounts':
            case 'gc-ca-addnewbankaccount':
            case 'gc-ca-rewards':
                ////added for All menu Page which is on Cat Card Page
                 helper.removeStyling();
                 //console.log('check highlight 1135--');
                let inactiveDivsCatCardSummary = document.querySelector('[data-menu-item-link="/gc-ca-list-cca"]');
                //console.log('check highlight 1132--'+inactiveDivsCatCardSummary);
                var liActive ;
                if (inactiveDivsCatCardSummary) {
                    liActive = inactiveDivsCatCardSummary.closest("li");
                } 
                //console.log('check highlight 11--'+liActive);
                if (inactiveDivsCatCardSummary) { 
                    inactiveDivsCatCardSummary.classList.add("active");
                    //console.log('check highlight 112--'+liActive);
                }
                
                if (liActive) {
                    liActive.classList.add("active");
                    //console.log('check highlight 112787--'+liActive);
                }
                break;
            case 'gc-ca-contractsummary': 
            case 'gc-ca-ccasummarylist':
            case 'gc-RR-Summary':

                //added for GC_ContractSummary Page which is on Home Page
                helper.removeStyling();
                // MCF UI: princmr - Apply active styling to Home logo header nav
                let inactiveDivscontractsummary = document.querySelectorAll("li");
                let inactiveLiDivscontractsummary = document.querySelectorAll("li");
                
                if (inactiveDivscontractsummary.length > 0){ 
                    inactiveDivscontractsummary[0].classList.add("active");
                }
                
                if (inactiveLiDivscontractsummary.length > 0){ 
                    inactiveLiDivscontractsummary[0].classList.add("active");
                }
                
                break;
            case 'gc-forms':
                helper.removeStyling();
                // MCF UI: princmr - Apply active styling to Forms header nav
                let inactiveDivsForms = document.querySelector('[data-menu-item-link="/gc-forms"]');
                var liActiveForms = inactiveDivsForms.closest("li");
                
                if (inactiveDivsForms) { 
                    inactiveDivsForms.classList.add("active");
                }
                
                if (liActiveForms) {
                    liActiveForms.classList.add("active");
                }
                break;
            case 'gc-help':
                helper.removeStyling();
                // MCF UI: princmr - Apply active styling to Help header nav
                let inactiveDivsHelp = document.querySelector('[data-menu-item-link="/gc-help"]');
                var liActiveHelp = inactiveDivsHelp.closest("li");
                
                if (inactiveDivsHelp) { 
                    inactiveDivsHelp.classList.add("active");
                }
                
                if (liActiveHelp) {
                    liActiveHelp.classList.add("active");
                }
                break;
            case 'gc-faq':
            case 'topic':
            case 'article':
                helper.removeStyling();
                
                // MCF UI: princmr - if user is dealer/internal, apply styling to "More" dropdown
                // Otherwise, apply styling to FAQ link
                var userDealer = component.get("v.isDealerUser");
                var userInternal = component.get("v.isInternalUser");
                if (userDealer || userInternal) {
                    let inactiveLiMore = document.querySelector('#activeSubMenu');
                    
                    if (inactiveLiMore) {
                        inactiveLiMore.classList.add("active");
                    }
                }
                
                else {
                    // MCF UI: princmr - Apply active styling to FAQ header nav
                    let inactiveDivsFAQ = document.querySelector('[data-menu-item-link="/gc-faq"]');
                    var liActiveFAQ = inactiveDivsFAQ.closest("li");
                    
                    if (inactiveDivsFAQ) { 
                        inactiveDivsFAQ.classList.add("active");
                    }
                    
                    if (liActiveFAQ) {
                        liActiveFAQ.classList.add("active");
                    }
                }
                
                break;
            case 'gc-search':
                helper.removeStyling();
                // MCF UI: princmr - Apply active styling to Search header nav
                let inactiveDivsSearch = document.querySelector('[data-menu-item-link="/gc-search"]');
                var liActiveSearch = inactiveDivsSearch.closest("li");
                
                if (inactiveDivsSearch) { 
                    inactiveDivsSearch.classList.add("active");
                }
                
                if (liActiveSearch) {
                    liActiveSearch.classList.add("active");
                }
                break;
            case 'gc-useraccountlookup':
                helper.removeStyling();
                // MCF UI: princmr - Apply active styling to User Account Lookup header nav
                let inactiveDivsLookup = document.querySelector('[data-menu-item-link="/gc-useraccountlookup"]');
                var liActiveLookup = inactiveDivsLookup.closest("li");
                
                if (inactiveDivsLookup) { 
                    inactiveDivsLookup.classList.add("active");
                }
                
                if (liActiveLookup) {
                    liActiveLookup.classList.add("active");
                }
                break;
            case 'gc-reports':
                helper.removeStyling();
                // MCF UI: princmr - Apply active styling to User Account Lookup header nav
                let inactiveDivsReports = document.querySelector('[data-menu-item-link="/gc-reports"]');
                var liActiveReports = inactiveDivsReports.closest("li");
                
                if (inactiveDivsReports) { 
                    inactiveDivsReports.classList.add("active");
                }
                
                if (liActiveReports) {
                    liActiveReports.classList.add("active");
                }
                break;
            case 'gc-oca-tab':
            case 'gc-oca-additional-owner-form':
            case 'gc-oca-relatedpartyform':
            case 'gc-online-credit-application':
                helper.removeStyling();
                // MCF UI: princmr - Apply active styling to Contracts header nav
                let inactiveDivsOCA = document.querySelector('[data-menu-item-link="/gc-oca-tab"]');
                var liActiveOCA = inactiveDivsOCA.closest("li");
                
                if (inactiveDivsOCA) { 
                    inactiveDivsOCA.classList.add("active");
                }
                
                if (liActiveOCA) {
                    liActiveOCA.classList.add("active");
                }
                break;
            case 'gc-usermaintenance':
            case 'gc-preferencescenter':
            case 'gc-invoice-delivery-options':
            case 'gc-changeaddress':
            case 'gc-validate-contract':
            case 'gc-enroll-direct-debit':
            case 'gc-globalcontact':
                helper.removeStyling();
                
                var guestUser = component.get('v.isGuestUser');
                if (!guestUser) {
                    
                    // MCF UI: princmr - Apply active styling to User icon in nav
                    let inactiveDivsSettings = document.querySelector('#userIcon');
                    
                    if (inactiveDivsSettings) { 
                        inactiveDivsSettings.classList.add("active");
                    }
                }
                break;
            case 'contactsupport':
                helper.removeStyling();
                // MCF UI: princmr - Apply active styling to User icon in nav
                let inactiveDivsQuestion = document.querySelector('#cmpQuestionIcon');
                
                if (inactiveDivsQuestion) { 
                    inactiveDivsQuestion.classList.add("active");
                }
                break;
           
            default:
                break;
        } 
    },
    
    gotoURL : function (component, event, helper) { 
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url": "/contactsupport"
        });
        urlEvent.fire();
        
        helper.removeStyling(component, event, helper);
        helper.addStyling(component, event, helper);
        
        /*if(event.type == 'click'){
            let targetElement = event.target;
            var topSpan = targetElement.parentElement.parentElement;
            if(topSpan){
                topSpan.classList.add('clicked');
            }
        }*/

    },
    
     //Redirect to MessageCenter page
    gotoMessageCenter : function (component, event, helper) { 
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url": "/gc-messagecenterhome"
        });
        urlEvent.fire();
        
        helper.removeStyling(component, event, helper);
        helper.addStylingBell(component, event, helper);

    },
    
    // MCF UI: princmr - for logo link in header
    gotoHome : function (component, event, helper) {        
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url": "/"
        });
        urlEvent.fire();
        
        helper.removeStyling(component, event, helper);
    },
    
    showMenu : function (component, event, helper) {  
        
        // MCF UI: princmr - Remove the slds-hide to show the mobile menu
        let hideDivs = document.getElementById("mobileMenu").classList.remove('slds-hide');
        
        // MCF UI: princmr - If the current page is on the header/menu, keep active styling
        // If not, remove the styling
        var currentPage = _GCUtility.getCurrentPage();
        switch (currentPage) {
                // Home page
            case '':
                helper.removeStyling();
                let inactiveDivsHome = document.querySelector('[data-menu-item-link="/"]');
                var liActive = inactiveDivsHome.closest("li");

                if (inactiveDivsHome) { 
                    inactiveDivsHome.classList.add("active");
                }
                
                if (liActive) {
                    liActive.classList.add("active");
                }
                break;
                // MCF UI: princmr - Apply active styling to Home logo header nav
               /* let inactiveDivs = document.querySelectorAll("li");
                let inactiveLiDivs = document.querySelectorAll("li");
                
                if (inactiveDivs.length > 0){ 
                    inactiveDivs[0].classList.add("active");
                }
                
                if (inactiveLiDivs.length > 0){ 
                    inactiveLiDivs[0].classList.add("active");
                }
                break;*/

            case 'gc-contracts':
            case 'contract-c':
            case 'gc-buyout':
            case 'gc-makeapayment':
            case 'gc-payment-history':
            case 'gc-invoicedetails':
            case 'gc-invoice':
            case 'gc-invoiceletter':
            case 'gc-amortization':
            case 'gc-taxinformation':
            case 'gc-documents':
            case 'gc-openitemdetails':
            case 'gc-add-bank-account':
            case 'gc-manage-bank-accounts':
                helper.removeStyling();
                // MCF UI: princmr - Apply active styling to Contracts header nav
                let inactiveDivsCon = document.querySelector('[data-menu-item-link="/gc-contracts"]');
                var liActive = inactiveDivsCon.closest("li");
                
                if (inactiveDivsCon) { 
                    inactiveDivsCon.classList.add("active");
                }
                
                if (liActive) {
                    liActive.classList.add("active");
                }
                break;
            case 'gc-ca-ccapromotional':
                 helper.removeStyling();
                // MCF UI: princmr - Apply active styling to Contracts header nav
                let inactiveDivsCatCard = document.querySelector('[data-menu-item-link="/gc-ca-ccapromotional"]');
                var liActive = inactiveDivsCatCard.closest("li");

                if (inactiveDivsCatCard) { 
                    inactiveDivsCatCard.classList.add("active");
                }
                
                if (liActive) {
                    liActive.classList.add("active");
                }
                break;
                
                /*case 'gc-ca-RRSummary':
                    helper.removeStyling();
                   // MCF UI: princmr - Apply active styling to Contracts header nav
                   //let inactiveDivsRRSummary = document.querySelector('[data-menu-item-link="/gc-ca-RRSummary"]');
                   let inactiveDivsRRSummary = document.querySelector('[data-menu-item-link="/gc-ca-ccapromotional"]');

                   var liActive = inactiveDivsRRSummary.closest("li");
   
                   if (inactiveDivsRRSummary) { 
                    inactiveDivsRRSummary.classList.add("active");
                   }
                   
                   if (liActive) {
                       liActive.classList.add("active");
                   }
                   break;*/
                
            case 'gc-ca-makepayment':
            case 'gc-ca-ccasummary':
            case 'gc-ca-transactions':
            case 'gc-ca-paymenthistory':
            case 'gc-ca-statementsbill':
            case 'gc-ca-authorizations':
            case 'gc-ca-invoicebillcopies':
            case 'gc-ca-list-cca':
            case 'gc-ca-managebankaccounts':
            case 'gc-ca-editbankaccounts':
            case 'gc-ca-addnewbankaccount':
            case 'gc-ca-rewards':

                ////added for All menu Page which is on Cat Card Page
                 helper.removeStyling();
                let inactiveDivsCatCardSummary = document.querySelector('[data-menu-item-link="/gc-ca-list-cca"]');
                var liActive = inactiveDivsCatCardSummary.closest("li");

                if (inactiveDivsCatCardSummary) { 
                    inactiveDivsCatCardSummary.classList.add("active");
                }
                
                if (liActive) {
                    liActive.classList.add("active");
                }
                break;
            case 'gc-ca-contractsummary': 
            case 'gc-ca-ccasummarylist':
            case 'gc-RR-Summary':
            
                //added for GC_ContractSummary Page which is on Home Page
                helper.removeStyling();
                // MCF UI: princmr - Apply active styling to Home logo header nav
                let inactiveDivsHomePage = document.querySelector('[data-menu-item-link="/"]');
                var liActive = inactiveDivsHomePage.closest("li");

                if (inactiveDivsHomePage) { 
                    inactiveDivsHomePage.classList.add("active");
                }
                
                if (liActive) {
                    liActive.classList.add("active");
                }
                break;
            case 'gc-forms':
                helper.removeStyling();
                // MCF UI: princmr - Apply active styling to Forms header nav
                let inactiveDivsForms = document.querySelector('[data-menu-item-link="/gc-forms"]');
                var liActiveForms = inactiveDivsForms.closest("li");
                
                if (inactiveDivsForms) { 
                    inactiveDivsForms.classList.add("active");
                }
                
                if (liActiveForms) {
                    liActiveForms.classList.add("active");
                }
                break;
            case 'gc-help':
                helper.removeStyling();
                // MCF UI: princmr - Apply active styling to Help header nav
                let inactiveDivsHelp = document.querySelector('[data-menu-item-link="/gc-help"]');
                var liActiveHelp = inactiveDivsHelp.closest("li");
                
                if (inactiveDivsHelp) { 
                    inactiveDivsHelp.classList.add("active");
                }
                
                if (liActiveHelp) {
                    liActiveHelp.classList.add("active");
                }
                break;
            case 'gc-faq':
            case 'topic':
            case 'article':
                helper.removeStyling();
                // MCF UI: princmr - Apply active styling to FAQ header nav
                let inactiveDivsFAQ = document.querySelector('[data-menu-item-link="/gc-faq"]');
                var liActiveFAQ = inactiveDivsFAQ.closest("li");
                
                if (inactiveDivsFAQ) { 
                    inactiveDivsFAQ.classList.add("active");
                }
                
                if (liActiveFAQ) {
                    liActiveFAQ.classList.add("active");
                }
                break;
            case 'gc-search':
                helper.removeStyling();
                // MCF UI: princmr - Apply active styling to Search header nav
                let inactiveDivsSearch = document.querySelector('[data-menu-item-link="/gc-search"]');
                var liActiveSearch = inactiveDivsSearch.closest("li");
                
                if (inactiveDivsSearch) { 
                    inactiveDivsSearch.classList.add("active");
                }
                
                if (liActiveSearch) {
                    liActiveSearch.classList.add("active");
                }
                break;
            case 'gc-useraccountlookup':
                helper.removeStyling();
                // MCF UI: princmr - Apply active styling to User Account Lookup header nav
                let inactiveDivsLookup = document.querySelector('[data-menu-item-link="/gc-search"]');
                var liActiveLookup = inactiveDivsLookup.closest("li");
                
                if (inactiveDivsLookup) { 
                    inactiveDivsLookup.classList.add("active");
                }
                
                if (liActiveLookup) {
                    liActiveLookup.classList.add("active");
                }
                break;
            case 'gc-oca-tab':
            case 'gc-online-credit-application':
            case 'gc-oca-additional-owner-form':
            case 'gc-oca-relatedpartyform':
                helper.removeStyling();
                // MCF UI: princmr - Apply active styling to Contracts header nav
                let inactiveDivsOCA = document.querySelector('[data-menu-item-link="/gc-oca-tab"]');
                var liActiveOCA = inactiveDivsOCA.closest("li");
                
                if (inactiveDivsOCA) { 
                    inactiveDivsOCA.classList.add("active");
                }
                
                if (liActiveOCA) {
                    liActiveOCA.classList.add("active");
                }
                break;
            case 'gc-cva-accountsummary':
                helper.removeStyling();
                // MCF UI: princmr - Apply active styling to Contracts header nav
                let inactiveDivsCVA = document.querySelector('[data-menu-item-link="/gc-cva-accountsummary?show=GC_CVA_Account_Summary_Main"]');
                var liActiveCVA = inactiveDivsCVA.closest("li");
                
                if (inactiveDivsCVA) { 
                    inactiveDivsCVA.classList.add("active");
                }
                
                if (liActiveCVA) {
                    liActiveCVA.classList.add("active");
                }
                break;
            default:
                // MCF UI: princmr - Finding all elements of a class (creates an array of results)
                let activeMobileLi = document.getElementsByClassName("active");
                
                // MCF UI: princmr - If it exists, remove it.
                if (activeMobileLi.length > 0) { 
                    activeMobileLi[0].classList.remove("active"); 
                }  
                
                let activeMobileLink = document.querySelectorAll("a.active");
                
                // MCF UI: princmr - If it exists, remove it.
                if (activeMobileLink.length > 0) { 
                    activeMobileLink[0].classList.remove("active"); 
                }  
                
        }
    },
    
    stylingChange : function (component, event, helper) {  
        helper.removeStyling(component, event, helper);
        helper.addStylingUser(component, event, helper);
        //console.log('Styling Change');
        /*var element = document.querySelector("span#userIcon");
        
        if(!element.classList.contains('tab-clicked')){            
            element.classList.add('tab-clicked');            
        } */
    },
    
    //<!--START of US-177847 By Pratyu--> 
    handleReceiveMessage:function(component,event,helper){
        	 if (event != null) {
                    const message = event.getParam('unReadMailCount');
                    component.set("v.unReadMailCount", message);
                }
    },
    //<!--END of US-177847 By Pratyu--> 
	focused : function(component, event, helper){		        
        var element = document.querySelector("span#cmpQuestionIcon");        
        if(element.classList.contains('active')){  
            element.classList.add('tab-focused');            
        }        
    },
     /*// Open Delete My Account pop-up
     ReactivateAccount: function (component, event, helper) {
        component.set('v.ReactivateAccount', false);
    },*/

    lostfocus :function(component, event, helper){
        var element = document.querySelector("span#cmpQuestionIcon");        
        if(element.classList.contains('tab-focused')){
            element.classList.remove('tab-focused');            
        }        
    }    
})