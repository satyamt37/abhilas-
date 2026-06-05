import { LightningElement, api } from "lwc";
export default class Gc_CVA_StagingWizardContainer extends LightningElement {
  @api recordId;
  currentScreen = "quoteDetails";
  nextScreen;
  prevScreen;
  showQuoteDetailsScreen = true;
  showShipToAddressScreen = false;
  showBillToAddressScreen = false;
  showInstallAtAddressScreen = false;
  showCVADetailsScreen = false;
  showPriceDetailsScreen = false;
  stagingRecord;
  shipToAddressData = {};
  showHeliosError;
  handleNextButton(event) {
    this.nextScreen = event.detail.nextScreen;
    if (this.nextScreen === "shipToAddress") {
      this.showShipToAddressScreen = true;
      this.showQuoteDetailsScreen = false;
      this.showHeliosError = event.detail.showHeliosError;
    } else if (this.nextScreen === "billToAddress") {
      this.showShipToAddressScreen = false;
      this.showBillToAddressScreen = true;
    } else if (this.nextScreen === "installAtAddress") {
      this.showBillToAddressScreen = false;
      this.showInstallAtAddressScreen = true;
    } else if (this.nextScreen === "cvaDetailsScreen") {
      this.showInstallAtAddressScreen = false;
      this.showCVADetailsScreen = true;
    } else if (this.nextScreen === "priceDetailsScreen") {
      this.showCVADetailsScreen = false;
      this.showPriceDetailsScreen = true;
    }
  }
  handleUpdatedData(event) {
    if (this.currentScreen === "shipToAddress") {
		const updatedData = event.detail;
		this.shipToAddressData = {
        ...this.shipToAddressData,
        enteredCounty: updatedData.enteredCounty,
        addressId: updatedData.addressId
      };
    }
  }

  displayPrevScreen(event) {
    this.prevScreen = event.detail.prevScreen;
    if (this.prevScreen === "quoteDetails") {
      this.currentScreen = "quoteDetails";
      this.showQuoteDetailsScreen = true;
      this.showShipToAddressScreen = false;
    } else if (this.prevScreen === "shipToAddress") {
      this.currentScreen = "shipToAddress";
      this.showShipToAddressScreen = true;
      this.showBillToAddressScreen = false;
    } else if (this.prevScreen === "billToAddress") {
      this.currentScreen = "billToAddress";
      this.showBillToAddressScreen = true;
      this.showInstallAtAddressScreen = false;
    } else if (this.prevScreen === "installAtAddress") {
      this.currentScreen = "installAtAddress";
      this.showInstallAtAddressScreen = true;
      this.showCVADetailsScreen = false;
    } else if (this.prevScreen === "displayCVADetailsScreen") {
      this.currentScreen = "displayCVADetailsScreen";
      this.showCVADetailsScreen = true;
      this.showPriceDetailsScreen = false;
    }
  }
}