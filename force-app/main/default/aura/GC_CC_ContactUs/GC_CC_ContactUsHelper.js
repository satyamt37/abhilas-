/**
 * @author  dbacher, salesforce.com
 * @date    8/8/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 8/8/18     dbacher
 */
({
	initChatButton: function (component, event, helper) {
		function liveAgentStart(){
			//timeout to initiate liveAgent
			window.setTimeout(
				$A.getCallback(function() {
					if (component.isValid()) {
						var data = {};
						data.LA_chatServerURL =component.get("v.endpointUrl");
						data.LA_deploymentId =component.get("v.deploymentId");
						data.organizationId =component.get("v.organizationId");
						data.chatButtonId =component.get("v.chatButtonId");
						data.userSessionData =component.get("v.userSessionData");
						if (component.get("v.contact") != null){
							data.contactId =component.get("v.contact").Id;
							data.contactName =component.get("v.contact").Name;
						}
						function initLiveAgent (data){
							var self = this;
							self.data = data;

							if ((typeof liveagent == "object") && (document.getElementById('btONline') != null )){
								clearInterval(interV);
								liveagent.setChatWindowHeight(750);
								liveagent.setChatWindowWidth(480);
								helper.bindLiveAgent(component,data);
							}
							else{
							}
						}
						//setInterval to initiate liveAgent when liveagent object is available
						var interV = setInterval(initLiveAgent,500,data);
					}
					else{
					}
				}), 100
			);
		}

		var isValid = helper.validateComponent(component);
		component.set("v.isValidInput", isValid);
		if ( isValid){
			if ( component.get("v.userSessionData") == true){
				//retrieve logged user Contact Details
				var action = component.get("c.getContact");
				action.setCallback(this, function(a) {
					component.set("v.contact", a.getReturnValue());
					liveAgentStart();
				});
				$A.enqueueAction(action);
			}
			else {
				liveAgentStart();
			}

			var chatBtn = component.get("v.chatButtonId")+'';
			//adding liveAgent buttons wo global array
			if (!window._laq) { window._laq = []; }
			window._laq.push(function(){
				liveagent.showWhenOnline(
					(function (chatBtn) {
						return chatBtn;
					})(chatBtn)
					, document.getElementById('btONline'));
				liveagent.showWhenOffline(
					(function (chatBtn) {
						return chatBtn;
					})(chatBtn)
					, document.getElementById('btOFFline'));
			});
		}
	},

	validateComponent: function (component) {
		var valid = true;

		if (component.isValid()) {
			valid = (component.get("v.chatButtonId") != undefined && component.get("v.chatButtonId") != '')
				&& (component.get("v.endpointUrl") != undefined && component.get("v.endpointUrl") != '')
				&& (component.get("v.deploymentId") != undefined && component.get("v.deploymentId") != '')
				&& (component.get("v.deploymentUrl") != undefined && component.get("v.deploymentUrl") != '')
				&& (component.get("v.organizationId") != undefined && component.get("v.organizationId") != '');
		}
		return valid;
	},

	bindLiveAgent: function (component, data) {
		//custom handler for online/offline update
		function updateLiveAgentButton(component) {

			if (component.isValid()) {
				var onlineBtn = document.getElementById('btONline');//component.find("btONline");
				var offlineBtn = document.getElementById('btOFFline');//component.find("btOFFline");
				if ((typeof onlineBtn != "undefined") &&
					(typeof offlineBtn != "undefined")) {
					if (component.get("v.isLiveAgentOnline") == true) {
						$A.util.removeClass(onlineBtn, "toggle");
                        
						$A.util.addClass(offlineBtn, "toggle");
                        
					}
					else {
						$A.util.removeClass(offlineBtn, "toggle");
                        
						$A.util.addClass(onlineBtn, "toggle");
					}
				}
			}
		}
		component.set("v.isLiveAgentOnline", false);
		var chatBtn = data.chatButtonId;
		liveagent.addButtonEventHandler(chatBtn, function (e) {
			if (e == liveagent.BUTTON_EVENT.BUTTON_AVAILABLE) {
				component.set("v.isLiveAgentOnline", true);
			}
			else if (e == liveagent.BUTTON_EVENT.BUTTON_UNAVAILABLE) {
				component.set("v.isLiveAgentOnline", false);
			}

			if (component.get("v.previousIsLiveAgentOnline") == true) {
				component.set("v.previousIsLiveAgentOnline", false);
			}
			else {
				component.set("v.previousIsLiveAgentOnline", component.get("v.isLiveAgentOnline"));
			}

			updateLiveAgentButton(component);
		});

		if (data.userSessionData && typeof data.contactId != undefined) {
			var contactId = data.contactId;
			if (contactId != undefined) {
				liveagent.addCustomDetail('Contact Id', contactId, false);
				// An auto query that searches contacts whose id exactly matches based on
				//the community user's contact. The guid for the contact will be hidden from the agent.
				// The contact will be automatically associated to the chat and opened in the Console for the agent
				liveagent.findOrCreate('Contact').map('Id', 'Contact Id', true, true, false).saveToTranscript('ContactId').showOnCreate();
				//set the visitor's name to the value of the contact's first and last name
				liveagent.setName(data.contactName);
			}
		}
		liveagent.init(data.LA_chatServerURL, data.LA_deploymentId, data.organizationId);
	}
})