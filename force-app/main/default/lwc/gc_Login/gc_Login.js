import { LightningElement, track} from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import myLogo from '@salesforce/resourceUrl/catfiLogo';
import backgroundImage from '@salesforce/resourceUrl/GC_globalMap';
import GC_GlobalGateway_Header from '@salesforce/label/c.GC_GlobalGateway_Header';
import Region from '@salesforce/label/c.Region';
import GP_Country from '@salesforce/label/c.GP_Country';
import GP_Language from '@salesforce/label/c.GP_Language';
import GC_Select_Region from '@salesforce/label/c.GC_Select_Region';
import GC_Select_a_Country from '@salesforce/label/c.GC_Select_a_Country';
import GP_Select_Language from '@salesforce/label/c.GP_Select_Language';
import 	GC_GlobalGateway_Button from '@salesforce/label/c.GC_GlobalGateway_Button';
import { loadStyle } from "lightning/platformResourceLoader";
import gc_GlobalGatewayCSS from "@salesforce/resourceUrl/gc_GlobalGatewayCSS";
import getGatewayData from '@salesforce/apex/GC_LoginController.getGatewayData';
import getSelectedCountryData from '@salesforce/apex/GC_LoginController.getSelectedCountryData';
import getPathPrefix from '@salesforce/apex/GC_LoginController.getPathPrefix';

export default class Gc_Login extends NavigationMixin (LightningElement) {
    @track isModalOpen = true;
    catLogo = myLogo;
    backgroundImage = backgroundImage;
    @track allRecords = [];
    @track regionOptions = [];
    @track countryOptions = [];
    @track languageOptions = [];
    
    @track selectedRegion = '';
    @track selectedCountry = '';
    @track selectedLanguage = '';
    @track isCountryDisabled = true;
    @track isLanguageDisabled = true;
    @track isButtonDisabled = true;
    countryData;
    pathPrefix;
    labels = {
        GC_GlobalGateway_Header,
        GC_GlobalGateway_Button,
        Region,
        GP_Country,
        GP_Language,
        GP_Select_Language,
        GC_Select_Region,
        GC_Select_a_Country
    };
    connectedCallback(){
          loadStyle(this, gc_GlobalGatewayCSS);
            getGatewayData()
            .then(data => {
                this.allRecords = data;
                const regions = [...new Set(data.map(item => item.region))];
                regions.sort();
                this.regionOptions = regions.map(r => ({ label: r, value: r }));
            })
            .catch(error => {
                console.error('Error fetching gateway data:', error);
            });
            getPathPrefix()
                    .then((result) => {
                        this.pathPrefix = result;
                        //pathPrefix = pathPrefix.replace('/s','');
                        console.log('Path Prefix:', this.pathPrefix);
                    })
                    .catch((error) => {
                        console.error('Error fetching path prefix:', error);
                    });
    }
    
    handleSubmit() {
    console.log('Selected values:', {
        region: this.selectedRegion,
        country: this.selectedCountry,
        language: this.selectedLanguage
    });
    const country = this.selectedCountry;
    const region = this.selectedRegion;
    const language = this.selectedLanguage;
    console.log('Selected constant Language:', language);
    console.log('Selected constant Country:', country);
    console.log('Selected constant Region:', region);
     // Call Apex to get codes + locale
    getSelectedCountryData({ selectedCountry: country, selectedRegion: region, selectedLanguage: language })
        .then(data => {
            console.log('Selected country data:', data);
            this.countryData = data;
            const selectedLanguageLabel = encodeURIComponent(this.selectedLanguage || '');

            // Use the returned codes/locale for navigation
            this[NavigationMixin.Navigate]({
                type: 'standard__webPage',
                attributes: {
                    url: `${this.pathPrefix}/gc-login-home?country=${data.countryCode}&language=${data.languageCode}&locale=${data.locale}&selectedLanguage=${selectedLanguageLabel}`
                }
            });
        })
        .catch(error => {
            console.error('Error fetching country data:', error);
        });
    }
    
   handleChange(event) {
    
        const { name, value } = event.target;
        const combo = this.template.querySelector(`[data-id="${name}Combo"]`);
    if (combo) {
        combo.setCustomValidity('');
        combo.reportValidity();
    }
        if (name === 'region') {
            this.selectedRegion = value;
            this.selectedCountry = '';
            this.selectedLanguage = '';
            this.isCountryDisabled = false;
            this.isLanguageDisabled = true;
            this.isButtonDisabled = true;
            // Filter countries for selected region
            const countries = [...new Set(
                this.allRecords
                    .filter(item => item.region === value)
                    .map(item => item.country)
            )];
            // this.countryOptions = countries.map(c => ({ label: this.capitalizeWords(c), value: c }));
            // this.countryOptions.sort();
            this.countryOptions = countries.map(c => ({ label: this.capitalizeWords(c), value: c })).sort((a, b) => a.label.localeCompare(b.label));
            this.languageOptions = [];
        }

        if (name === 'country') {
            this.selectedCountry = value;
            this.selectedLanguage = '';
            this.isLanguageDisabled = false;
            this.isButtonDisabled = true;
            const languageSet = new Set();

                this.allRecords
                    .filter(item => item.region === this.selectedRegion && item.country === value)
                    .forEach(item => {
                        if (item.language1) languageSet.add(item.language1);
                        if (item.language2) languageSet.add(item.language2);
                        if (item.language3) languageSet.add(item.language3);
                        if (item.language4) languageSet.add(item.language4);
                    });
                
                const languages = Array.from(languageSet);
                this.languageOptions = languages.map(l => ({ label: l, value: l }));
        }

        if (name === 'language') {
            this.selectedLanguage = value;
            this.isButtonDisabled = !(this.selectedRegion && this.selectedCountry && value);
        }
    }
    capitalizeWords(str) {
    //return str.toLowerCase().replace(/\b\w/g, char => char.toUpperCase());
    const exceptions = ['and', 'of', 'the'];
    return str
        .toLowerCase()
        .split(' ')
        .map((word, index) => {
            return exceptions.includes(word) && index !== 0
                ? word
                : word.charAt(0).toUpperCase() + word.slice(1);
        })
        .join(' ');
    }
     
    openModal() {
        this.isModalOpen = true;
    }

    closeModal() {
        this.isModalOpen = false;
    }
}