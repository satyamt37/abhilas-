import { LightningElement, api, wire,track } from 'lwc';

import accModalOtherValue from '@salesforce/label/c.GC_OCA_OnlineCreditApplicationAccModalOtherValue';
// import SERVICE_IMAGES from "@salesforce/resourceUrl/GC_OCA_Images";
import getOCAUrl from '@salesforce/apex/GC_OCA_CommonUtils.getOCAUrl';
import getAUOCAUrl from '@salesforce/apex/GC_OCA_CommonUtils.getAUOCAUrl';
import getUSOCAUrl from '@salesforce/apex/GC_OCA_CommonUtils.getUSOCAUrl';
import getAccountList from '@salesforce/apex/GC_OCA_CommonUtils.getUserAccountList';
import getAccountModelCountrySetting from '@salesforce/apex/GC_OCA_CommonUtils.getAccountModelCountrySetting';
import getSelectedAccount from '@salesforce/apex/GC_OCA_CommonUtils.getSelectedAccount';
import getCurrentUserCountry from '@salesforce/apex/GC_OCA_CommonUtils.getCurrentUserCountry';
import recommendedLabel from '@salesforce/label/c.GC_OCA_RecommendedLabel';
import GC_CA_CreditApplications from '@salesforce/label/c.GC_CA_CreditApplications';
import GC_OCALand_NewApplicationBtn from '@salesforce/label/c.GC_OCALand_NewApplicationBtn';
import GC_OCA_Button_Label_Next from '@salesforce/label/c.GC_OCA_Button_Label_Next';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import fetchSupportedTileDetails from '@salesforce/apex/GC_OCA_CommonUtils.getSupportedRecordTypes'; 
const tileArray = ['tile1','tile2', 'tile3','tile4'];

export default class GC_OCA_DualOCA extends LightningElement {
    // serviceImageResourceTile1 = SERVICE_IMAGES + '/images/credit-card.png';
    // serviceImageResourceTile2 = SERVICE_IMAGES + '/images/machine-tractor.png';
    // catLogo = SERVICE_IMAGES + '/images/White-Cat-Logo.jpg';
    navigateToUrl = '';
    ocaUrlResult;
    ocaAUUrlResult;
    recordType = '';
    isAccountModalOpen = false;
    isLoading = false;
    accOptions = null;
    existingAccount = false;
    @track isEquipmentSelected = false;
    @track isPartsServiceSelected = false;
    @track isWorkToolsSelected = false;
    @track isTooltipOpen = false;
    isRentalSelected = false;
    portalCountry = '';
    @api displaySubmittedApplication;
    @api oca;
    @api owners;
    @api user;
    @api enableNewUIDesign = false;
    @api isTilePage;
    displaydealertncmodel = false;
    isFirstRender = true;  // Flag to run only once

    // hideRecommended = false; // Hide "Recommended" title if true - 64213 story
    // countryChecked = false; // Set to true once user's country check is completed - 64213 story

    screenDetails= [];
    screenName = 'OCA Landing Page';
    ocaType ='catcard';

    labels = {
        recommendedLabel, // Added as part of 64213 story
        GC_CA_CreditApplications,
        GC_OCALand_NewApplicationBtn,
        GC_OCA_Button_Label_Next
    };

    get isnextDisabled() {
        return this.navigateToUrl == '';
    }

    connectedCallback() {

        this.getOCALandingPageCountry();

        
        // this.fetchOCAUrl();
        // this.fetchAUOCAUrl();
        this.enableDealerAccountModel();
        // this.setRecommendedVisibility(); // Added as part of the 64213 story
        this.displaySupportedTileDetails();
         console.log('Check oca');
        // console.log('Active applictaion Component - OCA ', JSON.parse(JSON.stringify(this.oca)));
        // console.log('Active applictaion Component - owners ',  JSON.parse(JSON.stringify(this.owners)));
        // console.log('Active applictaion Component - user ',  JSON.parse(JSON.stringify(this.user)));
          //Changes of US 99841 
           
    }

    get checkInProgressOCAExist() {
        if(this.isTilePage) {
            return this.oca != undefined && this.owners != undefined && this.owners.length > 0 && this.oca.Status__c == 'Waiting on Co-Applicants';
        }
        return this.oca != undefined;
    }

    get displayContinueAndSubmittedSection() {
        return (this.enableNewUIDesign && (this.displaySubmittedApplication || this.checkInProgressOCAExist));
    }

// to keep box highlighted when page is load 
     get tile1Class(){
        let baseClass = 'section-passive-tile4 slds-tabs_card tile1';
        if (this.isEquipmentSelected) {
         return this.isEquipmentSelected ? baseClass + ' section-active' : baseClass;
        }
        return baseClass;

     }
      get tile3Class(){
        let baseClass = 'section-passive-tile4 slds-tabs_card tile3';
            if (this.isWorkToolsSelected) {
         return this.isWorkToolsSelected ? baseClass + ' section-active' : baseClass;
        }
        return baseClass;

      }
       get tile2Class(){
        let baseClass = 'section-passive-tile4 slds-tabs_card tile2';
          if (this.isPartsServiceSelected) {
         return this.isPartsServiceSelected ? baseClass + ' section-active' : baseClass;
        }
        return baseClass;

       }
         get tile4Class(){
        let baseClass = 'section-passive-tile4 slds-tabs_card tile4';
          if (this.isRentalSelected) {
          return this.isRentalSelected ? baseClass + ' section-active' : baseClass;
         }
         return baseClass;

         }
       


    getOCALandingPageCountry() {
        getCurrentUserCountry()
            .then(result => {
                // console.log('Check Portal Country', result);
                this.portalCountry = result;
                if(this.portalCountry == 'US') {
                    this.fetchUSOCAUrl();
                 
                } else if (this.portalCountry == 'AU') {
                    this.fetchAUOCAUrl();
                } else {
                    this.fetchOCAUrl();
                }

            })
            .catch(error => {
                // console.log('Something wrong with getCurrentUserCountry ' + error);
            });
    }
    renderedCallback() {
        
      if (this.isFirstRender) {
            this.isFirstRender = false;
            this.setDefaultFlag();
        }
    }
    
     setDefaultFlag(){
         if(this.portalCountry == 'US') {
            this.isEquipmentSelected = true;
            this.isPartsServiceSelected = true;
            this.isWorkToolsSelected = true; 
             this.isRentalSelected = true;
               this.navigateToUrl = this.ocaAUUrlResult.allOCA;
                this.recordType = 'Dual';
                console.log('in 123');
         }
     }
    
          
            
     
    //Added by Ashwini K - This function will return the landing page setup from custom mdt - Credit App detail
    displaySupportedTileDetails() {
        fetchSupportedTileDetails({
                    screenName: this.screenName,
                    ocaType: this.ocaType
        
                }).then(result => {
                    // console.log('check result =' + JSON.stringify(result));
                    this.screenDetails = result;

                }).catch(error => {
                    // console.log('initializeScreen error--'+error);
                    // console.log('initializeScreen error--'+JSON.stringify(error));
                });
    }

    // Added by Ashwini K to fetch OCA URLs
    fetchOCAUrl() {
        getOCAUrl()
            .then(result => {
                this.ocaUrlResult = result;
            })
            .catch(error => {
                // Handle error if needed
                // console.error('Error fetching OCA URL:', error);
            });
    }

    fetchAUOCAUrl() {
        getAUOCAUrl()
            .then(result => {
                this.ocaAUUrlResult = result;
            })
            .catch(error => {
                // Handle error if needed
                // console.error('Error fetching OCA URL:', error);
            });
    }

    fetchUSOCAUrl() {
        getUSOCAUrl()
            .then(result => {
                this.ocaAUUrlResult = result;
                this.setDefaultFlag();

            })
            .catch(error => {
                // Handle error if needed
                // console.error('Error fetching OCA URL:', error);
            });
    }

    serviceSelectionHandler(event) {
        var clickedTile = event.currentTarget.name;
        this.template.querySelector('.' + clickedTile).classList.add('section-active');

        if(clickedTile != 'tile4'){
            tileArray.forEach(tile => {    
                if (tile != clickedTile && tile !='tile4') {
                    this.template.querySelector('.' + tile).classList.remove('section-active');
                }
            });
        }

        // Added by Ashwini K to Use dynamically received OCA URLs
        if (clickedTile === 'tile1') {
            this.navigateToUrl = this.ocaUrlResult.retailOCA;
            this.recordType = 'retail';
        } else if (clickedTile === 'tile2') {
            this.navigateToUrl = this.ocaUrlResult.catCardOCA;
            this.recordType = 'CatCard';
        } else if (clickedTile === 'tile3' ||clickedTile === 'tile4') {
            this.navigateToUrl = this.ocaUrlResult.dualOCA;
            this.recordType = 'Dual';
        }
    }
    //START : Added by Aishwarya
    get equipmentSelectedClass() {
        return this.isEquipmentSelected ? 'tile-selected' : '';
    }
    get partsServiceSelectedClass() {
        return this.isPartsServiceSelected ? 'tile-selected' : '';
    }
    get workToolsSelectedClass() {
        return this.isWorkToolsSelected ? 'tile-selected' : '';
    }
    get rentalSelectedClass() {
        return this.isRentalSelected ? 'tile-selected' : '';
    }
    get allSelected() {
        if(this.portalCountry == 'US') {
            return this.isEquipmentSelected && this.isPartsServiceSelected && this.isWorkToolsSelected && this.isRentalSelected;
        }
        return this.isEquipmentSelected && this.isPartsServiceSelected && this.isWorkToolsSelected;
    }

    get tooltipClass() {
        return this.isTooltipOpen ? 'slds-show' : 'slds-hide';
    }

    serviceSelectionHandlerTest(event) {
        const type = event.currentTarget.dataset.financingType;
   
        const checkbox = event.currentTarget.querySelector('.tile-checkbox');
     
        if (checkbox) {
            checkbox.checked = !checkbox.checked;
            checkbox.dispatchEvent(new CustomEvent('change'));
        }
    }
    
handleCheckboxChange(event) {
    const type = event.target.dataset.type;
    const isChecked = event.target.checked;

    // Update state and apply class for ONLY the clicked tile
    switch (type) {
        case 'equipment':
            this.isEquipmentSelected = isChecked;
            this.updateTileClass('tile1', isChecked);
            break;
        case 'parts-service':

            this.isPartsServiceSelected = isChecked;
            this.updateTileClass('tile2', isChecked);
            break;
        case 'work-tools':
            this.isWorkToolsSelected = isChecked;
            this.updateTileClass('tile3', isChecked);
            break;
        case 'Rental':
            this.isRentalSelected = isChecked;
            this.updateTileClass('tile4', isChecked);
            break;
    }
     if(this.portalCountry == 'AU') {
                this.handleOCATypeSelectionAU();
            } else if(this.portalCountry == 'US') {
                this.handleOCATypeSelectionUS();
            }
  }

// ✅ Separate method to update class
      updateTileClass(tileClass, isChecked) {
    const tileElement = this.template.querySelector('.' + tileClass);

    if (tileElement) {
        if (isChecked) {
            tileElement.classList.add('section-active');
        } else {
            tileElement.classList.remove('section-active');
        }
      }      
           
     }

    
    handleOCATypeSelectionAU() {
        const anySelected = this.isEquipmentSelected || this.isPartsServiceSelected || this.isWorkToolsSelected;
        if (anySelected) {
            if (this.isEquipmentSelected && this.isPartsServiceSelected && this.isWorkToolsSelected) {
                this.navigateToUrl = this.ocaAUUrlResult.allOCA;
                this.recordType = 'Dual';
            } else if (this.isEquipmentSelected && this.isWorkToolsSelected) {
                this.navigateToUrl = this.ocaAUUrlResult.equipmentWorkOCA;
                this.recordType = 'Dual';
                //  console.log('Equipment and Work Tools selected');
            } else if (this.isPartsServiceSelected && this.isWorkToolsSelected) {
                this.navigateToUrl = this.ocaAUUrlResult.partWorkOCA;
                this.recordType = 'Dual';
                // console.log('Parts Service and Work Tools selected');
            } else if (this.isEquipmentSelected && this.isPartsServiceSelected) {
                this.navigateToUrl = this.ocaAUUrlResult.equipmentPartOCA;
                this.recordType = 'Dual';
                // console.log('Equipment and Parts Service selected');
            } else if (this.isEquipmentSelected) {
                this.navigateToUrl = this.ocaAUUrlResult.equipmentOCA;
                this.recordType = 'Dual';
                // console.log('Only Equipment selected');
            } else if (this.isPartsServiceSelected) {
                this.navigateToUrl = this.ocaAUUrlResult.partServiceOCA;
                this.recordType = 'Dual';
                // console.log('Only Parts Service selected');
            } else if (this.isWorkToolsSelected) {
                this.navigateToUrl = this.ocaAUUrlResult.workToolOCA;
                this.recordType = 'Dual';
                //  console.log('Only Work Tools selected');
            } else if (this.isRentalSelected) {
                this.navigateToUrl = this.ocaAUUrlResult.rentalOCA;
                this.recordType = 'Dual';
                //  console.log('Only Rental selected');
            }
        } else {
            // If NONE of the options are selected, clear the navigation state
            this.navigateToUrl = '';
        }
    }

    handleOCATypeSelectionUS() {
        const anySelected = this.isEquipmentSelected || this.isPartsServiceSelected || this.isWorkToolsSelected || this.isRentalSelected;
        if (anySelected) { 
            if(this.isEquipmentSelected && this.isPartsServiceSelected && this.isWorkToolsSelected && this.isRentalSelected) {
                this.navigateToUrl = this.ocaAUUrlResult.allOCA;
                this.recordType = 'Dual';
            } else if (this.isEquipmentSelected && this.isPartsServiceSelected && this.isWorkToolsSelected) {
                this.navigateToUrl = this.ocaAUUrlResult.equipmentPartWorkOCA;
                this.recordType = 'Dual';
            } else if(this.isEquipmentSelected && this.isPartsServiceSelected && this.isRentalSelected) {
                this.navigateToUrl = this.ocaAUUrlResult.equipmentPartRentalOCA;
                this.recordType = 'Dual';
            } else if(this.isEquipmentSelected && this.isWorkToolsSelected && this.isRentalSelected) {
                this.navigateToUrl = this.ocaAUUrlResult.equipmentWorkRentalOCA;
                this.recordType = 'Dual';
            } else if(this.isPartsServiceSelected && this.isWorkToolsSelected && this.isRentalSelected) {
                this.navigateToUrl = this.ocaAUUrlResult.partWorkRentalOCA;
                this.recordType = 'CatCard';
            } else if(this.isEquipmentSelected && this.isPartsServiceSelected) {
                this.navigateToUrl = this.ocaAUUrlResult.equipmentPartOCA;
                this.recordType = 'Dual';
            } else if(this.isEquipmentSelected && this.isWorkToolsSelected) {
                this.navigateToUrl = this.ocaAUUrlResult.equipmentWorkOCA;
                this.recordType = 'Dual';
            } else if(this.isEquipmentSelected && this.isRentalSelected) {
                // Equipment + Rental
                this.navigateToUrl = this.ocaAUUrlResult.equipmentRentalOCA;
                this.recordType = 'Dual';
            } else if(this.isPartsServiceSelected && this.isWorkToolsSelected) {
                // Parts & Service + Work Tools 
                this.navigateToUrl = this.ocaAUUrlResult.partWorkOCA;
                this.recordType = 'CatCard';
            } else if(this.isPartsServiceSelected && this.isRentalSelected) {
                // Parts & Service + Rental 
                this.navigateToUrl = this.ocaAUUrlResult.partRentalOCA;
                this.recordType = 'CatCard';
            } else if(this.isWorkToolsSelected && this.isRentalSelected) {
                // Work Tools + Rental 
                this.navigateToUrl = this.ocaAUUrlResult.workRentalOCA;
                this.recordType = 'CatCard';
            } else if(this.isEquipmentSelected) {
                // Equipment 
                this.navigateToUrl = this.ocaAUUrlResult.equipmentOCA;
                this.recordType = 'Retail';
            } else if(this.isPartsServiceSelected) {
                // Parts & Service 
                this.navigateToUrl = this.ocaAUUrlResult.partServiceOCA;
                this.recordType = 'CatCard';
            } else if(this.isWorkToolsSelected) {
                // Work Tools 
                this.navigateToUrl = this.ocaAUUrlResult.workToolOCA;
                this.recordType = 'CatCard';
            } else if(this.isRentalSelected) {
                // Rental
                this.navigateToUrl = this.ocaAUUrlResult.rentalOCA;
                this.recordType = 'CatCard';
            } 
        } else {
            this.navigateToUrl = '';
        }
    }

        handleSelectAllChange(event) {
            const isChecked = event.target.checked;

            this.isEquipmentSelected = isChecked;
            this.isPartsServiceSelected = isChecked;
            this.isWorkToolsSelected = isChecked; 
        
            const tileClasses = ['tile1', 'tile2', 'tile3'];

            if(this.portalCountry == 'US') {
                this.isRentalSelected = isChecked;
                tileClasses.push('tile4');
            }
        
            tileClasses.forEach(tileClass => {
                const tileElement = this.template.querySelector('.' + tileClass);
                if (tileElement) {
                    if (isChecked) {
                        tileElement.classList.add('section-active');
                    } else {
                        tileElement.classList.remove('section-active');
                    }
                }
            });
        
            if (isChecked) {
                this.navigateToUrl = this.ocaAUUrlResult.allOCA;
                   // console.log('I am here inside  all checkbox');
                this.recordType = 'Dual';
            } else {
                this.navigateToUrl = '';
            }
        }
    //END : Added by Aishwarya
    navigateToApplication() {
        if (this.accOptions != null) {
            this.isAccountModalOpen = true;
        } else {
            window.open(this.navigateToUrl, '_self');
        }
    }

    openAccountModal() {
        this.isAccountModalOpen = true;
    }

    handleAccountModal(event) {
        // console.log('event.detail --' +JSON.stringify(event.detail));
        if (event.detail.buttonClicked === 'Cancel') {
            this.isAccountModalOpen = false;
        }
        if (event.detail.buttonClicked == 'Continue') {
            // console.log('event.detail --' +JSON.stringify(event.detail.selectedAccValue));
            this.isLoading = true;
            this.isAccountModalOpen = false;
            getSelectedAccount({
                selectedAccount: event.detail.selectedAccValue,
                recordType: this.recordType
            })
                .then((result) => {
                    //console.log('result 111' +result);
                    window.open(this.navigateToUrl, '_self');
                    this.isLoading = false;
                })
                .catch((error) => {
                    // console.log('in error'+JSON.stringify(error));
                    this.isLoading = false;
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Error',
                            message: 'Something went wrong. please contact your system admin',
                            variant: 'error',
                        }),
                    );
                });
            // Apex method to send the selected account value to OCA

        }
    }

    enableDealerAccountModel() {
        getAccountModelCountrySetting()
            .then(result => {
                // console.log('enableDealerAccountModel +' + result);
                if (this.accOptions == null && result) {
                    this.populateAccountModalRadioOptions();
                }

            })
            .catch(error => {
                //console.log(error)
            });
    }
    //Commented out its moved to custom mdt
    // // Checks the current user's country and hides the "Recommended" label if the country is AU - 64213 story
    // setRecommendedVisibility() {
    //     getCurrentUserCountry()
    //         .then(result => {

    //             if (result === 'AU') {
    //                 this.hideRecommended = true; // Hide "Recommended" title if true - 64213 story
    //                 this.displayAU = true;

    //             }
    //             else {
    //                 this.hideRecommended = false; // Show "Recommended" title if false - 64213 story
    //                 this.countryChecked = true; // Country check is completed - 64213 story
    //                 this.displayAU = false;
    //             }
    //         })
    //         .catch(error => {

    //         });
    // }

    populateAccountModalRadioOptions() {
        getAccountList()
            .then(result => {
                // console.log('populateAccountModalRadioOptions +' + result);
                if (result.length > 0) {
                    this.accOptions = result.map(acr => {
                        return {
                            label: acr.Account.Name,
                            value: acr.AccountId
                        };
                    });
                    this.accOptions.push({ label: accModalOtherValue, value: 'Other' });
                    // console.log('accOptions --' + JSON.stringify(this.accOptions));
                }
            })
            .catch(error => {
                //console.log(error);
            });
    }

}