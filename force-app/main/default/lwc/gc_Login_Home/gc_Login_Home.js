import { LightningElement, track, wire } from 'lwc';
import { loadStyle } from 'lightning/platformResourceLoader';
import { CurrentPageReference } from 'lightning/navigation';
import GC_Login_Home from '@salesforce/resourceUrl/GC_Login_Home';
import labelAccountTitle from '@salesforce/label/c.GC_Account_Title';
import labelSignInBtn from '@salesforce/label/c.GC_SignIn_Button';
import labelCreateAccountBtn from '@salesforce/label/c.GC_CreateAccount';
import labelAccountInformation from '@salesforce/label/c.GC_Account_Information';
import labelAccountTheme from '@salesforce/label/c.GC_Account_Theme';
import labelDealerLogin from '@salesforce/label/c.GC_Dealer_Login_Link';
import labelFinaceCatMachineryTitle from '@salesforce/label/c.GC_Finance_Cat_Machinery_Title';
import labelWhenOpportunitiesAriseText from '@salesforce/label/c.GC_When_Opportunities_Arise_Text';
import GC_Protect_Your_Investment from '@salesforce/label/c.GC_Protect_Your_Investment';
import GC_Protect_Your_Investment_text from '@salesforce/label/c.GC_Protect_Your_Investment_text';
import shouldDisplayLoginBanner from '@salesforce/apex/GC_Login_HomeController.shouldDisplayLoginBanner';
import getB2CLoginUrl from '@salesforce/apex/GC_Login_HomeController.getB2CLoginUrl';

export default class gc_Login_Home extends LightningElement {
    @track isOverlayOpen = false;
    @track isDealerLoginView = false;
    @track shouldDisplayBanner = false;
    @track isCreateAccountModalOpen = false;
    catLogo = GC_Login_Home + '/CatFi.png';
    signInImage = GC_Login_Home + '/Person.png'; 
    bannerImage = GC_Login_Home + '/BannerCarousel.png';
    // Default to US English, in the future these values will be set dynamically
    countryCode;
    languageCode;
    locale;

    label = {
        accountTitle: labelAccountTitle,
        signInBtn: labelSignInBtn,
        createAccountBtn: labelCreateAccountBtn,
        accountInfo: labelAccountInformation,
		accountTheme: labelAccountTheme,
        dealerLogin: labelDealerLogin,
        finaceCatMachinery: labelFinaceCatMachineryTitle,
        whenOpportunitiesArise: labelWhenOpportunitiesAriseText,
        protectYourInvestment: GC_Protect_Your_Investment,
        protectYourInvestmentText: GC_Protect_Your_Investment_text
    };
    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference && currentPageReference.state) {
            this.countryCode = currentPageReference.state.country;
            this.languageCode = currentPageReference.state.language;
            this.locale = currentPageReference.state.locale;
            console.log('Country: ' + this.countryCode);
            console.log('Language: ' + this.languageCode);
            console.log('locale: ' + this.locale);
        }
    }
    connectedCallback() {
        loadStyle(this, GC_Login_Home + '/gc_AccountSignIn.css')
            .then(() => {
                console.log('Styles loaded successfully');
            })
            .catch(error => {
                console.error('Error loading CSS', error);
            });
        
        // Check if login banner should be displayed for this country
        this.checkBannerDisplay();
        this.loadB2CLoginUrl();

        this.handleScrollLimit = this.enforceScrollLimit.bind(this);
        window.addEventListener('scroll', this.handleScrollLimit, { passive: true });
        window.addEventListener('resize', this.handleScrollLimit);
        requestAnimationFrame(() => this.enforceScrollLimit());
    }

    disconnectedCallback() {
        window.removeEventListener('scroll', this.handleScrollLimit);
        window.removeEventListener('resize', this.handleScrollLimit);
    }

    enforceScrollLimit() {
        // Dealer view has its own layout/footer behavior.
        if (this.isDealerLoginView || window.innerWidth <= 768) {
            return;
        }

        const footerEl = this.template.querySelector('c-gc-_-login-_-footer');
        if (!footerEl) {
            return;
        }

        const footerRect = footerEl.getBoundingClientRect();
        const footerBottomInDocument = window.scrollY + footerRect.bottom;
        const maxScrollY = Math.max(0, Math.ceil(footerBottomInDocument - window.innerHeight));

        if (window.scrollY > maxScrollY) {
            window.scrollTo(0, maxScrollY);
        }
    }

    async checkBannerDisplay() {
        try {
            this.shouldDisplayBanner = await shouldDisplayLoginBanner({ country: this.countryCode });
            console.log('shouldDisplayBanner:', this.shouldDisplayBanner);
        } catch (error) {
            console.error('Error checking banner display:', error);
            this.shouldDisplayBanner = false;
        }
    }
    async loadB2CLoginUrl() {
        try {
            this.b2cLoginUrl = await getB2CLoginUrl();
        } catch (error) {
            console.error('Error loading B2C login URL:', error);
            this.b2cLoginUrl = '';
        }
    }

    get shouldShowSignIn() {
        return !this.isDealerLoginView;
    }

    handleDealerLoginClick(event) {
        event.preventDefault();
        this.isDealerLoginView = true;
        this.isOverlayOpen = false;
    }

    handleSignIn() {
        if (this.b2cLoginUrl) {
            window.open(this.b2cLoginUrl, '_self');
        } else {
            console.error('B2C login URL is not available.');
        }
    }

    toggleOverlay() {
        this.isOverlayOpen = !this.isOverlayOpen;
        const isMobile = window.innerWidth <= 768;

        if (this.isOverlayOpen && isMobile) {
            document.body.style.overflow = 'hidden';
            document.body.style.height = '100vh';
        } else {
            document.body.style.overflow = '';
            document.body.style.height = '';
        }
    }

    handleOpenCreateAccount() {
        this.isCreateAccountModalOpen = true;
        this.isOverlayOpen = false;
        document.body.style.overflow = 'hidden';
        document.body.style.height = '100vh';
    }

    handleCloseCreateAccount() {
        this.isCreateAccountModalOpen = false;
        document.body.style.overflow = '';
        document.body.style.height = '';
    }

    handleCreateAccountOverlayClick(event) {
        if (event.target === event.currentTarget) {
            this.handleCloseCreateAccount();
        }
    }
}