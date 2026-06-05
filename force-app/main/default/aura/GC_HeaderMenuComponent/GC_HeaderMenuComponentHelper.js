({
	/* https://developer.salesforce.com/docs/atlas.en-us.lightning.meta/lightning/labels_dynamic.htm
	* hints to ensure labels are preloaded
	* $Label.c.GP_HomeLink
	* $Label.c.GP_Forms
	* $Label.c.GP_Reports
	* $Label.c.GP_User_Account_Lookup
	* $Label.c.GC_CreditApplications
	* $Label.c.GP_Lease_Loan_Contracts
	* $Label.c.GP_Contracts
	* $Label.c.GP_Payments
	* $Label.c.GP_HelpLink
	* $Label.c.GP_New_Search
    * $Label.c.GC_FAQ
    * $Label.c.GC_LoggedOut_Tile4_Button
    * $Label.c.GC_CA_CatCard
    * $Label.c.GC_CA_Contracts
	* $Label.c.GC_CA_CreditApplications
	* $Label.c.GC_RR_REWARDS
    * $Label.c.GC_Insurance
	* $Label.c.GC_CP_CatCredits
	*/
    
    removeStyling: function(component, event, helper) {
        // MCF UI: princmr - toggle active class on MCF logo
         var url = window.location.pathname;
	       if (url.substring(url.lastIndexOf('/'), url.length) == '/') {
				var cmpTarget = component.find("activeClass");
        		$A.util.addClass(cmpTarget, "active");
               
                var cmpTargetSubMenu = component.find("activeSubMenu");
                $A.util.removeClass(cmpTargetSubMenu, "active");
		   } 
           else {
     			var cmpTarget = component.find("activeClass");
        		$A.util.removeClass(cmpTarget, "active"); 
               
                var cmpTargetSubMenu = component.find("activeSubMenu");
                $A.util.removeClass(cmpTargetSubMenu, "active");
		   }
        
        // MCF UI: princmr - Finding all active elements on page
        let activeDivs = document.querySelectorAll("li.active .active");
        let activeLiDivs = document.querySelectorAll("li.active");
        let activeClass = document.querySelectorAll(".active");
        // MCF UI: princmr - If it exists, remove it.
        if(activeDivs.length > 0){ 
            activeDivs[0].classList.remove("active");
        }
     
        if (activeLiDivs.length > 0){ 
            activeLiDivs[0].classList.remove("active");
        }
        
        if (activeClass.length > 0){ 
            activeClass[0].classList.remove("active");
        }
        
    },
    
	refreshNav: function(component, event, helper) {
		var urlLocale = _GCUtility.getURLParamValue('language');
		var cookieLocale = _GCUtility.getCookie('localeCookie');
		var currentLocale = _GCUtility.getLocale(urlLocale, null, cookieLocale);

        //SP ALM2853 10_28
        var url_string = window.location.href;
        var url = new URL(url_string);
        var locale = url.searchParams.get("c__locale");
        
        if(currentLocale != locale && locale != null){
            currentLocale = locale;
        }
        // SP changes ends

		helper.loadMenuItems(currentLocale, component, event, helper);
	},
    
	loadMenuItems: function (currentLocale, component, event, helper) {
		var action = component.get("c.getMainMenu");
		action.setParams({
			locale: currentLocale
		});
		action.setCallback(this, function (response) {
			var state = response.getState();
			if (state === "SUCCESS") {
                var response = response.getReturnValue();
				var data = JSON.parse(response);
                var currentPage = _GCUtility.getCurrentPage();
                /* MCF UI: princmr - removing as logo in cmp serves as new Home link */
				/*data.splice(0, 0, {
					Id:"home",
					Label:"GP_HomeLink",
					Page_Reference__c: "/",
					Sort_Order__c: 0,
					active:false,
					displayLabel:$A.get("$Label.c.GP_HomeLink"),
				});*/
               //console.log('menu data ----> ' , data);
				var menu = (data || []).sort(function (a, b) {
					return a.Sort_Order > b.Sort_Order;
				}).map(function (section) {
					var url = window.location.pathname;
                    //Added Shankar for 5698
                    var isTabactive = false;
                    if(url.substring(url.lastIndexOf('/'), url.length) ===section.Page_Reference){
                        section.active = true;
                       // isTabactive = true;
                    }else{
                        section.active = false;
                    }
                    if(section.Page_Reference =='/gc-oca-tab' && currentPage=='gc-online-credit-application' 
                       && url.substring(url.lastIndexOf('/'), url.length) ==='/gc-online-credit-application'){
                        section.active = true;
                        isTabactive = true;
                    }else{

                        section.active = false;
                    }
                    if(isTabactive === false){
                        if (url.substring(url.lastIndexOf('/'), url.length) === section.Page_Reference) {
                            section.active = true;
                        } else {
                            section.active = false;
                        }
                    }
                                                if(section.Page_Reference == "/gc-cva-accountsummary?show=GC_CVA_Account_Summary_Main" && currentPage == 'gc-cva-accountsummary'){
                                                section.active = true;
                                               } else {
                                                section.active = false;
                                               }
                    

					return section;
				})
                //console.log('menu', JSON.stringify(menu));
				component.set("v.customMenuItems", menu);
                
                // Getthe menu type for applying specific styles
                // for customer/prospective customer/internal we have only 3 items in main menu 
                // and we add gc-cc-custom-menu-customer class to differentiate from other menu types
                var menuType = '';

                if (menu && menu.length > 0 && menu[0].mainMenuItem.menuType) {
                    menuType = String(menu[0].mainMenuItem.menuType).trim();
                }
                component.set("v.menuType", menuType);
                var containerClass = 'gc-cc-custom-menu';

                if (menuType === 'Customer' || menuType === 'Prospective Customer' || menuType === 'Internal') {
                    containerClass += ' customer-menu';
                } else {
                    containerClass += ' cm';
                }

                component.set("v.menuContainerClass", containerClass);

			}
			else if (state === "INCOMPLETE") {
			}
			else if (state === "ERROR") {
				var errors = response.getError();
				if (errors) {
					if (errors[0] && errors[0].message) {
					}
				}
				else {
				}
			}
		});
		$A.enqueueAction(action);
	},

    getLabelValue : function(labelAPI){
        var labelVal = $A.get('$Label.c.'+labelAPI);
        return labelVal;
    },
    
    // MCF UI: princmr - this menu contains items shown in "More" dropdown
    loadSubMenuItems: function (currentLocale, component, event, helper) {
		var action = component.get("c.getSubMenu");
		action.setParams({
			locale: currentLocale
		});
		action.setCallback(this, function (response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var data = response.getReturnValue();
                
				var menu = (data || []).sort(function (a, b) {
					return a.Sort_Order__c > b.Sort_Order__c;

				}).map(function (section) {
					// Check For custom label matching label and use translated value if it exists.
					// See link above
					var labelReference = $A.getReference("$Label.c." + section.Label);
					component.set("v.tempLabelAttrSubMenu", labelReference);
					var displayLabel = component.get("v.tempLabelAttrSubMenu");
					section.displayLabel = displayLabel || section.displayLabel || section.Label;
                     
                    // MCF UI: princmr - get MenuType for "More" dropdown menu
                    /* below is not used currently
                    var menuRef = section.Menu_Type__c;
                    component.set("v.tempLabelMenuType", menuRef);
                    */
                						
					var url = window.location.pathname;
					if (url.substring(url.lastIndexOf('/'), url.length) === section.Page_Reference__c) {
						section.active = true;
					} else {
						section.active = false;

					}
                    
                    //console.log('iteration submenu section --> ', section);
                    // MCF UI: princmr - set complete page ref link since data-menu-item-link cannot be used
                    // Added the windlo.location by shankar to check if sanbox or production org.
                    if(window.location.href.split('/')[3] == 'mycatfinancial'){
                        
                         section.Page_Reference__c = '/mycatfinancial/s' + section.Page_Reference__c;
                    }else{
                       section.Page_Reference__c = '/s' + section.Page_Reference__c; 
                    }
                    //console.log( ' section.Page_Reference ',section);
                    // set data-menu-item-link 
                    section.dataMenuItemLink = section.Page_Reference__c;


					return section;
				})
				component.set("v.customSubMenuItems", menu);
                
			}
			else if (state === "INCOMPLETE") {
			}
			else if (state === "ERROR") {
				var errors = response.getError();
				if (errors) {
					if (errors[0] && errors[0].message) {
					}
				}
				else {
				}
			}
		});
        $A.enqueueAction(action);
    }
})