({
        doInit: function (component, event, helper) {
            //set contract columns
            component.set("v.processing", true);
            component.set("v.contractColumns", [
                { label: $A.get("$Label.c.cp_Contract"), fieldName: 'contractName', type: 'text', sortable: false },
                { label: $A.get("$Label.c.Assets"), fieldName: 'activeAssets', type: 'number', sortable: false },
                { label: $A.get("$Label.c.GC_Payment_Due_Date"), fieldName: 'paymentDueDate', type: 'date', sortable: false },
                { label: $A.get("$Label.c.GC_Commencement_Date"), fieldName: 'commencementDate', type: 'date', sortable: false },
                { label: $A.get("$Label.c.Contract_Balance"), fieldName: 'contractBalance', type: 'text', sortable: false },
                //{label: $A.get("$Label.c.State"), fieldName: 'state', type: 'string', sortable: false}
            ]);
            helper.getAccountList(component, event, helper); //Start added to show Account list for user story 9728 by Amol on 11-Nov 2021
            helper.getLocalemethod(component, event, helper);
            helper.getContractsemethod(component, event, helper);
            /* var getInitializationData = component.get("c.getInitializationData");
            getInitializationData.setCallback(this, function(response) {
                //var accId ='0017X00000nLSDUQA4' ;// component.get("v.accountSelectedId");
                
                getInitializationData.setParams({
                accId : '0017X00000nLSDUQA4'
            });
                //getInitializationData.setParams({ "accountId" : accId});
                component.set("v.processing", false);
                var state = response.getState();
                if (state === "SUCCESS") {
                    var result = response.getReturnValue();
                    if(result.isSuccess){
                        component.set("v.enrollList", result.enrollList);
                        component.set("v.denrollList", result.denrollList);
                    }
                    else{
                        helper.showError(result.message);
                    }
                }
            });
            $A.enqueueAction(getInitializationData);
            */
        },

        handleRowSelection: function (component, event, helper) {
            var tableIdentifier = event.getParam("tableIdentifier");
                
            component.set("v.isPastDue", event.getParam("boolValue"));

            if (tableIdentifier == 'notEnrolled') {
                component.set("v.selectedEnrollList", event.getParam("selectedRows"));
            }
            else if (tableIdentifier == 'enrolled') {
                component.set("v.selectedUpdateList", event.getParam("selectedRows"));
            }

        },
        enrollContracts: function (component, event, helper) {
            var selectedEnrollList = component.get("v.selectedEnrollList");
            var selectedUpdateList = component.get("v.selectedUpdateList");
            if (selectedEnrollList.length > 0 && selectedUpdateList.length > 0) {
                helper.showError($A.get("$Label.c.Cant_Select_frm_bth_tables"));
            }
            else if (selectedUpdateList.length > 0) {
                helper.showError($A.get("$Label.c.Plse_Slct_cntrct_frm_notEnrlld_to_Enrll_DrctPay"));
            }
            else if (selectedEnrollList.length == 0) {
                helper.showError($A.get("$Label.c.Plse_Slct_at_least_one_conctract"));
            }
            else {
                //redirect to direct debit page passing contract ids
                var contractIds = helper.getContractIds(selectedEnrollList);
                component.set("v.contractids",contractIds);
                const contractIdslist = selectedEnrollList[0].contract.Id;
                component.set("v.contractidslist",contractIdslist);
                // US 45516 Code Change Starts
                var caseSubject = 'Direct Debit Request';
                var caseDesc = 'Enroll for Direct Pay';
                var isCaseOpen =helper.findExistingCaseForContract(component, event, helper, contractIds,caseSubject,caseDesc)
                .then(function(results) {
                var isCaseOpen =results;
                if(isCaseOpen!= true){
                component.set("v.changebank",false);
               component.set("v.isModalOpen", true);}
                else{
                    helper.displayError($A.get("$Label.c.GC_AutoPay_Duplicate_SecondaryMessage"));
                }
                     })
                //45166 Code Change ends
                /*var urlEvent = $A.get("e.force:navigateToURL");
                urlEvent.setParams({
                    "url": "/gc-direct-debit?contrids=" + contractIds + '&contractid=' + contractIdslist
                });
                urlEvent.fire();*/
	           //component.set("v.changebank",false);
               //component.set("v.isModalOpen", true);
            }



        },
        changeBankInfo: function (component, event, helper) {
            var selectedEnrollList = component.get("v.selectedEnrollList");
            var selectedUpdateList = component.get("v.selectedUpdateList");
            if (selectedEnrollList.length > 0 && selectedUpdateList.length > 0) {
                helper.showError($A.get("$Label.c.Cant_Select_frm_bth_tables"));
            }
            else if (selectedEnrollList.length > 0) {
                helper.showError($A.get("$Label.c.Plse_Slct_cntrct_frm_Enrlld_tble_to_chnge_bankacct"));
            }
            else if (selectedUpdateList.length == 0) {
                helper.showError($A.get("$Label.c.Plse_Slct_at_least_one_conctract"));
            }
            else {
                //redirect to direct debit page passing contract ids
                /*var contractIds = helper.getContractIds(selectedUpdateList);

                var urlEvent = $A.get("e.force:navigateToURL");
                urlEvent.setParams({
                    "url": "/gc-direct-debit?changebank=true&contrids=" + contractIds
                });
                urlEvent.fire();*/
                var contractIds = helper.getContractIds(selectedUpdateList);
                component.set("v.contractids",contractIds);
                //24885 BFX Code Change Starts
                const contractIdslist = selectedUpdateList[0].contract.Id;
                component.set("v.contractidslist",contractIdslist);
                //24885 BFX Code Change ends
                //US 45516 Code Change Starts
                var caseSubject = 'Direct Debit Request';
                var caseDesc = 'Change Bank Account';
                var isCaseOpen =helper.findExistingCaseForContract(component, event, helper, contractIds,caseSubject,caseDesc)
                .then(function(results) {
                 var isCaseOpen =results;
                if(isCaseOpen!= true){
                component.set("v.changebank",true);
               component.set("v.isModalOpen", true);}
                else{
                    helper.displayError($A.get("$Label.c.GC_AutoPay_Duplicate_SecondaryMessage"));
                }
                     })
                //45166 Code Change ends
				//component.set("v.changebank",true);
                
               //component.set("v.isModalOpen", true);
            }

        },
        cancelDirectPay: function (component, event, helper) {
            var selectedEnrollList = component.get("v.selectedEnrollList");
            var selectedUpdateList = component.get("v.selectedUpdateList");
            var getPastDue = selectedUpdateList.find(x => x.pastDue > 0);

            if (selectedEnrollList.length > 0 && selectedUpdateList.length > 0) {
                helper.showError($A.get("$Label.c.Cant_Select_frm_bth_tables"));
            }
            else if (selectedEnrollList.length > 0) {
                helper.showError($A.get("$Label.c.Plse_Slct_cntrct_frm_Enrlld_tble_to_chnge_bankacct"));
            }
            else if (selectedUpdateList.length == 0) {
                helper.showError($A.get("$Label.c.Plse_Slct_at_least_one_conctract"));
            }
            else {
                //US 45516 Code Change Starts
                var caseSubject = 'Direct Debit Cancellation Request';
                var caseDesc = null;
                var contractIds = helper.getContractIds(selectedUpdateList);
                component.set("v.contractids",contractIds);
                var isCaseOpen =helper.findExistingCaseForContract(component, event, helper, contractIds,caseSubject,caseDesc)
                .then(function(results) {
                var isCaseOpen =results;
                if(isCaseOpen!= true){
                component.set("v.openAuthorizeDialog", true);}
                else{
                    helper.displayError($A.get("$Label.c.GC_AutoPay_Duplicate_SecondaryMessage"));
                }
                     })
                //45166 Code Change ends
            }

        },
        cancelCase: function (component, event, helper) {
            var autorized = component.get('v.authorize');
            if (autorized == false) {
                helper.showError($A.get("$Label.c.Plse_authorized_to_cncl_directpay"));
            }
            else {
                component.set("v.processing", true);

                //get selected contract ids
                var selectedUpdateList = component.get("v.selectedUpdateList");
                var contractIds = helper.getContractIds(selectedUpdateList);

                var createCancelCaseAction = component.get("c.createCancelCase");
                createCancelCaseAction.setParams({ "contractIds": contractIds });

                createCancelCaseAction.setCallback(this, function (response) {
                    component.set("v.processing", false);
                    var state = response.getState();
                    if (state === "SUCCESS") {
                        var result = response.getReturnValue();
                        if (result.isSuccess) {
                            //show success dialog 
                            component.set("v.openAuthorizeDialog", false);
                            component.set("v.openSuccessDialog", true);
                        }
                        else {
                            helper.showError(result.message);
                        }
                    }
                });
                $A.enqueueAction(createCancelCaseAction);
            }
        },
        redirectToContactUs: function (component, event, helper) {
            var urlEvent = $A.get("e.force:navigateToURL");
            urlEvent.setParams({
                "url": "/contactsupport"
            });
            urlEvent.fire();
        },
        cloaseDialog: function (component, event, helper) {
            component.set("v.openAuthorizeDialog", false);
        },
        reloadPage: function (component, event, helper) {
            var urlEvent = $A.get("e.force:navigateToURL");
            urlEvent.setParams({
               // "url": "/gc-enroll-direct-debit"
               // Redirected to new Manage Autopay page US 29459
                "url": "/gc-manage-auto-pay"
            });
            urlEvent.fire();
        },
        onChange: function (component, event, helper) {
            // Get account user selected
            var selection = component.find('accountsId').get('v.value');
            //Start added sum of all Balance Remaining fields for all contracts linked to the account for Account Balance By Amol,Amit Sep 13 US 9325
            var accId = selection;
            // Get list of accounts
            var acctList = component.get('v.accounts');
            helper.getInitializationDataList(component, event, helper, accId);// to get updated table data
        },
            closeModel: function (component, event, helper) {
				component.set('v.isModalOpen', false);
            },
		handleComponentEvent : function(component, event, helper) {
            var accountname = event.getParam("accountname");
            component.set('v.accountnameval',accountname);
			let contractidsvalue = component.get('v.contractids');
			var contractsnameval = contractidsvalue.split(",").join("<br />");
			component.set('v.contractsnameval',contractsnameval);
            component.set('v.isModalOpen', false);
			component.set('v.dialogOpen', true);
    	},
		closeSuccess: function (component, event, helper) {
            var urlEvent = $A.get("e.force:navigateToURL");
            urlEvent.setParams({
                "url": '/gc-manage-auto-pay'
            });
            urlEvent.fire();
        },
    })