/**
 * @author  dbacher, salesforce.com
 * @date    6/28/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 6/28/18     dbacher          Initial Creation (US321)
 */
({
	// TODO: add breadcrumb custom labels here -- will not work otherwise
	/* hints to ensure labels are preloaded
	 * https://developer.salesforce.com/docs/atlas.en-us.lightning.meta/lightning/labels_dynamic.htm
	 * $Label.c.GP_HomeLink
	 * $Label.c.GP_Account_Summary
	 * $Label.c.GP_HelpLink
	 * $Label.c.GP_Reports
	 * $Label.c.GP_Forms
	 * $Label.c.GP_Preferences
	 * $Label.c.GP_Contact_Us_Lease_Loan_Contracts
	 * $Label.c.GP_ContactUS
	 * $Label.c.GP_GlobalContact
	 * $Label.c.GP_Account_Verification_Lease_Loan
	 * $Label.c.GP_Privacy_Policy
	 * $Label.c.GP_TaxInformation
	 * $Label.c.GP_User_Account_Lookup
	 * $Label.c.Gc_cva_breadcrumb
	 * $Label.c.GC_CVA_Fulfilments
	 * $Label.c.GC_CVA_Account_Summary_Main
	 * $Label.c.GC_CVA_MachineInformation
	 * $Label.c.GC_CVA_ManageContacts
	 * $Label.c.GC_CVA_Summary
	 * $Label.c.Gc_cva_breadcrumb
	 *
	 * $Label.c.GP_Contracts
	 * $Label.c.GP_Contract_Summary
	 * $Label.c.GP_Open_Item_Details
	 * $Label.c.GP_Buyout
	 * $Label.c.GP_Amortization
	 * $Label.c.GP_Payment_History
	 * $Label.c.GP_Make_a_Payment
	 * $Label.c.GP_Invoices
	 * $Label.c.GP_Invoice_Details
	 *
	 * $Label.c.GP_Settings_and_Preferences
	 * $Label.c.GP_Change_Address
	 * $Label.c.GP_Invoice_Delivery_Options
	 * $Label.c.GP_Account_Maintenance
	 * $Label.c.GP_Error
	 * $Label.c.Enroll_Manage_DirectPay
	 *
	 * $Label.c.GC_CreditApplications
	 * $Label.c.GC_NewCreditApplication
	 * $Label.c.GC_AdditionalOwners
	 * $Label.c.Add_New_Bank_Account
	 * $Label.c.CP_WU_Manage_Bank_Info
	 *
	 * $Label.c.MQA_CreateQuote
	 * $Label.c.MQA_ExistingAccounts
	 * $Label.c.MQA_ExistingQuotes
	 * $Label.c.MQA_QuoteApp
	 * $Label.c.MQA_Quotes
	 * 
	 * $Label.c.CPC_Submit_New_Order
	 * $Label.c.gc_CPC_Program_Summary
	 * $Label.c.CPC_View_Programs
	 * 
	 * //for GC_CA Labels used in Bread scrumb
	 * 	$Label.c.GC_CA_AddNewBankAccount
	 *  $Label.c.GC_CA_Authorizations
	 *  $Label.c.GC_CA_CCASummary
	 *  $Label.c.GC_CatCard_TaxInformation
	 *  $Label.c.GC_CA_Edit_Bank_Account
	 *  $Label.c.GC_CA_MakePayment
	 *  $Label.c.GC_CA_ManageBankAccount
	 *  $Label.c.GC_CA_PaymentHistory
	 *  $Label.c.GC_CA_Transactions
	 *  $Label.c.GC_CA_CatCard
	 *  $Label.c.GC_CA_Contracts 
	 *  $Label.c.GC_CA_Invoice
	 *  $Label.c.GC_CA_StatementsBill
	 *  $Label.c.GC_CA_ManagePaymentMandates
	 * 
	 *  $Label.c.GC_CVA_Open_Service_Intervals_Tile
	 *  $Label.c.GC_CVA_Customer_Value_Agreements
	 *  $Label.c.GC_CVA_Create_Quote_Tile
	 *  $Label.c.GC_CVA_Quote_Tile
	 * 	$Label.c.GC_CVA_Existing_Quote_Tile
	 *  $Label.c.GC_CVA_Manage_Contracts_Tile
	 *  $Label.c.GC_CVA_CVA_Contract_Details
	 *  $Label.c.GC_CVA_View_Quote_Tile
	 *  $Label.c.GC_CVA_Reports
	 * 	 
	 * //for GC_RR Labels used in Bread scrumb
	 *  $Label.c.GC_RR_RewardsDetail
	 *  $Label.c.GC_RR_RewardsSummary
	 * 
	 *  $Label.c.GC_PhysicalDamageInsurance
	 * 
	 *  $Label.c.GC_CP_CatCredits
	 *  $Label.c.GC_CP_CatCreditsDetails
	 */

	doInit: function (component, event, helper) {       
 		// get the current page
		var currentPage = _GCUtility.getCurrentPage();
		component.set("v.page", currentPage);

		// get current path and retrieve the path parts around the current page
		// we want this when reconstructing the url to navigate to
		var path = _GCUtility.getURLPathName();
		var remainingPath = null;
		var beginningPath = null;
		var pathParts = path.split(currentPage);

		//if there is a current page (home will be null), get the beginning and remainder path parts
		if(currentPage && pathParts.length > 0){
			remainingPath = pathParts[pathParts.length - 1];
			beginningPath = pathParts[0];
		}
		else{
			beginningPath = path;
		}

		// get the current url parameters
		var currentURLParams = _GCUtility.getURLParams();
		component.set("v.urlParams", currentURLParams);
        //SP USerstory8489
  		if(currentPage == 'mqa-create-quote' &&  currentURLParams == 'template=create' ){
            currentPage = 'mqa-create-template';
        }
        // SP Changes end. USerstory8489
		// define getBreadcrumbs controller action
		var action = component.get("c.getBreadcrumbs");
		action.setParams({
			currentPage: currentPage
		});

		action.setCallback(this, function (response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var response = response.getReturnValue();
				var breadcrumbs = [];
				var tempLabels = [];

				for( var i = 0; i < response.length; i++){
                    
					var obj = response[i];

					// get the label value
					// https://developer.salesforce.com/docs/atlas.en-us.lightning.meta/lightning/labels_dynamic.htm
					var labelReference = $A.getReference("$Label.c." + obj.displayLabel);
					component.set("v.tempLabelAttr", labelReference);
					//var labelCheck = $A.get("$Label.c.GC_CA_CatCard");
                    
					var displayLabel = component.get("v.tempLabelAttr");
                    
					obj.displayLabel = displayLabel;
					// construct the navigate url, the last breadcrumb will not have a link
					if( i < response.length - 1) {
						obj.navigateTo = beginningPath
							+ obj.pageName
							+ (obj.includeURLParams && remainingPath ? remainingPath : '')
							+ (obj.includeURLParams && currentURLParams ? '?' + currentURLParams : '');
					}
					else{
						obj.navigateTo = "";
					}

					// add the breadcrumb to the list
					breadcrumbs.push(obj);
				}
                
				// set the component variables
				component.set("v.tempLabels", tempLabels);
				component.set("v.breadcrumbs", breadcrumbs);
			}
			else {
				
			}
		});
		$A.enqueueAction(action);
        
	},
    
    applyPageStyling: function (component, event ,helper) { 
        
        // MCF UI: princmr - get breadcrumb link that was clicked
        var name = event.getSource().get('v.name');
        
         		let activeDivs = document.querySelectorAll("li.active .active");
            	let activeLiDivs = document.querySelectorAll("li.active");
                let activeClass = document.querySelectorAll(".active");
    			
                // Removing active links from top navigation
                if (activeDivs.length > 0){ 
                    activeDivs[0].classList.remove("active");
                }
                
                if (activeLiDivs.length > 0){ 
                    activeLiDivs[0].classList.remove("active");
                }
                
                if (activeClass.length > 0){ 
                    activeClass[0].classList.remove("active");
                }
        
        switch (name) {
            // Home page
            case '':   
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
            case 'gc-oca-tab':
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
            default:
                break;
        } 
    }   
    
})