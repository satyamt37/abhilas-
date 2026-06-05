import { LightningElement, track, api, wire } from "lwc";
import GC_CVA_CSS from "@salesforce/resourceUrl/GC_CVA_CSS";
import { NavigationMixin } from "lightning/navigation";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { loadStyle } from "lightning/platformResourceLoader";
import getEnvelopeData from "@salesforce/apex/GC_CVA_ContractDocumentsController.getEnvelopeData";
import getDocuSignPacketDocs from "@salesforce/apex/GC_CVA_ContractDocumentsController.getDocuSignPacketDocs";
import getDocumentData from "@salesforce/apex/GC_CVA_ContractDocumentsController.getDocumentData";
import getCvaQuote from "@salesforce/apex/GC_CVA_QuoteUtility.getCvaQuote";
import calculateTax from "@salesforce/apex/GC_CVA_Vertex_API_Callout.vertexCallout";
import callDocusignFlow from "@salesforce/apex/GC_CVA_ContractDocumentsController.callDocusignFlow";
import updateDocNamesonOpp from "@salesforce/apex/GC_CVA_ContractDocumentsController.UpdateDocNameonOpp";
import UpdateDocUploadonOpp from "@salesforce/apex/GC_CVA_ContractDocumentsController.UpdateDocUploadonOpp";
import invokeBridger from "@salesforce/apex/GC_CVA_OFAC_Callout.invokeBridger";
import { loadScript } from "lightning/platformResourceLoader";
import cometdlwc from "@salesforce/resourceUrl/cometd";
import getSessionId from "@salesforce/apex/GC_CVA_ContractDocumentsController.getSessionId";

import GC_CVA_Contract_Documents from "@salesforce/label/c.GC_CVA_Contract_Documents";
import GC_CVA_Quote_Letter from "@salesforce/label/c.GC_CVA_Quote_Letter";
import GC_CVA_Quote_Summary from "@salesforce/label/c.GC_CVA_Quote_Summary";
import GC_CVA_Quote_Customer_Details from "@salesforce/label/c.GC_CVA_Quote_Customer_Details";
import GC_CVA_Account from "@salesforce/label/c.GC_CVA_Account";
import GC_CVA_Name from "@salesforce/label/c.GC_CVA_Name";
import GC_CVA_Email from "@salesforce/label/c.GC_CVA_Email";
import GC_CVA_Phone from "@salesforce/label/c.GC_CVA_Phone";
import GC_CVA_Contact_Details_1 from "@salesforce/label/c.GC_CVA_Contact_Details_1";
import GC_CVA_Customer_Details from "@salesforce/label/c.GC_CVA_Customer_Details";
import GC_CVA_Quote_Details from "@salesforce/label/c.GC_CVA_Quote_Details";
import GC_CVA_Asset_Details from "@salesforce/label/c.GC_CVA_Asset_Details";
import GC_CVA_Billing_Address from "@salesforce/label/c.GC_CVA_Billing_Address";
import GC_CVA_SaveExit from "@salesforce/label/c.GC_CVA_SaveExit";
import GC_CVA_Equipment_Location from "@salesforce/label/c.GC_CVA_Equipment_Location";
import GC_CVA_Ship_To_Address from "@salesforce/label/c.GC_CVA_Ship_To_Address";
import GC_CVA_Generate_Quote_Letter from "@salesforce/label/c.GC_CVA_Generate_Quote_Letter";
import GC_CVA_Previous from "@salesforce/label/c.GC_CVA_Previous";
import GC_CVA_Send_Via_Docusign from "@salesforce/label/c.GC_CVA_Send_Via_Docusign";
import GC_CVA_review1 from "@salesforce/label/c.GC_CVA_review1";
import GC_CVA_review2 from "@salesforce/label/c.GC_CVA_review2";
import GC_CVA_review3 from "@salesforce/label/c.GC_CVA_review3";
import GC_CVA_Upload from "@salesforce/label/c.GC_CVA_Upload";
import GC_CVA_Generate_Documents from "@salesforce/label/c.GC_CVA_Generate_Documents";
import GC_CVA_Expiration from "@salesforce/label/c.GC_CVA_Expiration";
import GC_CVA_Edit from "@salesforce/label/c.GC_CVA_Edit";
import GC_CVA_Address_Details_Button from "@salesforce/label/c.GC_CVA_Address_Details_Button";
import GC_CVA_Model from "@salesforce/label/c.GC_CVA_Model";
import GC_CVA_Status_Label from "@salesforce/label/c.GC_CVA_Status_Label";
import GC_CVA_Serial_Number from "@salesforce/label/c.GC_CVA_Serial_Number";
import GC_CVA_Program_Code from "@salesforce/label/c.GC_CVA_Program_Code";
import GC_CVA_Amount from "@salesforce/label/c.GC_CVA_Amount";
import GC_CVA_CFAS_Discount from "@salesforce/label/c.GC_CVA_CFAS_Discount";
import GC_CVA_Dealer_Discount from "@salesforce/label/c.GC_CVA_Dealer_Discount";
import GC_CVA_FPD_Discount from "@salesforce/label/c.GC_CVA_FPD_Discount";
import GC_CVA_Accept from "@salesforce/label/c.GC_CVA_Accept";
import GC_CVA_Description from "@salesforce/label/c.GC_CVA_Description";
import GC_CVA_CVA_Cost from "@salesforce/label/c.GC_CVA_CVA_Cost";
import GC_CVA_Discounted_Cost from "@salesforce/label/c.GC_CVA_Discounted_Cost";
import GC_CVA_Discounted_Cost_Mobile from "@salesforce/label/c.GC_CVA_Discounted_Cost_Mobile";
import GC_CVA_Tax from "@salesforce/label/c.GC_CVA_Tax";
import GC_CVA_Net_Cost from "@salesforce/label/c.GC_CVA_Net_Cost";
import GC_CVA_CVA_Details from "@salesforce/label/c.GC_CVA_CVA_Details";
import GC_CVA_Required_Msg from "@salesforce/label/c.GC_CVA_Required_Msg";
import GC_CVA_Required_Msg_Docusign from "@salesforce/label/c.GC_CVA_Required_Msg_Docusign";
import GC_CVA_Error_Message from "@salesforce/label/c.GC_CVA_Error_Message";
import GC_CVA_Envelope_Sent_Date from "@salesforce/label/c.GC_CVA_Envelope_Sent_Date";
import GC_CVA_Deal_Status from "@salesforce/label/c.GC_CVA_Deal_Status";
import GC_CVA_SendDocusign_Error_Message from "@salesforce/label/c.GC_CVA_SendDocusign_Error_Message";
import GC_CVA_SendDocusign_Error_From_Callout from "@salesforce/label/c.GC_CVA_SendDocusign_Error_From_Callout";
import GC_CVA_PopupBlockedContractDocsLink from "@salesforce/label/c.GC_CVA_PopupBlockedContractDocsLink";
import GC_CVA_PopupBlockedContractDocsBody from "@salesforce/label/c.GC_CVA_PopupBlockedContractDocsBody";
import GC_CVA_Vertex_Error from "@salesforce/label/c.GC_CVA_Vertex_Error";
import GC_CVA_Net_Total from "@salesforce/label/c.GC_CVA_Net_Total";
import GC_CVA_Exit from "@salesforce/label/c.GC_CVA_Exit";
import GC_CVA_Autopacket_Required from "@salesforce/label/c.GC_CVA_Autopacket_Required";
import GC_CVA_Close from "@salesforce/label/c.GC_CVA_Close";
import GC_CVA_Select from "@salesforce/label/c.GC_CVA_Select";
import GC_CVA_Loading from "@salesforce/label/c.GC_CVA_Loading";
import GC_CVA_View_Contract  from "@salesforce/label/c.GC_CVA_View_Contract";
import GC_CVA_Customer_Signature from "@salesforce/label/c.GC_CVA_Customer_Signature";
import GC_CVA_Finish from "@salesforce/label/c.GC_CVA_Finish";
import GC_CVA_ReviewDetails from "@salesforce/label/c.GC_CVA_ReviewDetails";
import CVA_File_Upload_Option_Error from "@salesforce/label/c.CVA_File_Upload_Option_Error";
import gc_CVA_EnvelopeSentDateMessage from "@salesforce/label/c.gc_CVA_EnvelopeSentDateMessage";
import GC_CVA_FilterDiscount from "@salesforce/label/c.GC_CVA_FilterDiscount";


const COLUMNS = [
  { label: 'Name', fieldName: 'MasterLabel' }
];

export default class Gc_CVA_ContractDocuments extends NavigationMixin(
  LightningElement
) {
  records; 

//@track  communityUrl = sitePath.substring(0, sitePath.indexOf('/s')+1);  
  currentSelectedRows =[];
  error;
  @track showtabel =true;
  columns = COLUMNS;
  labels = {
    GC_CVA_Quote_Letter,
    GC_CVA_Required_Msg_Docusign,
    GC_CVA_Send_Via_Docusign,
    GC_CVA_review1,
    GC_CVA_review2,
    GC_CVA_review3,
    GC_CVA_Upload,
    GC_CVA_Contract_Documents,
    GC_CVA_Quote_Summary,
    GC_CVA_Quote_Customer_Details,
    GC_CVA_Quote_Details,
    GC_CVA_Account,
    GC_CVA_Name,
    GC_CVA_Email,
    GC_CVA_Phone,
    GC_CVA_Contact_Details_1,
    GC_CVA_Asset_Details,
    GC_CVA_Billing_Address,
    GC_CVA_SaveExit,
    GC_CVA_Equipment_Location,
    GC_CVA_Ship_To_Address,
    GC_CVA_Generate_Quote_Letter,
    GC_CVA_Customer_Details,
    GC_CVA_Previous,
    GC_CVA_Generate_Documents,
    GC_CVA_Expiration,
    GC_CVA_Error_Message,
    GC_CVA_Edit,
    GC_CVA_Address_Details_Button,
    GC_CVA_Model,
    GC_CVA_Status_Label,
    GC_CVA_Serial_Number,
    GC_CVA_Program_Code,
    GC_CVA_Amount,
    GC_CVA_CFAS_Discount,
    GC_CVA_Dealer_Discount,
    GC_CVA_FPD_Discount,
    GC_CVA_Accept,
    GC_CVA_Description,
    GC_CVA_CVA_Cost,
    GC_CVA_Discounted_Cost,
    GC_CVA_Discounted_Cost_Mobile,
    GC_CVA_Tax,
    GC_CVA_Net_Cost,
    GC_CVA_CVA_Details,
    GC_CVA_Required_Msg,
    GC_CVA_Envelope_Sent_Date,
    GC_CVA_Deal_Status,
    GC_CVA_SendDocusign_Error_Message,
    GC_CVA_SendDocusign_Error_From_Callout,
    GC_CVA_PopupBlockedContractDocsLink,
    GC_CVA_PopupBlockedContractDocsBody,
    GC_CVA_Net_Total,
    GC_CVA_Exit,
    GC_CVA_Close,
    GC_CVA_Select,
    GC_CVA_Loading,
    GC_CVA_View_Contract,
    GC_CVA_Customer_Signature,
    GC_CVA_Finish ,
    GC_CVA_ReviewDetails,CVA_File_Upload_Option_Error,
    gc_CVA_EnvelopeSentDateMessage,
    GC_CVA_FilterDiscount
  };

  _quote;
  _isExpired;
  opprecId; 
  showEnvSentDate = false;
  @api
  get quote() {
    return this._quote;
  }
  set quote(value) {
    this._quote = JSON.parse(JSON.stringify(value));
    this.opprecId = this._quote.id;
    this.setCvaQuoteDetails();
  }

  @api
  get isExpired() {
    return this._isExpired;
  }
  set isExpired(value) {
    this._isExpired = value;
    if (value) {
      this.isdisableDocusign = value;
      this.isdisableUpload = value;
    }
  }
  
  @track cvaProducts;
  offers = [];
  @track showModel = false;
  @track showFileUploadModel=false;
  cvaOffers = [];
  @track isscrolled = false;
  @track hasSelected = false;
  @track isLoading = false;
  account;
  contactFirstName;
  contactLastName;
  contactEmail;
  contactMobile;
  quoteExpiration;
  quoteName;
  billToAddress_street1;
  billToAddress_street2;
  billToAddress_city;
  billToAddress_state;
  billToAddress_postalCode;
  equipmentAddress_street1;
  equipmentAddress_street2;
  equipmentAddress_city;
  equipmentAddress_state;
  equipmentAddress_postalCode;
  shipToAddress_street1;
  @track sumtotalPrice = 0;
  @track sumtotalcustomerPrice = 0;
  @track sumtotalcustomerSalesTax = 0;
  @track sumtotalnetCost = 0;
  shipToAddress_street2;
  shipToAddress_city;
  shipToAddress_state;
  shipToAddress_postalCode;
  modelNumber;
  serialNumber;
  status;
  parseData;
  cfasDiscount;
  fpdDiscount;
  dealerDiscount;
  description;
  CurrencyIsoCode;
  enableGenerateButton = true;
  isGenerateDocNotCompleted = true;
  isdisableDocusign = true;
  isdisableUpload = true;
  signorIndex = 0;
  @track isFirstCall = true;
  _cvaProduct;
  docType = "CVA_Contract_Letter";
  @track vfURL;
  @track showContact;
  @track showContactEmail;
  @track showContactMobile;
  @track showShippingAddress;
  @track showEquipmentAddress;
  @track showBillingAddress;
  @track bridgerPassed = false;
  @track DocusignStatus;
  @track DocusignMessage;
  @track recordId;
  @track preSelectedRows = [];
  activeSections = ["quote_Details", "address_Details", "cva_Details"];
  showHeaderButton = "false";
  subscription = {};
  @api channelName = "/event/Docusign_Status__e";
  wiredEnvelope;
  @track envelopeData;
  wiredContractDocumentData;
  @track _contractDocumentId;
  @track contractDocumentError = false;
  error;
  @track fileuploadDate;
  @track envelopeSentDate;
  @track envelopeSentStatus;
  @track docGenCost;
  libInitialized = false;
  @track sessionId;
  @track cometdError;
  @track quoteId;
  @track hasOfacError = false;
  @track hasShownMismatchError = false;
  @track _docGenCostIsCurrent;
  timestamp = new Date().toISOString(); //needed to force fresh apex data on the getDocumentData callout
  timestamp2 = new Date().toISOString(); // needed to force fresh apex data on the getEnvelopeData callout
  showPopupBlocked = false;
  newWin;
  vertexCaseOpen = false;
  _selection='';
  displayFilterDiscount = false;
  @api isInternal = false;

  @wire(getEnvelopeData, { oppId: "$quote.id", timestamp: "$timestamp2" })
  envelope(result) {
    this.wiredEnvelope = result;
    this.envelopeData = result.data;
    this.docGenCost = null;
    this.processEnvelopeData(result);
  }

  get isFinishDisabled(){
    return this._selection=='';
  }

  get isFinishOptionDisabled(){
       return(this.disableBtn || this.isGenerateDocNotCompleted || this.isdisableDocusign ) //???
  }

  get isFinishOptionDisabledUpload(){

    return(this.disableBtn || this.isGenerateDocNotCompleted || this.isdisableUpload )
}
  
    handleChange(event) {
      try {
        this._selection = event.target.value;
      } catch (error) {
       // console.error(error);
      }
    }

  handleFinish() {
      if(this._selection =='')
      {
        const evt = new ShowToastEvent({
          title: "",
          message: CVA_File_Upload_Option_Error,
          variant: "error",
          mode: "dismissable"
        });
        this.dispatchEvent(evt);
      
      }
      else if(this._selection == 'docusign' )
      {
        this.handleSendDocusign();
      }
      else if(this._selection == 'upload' ){
        this.handleUploadDoc();
      }
  }

  handleFileUploadDone(){
  UpdateDocUploadonOpp({ OppId: this.quoteId})
  .then((result) => {
   this.handleSaveExit();
  })
  .catch((error) => {
    this.isLoading = false;
    const evt = new ShowToastEvent({
      title: "",
      message: "Error in updating the File upload on Opportunity",
      variant: "error",
      mode: "dismissable"
    });
    this.dispatchEvent(evt);
  });
}
  processEnvelopeData(result) {
    const { data, error } = result;
    if (data) {
      this.envelopeData = data;
      this.error = error;
      if (this.envelopeData.Docusign_Envelope_Sent_Date__c) {
        const dateString = String(
          this.envelopeData.Docusign_Envelope_Sent_Date__c
        );
        const timeIndex = dateString.indexOf("T");
        const unformattedDate = dateString.substring(0, timeIndex);
        const dateArray = unformattedDate.split("-");
        this.envelopeSentDate =
          dateArray[1] + "/" + dateArray[2] + "/" + dateArray[0];
      } else {
        this.envelopeSentDate = null;
      }
      if (this.envelopeData.StageName) {
        const statusString = String(this.envelopeData.StageName);
        this.envelopeSentStatus = statusString;
      }
      if (this.envelopeData.Docusign_Envelope_Complete__c) {
        this.enableGenerateButton = false;
        this.isdisableDocusign = true;
        this.isdisableUpload = true;
      }
      if (this.envelopeData.CVA_Doc_Gen_Cost__c !== undefined) {
        this.docGenCost = parseFloat(this.envelopeData.CVA_Doc_Gen_Cost__c);
        if (isNaN(this.docGenCost)) {
          this.docGenCost = 0;
        }
        this.docGenCostIsCurrent; // run getter to validate that costs match.
        if (
          this._contractDocumentId &&
          this.envelopeData.Docusign_Envelope_Complete__c === false
        ) {
          if (!this._docGenCostIsCurrent && !this.hasShownMismatchError) {
            this.hasShownMismatchError = true;
            this.showMismatchError();
          }
        }
      }
    } else if (error) {
      this.error = error;
      // console.log('Envelope error: ', this.error)
    }
  }

  // timestamp here forces a new callout and true refresh of the data
  @wire(getDocumentData, { oppId: "$quote.id", timestamp: "$timestamp" })
  contractDoc(result) {
    this.wiredContractDocumentData = result;
    this._contractDocumentId = null;
    this.contractDocumentError = false;
    this.processContractDoc(result);
    if (this.isExpired) {
      this.isdisableDocusign = true;
      this.isdisableUpload = true;
    }
  }
  processContractDoc(result) {
    if (result.data) {
      
      if (result.data.ContentDocumentId) {
        this._contractDocumentId = result.data.ContentDocumentId;
        this.docGenCostIsCurrent; // run getter to validate that costs match
        if (
          !this.envelopeData ||
          !this.envelopeData.Docusign_Envelope_Complete__c
        ) {
          this.enableGenerateButton = true;
         
          this.isdisableUpload = false;
          if(this.contactEmail && this.contactMobile){
            this.isdisableDocusign = false;
          }

          if (
            this.isNumericValueSet(this.docGenCost) &&
            !this._docGenCostIsCurrent
          ) {
            this.isdisableDocusign = true;
            this.isdisableUpload = true;
          }
        } else {
          this.enableGenerateButton = false;
          this.isdisableDocusign = true;
          this.isdisableUpload = true;
        }
        if (
          this.envelopeData &&
          this.envelopeData.Docusign_Envelope_Complete__c === false
        ) {
          if (!this._docGenCostIsCurrent && !this.hasShownMismatchError) {
            this.hasShownMismatchError = true;
            this.showMismatchError();
          }
        }
      }
    } else if (result.error) {
      this._contractDocumentId = null;
      this.contractDocumentError = true;
      // console.log(result.error);
    }
  }

  refreshContractDoc() {
    this.timestamp = new Date().toISOString();
  }

  refreshEnvelope() {
    this.timestamp2 = new Date().toISOString();
  }

  @wire(getSessionId)
  wiredSessionId({ error, data }) {
    if (data) {
      this.sessionId = data;
      this.error = undefined;
      loadScript(this, cometdlwc).then(() => {
        this.initializecometd();
      });
    } else if (error) {
      // console.log(error);
      this.cometdError = error;
      this.sessionId = undefined;
    }
  }

  initializecometd() {
    if (this.libInitialized) {
      return;
    }

    this.libInitialized = true;
    const instance = this;
    //inintializing cometD object/class
    var cometdlib = new window.org.cometd.CometD();

    //Calling configure method of cometD class, to setup authentication which will be used in handshaking
    cometdlib.configure({
      url:
        window.location.protocol +
        "//" +
        window.location.hostname +
        "/cometd/47.0/",
      requestHeaders: { Authorization: "OAuth " + this.sessionId },
      appendMessageTypeToURL: false,
      logLevel: "debug"
    });

    cometdlib.websocketEnabled = false;

    cometdlib.handshake(function (status) {
      if (status.successful) {
        // Successfully connected to the server.
        // Now it is possible to subscribe or send messages
        cometdlib.subscribe("/event/Docusign_Status__e", function (message) {
          var obj = JSON.parse(JSON.stringify(message));
          let objData = obj.data.payload;
          self.DocusignMessage = objData.Message__c;
          self.DocusignStatus = objData.Status__c;
          self.recordId = objData.Record_Id__c;
          if (self.recordId == self.quoteId) {
            const evt = new ShowToastEvent({
              title: "",
              message: self.DocusignMessage,
              variant: self.DocusignStatus,
              mode: "dismissable"
            });
            self.dispatchEvent(evt);
            instance.isLoading = false;
            instance.refreshEnvelope();
          }
        });
        cometdlib.subscribe(
          "/event/GC_CVA_CalloutResult__e",
          function (message) {
            var obj = JSON.parse(JSON.stringify(message));
            let objData = obj.data.payload;
            if (
              objData.Record_Id__c == instance.quoteId &&
              objData.Type__c == instance.docType
            ) {
              instance._contractDocumentId = objData.Message__c;
              instance.refreshContractDoc();
            }
          }
        );
      } else {
        /// Cannot handshake with the server, alert user.
       // console.error("Error in handshaking: " + JSON.stringify(status));
      }
    });
  }

  connectedCallback() {
    this.isLoading = true;
    //this.displayFilterDiscount = this.isInternal ? true : false;
    loadStyle(this, GC_CVA_CSS + "/gcCvaFormFieldStyles.css");
    calculateTax({ OppId: this.quote.id }).then((result) => {
      getCvaQuote({ oppId: this.quote.id }).then((result) => {
        if (result && result.id) {
          this._quote = JSON.parse(JSON.stringify(result));
          this.fileuploadDate = this._quote.quoteDetail.fileuploadDate;
          //console.log('############'+this._quote.quoteDetail);
          if(this._quote.quoteDetail.docGenerated !=null && this._quote.quoteDetail.docGenerated != '')
          this.isGenerateDocNotCompleted = false;
          this.vertexCaseOpen = this._quote.quoteDetail.vertexCaseOpen;
          
          if (
            this.vertexCaseOpen &&
            this._quote.quoteDetail.equipmentAddress.city != null &&
            this._quote.quoteDetail.equipmentAddress.state != null &&
            this._quote.quoteDetail.equipmentAddress.postalCode != null
          ) {
            const evt = new ShowToastEvent({
              title: "",
              message: GC_CVA_Vertex_Error,
              variant: "error",
              mode: "dismissable"
            });
            this.dispatchEvent(evt);
          }
        }
        //this.isLoading = false;
      }).finally(() => {
        this.isLoading = false;
      });
    }) .catch((error) => {
      this.isLoading = false;
    });
    this._contractDocumentId = null;
    
  }
  renderedCallback() {
    if (!this.isscrolled) {
      this.isscrolled = true;
      window.scroll(0, 0);
    }
    if(this._quote.quoteDetail.envelopeSentDate != null) {
			this.showEnvSentDate = true;
    }
    if(this.isInternal) {
      this.adjustTableColumns();
    }
  }

  adjustTableColumns() {
    const discounts = this.template.querySelectorAll('.discount-cost');
    discounts.forEach(discount => {
      discount.classList.add('discount-cost_small');
    });
    const models = this.template.querySelectorAll('.model');
    models.forEach(model => {
      model.classList.add('model-small');
    });
    const descriptions = this.template.querySelectorAll('.description');
    descriptions.forEach(description => {
      // description.classList.remove('description')
      description.classList.add('description_small');
    });
  }
  getOFACResults() {
    this.isLoading = true;
    invokeBridger({
      oppId: this.quote.id
    })
      .then((result) => {
        if (result.OFAC_Fail__c !== true || result.Resolved__c) {
          this.hasOfacError = false;
          this.enableGenerateButton = true;
          this.openContractLink();
          this.docGenCost = parseFloat(this.sumtotalnetCost);
          this.docGenCostIsCurrent; // run getter to validate that costs match
        } else {
          this.handleOfacError();
        }
      })
      .catch((error) => {
        // console.log(error);
        this.handleOfacError();
      })
      .finally(() => {
        this.isLoading = false;
      });
  }

  handleOfacError() {
    this.enableGenerateButton = false;
    this.isdisableDocusign = true;
    this.isdisableUpload = true;
    this.hasOfacError = true;
    const evt = new ShowToastEvent({
      title: "",
      message: GC_CVA_Error_Message,
      variant: "error",
      mode: "dismissable"
    });
    this.dispatchEvent(evt);
  }

  get disableBtn() {
    return (
      this.vertexCaseOpen ||
      !this.contactFirstName ||
      !this.contactLastName ||
      !this.shipToAddress_street1 ||
      !this.shipToAddress_city ||
      !this.shipToAddress_state ||
      !this.shipToAddress_postalCode ||
      !this.equipmentAddress_street1 ||
      !this.equipmentAddress_city ||
      !this.equipmentAddress_state ||
      !this.equipmentAddress_postalCode ||
      !this.billToAddress_street1 ||
      !this.billToAddress_city ||
      !this.billToAddress_state ||
      !this.billToAddress_postalCode ||
      !this.enableGenerateButton ||
      this.isExpired ||
      this.envelopeSentDate != null  ||
      this.fileuploadDate !=null
    );
  }

  get docGenCostIsCurrent() {
    if (
      (this.isNumericValueSet(this.docGenCost) &&
        this.isNumericValueSet(this.sumtotalnetCost) &&
        this.sumtotalnetCost === this.docGenCost) ||
      (!this.docGenCost && !this.sumtotalnetCost)
    ) {
      if (!this._contractDocumentId) {
        if (!this.contractDocumentError) {
          this.refreshContractDoc();
        }
      } else if (
        !this.envelopeData ||
        !this.envelopeData.Docusign_Envelope_Complete__c
      ) {
        if (!this.hasOfacError) {
          this.enableGenerateButton = true;
          if ( this.contactMobile) {
            this.isdisableUpload = false;
            if(this.contactEmail){
              this.isdisableDocusign = false;
            }
          }
        }
      }
      this._docGenCostIsCurrent = true;
    } else {
      this.isdisableDocusign = true;
      this.isdisableUpload = true;
      if (
        !this.hasOfacError &&
        (!this.envelopeData || !this.envelopeData.Docusign_Envelope_Complete__c)
      ) {
        this.enableGenerateButton = true;
      }
      this._docGenCostIsCurrent = false;
    }
    return this._docGenCostIsCurrent;
  }

  isNumericValueSet(value) {
    return typeof value !== "undefined" && value !== null && !isNaN(value);
  }

  setCvaQuoteDetails() {
    if (this.quote) {
      this.quoteId = this.quote.id;
      self.quoteId = this.quote.id;
      this.account = this.quote.quoteDetail.accountInfo.acctName;
      this.opportunityName = this.quote.quoteDetail.quoteName;
      this.quoteExpiration = this.quote.quoteDetail.expirationDate;
      this.CurrencyIsoCode = this.quote.quoteDetail.accountInfo.currencyIsoCode;


      if(this.quote.quoteDetail.contactDetails) {
				let signorSelected = false
				while(this.signorIndex < this.quote.quoteDetail.contactDetails.length) {
					if(this.quote.quoteDetail.contactDetails[this.signorIndex].signor) {
						signorSelected = true;
						break;
					}
					this.signorIndex = this.signorIndex + 1;
				}
				if(!signorSelected){
					this.quote.quoteDetail.contactDetails[0].signor = true;
					this.signorIndex = 0;
				}
			}
      if (
        this.quote.quoteDetail.contactDetails[this.signorIndex].firstName == null ||
        this.quote.quoteDetail.contactDetails[this.signorIndex].lastName == null
      ) {
        this.showContact = false;
      } else {
        this.contactFirstName = this.quote.quoteDetail.contactDetails[this.signorIndex].firstName;
        this.contactLastName = this.quote.quoteDetail.contactDetails[this.signorIndex].lastName;
        this.showContact = true;
      }

      if (this.quote.quoteDetail.contactDetails[this.signorIndex].email == null) {
        this.showContactEmail = false;
      } else {
        this.contactEmail = this.quote.quoteDetail.contactDetails[this.signorIndex].email;
        this.showContactEmail = true;
      }
      if (this.quote.quoteDetail.contactDetails[this.signorIndex].mobile == null) {
        this.showContactMobile = false;
      } else {
        this.contactMobile = this.quote.quoteDetail.contactDetails[this.signorIndex].mobile;
        this.showContactMobile = true;
      }

      // this.contactEmail = this.quote.quoteDetail.contactDetails.email;
      // this.contactEmail = toNorthAmericanPhoneNumber(this.quote.quoteDetail.contactDetails.mobile);

      this.billToAddress_street1 = this.quote.quoteDetail.billToAddress.street1;
      this.billToAddress_street2 = this.quote.quoteDetail.billToAddress.street2;
      this.billToAddress_city = this.quote.quoteDetail.billToAddress.city + ",";
      if (this.billToAddress_city == "undefined,") {
        this.billToAddress_city = " ";
      }
      this.billToAddress_state = this.quote.quoteDetail.billToAddress.state;
      this.billToAddress_postalCode =
        this.quote.quoteDetail.billToAddress.postalCode;

      if (
        this.quote.quoteDetail.equipmentAddress.street1 == null ||
        this.quote.quoteDetail.equipmentAddress.city == null ||
        this.quote.quoteDetail.equipmentAddress.state == null ||
        this.quote.quoteDetail.equipmentAddress.postalCode == null
      ) {
        this.showEquipmentAddress = false;
      } else {
        this.equipmentAddress_street1 =
          this.quote.quoteDetail.equipmentAddress.street1;
        this.equipmentAddress_street2 =
          this.quote.quoteDetail.equipmentAddress.street2;
        this.equipmentAddress_city =
          this.quote.quoteDetail.equipmentAddress.city + ",";
        this.equipmentAddress_state =
          this.quote.quoteDetail.equipmentAddress.state;
        this.equipmentAddress_postalCode =
          this.quote.quoteDetail.equipmentAddress.postalCode;
        this.showEquipmentAddress = true;
      }

      if (
        this.quote.quoteDetail.shipToAddress.street1 == null ||
        this.quote.quoteDetail.shipToAddress.city == null ||
        this.quote.quoteDetail.shipToAddress.state == null ||
        this.quote.quoteDetail.shipToAddress.postalCode == null
      ) {
        this.showShippingAddress = false;
      } else {
        this.shipToAddress_street1 =
          this.quote.quoteDetail.shipToAddress.street1;
        this.shipToAddress_street2 =
          this.quote.quoteDetail.shipToAddress.street2;
        this.shipToAddress_city =
          this.quote.quoteDetail.shipToAddress.city + ",";
        this.shipToAddress_state = this.quote.quoteDetail.shipToAddress.state;
        this.shipToAddress_postalCode =
          this.quote.quoteDetail.shipToAddress.postalCode;
        this.showShippingAddress = true;
      }

      if (
        this.quote.quoteDetail.billToAddress.street1 == null ||
        this.quote.quoteDetail.billToAddress.city == null ||
        this.quote.quoteDetail.billToAddress.state == null ||
        this.quote.quoteDetail.billToAddress.postalCode == null
      ) {
        this.showBillingAddress = false;
      } else {
        this.billToAddress_street1 =
          this.quote.quoteDetail.billToAddress.street1;
        this.billToAddress_street2 =
          this.quote.quoteDetail.billToAddress.street2;
        this.billToAddress_city =
          this.quote.quoteDetail.billToAddress.city + ",";
        this.billToAddress_state = this.quote.quoteDetail.billToAddress.state;
        this.billToAddress_postalCode =
          this.quote.quoteDetail.billToAddress.postalCode;
        this.showBillingAddress = true;
      }

      this.cvaProducts = this.quote.products;

      this.cvaProducts.forEach((product) => {
        product.cvaOffers = product.cvaOffers.filter(
          (cvaOffer) => cvaOffer.accepted
        );
      });

      //this.cvaProducts = this.cvaProducts.filter(product => product.cvaOffers.some(offer => offer.accepted ));

      let rowMap = this.cvaProducts.map((product) => {
        let totalOffersPrice = product.cvaOffers.reduce(
          (prev, curr) => prev + curr.totalPrice,
          0
        );
        let totalOfferscustomerPrice = product.cvaOffers.reduce(
          (prev, curr) => prev + curr.customerPrice,
          0
        );
        let totalOfferscustomerSalesTax = product.cvaOffers.reduce(
          (prev, curr) => prev + curr.customerSalesTax,
          0
        );
        let totalOffersnetCost = product.cvaOffers.reduce(
          (prev, curr) => prev + curr.netCost,
          0
        );

        return {
          totalOffersPrice,
          totalOfferscustomerPrice,
          totalOfferscustomerSalesTax,
          totalOffersnetCost
        };
      });

      this.sumtotalPrice = rowMap.reduce(
        (prev, curr) => prev + curr.totalOffersPrice,
        0
      );
      this.sumtotalcustomerPrice = rowMap.reduce(
        (prev, curr) => prev + curr.totalOfferscustomerPrice,
        0
      );
      this.sumtotalcustomerSalesTax = rowMap.reduce(
        (prev, curr) => prev + curr.totalOfferscustomerSalesTax,
        0
      );
      this.sumtotalnetCost = parseFloat(
        rowMap.reduce((prev, curr) => prev + curr.totalOffersnetCost, 0)
      );
    }
  }
  handlePrevious() {
    const detail = {
      nextStep: "summary"
    };
    this.sendSaveStep(detail);
  }
  handleSaveExit() {
     const detail = {
      nextStep: "GC_CVA_Quote_Landing__c"
    };
    this.sendSaveStep(detail);
  }

  handleExit() {
    const detail = {
      nextStep: "GC_CVA_Existing_Quotes__c"
    };
    this.sendSaveStep(detail);
  }

  handleContactHyperlink() {
    const detail = {
      nextStep: "details",
      section: "contact",
      returnTo: "contract_documents"
    };
    this.sendSaveStep(detail);
  }
  handleAddressHyperlink() {
    const detail = {
      nextStep: "details",
      section: "address",
      returnTo: "contract_documents"
    };
    this.sendSaveStep(detail);
  }

  editQuoteDetails() {
    const detail = {
      nextStep: "details",
      section: "contact",
      returnTo: "contract_documents"
    };
    this.sendSaveStep(detail);
  }
  editAddressDetails() {
    const detail = {
      nextStep: "details",
      section: "address",
      returnTo: "contract_documents"
    };
    this.sendSaveStep(detail);
  }
  editAssetDetails() {
    const detail = {
      nextStep: "offers",
      returnTo: "contract_documents"
    };
    this.sendSaveStep(detail);
  }

  sendSaveStep(detail) {
    const saveStepEvent = new CustomEvent("savestep", {
      detail: detail
    });
    this.dispatchEvent(saveStepEvent);
  }

  hideModalBox(event) {
    this.showModel = false;
  }
  handleNextButton(event) {
    //var selectedRecords =  this.template.querySelector("lightning-datatable").getSelectedRows();

    var selectedDocs = [];

    let selectedRows = this.template.querySelectorAll('lightning-input');

    // based on selected row getting values of the contact
    for(let i = 0; i < selectedRows.length; i++) {
        if(selectedRows[i].checked && selectedRows[i].type === 'checkbox') {
            selectedDocs.push(this.records[i]);
        }
     }
     
    updateDocNamesonOpp({ OppId: this.quoteId,DocList : this.records })
    .then((result) => {
     // this.isdisableDocusign = false;
     this.isGenerateDocNotCompleted = false;
     //this.isFinishOptionDisabled;
    })
    .catch((error) => {
      this.isLoading = false;
      const evt = new ShowToastEvent({
        title: "",
        message: "Error in updating the Opportunity",
        variant: "error",
        mode: "dismissable"
      });
      this.dispatchEvent(evt);
    });
    this.showModel = false;
    event.preventDefault();
    this.getOFACResults();

  }
  onRowSelection(event) { 
 
    var dataIndex = parseInt(event.target.name);
		//console.log(this.records[dataIndex]);
    if( event.target.checked ){
     // debugger;
      var data = this.records[dataIndex];
      this.preSelectedRows.push(data.Label);
      let tempAllRecords = Object.assign([], this.records);
      let tempRec = Object.assign({}, tempAllRecords[dataIndex]);
      tempRec.selected = true;
      tempAllRecords[dataIndex] = tempRec;
    this.records = tempAllRecords;

    }else{
      var data = this.records[dataIndex];
	    data.selected = false;
      if(data.required){

        const evt = new ShowToastEvent({
            title: 'Error',
            message: GC_CVA_Autopacket_Required,
            variant: 'error',
            mode: 'dismissable'
        });
        this.dispatchEvent(evt);
        data.selected = true;
        event.target.checked = true;
      }
  }
}

  handleGenerateContract(event) {

    //Code to show Model
   
    getDocuSignPacketDocs({totalnetCost: this.sumtotalnetCost, dealerManagedInvoice: this.quote.quoteDetail.dealerManagingInvoice}) 
    .then(result =>{
      this.records = JSON.parse(JSON.stringify(result));
      this.records.forEach((currentItem, inx) => {
		currentItem.index = inx;
        if(currentItem.selected){
			this.preSelectedRows.push(currentItem.Label);
			this.currentSelectedRows.push(currentItem);
        }
    });
      this.error = undefined;
     
      this.showModel = true;
    })
    .catch(error =>{
      this.records = undefined;
      this.error = error;
      this.showModel = true;
      alert('Error '+JSON.stringify(error) );

    })
  }
 
  openContractLink() {
    let parmString = "";
	  let linkUrl = '/apex/GC_CVA_GeneratePdf';
    if (window.location.hostname.includes('sandbox')){
      linkUrl = '/mycatfinancial/apex/GC_CVA_GeneratePdf';
    }

    if (this.quote.id != null) {
      parmString = "?id=" + this.quote.id + "&type=" + this.docType;
      this[NavigationMixin.GenerateUrl]({
        type: "standard__webPage",
        attributes: {
          url: linkUrl + parmString
        }
      }).then((vfURL) => {
        this.newWin = window.open(vfURL);
        if (
          !this.newWin ||
          this.newWin.closed ||
          typeof this.newWin.closed === "undefined"
        ) {
          this.vfURL = vfURL;
          this.showPopupBlocked = true;
        }
      });
    }
  }

  hidePopupBlocked() {
    this.showPopupBlocked = false;
  }

  handleUploadDoc(){

    this.template.querySelector('c-gc-_-c-v-a-_-fileupload').show();  
   
//this.showFileUploadModel= true;

  }

   handleCancelModal() {
        //this.template.querySelector('c-gc-_-c-v-a-_-Fileupload').hide();        
        this.showFileUploadModel =false;
    }
  
    hideUploadModalBox(event) {
    this.showFileUploadModel = false;
  }

  handleSendDocusign() {
    //console.log(this._contractDocumentId +'@@@'+ this.docGenCostIsCurrent);
    var isdocerror=false;
      if (this._contractDocumentId && this.docGenCostIsCurrent) {
      this.isLoading = true;
      callDocusignFlow({ OppId: this.quoteId })
        .then((result) => {
          this.isdisableDocusign = false;
          this.isdisableUpload = false;
        })
        .catch((error) => {
          isdocerror= true;
          this.isLoading = false;
          const evt = new ShowToastEvent({
            title: "",
            message: GC_CVA_SendDocusign_Error_From_Callout,
            variant: "error",
            mode: "dismissable"
          });
          this.dispatchEvent(evt);
        }).finally(() => {
          //console.log('print'+isdocerror);
          if(!isdocerror)
          this.handleSaveExit(); 
        });
    } else {
      this.showMismatchError();
    }
    //event.preventDefault();
    //this.getOFACResults();
  }
  

  showMismatchError() {
    if (
      this.enableGenerateButton &&
      this._contractDocumentId &&
      !this._docGenCostIsCurrent &&
      this.envelopeData &&
      this.envelopeData.Docusign_Envelope_Complete__c === false
    ) {
      this.isdisableDocusign = true;
      this.isdisableUpload = true;
      const evt = new ShowToastEvent({
        title: "",
        message: GC_CVA_SendDocusign_Error_Message,
        variant: "error",
        mode: "dismissable"
      });
      this.dispatchEvent(evt);
    }
  }
}