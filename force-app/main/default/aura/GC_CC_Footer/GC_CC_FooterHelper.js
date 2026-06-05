({
    checkConsoleLog : function(component, event, helper) {
        var action = component.get("c.checkConsoleLogStatus");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                if (response.getReturnValue() == true) {
                    // Change console.log to no-op
                    //console.log('[SB] disabling console log');
                    //console.log = function () {};
                    //console.log('[SB] this should not print');
                }
            }
        });
        $A.enqueueAction(action);
    },

    loadFooterData : function(component, event, helper) {
        var urlLocale = helper.getURLParamValue('language');
        var browserLanguage = helper.getBrowserLanguageLocale();
        var cookieLocale = helper.getCookie('localeCookie');
        var currentLocale = helper.getLocale(urlLocale, browserLanguage, cookieLocale);
        
        var currentCountry = helper.getCountry(currentLocale);
        component.set('v.country',currentCountry);
        //console.log('current country is',currentCountry);
        var action = component.get('c.getFooterInfo');
        action.setParams({  pageLocale : currentLocale });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
               //console.log('########'+response.getReturnValue().cookieStatementLink);
               component.set('v.country', response.getReturnValue().country);
               component.set('v.portalCountry', response.getReturnValue().portalCountry); //ALM 3341 - Keith Baker 01/22 Release - Check for Portal Country for WeChat Icon
               component.set('v.privacyStatementLink', response.getReturnValue().privacyStatementLink);
               component.set('v.dataPrivacyURL', response.getReturnValue().dataPrivacyURL);
               component.set('v.cookieStatementLink', response.getReturnValue().cookieStatementLink);
               component.set('v.isGuestUser', response.getReturnValue().isGuestUser);
               component.set('v.isSandbox',response.getReturnValue().isSandbox);
               //console.log(response.getReturnValue().isGuestUser);
               //console.log(document.cookie);
               //console.log(response.getReturnValue().showCookieBanner);
               
               document.dispatchEvent(new CustomEvent
                                        ("updateGAdataLayer", 
                                          { "detail" : 
                                            { event: "b2cloaded", 
                                              affiliationOrgCode: response.getReturnValue().affiliationOrgCode, 
                                              affiliationOrgName: response.getReturnValue().affiliationOrgName,
                                              affCode: response.getReturnValue().affCode,
                                              affClass: response.getReturnValue().affCode,
                                              catRecId: response.getReturnValue().fedId,
                                              HEM: response.getReturnValue().HEM,
                                              loginId: response.getReturnValue().loginId,
                                              contactId: response.getReturnValue().contactId,
                                            },
                                            bubbles: true, 
                                            composed: true
                                          }
                                        )
                                      );
               //document.cookie = "CF_SFCID=" + response.getReturnValue().contactId + "; path=/; Secure; max-age=31536000; SameSite=None";
               var bannerCookie = _GCUtility.getCookie('cookie-consent-status');
               //console.log(bannerCookie);
               if(response.getReturnValue().isGuestUser == false && response.getReturnValue().isMobile == false)
               {
                  console.log('entered first if');
                  
                  if(bannerCookie != null)
                  {
                     //console.log(bannerCookie);
                     //console.log('entered 1');
                     component.set('v.showCookieBanner',response.getReturnValue().showCookieBanner);
                  }
                  else
                  {
                     //console.log('entered 2');
                     component.set('v.showCookieBanner',true);
                  }
                }
                else
                {
                    component.set('v.showCookieBanner',false); 
                }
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
    },
    getMarketingPreferences: function(component, event, helper){
        var action = component.get("c.getMarketingPreferencesLink");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                    component.set("v.marketingPreferenceLink", response.getReturnValue());
            }
        });
        $A.enqueueAction(action);
    },
    getCountrySettings : function(component, event, helper) {
        var action = component.get('c.getCountrySettings'); 
        action.setCallback(this, function(response){
            var state = response.getState(); // get the response state
            if(state == 'SUCCESS') {
                var results = response.getReturnValue();
                if(results !=null && results !== undefined && results !=''){
                  component.set("v.managePersonalInfo", response.getReturnValue().GC_Do_Not_Share_Personal_Info_Footer__c);
                  component.set("v.feedbackCountry", response.getReturnValue().GC_Give_Feedback_Footer__c);
                } }
        });
        $A.enqueueAction(action);
    },
    getManagePersonalInformation: function(component, event, helper){
        var action = component.get("c.getManagePersonalInformationLink");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                    var results = response.getReturnValue();
                    component.set("v.managePersonalInfoLink", response.getReturnValue());
            }
        });
        $A.enqueueAction(action);
    },
    getPrivacyLink: function(component, event, helper){
        var action = component.get("c.getPrivacyLink");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                    var results = response.getReturnValue();
                    component.set("v.privacyLink", response.getReturnValue());
            }
        });
        $A.enqueueAction(action);
    },
    getGiveFeedbackLink: function(component, event, helper){
        var action = component.get("c.getFeedbackLink");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                    var results = response.getReturnValue();
                     if(results != null && results != undefined){
                     component.set("v.feedbackWrapper", response.getReturnValue());   
                     }}
        });
        $A.enqueueAction(action);
    },
    // Need to copy functions from GC_Utility.js because of timing of events.
    getBrowserLanguageLocale: function() {
        return navigator.language;
    },
    getURLParamValue: function(paramName){
        var paramValue = null;
        var pageURL = decodeURIComponent(window.location.search.substring(1));
        
        var queryParameterPairs = pageURL.split('&');
        //var queryParameterPairs = pageURL.split('?');
        var queryParameterPair;
        var i;
        
        if(queryParameterPairs.length){
            for (i = 0; i < queryParameterPairs.length; i++) {
                queryParameterPair = queryParameterPairs[i].split('=');
                if (queryParameterPair[0] === paramName) {
                    paramValue = queryParameterPair[1] === undefined ? null : queryParameterPair[1];
                    break;
                }
            }
        }
        //console.log('!!!!URL PARAM ',paramValue)
        return paramValue;
    },
    getCookie: function (name) {
        var nameEQ = name + "=";
        var ca = document.cookie.split(';');
        for(var i=0;i < ca.length;i++) {
            var c = ca[i];
            while (c.charAt(0)==' ') c = c.substring(1,c.length);
            if (c.indexOf(nameEQ) == 0) return c.substring(nameEQ.length,c.length);
        }
        return null;
    },
    getLocale: function(urlLocale, browserLocale, cookieLocale){
        var locale = null;
        if(urlLocale){
            locale = urlLocale.replace('-', '_');
        }
        else if(cookieLocale){
            locale = cookieLocale.replace('-', '_');
        }
            else if(browserLocale){
                locale = browserLocale.replace('-', '_');
            }
        
        if (!locale.includes('_')){
            locale = locale + '_' + locale.toUpperCase();
        }
        
        return locale;
    },
    getCountry: function(locale){
        var countryCode = '';
        if (locale.includes('_')) {
            var locale1 = locale.split('_');
            countryCode = locale1[1].toUpperCase();
        }
        else {
            countryCode = locale.toUpperCase();
        }
        return countryCode;
    },
    
    checkCookieStatus : function(component, event, helper){
        var action = component.get("c.checkCookieConsent");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                if(response.getReturnValue() == true )
                {
                    component.set("v.showCookieBanner", true);
                }
                else
                {
                    component.set("v.showCookieBanner",false)
                }
            }
        });
        $A.enqueueAction(action);
    },
    startWebchat: function(component, event, helper,webchatData){
      console.log('inside start webchat');
      function hasChildNode(parentNode, childNode) {
      if (parentNode === childNode) {
         return true;
      }
   
      if (!parentNode.childNodes || !parentNode.childNodes.length) {
         return false;
      }
   
      for (const child of parentNode.childNodes) {
         if (hasChildNode(child, childNode)) {
            return true;
         }
      }
   
      return false;
   }
   
   function getAfterHours() {
      return fetch(webchatData.metaConfig.GC_TW_AfterHoursURL).then((data) =>{
         return data.json().then(obj => {
            return JSON.stringify(obj);
         });
      })
   }
   
   function getAgentAvailability(queue) {
      return fetch(webchatData.metaConfig.GC_TW_AgentsAvailabilityURL + queue).then((data) =>{
         return data.json().then(obj => {
            return JSON.stringify(obj);
         });
      })
   }
   
   // globally scoped
   let hoursChecked = false;
   let agentsChecked = false;
   let twilioConfig;
   
   const listenersAdded = {
      queueFieldClick: false,
   }
   
   const formFields = [];
   
   const originalName = webchatData.metaConfig.friendlyName;
   
   const queueFieldConfig = {clicked: 0};
   const questionFieldConfig = {clicked: 0};
   const nameFieldConfig = {clicked: 0};
   const startButton = document.getElementsByClassName('css-10ve73h')[0];
   const imageUrl = $A.get("$Resource.GC_TW_Twilio_Webchat") + "/assets/images/catfin.png";
   const userSlashImageUrl = $A.get("$Resource.GC_TW_Twilio_Webchat") + "/assets/icons/users-slash.svg";
   const commentSlashImageUrl = $A.get("$Resource.GC_TW_Twilio_Webchat") + "/assets/icons/comment-slash.svg";
   console.log('after const declaration');

   const now = new Date();
   const randomNumber = Math.floor(Math.random()*100000).toString();
   const uniqueName = 'web_chat_' + webchatData.userInfo.Name + '_' + now.toISOString() + '_' + randomNumber;
   const baseURL = webchatData.metaConfig.GC_TW_BaseURL;

   //window.addEventListener("load", () => {
      console.log('web chat data in listener ', webchatData);
       const appConfig = {
         deploymentKey: webchatData.metaConfig.GC_TW_Deployment_Key,
         appStatus: "closed",
         theme: {
            isLight: true
         },
         disablePreEngagementForm: false,
         context: {
            customerNameMCF: webchatData.userInfo.Name,
            customerCountry: webchatData.userCountry,
            customerLanguage: webchatData.userInfo.Portal_Language__c,
            customerEmail: webchatData.userInfo.Email,
            customerAccountID: webchatData.userInfo.Contact.AccountId,
            customerContactID: webchatData.userInfo.ContactId,
            uniqueName: uniqueName
         },
         preEngagementConfig: {
            title: webchatData.metaConfig.GC_TW_PreEngagementHeaderTitle,
            description: webchatData.metaConfig.GC_TW_PreEngagement_FormTitle,
            submitLabel: webchatData.metaConfig.GC_TW_PreEngagement_FormSubmit,
            fields: [
               {
                  label: webchatData.metaConfig.GC_TW_PreEngagement_Name_Text,
                  type: "InputItem",
                  attributes: {
                     name: "friendlyName",
                     type: "text",
                     placeholder: webchatData.metaConfig.GC_TW_PreEngagement_Name_Place_Holder,
                     required: true,
                     pattern: "^[a-zA-Z]+(([',. -][a-zA-Z ])?[a-zA-Z]*)*$",
                     readOnly: false,
                     value: webchatData.userInfo.Name
                  }
               },
               {
                  label: webchatData.metaConfig.GC_TW_PreEngagement_DepartmentTitle,
                  type: "SelectItem",
                  attributes: {
                     name: "InquiryType",
                     required: true,
                     readOnly: false
                  },
                  options: [
                     {
                        value: "",
                        label: webchatData.metaConfig.GC_TW_PreEngagement_DepartmentDDSelect,
                        selected: true
                     },
                     {
                        value: "catcard",
                        label: webchatData.metaConfig.GC_TW_PreEngagement_DepartmentDDCatCard,
                        selected: false
                     },
                     {
                        value: "loanlease",
                        label: webchatData.metaConfig.GC_TW_PreEngagement_DepartmentDDLoanLease,
                        selected: false
                     }
               ]
               },
               {
                  label: webchatData.metaConfig.GC_TW_PreEngagement_ProblemStatementText,
                  type: "TextareaItem",
                  attributes: {
                     name: "query",
                     type: "text",
                     placeholder: webchatData.metaConfig.GC_TW_PreEngagement_ProblemStatementPlaceholder,
                     required: true
                  }
               },
                  ]
         }
       }
      
       twilioConfig = appConfig;
       Twilio.initWebchat(appConfig);
       console.log('before change button');
       changeButton()
     //})


   function changeButton(e) {
      const expandWidth='150px'
      const collapseWidth='50px';
      const entryPointButtonContainer = document.getElementsByClassName('css-wonh0e')[0];
      entryPointButtonContainer.style.width = expandWidth
      const entryPointButton = document.getElementsByClassName('css-nbntra')[0];
      console.log('in change button');
      if (entryPointButton) {
          if (
              !e ||
              (e && e.target && e.target.parentNode && e.target.parentNode.className === 'css-d32nvv') ||
              (e && e.target && e.target.parentNode && e.target.parentNode.className === 'css-wonh0e') ||
              (e && e.target && e.target.parentNode && e.target.parentNode.parentNode && e.target.parentNode.parentNode.className === 'css-d32nvv')
          ) {
            entryPointButton.className = 'css-10ve73h';
            entryPointButton.style.width = expandWidth;
            hoursChecked = false;
            agentsChecked = false;
         }
      } else {
         const makeButtonSmall = document.getElementsByClassName('css-10ve73h')[0];
         makeButtonSmall.style.width = collapseWidth;
         makeButtonSmall.className = 'css-nbntra';
         makeButtonSmall.style.backgroundColor = 'rgb(255, 204, 0)';
         makeButtonSmall.style.color = 'black';
         makeButtonSmall.style.boxShadow = 'rgba(0, 0, 0, 0.5) 0px 2px 4px 0px';
      }
      const entryPointButtonInner = document.getElementsByClassName('css-zhc3mm')[0];
   
      if (entryPointButtonInner) {
         entryPointButtonContainer.style.width = expandWidth;
         const icon = entryPointButtonInner.getElementsByTagName('svg')[0];
         icon.style.width = '40%';
         icon.style.height = '70%';
         const needHelp = document.createElement('span');
         needHelp.className = 'new-inner-button';
         needHelp.innerHTML = webchatData.metaConfig.GC_TW_EntryPointTagline;
         needHelp.style.fontFamily = 'arial, helvetica, sans-serif';
         needHelp.style.fontSize = '14px';
         needHelp.style.width = '50%';
         needHelp.style.marginTop = '5px';
         needHelp.style.marginBottom = '10px';
         entryPointButtonInner.prepend(needHelp);
         entryPointButtonInner.style.width = expandWidth;
         entryPointButtonInner.style.fontSize = 'smaller';
      }
      removeFile();
   }
   function removeFile(){
      const targetNodes = document.getElementsByClassName("css-2punnj");
      if (targetNodes.length>0){
         const config = { attributes: true, childList: true, subtree: true };
 
         const callback = (mutationList, observer) => {
            for (const mutation of mutationList) {
               if (mutation.type === "childList") {
                  const addFileButtons = document.getElementsByClassName('css-nswdrr');
                  if (addFileButtons.length === 2) {
                     const addFileButton = addFileButtons[0];
                     addFileButton.remove();
                     //observer.disconnect();
                  }
               }
            }
         };
 
         // Create an observer instance linked to the callback function
         const observer = new MutationObserver(callback);
         console.log('obeserver.', observer);
         // Start observing the target node for configured mutations
         observer.observe(targetNodes[0], config);
      }
         
   }
   window.addEventListener("mousemove", (e) => {
      const chatAwayMessage = document.getElementsByClassName('css-utb4oj');
      if(chatAwayMessage.length>0){
         console.log('in changing text');
         chatAwayMessage[0].innerHTML = webchatData.metaConfig.GC_TW_MessageCanvasTrayContentText;
      }
   
   });
      
   window.addEventListener("mouseover", (e) => {
      const chatAwayMessage = document.getElementsByClassName('css-utb4oj');
      if(chatAwayMessage.length>0){
         chatAwayMessage[0].innerHTML = webchatData.metaConfig.GC_TW_MessageCanvasTrayContentText;
      }
      
   });
   window.addEventListener('beforeunload', (event) => {
      fetch(baseURL+'chat/conversations-end-chat?uniqueName=' + uniqueName );
   });
   /*window.addEventListener("click", (e) => {
      fetch ('https://tcom-twilio-service-9295-dev.twil.io/chat/conversations-end-chat?uniqueName=' + uniqueName);
   })*/
   
   window.addEventListener("click", (e) => {

      const chatAwayMessage = document.getElementsByClassName('css-utb4oj');
      if(chatAwayMessage.length>0){
         chatAwayMessage[0].innerHTML = webchatData.metaConfig.GC_TW_MessageCanvasTrayContentText;
      }
      
 
      // increment click counters for "required" tag
      if (queueFieldConfig.clicked) {
         queueFieldConfig.clicked++;
      }
   
      if (questionFieldConfig.clicked) {
         questionFieldConfig.clicked++;
      }
   
      if (nameFieldConfig.clicked) {
         nameFieldConfig.clicked++;
      }
   
      // customize button
      const newButtonText = document.getElementsByClassName('new-inner-button');
      if (!newButtonText.length) {
         changeButton(e);
      }
      if (document.getElementsByClassName('css-vjwxj7').length) {
         const startChatButton = document.getElementsByClassName('css-vjwxj7')[0];
         startChatButton.style.backgroundColor = 'rgb(255, 204, 0)';
         startChatButton.style.color = 'black';
         startChatButton.style.marginLeft = '14px';
      }
      if (document.getElementsByClassName('css-slcqjs').length) {
         Array.from(document.getElementsByClassName('css-slcqjs')).forEach(element => {
            element.style.marginLeft = '14px';
         })
      }
   
      // office hours check
      const preEngagementForms = document.getElementsByClassName('css-8w9ial');
      if (preEngagementForms.length && !hoursChecked) {
         //header
         const loadingHeader = document.createElement('div');
         loadingHeader.innerHTML = `
            <img class="css-5qycqm" src="${imageUrl}"/>
            <div class="twilio-header">${webchatData.metaConfig.GC_TW_PreEngagementHeaderTitle}</>
         `;
         loadingHeader.className = 'css-11qrk9w';
         const reclaimForm = preEngagementForms[0];
         reclaimForm.style.display = 'none';
         const formHolder = document.getElementsByClassName('css-2punnj')[0];
         const loading = document.createElement('div');
         loading.innerHTML = webchatData.metaConfig.GC_TW_LoadingMessage;
         loading.className ='chat-loading-message';
         if (!document.getElementsByClassName('chat-loading-message').length) {
             formHolder.prepend(loading);
             loading.prepend(loadingHeader);
         }
         const newHeader = document.getElementsByClassName('css-sunllh')[0]; // css-sunllh
         const exitButtons = document.getElementsByClassName('css-16zcszj'); 
         if (newHeader && exitButtons.length == 0) {
            newHeader.innerHTML = '<div></div>';
            newHeader.style.color = 'white';
            newHeader.style.padding = '0';
         }
         getAfterHours().then((data) => {
            hoursChecked = true;
            const parsedData = JSON.parse(data);
            if (parsedData.closed) {
                const canvas = document.getElementsByClassName('css-2punnj')[0];
                canvas.innerHTML = officeClosed();
            } else {
               const loading = document.getElementsByClassName('chat-loading-message')[0];
               if (loading) {
                  loading.remove();
               }
               const reclaimForm = preEngagementForms[0];
               if (reclaimForm) {
                   reclaimForm.style.display = 'block';
               }
               customizePreEngagementForm();
               const requiredWarnings = document.getElementsByClassName('field-required');
               if (requiredWarnings.length) {
                  Array.from(requiredWarnings).forEach((warning) => {
                     warning.remove();
                  })
               }
               const selectElements = document.getElementsByClassName('css-yf6s6l')[0];
               if (selectElements && selectElements.length) {
                  selectElements.style.border = 'none';
               }
               const questionTextBoxes= document.getElementsByClassName('css-b22qn9');
               if (questionTextBoxes.length) {
                  questionTextBoxes[0].style.border = 'none';
               }
               // reset listeners and trackers
               queueFieldConfig.clicked = 0;
               questionFieldConfig.clicked = 0;
            }
          });
      }
      // show customized form after hours check
      if (hoursChecked) {
       customizePreEngagementForm();
      }
  })// end onClick window listener
   
  function customizePreEngagementForm() {
      //add header
      const line_1 = document.getElementsByClassName('css-11qrk9w')[0];
      if (line_1) {
          line_1.innerHTML = `
            <img class="css-5qycqm" src="${imageUrl}" />
            <div class="twilio-header">${webchatData.metaConfig.GC_TW_PreEngagementHeaderTitle}</>
         `;
      }
     
      const newHeader = document.getElementsByClassName('css-sunllh')[0]; // css-sunllh
      const exitButtons = document.getElementsByClassName('css-16zcszj'); 
      if (newHeader && exitButtons.length == 0) {
         newHeader.innerHTML = '<div></div>';
         newHeader.style.color = 'white';
         newHeader.style.padding = '0';
      }
   
      const messageCanvas = document.getElementsByClassName('css-8w9ial')[0];
      if (messageCanvas) {
         messageCanvas.style.paddingTop = '0';
         //messageCanvas.style.paddingLeft = '2px';
         //messageCanvas.style.width = '276px';
        messageCanvas.style.width = '100%';
        messageCanvas.style.paddingLeft= null;
      }
      const formTitle = document.getElementsByClassName('css-1xtudba')[0];
      //add intent message
      if (formTitle) {
         formTitle.style.marginLeft = '14px';
         formTitle.style.fontFamily = 'arial, helvetica, sans-serif';
         formTitle.style.marginBottom = '15px';
         const intentMessage = document.createElement('div');
         intentMessage.className = "intent-message";
         intentMessage.style.fontFamily = 'arial, helvetica, sans-serif !important;'
         intentMessage.innerHTML = webchatData.metaConfig.GC_TW_PredefinedChatMessageBody1 + ' ' + webchatData.metaConfig.GC_TW_PredefinedChatMessageBody2;
         //'To ensure the safest handling of your data, the intended use of MyCatFinancial Chat is limited to general inquiries regarding navigating the MyCatFinancial site.For help involving Account and Personal information, please call us at 1-800-651-0567 for Loan & Lease, and 1-877-373-9510 for Cat Card.';
         intentMessage.style.fontSize = '12px';
         intentMessage.style.marginTop = '12px';
         if (formTitle.getElementsByClassName('intent-message').length === 0) {
            formTitle.append(intentMessage);
         }
      }
   
      // remove ugly borders
      const requiredFields = document.getElementsByClassName('css-slcqjs');
      Array.from(requiredFields).forEach(field => {
         field.childNodes[1].className = 'remove-class';
         field.childNodes[1].style.border = '1px solid #c6cad7';
      })
   
      // bold default dropdown option
      const dropDownOptions = document.getElementsByClassName('css-1raivgc');
      if (dropDownOptions) {
         Array.from(dropDownOptions).forEach((option, index) => {
            // make "select" bold
            if (option.innerHTML.includes('elect')) {
               option.style.fontSize = 'smaller';
               option.style.fontWeight = 'bold';
            }
         })
      }
     
      // ADD WARNINGS TO REQUIRED FIELDS
      const fields = document.getElementsByClassName('css-slcqjs');
      if (fields.length) {
         const requiredWarning = document.createElement('div');
         requiredWarning.innerHTML = webchatData.metaConfig.GC_TW_PreEngagement_FieldRequired;
         requiredWarning.className = 'field-required';
         requiredWarning.style.color = 'rgb(203, 50, 50)';
         requiredWarning.style.fontSize = '12px';
         requiredWarning.style.marginBottom = "-20px";
   
         // required field, enter name
         const enterNameFields = document.getElementsByClassName('css-1gc43fm');
         if (enterNameFields.length) {
            const enterName = enterNameFields[0];
            const nameField = Array.from(fields).filter(field => hasChildNode(field, enterName))[0];
            const beforeClick = enterName.value;
   
            if (enterName) {
               enterName.addEventListener('click', () => {
                  if (!nameFieldConfig.clicked) {
                     nameFieldConfig.clicked++;
                  }
                  const afterClick = enterName.value;
                  if (beforeClick && !afterClick) {
                     nameFieldConfig.clicked++;
                  }
               });
   
               enterName.addEventListener("keyup", () => {
                  const { value } = enterName;
                  webchatData.metaConfig.friendlyName = value;
                  twilioConfig.context = webchatData.metaConfig;
                  const warnings = nameField.getElementsByClassName('field-required');
                  if (value) {
                     if (warnings && warnings.length) {
                        Array.from(warnings).forEach((warning, index) => {
                           warnings[index].remove();
                        });
                        enterName.style.border = 'none';
                        queueFieldConfig.clicked = 0;
                     }
                  } else if (!warnings || !warnings.length) {
                     enterName.style.border = '1px solid rgb(203, 50, 50)'
                     nameField.append(requiredWarning);
                  }
               });
            }
            // add name field warning
            if (
               nameFieldConfig.clicked > 2 &&
               (enterName && !enterName.value) &&
               !nameField.getElementsByClassName('field-required').length
            ) {
               enterName.style.border = '1px solid rgb(203, 50, 50)'
               nameField.append(requiredWarning);
            }
            // remove name field warning
            if (enterName && enterName.value) {
               const questionField = document.getElementsByClassName('css-slcqjs')[2];
               const warnings = nameField.getElementsByClassName('field-required');
               Array.from(warnings).forEach((warning, index) => {
                  warnings[index].remove();
               });
               enterName.style.border = 'none';
               nameFieldConfig.clicked = 0;
            }
   
         }
         // required field, queue select
         const selectElementsArray = document.getElementsByClassName('css-yf6s6l');
         if (selectElementsArray.length) {
            const selectElements = selectElementsArray[0];
            const queueField = Array.from(fields).filter(field => hasChildNode(field, selectElements))[0];
            const dropdownSelection = selectElements.options[selectElements.selectedIndex].innerHTML;
            queueFieldConfig.value = dropdownSelection;
            const beforeClick = dropdownSelection;
            if (queueField) {
               queueField.addEventListener("click", e => {
                  if (queueFieldConfig && !queueFieldConfig.clicked) {
                     queueFieldConfig.clicked++;
                  }
                  const afterClick = selectElements.options[selectElements.selectedIndex].innerHTML;
                  if (beforeClick !== 'Select' && afterClick === 'Select') {
                     queueFieldConfig.clicked++;
                  }    
               });
            }
            // add queue select warning
            if (
               queueFieldConfig.clicked > 2 &&
               (dropdownSelection === 'Select') &&
               !queueField.getElementsByClassName('field-required').length
            ) {
               selectElements.style.border = '1px solid rgb(203, 50, 50)';
               const requiredWarning = document.createElement('div');
               requiredWarning.innerHTML = webchatData.metaConfig.GC_TW_PreEngagement_FieldRequired;
               requiredWarning.className = 'field-required';
               requiredWarning.style.color = 'rgb(203, 50, 50)';
               requiredWarning.style.fontSize = '12px';
               requiredWarning.style.marginBottom = "-20px";
               queueField.append(requiredWarning);
            }
            // remove queue select warning
            if (dropdownSelection && dropdownSelection !== 'Select') {
               const warnings = queueField.getElementsByClassName('field-required');
               Array.from(warnings).forEach((warning) => {
                  warning.remove();
               });
               const selectElements = document.getElementsByClassName('css-yf6s6l')[0];
               selectElements.style.border = 'none';
               queueFieldConfig.clicked = 0;
            }
         }
     
         // required field, question
         const questionTextBoxes = document.getElementsByClassName('css-b22qn9');
         if (questionTextBoxes.length) {
            const questionTextBox = questionTextBoxes[0];
            questionTextBox.addEventListener("keydown", (event) => {
               const { key } = event;
               if (key === 'Enter') {
                  event.preventDefault();
                  event.stopPropagation();
               }
            });
            const beforeClick = questionTextBox.value;
            questionTextBox.addEventListener('click', () => {
               if (!questionFieldConfig.clicked) {
                  questionFieldConfig.clicked++;
               }
               const afterClick = questionTextBox.value;
               if (beforeClick && !afterClick) {
                  questionFieldConfig.clicked++;
               }
            })
            // add questionfield warning
            const questionField = Array.from(fields).filter(field => hasChildNode(field, questionTextBox))[0];
            if (
               questionFieldConfig.clicked > 2 &&
               !questionFieldConfig.value &&
               !questionField.getElementsByClassName('field-required').length
            ) {
               questionTextBox.style.border = '1px solid rgb(203, 50, 50)'
               questionField.append(requiredWarning);
            }
            // remove question field warning
            if (questionField && questionTextBox && questionTextBox.value) {
               const warnings = questionField.getElementsByClassName('field-required') || [];
               Array.from(warnings).forEach((warning, index) => {
                  warnings[index].remove();
               });
               const questionTextBoxes= document.getElementsByClassName('css-b22qn9');
               questionTextBoxes[0].style.border = 'none';
               queueFieldConfig.clicked = 0;
            }
     
            questionTextBox.addEventListener("keyup", () => {
               const questionTextBoxes= document.getElementsByClassName('css-b22qn9');
               const warnings = questionField.getElementsByClassName('field-required') || [];
               if (questionTextBox && questionTextBox.value) {
                  if (warnings && warnings.length) {
                     Array.from(warnings).forEach((warning, index) => {
                        warnings[index].remove();
                     });
                     questionTextBoxes[0].style.border = 'none';
                     queueFieldConfig.clicked = 0;
                  }
               } else if (!warnings || !warnings.length) {
                  questionTextBoxes[0].style.border = '1px solid rgb(203, 50, 50)';
                  if (questionField) {
                     questionField.append(requiredWarning);
                  }
               }
            });
         
         }
     
      }
   
      // run hours and agent check before sending webchat
      const startChatButtons = document.getElementsByClassName('css-vjwxj7');
      if (startChatButtons.length) {
         const startChatButton = startChatButtons[0];
         startChatButton.addEventListener('click', (event) => {
            console.log('clicked, agents checked? ', agentsChecked);
            if (!agentsChecked) {
               event.preventDefault();
               startChatButton.innerText = webchatData.metaConfig.GC_TW_PreEngagement_FormSubmitInProgress;
               startChatButton.disabled = true;
               const preEngagementForms = document.getElementsByClassName('css-8w9ial');
               const dropDownOptions = document.getElementsByClassName('css-1raivgc');
               const selectedQueue = Array.from(dropDownOptions).filter(option => option.selected)[0].value;
               
               getAfterHours().then((data) => {
                  const parsedData = JSON.parse(data);
                  if (parsedData.closed) {
                     preEngagementForms[0].innerHTML = '<div class="chat-loading-message">Office Closed</div>'
                  } else {
                     getAgentAvailability(selectedQueue).then(availableAgents => {
                        if (+availableAgents === 0 && preEngagementForms.length) {
                            preEngagementForms[0].innerHTML = noAgentsAvailable();
                        } else {
                           agentsChecked = true;
                           startChatButton.disabled = false;
                           console.log('checks passed');
                           startChatButton.click();
                        }
                     });
                  }
               });
            } else {
              console.log('sending chat');
            }
         })// end event listener
      }      
    } // end customizePreEngagementForm
     
function backToForm() {
   const entryPointButton = document.getElementsByClassName('css-nbntra')[0];
   setTimeout(() => {
      entryPointButton.submit();
      setTimeout(() => {
         entryPointButton.submit();
         setTimeout(() => {
            entryPointButton.submit();
            setTimeout(() => {
               entryPointButton.submit();
            }, 0)
         }, 0)
      }, 0);
   }, 0)
}
  function noAgentsAvailable() {
   return (`
      <div class="new-banner">
         <img class="css-5qycqm" src="${imageUrl}" />
         <div class="new-twilio-header">${webchatData.metaConfig.GC_TW_PreEngagementHeaderTitle}</>
      </div>
      <br></br>
            <div class="webchat-modal-background">
               <div class="webchat-modal-container">
                  <div class="no-agent-image-container" style="background-image: url(${userSlashImageUrl})"></div>
                  <div class="webchat-modal-bold-text">${webchatData.metaConfig.GC_TW_AgentsUnavailableMainTitle}</div>
                  <div class="webchat-modal-message-text">
                     <p>
                        ${webchatData.metaConfig.GC_TW_AgentsUnavailableText} ${webchatData.metaConfig.GC_TW_AgentsUnavailableText2}
                        <a href="${webchatData.metaConfig.GC_TW_FaqLink}">${webchatData.metaConfig.GC_TW_FaqLinkText}</a>.
                     </p>
                  </div>
                  <div>
                     <div class="twilio-webchat-button" onclick="document.getElementsByClassName('css-nbntra')[0].click()"><p style="margin-top: 7px;">${webchatData.metaConfig.GC_TW_AgentsUnavailableButtonText}</p></button>
                  </div>
               </div>  
            </div>
   `);
}

 
function minimizeChatWindow() {
   const entryPointButton = document.getElementsByClassName('css-nbntra')[0];
   entryPointButton.click();
}
 
function officeClosed() {
   return (
      `
         <div class="new-banner">
         <img class="css-5qycqm" src="${imageUrl}" />
         <div class="new-twilio-header">${webchatData.metaConfig.GC_TW_PreEngagementHeaderTitle}</>
      </div>
      <br></br>
            <div class="webchat-modal-background">
               <div class="webchat-modal-container">
                  <div class="office-closed-image-container" style="background-image: url(${commentSlashImageUrl})"></div>
                  <div class="webchat-modal-bold-text">${webchatData.metaConfig.GC_TW_AfterHoursMainTitle}</div>
                  <div class="webchat-modal-message-text">
                     <p>
                        ${webchatData.metaConfig.GC_TW_AfterHoursText} ${webchatData.metaConfig.GC_TW_AfterHoursText2}
                        <a href="${webchatData.metaConfig.GC_TW_FaqLink}">${webchatData.metaConfig.GC_TW_FaqLinkText}</a>.
                     </p>
                  </div>
                  <div>
                     <div class="twilio-webchat-button" onclick="document.getElementsByClassName('css-nbntra')[0].click()"><p style="margin-top: 7px;">${webchatData.metaConfig.GC_TW_AfterHoursButtonText}</p></button>
                  </div>
               </div>  
            </div>
      `
   );
  }
  },
  isWebchatAllowed : function(component, event, helper, webchatData) {
      const webchatAllowedSites =
        webchatData.metaConfig.GC_TW_WebchatAllowedSites.split(",");
      const webchatAllowedCountries =
        webchatData.metaConfig.GC_TW_WebchatAllowedCountries.split(",");
      const webchatAllowedLanguages =
        webchatData.metaConfig.GC_TW_WebchatAllowedLanguages.split(",");
      const webchatEnablesCountries = webchatData.webchatEnabledCountries;

      // Webchat is currently embedded only on mycatfinancial
      if (
        !(
          webchatAllowedSites.indexOf(window.location.pathname.split("/")[1]) >
            -1 ||
          webchatAllowedSites.indexOf(
            window.location.hostname.split(".com")[0]
          ) > -1
        )
      ) {
        return false;
      }
      // Webchat is enabled only to portal users
      if (!webchatData.isCustomerPortalUser) {
        return false;
      }
      // Webchat is currently allowed only for US English speakers.
      const userCountry = webchatData.userCountry;
      const userLanguage = webchatData.userInfo.Portal_Language__c;
      if (
        !(
          webchatAllowedCountries.indexOf(userCountry) > -1 &&
          webchatAllowedLanguages.indexOf(userLanguage) > -1 &&
          webchatEnablesCountries.find(
            (country) => country.Name === userCountry
          )
        )
      ) {
        return false;
      }
      return true;
    }
})