import { LightningElement, track, wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import labelLoginTheme from '@salesforce/label/c.GC_Dealer_Login_Theme';
import labelLoginNote from '@salesforce/label/c.GC_Dealer_Login_Note';
import labelClickHere from '@salesforce/label/c.GC_Click_Here';
import labelSignInBtn from '@salesforce/label/c.GC_SignIn_Button';
import retrieveLoginUrl from '@salesforce/apex/GC_Dealer_Login_Controller.retrieveLoginUrl';
import GC_Login_Home from '@salesforce/resourceUrl/GC_Login_Home';
import supportEmail from '@salesforce/label/c.GC_Dealer_Support_Email';
export default class Gc_DealerLogin extends LightningElement{
    bannerImage = GC_Login_Home + '/DealerLoginBanner.jpeg';
    @track signInUrl;
    countryCode;
    languageCode;
    locale;
    isDesktopView = false;
    isAtPageBottom = false;

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference && currentPageReference.state) {
            this.countryCode = currentPageReference.state.country;
            this.languageCode = currentPageReference.state.language;
            this.locale = currentPageReference.state.locale;
        }
    }

label = {
        loginTheme: labelLoginTheme,
        loginNote: labelLoginNote,
        linklabel: labelClickHere,
        signInBtn: labelSignInBtn,
    };
    connectedCallback() {
        retrieveLoginUrl().then((data)=>{
            this.signInUrl = data;
        });
        const isDesktop = window.matchMedia('(min-width: 64em)').matches;
        document.documentElement.style.backgroundColor = isDesktop ? '#000000' : '';
        document.body.style.backgroundColor = isDesktop ? '#000000' : '';
        this.applyDesktopViewportLock(isDesktop);

        this.handleWindowResize = this.updateFooterVisibility.bind(this);
        this.handleWindowScroll = this.updateFooterVisibility.bind(this);
        window.addEventListener('resize', this.handleWindowResize);
        window.addEventListener('scroll', this.handleWindowScroll);
        this.updateFooterVisibility();
    }

    disconnectedCallback() {
        document.documentElement.style.backgroundColor = '';
        document.body.style.backgroundColor = '';
        document.documentElement.style.overflow = '';
        document.body.style.overflow = '';
        document.documentElement.style.height = '';
        document.body.style.height = '';
        window.removeEventListener('resize', this.handleWindowResize);
        window.removeEventListener('scroll', this.handleWindowScroll);
    }

    updateFooterVisibility() {
        this.isDesktopView = window.matchMedia('(min-width: 64em)').matches;
        this.applyDesktopViewportLock(this.isDesktopView);
        const scrollPosition = window.scrollY + window.innerHeight;
        const pageHeight = Math.max(
            document.body.scrollHeight,
            document.documentElement.scrollHeight
        );
        this.isAtPageBottom = scrollPosition >= pageHeight - 2;
    }

    applyDesktopViewportLock(isDesktop) {
        if (isDesktop) {
            document.documentElement.style.overflow = 'hidden';
            document.body.style.overflow = 'hidden';
            document.documentElement.style.height = '100%';
            document.body.style.height = '100%';
            return;
        }

        // Reset any global viewport locks from desktop mode on smaller viewports.
        document.documentElement.style.overflow = '';
        document.body.style.overflow = '';
        document.documentElement.style.height = '';
        document.body.style.height = '';
    }

    get footerWrapperClass() {
        return 'dealer-login__footer';
    }

    get supportMailto() {
        return `mailto:${supportEmail}`;
    }
    handleSignIn() {
        if (this.signInUrl) {
            window.open(this.signInUrl, '_self');
        
        } else {
            console.error('Sign In URL is missing.');
        }
    }
    }