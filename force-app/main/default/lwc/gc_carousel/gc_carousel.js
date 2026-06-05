import { LightningElement, api, track } from "lwc";
import { NavigationMixin } from "lightning/navigation";
import CarouselImages from "@salesforce/resourceUrl/Carousel_Images";
import getCarousels from "@salesforce/apex/GC_CarouselController.getCarouselSetting";

import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";

const SECOND_INTERVAL = 8;

export default class ExploreNavigation extends NavigationMixin(LightningElement) {
    @api location;

    @track error;
    @track country;
    CarouselsTemplates = [];

    @track hasRendered = true;
    @track position = 0;
    @track navigation = "";
    h4Classes = 'slds-text-title_bold carouselTitle carousel_text1 titleBorder';

    renderedCallback() {
        /*if(this.hasRendered) {
                this._interval = setInterval(() => { 
                    this.position = this.position == this.CarouselsTemplates.length-1 ? 0 : this.position + 1;
                    this.handleclick(null);
                }, 3000);
                this.hasRendered = false;
            }*/
    }
    connectedCallback() {
        loadStyle(this, gC_Ca_Css + "/carousel.css");

        getCarousels({location: this.location}).then((result) => {
            // console.log('carousels', result);
            if (result) {
                //Kevin update for sorting order Order__c
                result.sort((a, b) => a.Order__c - b.Order__c);
                this.CarouselsTemplates = result;
                for (var i = 0; i < result.length; i++) {
                    this.CarouselsTemplates[i].caroselBackground =
                        CarouselImages +
                        "/" +
                        this.CarouselsTemplates[i].Background_Image__c;
                    this.CarouselsTemplates[i].CatCard =
                        CarouselImages + "/" + this.CarouselsTemplates[i].Card_Image__c;
                    this.CarouselsTemplates[i].leftImg =
                        this.CarouselsTemplates[i].CatCard_Position__c == "Left"
                            ? true
                            : false;
                    this.CarouselsTemplates[i].prev = i - 1;
                    this.CarouselsTemplates[i].next = i;
                    this.CarouselsTemplates[i].navigationURL = this.CarouselsTemplates[i].Learn_More_URL__c;
                    this.CarouselsTemplates[i].URLTab = this.CarouselsTemplates[i].URL_Tab__c;

                    if(this.CarouselsTemplates[i].Title_Border_Style__c){
                        this.h4Classes = 'slds-text-title_bold carouselTitle carousel_text1';
                    }
                }
            }
            if (this.hasRendered) {
                this._interval = setInterval(() => {
                    this.position =
                        this.position == this.CarouselsTemplates.length - 1
                            ? 0
                            : this.position + 1;
                    this.handleclick(null);
                }, SECOND_INTERVAL * 1000);
                this.hasRendered = false;
            }
        }).catch((error) => {
            // console.log("In CarouselsTemplates error ");
            // console.log(error);
            //this.isLoaded = true;
        });
    }

    //Pratyu: 22/02/2022
    get hasSingleCarousel() {
        return this.CarouselsTemplates && this.CarouselsTemplates.length == 1;
    }

    get isCarouselTemplateIsNotEmpty() {
        return this.CarouselsTemplates && this.CarouselsTemplates.length > 0;
    }
    //Pratyu: 22/02/2022

    handleNavLeft() {
        if (this.position > 0) {
            this.position -= 1;
            this.handleclick(null);
        }
    }

    handleNavRight() {
        if (this.position < this.CarouselsTemplates.length - 1) {
            this.position += 1;

            this.handleclick(null);
        }
    }

    handleclick(event) {
        if (event) {
            this.position = parseInt(event.currentTarget.dataset.position);
        }

        if (this.isCarouselTemplateIsNotEmpty && !this.hasSingleCarousel) {
            let carouselPanels = this.template.querySelector(
                ".slds-carousel__panels"
            );

            if (carouselPanels != null) {
                carouselPanels.style.transform = `translateX(calc(${this.position} * (-100%)))`;
                // let activeButton = this.template.querySelectorAll('.slds-is-active');
                let activeButton = this.template.querySelectorAll("a");

                if (activeButton != null) {
                    activeButton.forEach(function (item) {
                        if (item.classList.contains("slds-is-active")) {
                            item.classList.remove("slds-is-active");
                        }
                    });
                }

                if (event) {
                    event.currentTarget
                        .querySelector("a")
                        .classList.add("slds-is-active");
                } else {
                    this.template
                        .querySelectorAll("li")
                    [this.position].querySelector("a")
                        .classList.add("slds-is-active");
                }
            }
        }
    }

    //Pratyu: 22/02/2022: Add redirect to navigate configured url
    handleApplyClick = (_e) => {
        let navigationURL = _e.currentTarget.dataset.url;
        let URLTab = _e.currentTarget.dataset.tab;
        if (navigationURL) {
            if (navigationURL == "gc-oca-tab") {
                this.redirectPage(navigationURL);
            } else if (URLTab == "Same Window") { window.open(navigationURL, "_self") }
            else {
                window.open(navigationURL, "_blank");
            }
        }
    };

    redirectPage(pageUrl) {
        const config = {
            type: "comm__namedPage",
            attributes: {
                name: "gc-oca-tab",
            },
        };
        this[NavigationMixin.Navigate](config);
    }
}