import { LightningElement, wire, track, api } from "lwc";
import getStagingData from "@salesforce/apex/gc_CVA_StagingWizardController.getGenerationField";
import savePriceDetails from "@salesforce/apex/gc_CVA_StagingWizardController.savePriceDetails";
import getSetting from "@salesforce/apex/GC_CVA_Utilities.getSetting";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { NavigationMixin } from "lightning/navigation";
import { getPicklistValues } from "lightning/uiObjectInfoApi";
import { getObjectInfo } from "lightning/uiObjectInfoApi";
import gc_CVA_Reason_Error from "@salesforce/label/c.gc_CVA_Reason_Error";
import gc_CVA_Staging_Price from "@salesforce/label/c.gc_CVA_Staging_Price";
import gc_CVA_CustomerDeposit from "@salesforce/label/c.gc_CVA_CustomerDeposit";
import gc_CVA_CurrentOraclePrice from "@salesforce/label/c.gc_CVA_CurrentOraclePrice";
import gc_CVA_CustomerPriceAdjustment from "@salesforce/label/c.gc_CVA_CustomerPriceAdjustment";
import gc_CVA_Customer_Price_Adjustment_Reason from "@salesforce/label/c.gc_CVA_Customer_Price_Adjustment_Reason";
import gc_CVA_Revenue_Adjustment from "@salesforce/label/c.gc_CVA_Revenue_Adjustment";
import gc_CVA_RevenueAdjustmentReason from "@salesforce/label/c.gc_CVA_RevenueAdjustmentReason";
import gc_CVA_InternalAdjustment from "@salesforce/label/c.gc_CVA_InternalAdjustment";
import gc_CVA_InternalAdjustmentReason from "@salesforce/label/c.gc_CVA_InternalAdjustmentReason";
//US-28159
import gc_CVA_SalesTaxAdjustment from "@salesforce/label/c.gc_CVA_SalesTaxAdjustment";
import gc_CVA_SalesTaxAdjustmentReason from "@salesforce/label/c.gc_CVA_SalesTaxAdjustmentReason";
//US-28159
import gc_CVA_StagingStateTax from "@salesforce/label/c.gc_CVA_StagingStateTax";
import gc_CVA_FPDDiscount from "@salesforce/label/c.gc_CVA_FPDDiscount";
import gc_CVA_CFSCProgramCode from "@salesforce/label/c.gc_CVA_CFSCProgramCode";
import gc_CVA_DealerProgramCode from "@salesforce/label/c.gc_CVA_DealerProgramCode";
import gc_CVA_NACDProgramCode from "@salesforce/label/c.gc_CVA_NACDProgramCode";
import gc_CVA_CVA_Country_Tax from "@salesforce/label/c.gc_CVA_CVA_Country_Tax";
import gc_CVA_DealerDiscount from "@salesforce/label/c.gc_CVA_DealerDiscount";
import gc_CVA_CityTax from "@salesforce/label/c.gc_CVA_CityTax";
import gc_CVA_NACDMerchandising from "@salesforce/label/c.gc_CVA_NACDMerchandising";
import gc_CVA_DistrictTax from "@salesforce/label/c.gc_CVA_DistrictTax";
import gc_CVA_CustomerBillable from "@salesforce/label/c.gc_CVA_CustomerBillable";
import gc_CVA_PriceValidation from "@salesforce/label/c.gc_CVA_PriceValidation";
import gc_CVA_Billing_Party_Validation from "@salesforce/label/c.gc_CVA_Billing_Party_Validation";
import gc_CVA_TotalTaxes from "@salesforce/label/c.gc_CVA_TotalTaxes";
import gc_CVA_BillingPartyTotal from "@salesforce/label/c.gc_CVA_BillingPartyTotal";
import gc_CVA_ValidationBalance from "@salesforce/label/c.gc_CVA_ValidationBalance";

import STAGING_OBJECT from "@salesforce/schema/CVA_EBS_Staging__c";
import Price_Adjustment_Reason from "@salesforce/schema/CVA_EBS_Staging__c.Customer_Price_Adjustment_Reason__c";
import Internal_Adjustment_Reason from "@salesforce/schema/CVA_EBS_Staging__c.Internal_Adjustment_Reason__c";
import Revenue_Adjustment_Reason from "@salesforce/schema/CVA_EBS_Staging__c.Revenue_Adjustment_Reason__c";
import Sales_Tax_Adjustment_Reason from "@salesforce/schema/CVA_EBS_Staging__c.Sales_Tax_Adjustment_Reason__c";

export default class Gc_CVA_StagingQuoteDetailsScreen extends NavigationMixin(
  LightningElement
) {
  stagingRecord;
  @api recordId;
  cvaPrice;
  customerDeposit;
  currentOraclePrice;
  customerPriceAdjustment;
  revenueAdjustment;
  internalAdjustment;
  salesTaxAdjustment;
  cvaStateTax = 0.0;
  fpdDiscount;
  cvaCountyTax;
  dealerDiscount;
  cvaCityTax;
  nacdMerch;
  cvaDisttTax;
  customerBillable;
  cvaTotalTaxes;
  billingPartyTotal;
  cvaPriceValidation;
  billingPartyValidation;
  validationBalance;
  disableSaveExit = true;
  invalidCustomerPriceAdjustmentError = false;
  invalidRevenueAdjustmentReason = false;
  invalidInternalAdjustmentReason = false;
  invalidSalesTaxAdjustmentReason = false;
  equipmentPrice = 0;
  showSpinner = false;
  showPrevious = true;
  showNext = false;
  isCapitalStreamQuote = false;

  programCodes = {
	CFSCProgramCode : "",
	DealerProgramCode : "",
	NACDProgramCode : ""
  }
  stagingReasons = {
	customerPriceAdjustmentReason : "",
	revenueAdjustmentReason : "",
	internalAdjustmentReason : "",
	salesTaxAdjustmentReason : ""
  };

  @track stagingReasonDefaults = {};

  label = {
    gc_CVA_Reason_Error,
    gc_CVA_CustomerDeposit,
    gc_CVA_CurrentOraclePrice,
    gc_CVA_CustomerPriceAdjustment,
    gc_CVA_Customer_Price_Adjustment_Reason,
    gc_CVA_Revenue_Adjustment,
    gc_CVA_RevenueAdjustmentReason,
    gc_CVA_InternalAdjustment,
    gc_CVA_InternalAdjustmentReason,
    gc_CVA_SalesTaxAdjustment,
    gc_CVA_SalesTaxAdjustmentReason,
    gc_CVA_StagingStateTax,
    gc_CVA_FPDDiscount,
    gc_CVA_CFSCProgramCode,
    gc_CVA_DealerProgramCode,
    gc_CVA_NACDProgramCode,
    gc_CVA_CVA_Country_Tax,
    gc_CVA_DealerDiscount,
    gc_CVA_CityTax,
    gc_CVA_NACDMerchandising,
    gc_CVA_DistrictTax,
    gc_CVA_CustomerBillable,
    gc_CVA_TotalTaxes,
    gc_CVA_BillingPartyTotal,
    gc_CVA_PriceValidation,
    gc_CVA_Billing_Party_Validation,
    gc_CVA_ValidationBalance,
    gc_CVA_Staging_Price
  };

  @wire(getSetting, {type : "Setting", subType : "StagingReasonDefaults", apexClass : null})
  reasonDefaults({ error, data }) { 
	if(data){
		const stagingReasonDefaults = JSON.parse(data);
		if(stagingReasonDefaults){
			for(let key in stagingReasonDefaults){
				if(this.stagingReasons.hasOwnProperty(key)){
					this.stagingReasonDefaults[key] = stagingReasonDefaults[key];
				}
			}
		}
	}
}
  @wire(getObjectInfo, { objectApiName: STAGING_OBJECT })
  contactInfo;

  @wire(getPicklistValues, {
    recordTypeId: "$contactInfo.data.defaultRecordTypeId",
    fieldApiName: Price_Adjustment_Reason
  })
  priceAdjustmentReasons;
  @wire(getPicklistValues, {
    recordTypeId: "$contactInfo.data.defaultRecordTypeId",
    fieldApiName: Sales_Tax_Adjustment_Reason
  })
  salesTaxAdjustmentReasons;
  @wire(getPicklistValues, {
    recordTypeId: "$contactInfo.data.defaultRecordTypeId",
    fieldApiName: Internal_Adjustment_Reason
  })
  internalAdjustmentReasons;
  @wire(getPicklistValues, {
    recordTypeId: "$contactInfo.data.defaultRecordTypeId",
    fieldApiName: Revenue_Adjustment_Reason
  })
  revenueAdjustmentReasons;

  connectedCallback() {
    getStagingData({ recordId: this.recordId })
      .then((data) => {
		this.stagingRecord = data;
		this.isCapitalStreamQuote = this.stagingRecord[0].Quote_Source__c.toUpperCase()==="CS";
        this.cvaPrice = this.numericValueOf(this.stagingRecord[0].CVA_Price__c);
        this.customerDeposit = this.numericValueOf(this.stagingRecord[0].Customer_Deposit__c);
        this.currentOraclePrice = this.numericValueOf(this.stagingRecord[0].Current_Oracle_Price__c);
        this.customerPriceAdjustment = this.numericValueOf(this.stagingRecord[0].Customer_Price_Adjustment__c);
        this.stagingReasons.customerPriceAdjustmentReason = this.stringValueOf(this.stagingRecord[0].Customer_Price_Adjustment_Reason__c);
        this.revenueAdjustment = this.numericValueOf(this.stagingRecord[0].Revenue_Adjustment__c);
        this.stagingReasons.revenueAdjustmentReason = this.stringValueOf(this.stagingRecord[0].Revenue_Adjustment_Reason__c);
        this.internalAdjustment = this.numericValueOf(this.stagingRecord[0].Internal_Adjustment__c);
        this.stagingReasons.internalAdjustmentReason = this.stringValueOf(this.stagingRecord[0].Internal_Adjustment_Reason__c);
        this.salesTaxAdjustment = this.numericValueOf(this.stagingRecord[0].Sales_Tax_Adjustment__c);
        this.stagingReasons.salesTaxAdjustmentReason = this.stringValueOf(this.stagingRecord[0].Sales_Tax_Adjustment_Reason__c);
        this.cvaStateTax = this.numericValueOf(this.stagingRecord[0].CVA_State_Tax__c);
        this.fpdDiscount = this.numericValueOf(this.stagingRecord[0].FPD_Discount__c);
        this.programCodes.CFSCProgramCode = this.stringValueOf(this.stagingRecord[0].CFSC_Program_Code__c);
        this.programCodes.DealerProgramCode = this.stringValueOf(this.stagingRecord[0].Dealer_Program_Code__c);
        this.programCodes.NACDProgramCode = this.stringValueOf(this.stagingRecord[0].NACD_Program_Code__c);
        this.cvaCountyTax = this.numericValueOf(this.stagingRecord[0].CVA_County_Tax__c);
        this.dealerDiscount = this.numericValueOf(this.stagingRecord[0].Dealer_Discount__c);
        this.cvaCityTax = this.numericValueOf(this.stagingRecord[0].CVA_City_Tax__c);
        this.nacdMerch = this.numericValueOf(this.stagingRecord[0].Merchandising__c);
        this.cvaDisttTax = this.numericValueOf(this.stagingRecord[0].CVA_District_Tax__c);
        this.customerBillable = this.numericValueOf(this.stagingRecord[0].Customer_Cost__c);
        this.cvaTotalTaxes = this.numericValueOf(this.stagingRecord[0].CVA_Total_Taxes__c);
        this.billingPartyTotal = this.fixedValueOf(this.stagingRecord[0].Billing_Party_Total__c);
        this.cvaPriceValidation = this.fixedValueOf(this.stagingRecord[0].CVA_Price_Validation__c);
        this.billingPartyValidation = this.fixedValueOf(this.stagingRecord[0].Billing_Party_Validation__c);
        this.validationBalance = this.fixedValueOf(this.stagingRecord[0].Validation_Balance__c);
        this.disableSaveExit = this.validationBalance*1 === 0 || this.validationBalance == null
            ? false : true;

		if(this.isCapitalStreamQuote){
			this.equipmentPrice = this.numericValueOf(this.stagingRecord[0].CVA_Price__c);
		} else {
			this.equipmentPrice = this.numericValueOf(this.stagingRecord[0].Quote_Name__r.CVA_Equipment_Total_Price__c);
		}
        this.calculateCustomerPriceAdjustment();
      })
      .catch((error) => {
        //console.log(error);
      });
  }

  handlePrevButton() {
    let data = { prevScreen: "displayCVADetailsScreen" };
    const nextScreenEvent = new CustomEvent("prevscreen", { detail: data });
    this.dispatchEvent(nextScreenEvent);
  }

  checkCustomValidations() {
    let customerPriceAdjustment = this.template.querySelector(
      "[data-id='customerPriceAdjustment']"
    );
    let customerPriceAdjustmentReason = this.template.querySelector(
      "[data-id='customerPriceAdjustmentReason']"
    );
    let revenueAdjustment = this.template.querySelector(
      "[data-id='revenueAdjustment']"
    );
    let revenueAdjustmentReason = this.template.querySelector(
      "[data-id='revenueAdjustmentReason']"
    );
    let internalAdjustment = this.template.querySelector(
      "[data-id='internalAdjustment']"
    );
    let internalAdjustmentReason = this.template.querySelector(
      "[data-id='internalAdjustmentReason']"
    );
    let salesTaxAdjustment = this.template.querySelector(
      "[data-id='salesTaxAdjustment']"
    );
    let salesTaxAdjustmentReason = this.template.querySelector(
      "[data-id='salesTaxAdjustmentReason']"
    );
    let cvaPrice = this.template.querySelector("[data-id='cvaPrice']");
    let customerDeposit = this.template.querySelector(
      "[data-id='customerDeposit']"
    );
    let currentOraclePrice = this.template.querySelector(
      "[data-id='currentOraclePrice']"
    );
    let cvaStateTax = this.template.querySelector("[data-id='cvaStateTax']");
    let fpdDiscount = this.template.querySelector("[data-id='fpdDiscount']");
    let cvaCountyTax = this.template.querySelector(
      "[data-id='cvaCountyTax']"
    );
    let dealerDiscount = this.template.querySelector(
      "[data-id='dealerDiscount']"
    );
    let cvaCityTax = this.template.querySelector("[data-id='cvaCityTax']");
    let nacdMerch = this.template.querySelector("[data-id='nacdMerch']");
    let cvaDisttTax = this.template.querySelector("[data-id='cvaDisttTax']");
    let customerBillable = this.template.querySelector(
      "[data-id='customerBillable']"
    );
    if (
      this.numericValueOf(customerPriceAdjustment.value)!==0 &&
      (!customerPriceAdjustmentReason.value ||
        customerPriceAdjustmentReason.value == "None")
    ) {
      customerPriceAdjustmentReason.setCustomValidity(
        this.label.gc_CVA_Reason_Error
      );
      this.invalidCustomerPriceAdjustmentError = true;
	  customerPriceAdjustmentReason.scrollIntoView();
    } else {
      customerPriceAdjustmentReason.setCustomValidity("");
      this.invalidCustomerPriceAdjustmentError = false;
    }
    customerPriceAdjustmentReason.reportValidity();
    if (
      this.numericValueOf(revenueAdjustment.value)!==0 &&
      (!revenueAdjustmentReason.value ||
        revenueAdjustmentReason.value == "None")
    ) {
      revenueAdjustmentReason.setCustomValidity(this.label.gc_CVA_Reason_Error);
      this.invalidAdjustmentReason = true;
	  revenueAdjustmentReason.scrollIntoView();
    } else {
      revenueAdjustmentReason.setCustomValidity("");
      this.invalidAdjustmentReason = false;
    }
    revenueAdjustmentReason.reportValidity();
    if (
      this.numericValueOf(internalAdjustment.value)!==0 &&
      (!internalAdjustmentReason.value ||
        internalAdjustmentReason.value == "None")
    ) {
      internalAdjustmentReason.setCustomValidity(
        this.label.gc_CVA_Reason_Error
      );
      this.invalidInternalAdjustmentReason = true;
	  internalAdjustmentReason.scrollIntoView();
    } else {
      internalAdjustmentReason.setCustomValidity("");
      this.invalidInternalAdjustmentReason = false;
    }
    	internalAdjustmentReason.reportValidity();

    if (
      this.numericValueOf(salesTaxAdjustment.value)!==0 &&
      (!salesTaxAdjustmentReason.value ||
        salesTaxAdjustmentReason.value == "None")
    ) {
      salesTaxAdjustmentReason.setCustomValidity(
        this.label.gc_CVA_Reason_Error
      );
      this.invalidSalesTaxAdjustmentReason = true;
	  salesTaxAdjustmentReason.scrollIntoView();
    } else {
      salesTaxAdjustmentReason.setCustomValidity("");
      this.invalidSalesTaxAdjustmentReason = false;
    }
    salesTaxAdjustmentReason.reportValidity();
    if (
      !this.invalidSalesTaxAdjustmentReason &&
      !this.invalidSalesTaxAdjustmentReason &&
      !this.invalidInternalAdjustmentReason &&
      !this.invalidCustomerPriceAdjustmentError
    ) {
      let priceValues = {
        revenueAdjustment: revenueAdjustment.value,
        revenueAdjustmentReason: revenueAdjustmentReason.value,
        customerPriceAdjustment: customerPriceAdjustment.value,
        customerPriceAdjustmentReason: customerPriceAdjustmentReason.value,
        internalAdjustment: internalAdjustment.value,
        internalAdjustmentReason: internalAdjustmentReason.value,
        salesTaxAdjustment: salesTaxAdjustment.value,
        salesTaxAdjustmentReason: salesTaxAdjustmentReason.value,
        cvaPrice: cvaPrice.value,
        customerDeposit: customerDeposit.value,
        currentOraclePrice: currentOraclePrice.value,
        cvaStateTax: cvaStateTax.value,
        fpdDiscount: fpdDiscount.value,
        cvaCountyTax: cvaCountyTax.value,
        dealerDiscount: dealerDiscount.value,
        cvaCityTax: cvaCityTax.value,
        nacdMerch: nacdMerch.value,
        cvaDisttTax: cvaDisttTax.value,
        customerBillable: customerBillable.value,
		NACDProgramCode: this.programCodes.NACDProgramCode,
		CFSCProgramCode: this.programCodes.CFSCProgramCode,
		DealerProgramCode: this.programCodes.DealerProgramCode
      };
      this.savePriceDetails(priceValues);
    }
  }

  savePriceDetails(priceValues) {
	this.showSpinner = true;
    savePriceDetails({
      values: JSON.stringify(priceValues),
      recordId: this.recordId
    })
      .then((result) => {
        this.navigateToRecordPage();
      })
      .catch((error) => {
        this.dispatchEvent(
          new ShowToastEvent({
            title: "Error updating record",
            message: error.body.message,
            variant: "error"
          })
        );
      })
	  .finally(()=>{
		this.showSpinner = false;
	  })
  }

  navigateToRecordPage() {
    let sfdcBaseURL = window.location.origin;
    window.open(sfdcBaseURL + "/" + this.recordId, "_self");
  }

  handleInternalAdjustment(event) {
    const fieldId = event.target.dataset.id;
    const fieldValue = this.numericValueOf(event.target.value);
    if (fieldId === "internalAdjustment") {
      this.internalAdjustment = fieldValue;
      this.defaultInputValues(fieldId, fieldValue);
    }
    this.billingPartyValidation =
		this.fixedValueOf(
			this.fixedValueOf(this.internalAdjustment) + this.fixedValueOf(this.billingPartyTotal)
		);		
    this.calculateVAlidationBalance();
  }

  handleTaxChange(event) {
    const fieldId = event.target.dataset.id;
    const fieldValue = this.numericValueOf(event.target.value);

    if (fieldId === "cvaCityTax") {
      this.cvaCityTax = fieldValue;
      this.defaultInputValues(fieldId, fieldValue);
    } else if (fieldId === "cvaStateTax") {
      this.cvaStateTax = fieldValue;
      this.defaultInputValues(fieldId, fieldValue);
    } else if (fieldId === "cvaDisttTax") {
      this.cvaDisttTax = fieldValue;
      this.defaultInputValues(fieldId, fieldValue);
    } else if (fieldId === "cvaCountyTax") {
      this.cvaCountyTax = fieldValue;
      this.defaultInputValues(fieldId, fieldValue);
    }

    this.calculateTotalTax();
  }

  defaultInputValues(fieldId, fieldValue) {
    if (fieldId === "cvaStateTax" && !fieldValue) {
      this.cvaStateTax = 0;
      this.template.querySelector("[data-id='cvaStateTax']").value = 0;
    } else if (fieldId === "cvaPrice" && !fieldValue) {
      this.cvaPrice = 0;
      this.template.querySelector("[data-id='cvaPrice']").value = 0;
    } else if (fieldId === "customerDeposit" && !fieldValue) {
      this.customerDeposit = 0;
      this.template.querySelector("[data-id='customerDeposit']").value = 0;
    } else if (fieldId === "customerPriceAdjustment" && !fieldValue) {
      this.customerPriceAdjustment = 0;
      this.template.querySelector(
        "[data-id='customerPriceAdjustment']"
      ).value = 0;
    } else if (fieldId === "revenueAdjustment" && !fieldValue) {
      this.revenueAdjustment = 0;
      this.template.querySelector("[data-id='revenueAdjustment']").value = 0;
    } else if (fieldId === "internalAdjustment" && !fieldValue) {
      this.internalAdjustment = 0;
      this.template.querySelector("[data-id='internalAdjustment']").value = 0;
    } else if (fieldId === "salesTaxAdjustment" && !fieldValue) {
      this.salesTaxAdjustment = 0;
      this.template.querySelector("[data-id='salesTaxAdjustment']").value = 0;
    } else if (fieldId === "cvaCountyTax" && !fieldValue) {
      this.cvaCountyTax = 0;
      this.template.querySelector("[data-id='cvaCountyTax']").value = 0;
    } else if (fieldId === "cvaCityTax" && !fieldValue) {
      this.cvaCityTax = 0;
      this.template.querySelector("[data-id='cvaCityTax']").value = 0;
    } else if (fieldId === "cvaDisttTax" && !fieldValue) {
      this.cvaDisttTax = 0;
      this.template.querySelector("[data-id='cvaDisttTax']").value = 0;
    } else if (fieldId === "fpdDiscount" && !fieldValue) {
      this.fpdDiscount = 0;
      this.template.querySelector("[data-id='fpdDiscount']").value = 0;
    } else if (fieldId === "dealerDiscount" && !fieldValue) {
      this.dealerDiscount = 0;
      this.template.querySelector("[data-id='dealerDiscount']").value = 0;
    } else if (fieldId === "nacdMerch" && !fieldValue) {
      this.nacdMerch = 0;
      this.template.querySelector("[data-id='nacdMerch']").value = 0;
    } else if (fieldId === "customerBillable" && !fieldValue) {
      this.customerBillable = 0;
      this.template.querySelector("[data-id='customerBillable']").value = 0;
    }
	this.setPriceAdjustmentReason(fieldId, fieldValue);
  }

  calculateTotalTax() {
    this.cvaTotalTaxes =
		this.fixedValueOf(this.cvaCityTax) +
		this.fixedValueOf(this.cvaStateTax) +
		this.fixedValueOf(this.cvaDisttTax) +
		this.fixedValueOf(this.cvaCountyTax)
	;
    // this.cvaPriceValidation =
    //   this.cvaPrice +
    //   this.cvaTotalTaxes +
    //   this.salesTaxAdjustment +
    //   this.revenueAdjustment;

    this.calculatePriceValidation();
  }

  handleBillingPartyTotalChange(event) {
    const fieldId = event.target.dataset.id;
	const fieldValueRaw = event.target.value;
    const fieldValue = this.numericValueOf(fieldValueRaw);
    if (fieldId === "fpdDiscount") {
      this.fpdDiscount = fieldValue;
      this.defaultInputValues(fieldId, fieldValue);
    } else if (fieldId === "dealerDiscount") {
      this.dealerDiscount = fieldValue;
      this.defaultInputValues(fieldId, fieldValue);
    } else if (fieldId === "nacdMerch") {
      this.nacdMerch = fieldValue;
      this.defaultInputValues(fieldId, fieldValue);
    } else if (fieldId === "customerBillable") {
      this.customerBillable = fieldValue;
      this.defaultInputValues(fieldId, fieldValue);
    }
    this.calculateBillingPartyTotal();
  }

  handleInputFocus(event){
	if(event.target.value==0){
		event.target.value = "";
	}
  }
  handleInputBlur(event){
	if(event.target.value===""||event.target.value===null){
		event.target.value = "0";
	}
  }

  calculateBillingPartyTotal() {
    this.billingPartyTotal =
		this.fixedValueOf(this.fpdDiscount) +
		this.fixedValueOf(this.dealerDiscount) +
		this.fixedValueOf(this.nacdMerch) +
		this.fixedValueOf(this.customerBillable)
	;

    this.billingPartyValidation =
		this.numericValueOf(this.internalAdjustment) + this.numericValueOf(this.billingPartyTotal);

    this.calculateVAlidationBalance();
  }

  handleCVAPriceValidationChange(event) {
    const fieldId = event.target.dataset.id;
    const fieldValue = this.numericValueOf(event.target.value);

    if (fieldId === "cvaPrice") {
      this.cvaPrice = fieldValue;
      this.defaultInputValues(fieldId, fieldValue);
      this.calculateCustomerPriceAdjustment();
    } else if (fieldId === "cvaTotalTaxes") {
      this.cvaTotalTaxes = fieldValue;
    } else if (fieldId === "salesTaxAdjustment") {
      this.salesTaxAdjustment = fieldValue;
	  if(!this.salesTaxAdjustmentReason){
		this.salesTaxAdjustmentReason = this.priceAdjustmentReasons.salesTaxAdjustmentReason;
	  }
      this.defaultInputValues(fieldId, fieldValue);
    } else if (fieldId === "revenueAdjustment") {
      this.revenueAdjustment = fieldValue;
	  if(!this.revenueAdjustmentReason){
		this.revenueAdjustmentReason = this.priceAdjustmentReasons.revenueAdjustmentReason;
	  }
      this.defaultInputValues(fieldId, fieldValue);
    }
    this.calculatePriceValidation();
  }

  checkIfReasonIsNeeded(event){
	const fieldId = event.target.dataset.id;
	const isValidField = this.stagingReasons.hasOwnProperty(fieldId);
	if(isValidField){
		const parentFieldId = fieldId.replace(/Reason$/,'');
		const parentValue = this.numericValueOf(this.template.querySelector("[data-id='" + parentFieldId + "']").value);
		if(parentValue===0){
			this.stagingReasons[fieldId] = "";
			event.target.value = "";
		}
	}
  }

  calculateCustomerPriceAdjustment() {
    this.customerPriceAdjustment = this.fixedValueOf(this.cvaPrice) - this.fixedValueOf(this.currentOraclePrice);
	this.setPriceAdjustmentReason('customerPriceAdjustment', this.customerPriceAdjustment);
  }

  calculatePriceValidation() {
    this.cvaPriceValidation =
		this.fixedValueOf(
			this.fixedValueOf(this.cvaPrice) +
			this.fixedValueOf(this.cvaTotalTaxes) +
			this.fixedValueOf(this.salesTaxAdjustment) +
			this.fixedValueOf(this.revenueAdjustment)
		);
	;
    this.calculateVAlidationBalance();
}

calculateVAlidationBalance() {
    this.validationBalance =
		this.fixedValueOf(
			this.fixedValueOf(this.cvaPriceValidation) - this.fixedValueOf(this.billingPartyValidation)
		);
    this.disableSaveExit = this.validationBalance*1 === 0 ? false : true;
  }

  handleCustomerDeposit(event) {
    // const fieldId = event.target.dataset.id;
    // const fieldValue = parseFloat(event.target.value);
    // this.customerBillable = parseFloat(
    //   this.equipmentPrice + this.customerDeposit
    // );
    // this.defaultInputValues(fieldId, fieldValue);
    const fieldId = event.target.dataset.id;
    const fieldValue = this.numericValueOf(event.target.value);
    if (fieldId === "customerDeposit") {
      this.customerDeposit = fieldValue;
      this.defaultInputValues(fieldId, fieldValue);
    }
    this.handleCustomerBillable();
    this.calculateBillingPartyTotal();
  }

  handleCustomerPriceAdjustment(event) {
    const fieldId = event.target.dataset.id;
    const fieldValue = this.numericValueOf(event.target.value);
    this.defaultInputValues(fieldId, fieldValue);
  }

  handleCustomerBillable() {
    this.customerBillable = this.numericValueOf(this.equipmentPrice) + this.numericValueOf(this.customerDeposit);
  }

  handleProgramCodeChange(event){
	const fieldId = event.target.dataset.id;
	const fieldValue = event.target.value;
	if(this.programCodes.hasOwnProperty(fieldId)){
		this.programCodes[fieldId] = fieldValue;
	}
  }

  numericValueOf(numericString){
	return (isNaN(parseFloat(numericString))) ? 0 : parseFloat(numericString);
  }

  stringValueOf(inputValue){
	return (inputValue===null || inputValue===undefined) ? "" : inputValue;
  }

  fixedValueOf(numericString, decimalPlaces){
	if(!decimalPlaces && decimalPlaces!==0){
		decimalPlaces = 2;
	}
	return this.numericValueOf(numericString).toFixed(decimalPlaces) * 1;
  }

  setPriceAdjustmentReason(fieldId, fieldValue){
	const fieldMap = {
		'customerPriceAdjustment':'customerPriceAdjustmentReason',
		'revenueAdjustment':'revenueAdjustmentReason',
		'internalAdjustment':'internalAdjustmentReason', 
		'salesTaxAdjustment':'salesTaxAdjustmentReason'
	};
	if(fieldMap.hasOwnProperty(fieldId)){
		let reasonName = fieldMap[fieldId];
		fieldValue = this.numericValueOf(fieldValue);
		let curVal = this.stagingReasons[reasonName];
		let defaultValue = this.stagingReasonDefaults[reasonName];
		if(fieldValue!==0){
			if(!curVal){ // if the current value is blank
				this.stagingReasons[reasonName] = defaultValue;
				this.template.querySelector("[data-id='" + reasonName +"']").value = defaultValue;
			}
		} else {
			if(curVal){ // if the current value is not blank
				this.stagingReasons[reasonName] = "";
				this.template.querySelector("[data-id='" + reasonName +"']").value = "";
			}
		}
	}
  }
  
  get recordFormClass(){
	if(this.showSpinner){
		return "slds-hidden";
	} else {
		return "";
	}
  }
}