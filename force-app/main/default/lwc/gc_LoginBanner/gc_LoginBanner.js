import { LightningElement, api, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import FORM_FACTOR from '@salesforce/client/formFactor';
import getBanners from '@salesforce/apex/GC_LoginBannerController.getBanners';
import GC_Login_Home from '@salesforce/resourceUrl/GC_Login_Home';

function getBannerResourceUrl(resourceName) {
    // Construct the resource URL dynamically without using imports
    // This will create URLs like /resource/GC_LoginBanner_OCA
    return resourceName ? `/resource/${resourceName}` : null;
}

const DEFAULT_ROTATION_SECONDS = 8;// keep consistent with existing carousel

export default class Gc_LoginBanner extends NavigationMixin(LightningElement) {
    @api country;
    @api language;
    @api rotationSeconds = DEFAULT_ROTATION_SECONDS;

    @track banners = [];
    @track currentIndex = 0;
    @track isPaused = false;
    @track isMobileViewport = false;

    _intervalId;
    _rawBanners = [];
    _mediaQuery;
    _onViewportChange;

    connectedCallback() {
        this.initializeViewportListener();
        this.fetchBanners();
    }

    disconnectedCallback() {
        this.clearTimer();
        this.teardownViewportListener();
    }

    get hasBanners() {
        return this.banners && this.banners.length > 0;
    }

    get hasMultipleBanners() {
        return this.banners && this.banners.length > 1;
    }

    get activeBanner() {
        if (!this.hasBanners) {
            return null;
        }
        return this.banners[this.currentIndex];
    }

    get pauseButtonLabel() {
        return this.isPaused ? 'Play' : 'Pause';
    }

    get pauseButtonIcon() {
        return this.isPaused ? 'utility:play' : 'utility:pause';
    }

    fetchBanners() {
        getBanners({ country: this.country, lang: this.language })
            .then((result) => {
                if (result && result.length) {
                    this._rawBanners = result;
                    this.banners = result.map((banner, index) => this.normalizeBanner(banner, index));
                    this.currentIndex = 0;
                    this.startTimer();
                } else {
                    this._rawBanners = [];
                    this.banners = [];
                    this.clearTimer();
                }
            })
            .catch(() => {
                this._rawBanners = [];
                this.banners = [];
                this.clearTimer();
            });
    }

    initializeViewportListener() {
        const isPhoneFormFactor = FORM_FACTOR === 'Small';

        if (!window.matchMedia) {
            this.isMobileViewport = isPhoneFormFactor;
            return;
        }

        this._mediaQuery = window.matchMedia('(max-width: 768px)');
        this.isMobileViewport = isPhoneFormFactor || this._mediaQuery.matches;
        this._onViewportChange = (event) => {
            this.isMobileViewport = isPhoneFormFactor || event.matches;
            this.refreshNormalizedBanners();
        };

        if (this._mediaQuery.addEventListener) {
            this._mediaQuery.addEventListener('change', this._onViewportChange);
        } else {
            this._mediaQuery.addListener(this._onViewportChange);
        }
    }

    teardownViewportListener() {
        if (!this._mediaQuery || !this._onViewportChange) {
            return;
        }

        if (this._mediaQuery.removeEventListener) {
            this._mediaQuery.removeEventListener('change', this._onViewportChange);
        } else {
            this._mediaQuery.removeListener(this._onViewportChange);
        }

        this._mediaQuery = null;
        this._onViewportChange = null;
    }

    refreshNormalizedBanners() {
        if (!this._rawBanners || this._rawBanners.length === 0) {
            return;
        }

        this.banners = this._rawBanners.map((banner, index) => this.normalizeBanner(banner, index));
    }

    
    // Computed indicators for dot navigation
    get indicators() {
        if (!this.banners || this.banners.length === 0) {
            return [];
        }
        return this.banners.map((banner, index) => {
            const baseClass = 'banner-dot';
            const activeClass = index === this.currentIndex ? ' banner-dot_active' : '';
            return {
                id: banner.id,
                index,
                className: baseClass + activeClass,
                ariaLabel: `Go to banner ${index + 1}`,
                ariaSelected: index === this.currentIndex
            };
        });
    }

    normalizeBanner(promoBanner, index) {
        const backgroundClass = this.getBackgroundClass(promoBanner.Background_Color__c);
        const buttonAlignmentClass = this.getButtonAlignmentClass(promoBanner.Button_Postion__c);
        const imageOnRight = promoBanner.Image_Position__c === 'Right';

        const imageColumnBaseClass = 'slds-col slds-size_1-of-1 slds-medium-size_7-of-12';
        const imageColumnClass = imageOnRight
            ? imageColumnBaseClass
            : imageColumnBaseClass + ' order-text-first';

        const titleStyleParts = [];
        if (promoBanner.Title_CSS__c) {
            titleStyleParts.push(promoBanner.Title_CSS__c);
        }
        if (promoBanner.Underline_Title__c && promoBanner.Underline_Color__c) {
            titleStyleParts.push(`text-decoration: underline; text-decoration-color: ${promoBanner.Underline_Color__c};`);
        }

        const descriptionStyleParts = [];
        if (promoBanner.Description_CSS__c) {
            descriptionStyleParts.push(promoBanner.Description_CSS__c);
        }
        if (promoBanner.Underline_Description__c && promoBanner.Underline_Color__c) {
            const underlinePosition = this.isMobileViewport ? 'bottom center' : 'bottom left';
            const underlineDisplay = this.isMobileViewport ? 'inline-block' : 'block';
            const underlineAlignSelf = this.isMobileViewport ? 'align-self: center !important;' : '';
            // Use #ffcd11 for yellow, otherwise use metadata color
            descriptionStyleParts.push(`
        background-image: linear-gradient(${promoBanner.Underline_Color__c}, ${promoBanner.Underline_Color__c}) !important;
        background-position: ${underlinePosition} !important;
        background-size: 80px 6px !important;
        background-repeat: no-repeat !important;
        padding-bottom: 12px !important;
        display: ${underlineDisplay} !important;
        ${underlineAlignSelf}
    `);
        }
        
        let titleStyle = this.resolveResponsiveCss(titleStyleParts.join(' '));
        let descriptionStyle = this.resolveResponsiveCss(descriptionStyleParts.join(' '));
        
        let buttonStyle = this.resolveResponsiveCss(promoBanner.Button_CSS__c);
        
        // Apply button color from metadata
        const buttonColor = promoBanner.Button_Color__c;
        if (buttonColor) {
            const backgroundColor = this.getButtonBackgroundColor(buttonColor);
            buttonStyle += `background-color: ${backgroundColor};`;
            
            // Set text color based on button background
            if (buttonColor === 'Yellow') {
                buttonStyle += 'color: #000000;'; // Black text for yellow background
            } else if (buttonColor === 'White') {
                buttonStyle += 'color: #000000;'; // Black text for white background
            } else {
                buttonStyle += 'color: #ffffff;'; // White text for black background
            }
        }

        // Handle banner dimensions from metadata or use defaults
        const bannerWidth = promoBanner.Banner_Width__c || 1600;
        const metadataBannerHeight = promoBanner.Banner_Height__c || 600;
        const bannerHeight = metadataBannerHeight;
        
        // Container CSS from metadata or fallback to default
        let containerStyle = this.resolveResponsiveCss(promoBanner.Container_CSS__c);
        if (!containerStyle) {
            // Default container styling when metadata is empty - use full banner dimensions
            containerStyle = 'width:100%;height:100%;margin:0 auto;display:flex;flex-wrap:wrap;align-items:center;';
        } else {
            // Ensure flexbox layout is maintained when custom CSS is provided
            if (!containerStyle.includes('display')) {
                containerStyle += 'display:flex;';
            }
            if (!containerStyle.includes('flex-wrap')) {
                containerStyle += 'flex-wrap:wrap;';
            }
            if (!containerStyle.includes('align-items')) {
                containerStyle += 'align-items:center;';
            }
        }

        if (this.isMobileViewport) {
            // Strip all dimension and flex-direction properties; CSS controls layout on mobile.
            containerStyle = this.removeCssProperties(containerStyle, [
                'width', 'min-width', 'max-width',
                'height', 'min-height', 'max-height',
                'flex-direction', 'align-items', 'justify-content',
                'position', 'top', 'right', 'bottom', 'left',
                'transform', 'z-index',
                'float', 'clear'
            ]);
        }
        
        // Image CSS from metadata or fallback to default
        let imageStyle = this.resolveResponsiveCss(promoBanner.Image_CSS__c);
        if (!imageStyle) {
            // Default image styling when metadata is empty
            imageStyle = 'width:100%;height:auto;object-fit:cover;border-radius:4px;';
        }

        if (this.isMobileViewport) {
            // Strip all layout/dimension properties so CSS media query fully controls the image.
            // Inline style attributes beat class rules in specificity, so we must clear them.
            imageStyle = this.removeCssProperties(imageStyle, [
                'width', 'min-width', 'max-width',
                'height', 'min-height', 'max-height',
                'object-fit', 'object-position',
                'border-radius',
                'position', 'top', 'right', 'bottom', 'left',
                'transform', 'z-index',
                'display', 'flex', 'flex-shrink', 'flex-grow', 'flex-basis',
                'padding', 'padding-top', 'padding-right', 'padding-bottom', 'padding-left'
            ]);
        }

        if (this.isMobileViewport) {
            // Prevent metadata desktop styles from breaking stacked mobile layout.
            titleStyle = this.removeCssProperties(titleStyle, [
                'position', 'top', 'right', 'bottom', 'left',
                'transform', 'z-index',
                'width', 'min-width', 'max-width',
                'height', 'min-height', 'max-height',
                'font-size', 'line-height',
                'margin', 'margin-top', 'margin-right', 'margin-bottom', 'margin-left',
                'padding', 'padding-top', 'padding-right', 'padding-bottom', 'padding-left',
                'float', 'clear'
            ]);

            descriptionStyle = this.removeCssProperties(descriptionStyle, [
                'position', 'top', 'right', 'bottom', 'left',
                'transform', 'z-index',
                'width', 'min-width', 'max-width',
                'height', 'min-height', 'max-height',
                'font-size', 'line-height',
                'margin', 'margin-top', 'margin-right', 'margin-bottom', 'margin-left',
                'padding', 'padding-top', 'padding-right', 'padding-bottom', 'padding-left',
                'float', 'clear'
            ]);

            buttonStyle = this.removeCssProperties(buttonStyle, [
                'position', 'top', 'right', 'bottom', 'left',
                'transform', 'z-index',
                'width', 'min-width', 'max-width',
                'height', 'min-height', 'max-height',
                'font-size',
                'margin', 'margin-top', 'margin-right', 'margin-bottom', 'margin-left',
                'float', 'clear'
            ]);

            if (promoBanner.Underline_Description__c && promoBanner.Underline_Color__c) {
                // Re-apply mobile underline spacing after sanitization removes metadata padding.
                descriptionStyle += [
                    'padding-bottom:10px !important',
                    'background-position:bottom center !important',
                    'background-size:72px 4px !important',
                    'background-repeat:no-repeat !important',
                    'display:inline-block !important'
                ].join(';') + ';';
            }
        }

        // Create banner wrapper style for overall dimensions and background color
        const backgroundColor = this.getBackgroundColorHex(promoBanner.Background_Color__c);
        const mobileHeight = Math.round(Math.min(metadataBannerHeight, 420));
        const bannerWrapperStyle = [
            `--banner-max-width:${bannerWidth}px`,
            `--banner-desktop-height:${bannerHeight}px`,
            `--banner-mobile-height:${mobileHeight}px`,
            `--banner-background-color:${backgroundColor}`,
            'width:100%'
        ].join(';') + ';';

        // Get image resource based on metadata value
        let imageUrl = '';
        if (promoBanner.Image__c) {
            imageUrl = getBannerResourceUrl(promoBanner.Image__c);
        }

        return {
            id: promoBanner.Id,
            index,
            title: promoBanner.Title__c,
            description: promoBanner.Description__c,
            buttonUrl: promoBanner.Button_URL__c,
            buttonLabel: promoBanner.Button_Label__c,
            buttonColor: promoBanner.Button_Color__c,
            imageUrl,
            showTitle: promoBanner.Show_Title__c,
            showDescription: promoBanner.Show_Description__c,
            showButton: promoBanner.Show_Button__c,
            showImage: promoBanner.Show_Image__c,
            backgroundClass,
            containerClass: 'banner-container slds-grid slds-grid_vertical-align-center ' + backgroundClass,
            containerStyle,
            imageStyle,
            imageOnRight,
            imageColumnClass,
            buttonAlignmentClass,
            titleStyle,
            descriptionStyle,
            buttonStyle,
            bannerWidth,
            bannerHeight,
            bannerWrapperStyle
        };
    }

    resolveResponsiveCss(rawCss) {
        if (!rawCss) {
            return '';
        }

        const cssText = rawCss.trim();
        if (!cssText) {
            return '';
        }

        const mobileRegex = /@mobile\s*\{([\s\S]*?)\}/gi;
        let mobileCss = '';
        let match;
        while ((match = mobileRegex.exec(cssText)) !== null) {
            mobileCss += `${match[1].trim()};`;
        }

        const desktopCss = cssText.replace(mobileRegex, '').trim();
        if (!this.isMobileViewport) {
            return desktopCss;
        }

        return [desktopCss, mobileCss].filter((part) => !!part).join(';');
    }

    hasMobileOverride(rawCss) {
        if (!rawCss) {
            return false;
        }
        return /@mobile\s*\{/i.test(rawCss);
    }

    parseNumericCssValue(rawValue) {
        if (rawValue === null || rawValue === undefined || rawValue === '') {
            return null;
        }

        const numericValue = parseInt(String(rawValue), 10);
        if (Number.isNaN(numericValue) || numericValue <= 0) {
            return null;
        }

        return numericValue;
    }

    removeCssProperties(cssText, propertiesToRemove) {
        if (!cssText) {
            return '';
        }

        const removalSet = new Set(propertiesToRemove.map((property) => property.toLowerCase()));
        const declarations = cssText
            .split(';')
            .map((declaration) => declaration.trim())
            .filter((declaration) => declaration.length > 0)
            .filter((declaration) => {
                const separatorIndex = declaration.indexOf(':');
                if (separatorIndex < 0) {
                    return true;
                }
                const property = declaration.substring(0, separatorIndex).trim().toLowerCase();
                return !removalSet.has(property);
            });

        return declarations.join(';') + (declarations.length ? ';' : '');
    }

    getBackgroundClass(color) {
        switch (color) {
            case 'Yellow':
                return 'banner--yellow';
            case 'Black':
                return 'banner--black';
            case 'White':
            default:
                return 'banner--white';
        }
    }

    getButtonAlignmentClass(position) {
        switch (position) {
            case 'Center':
                return 'slds-align_absolute-center';
            case 'Right':
                return 'slds-text-align_right';
            case 'Left':
            default:
                return 'slds-text-align_left';
        }
    }

    getButtonBackgroundColor(color) {
        switch (color) {
            case 'Yellow':
                return '#ffcc00';
            case 'Black':
                return '#000000';
            case 'White':
            default:
                return '#ffffff';
        }
    }

    getBackgroundColorHex(color) {
        switch (color) {
            case 'Yellow':
                return '#ffcc00';
            case 'Black':
                return '#000000';
            case 'White':
            default:
                return '#ffffff';
        }
    }

    startTimer() {
        this.clearTimer();
        if (!this.hasMultipleBanners || this.rotationSeconds <= 0) {
            return;
        }
        if (this.isPaused) {
            return;
        }
        const intervalMs = this.rotationSeconds * 1000;
        this._intervalId = window.setInterval(() => {
            this.next();
        }, intervalMs);
    }

    clearTimer() {
        if (this._intervalId) {
            window.clearInterval(this._intervalId);
            this._intervalId = null;
        }
    }

    next() {
        if (!this.hasMultipleBanners) {
            return;
        }
        const newIndex = (this.currentIndex + 1) % this.banners.length;
        this.currentIndex = newIndex;
    }

    previous() {
        if (!this.hasMultipleBanners) {
            return;
        }
        const newIndex =
            (this.currentIndex - 1 + this.banners.length) % this.banners.length;
        this.currentIndex = newIndex;
    }

    handleNextClick() {
        this.previousAndRestartIfNeeded(false);
    }

    handlePrevClick() {
        this.previousAndRestartIfNeeded(true);
    }

    previousAndRestartIfNeeded(isPrev) {
        if (isPrev) {
            this.previous();
        } else {
            this.next();
        }
        this.startTimer();
    }

    get pauseButtonIcon() {
        return this.isPaused ? 'utility:play' : 'utility:pause';
    }

    get pauseButtonLabel() {
        return this.isPaused ? 'Play' : 'Pause';
    }

    handlePauseToggle() {
        this.isPaused = !this.isPaused;
        if (this.isPaused) {
            this.clearTimer();
        } else {
            this.startTimer();
        }
    }

    handleButtonClick() {
        const banner = this.activeBanner;
        if (!banner || !banner.buttonUrl) {
            return;
        }
        window.open(banner.buttonUrl, '_blank');
    }

    handleIndicatorClick(event) {
        const index = event.currentTarget.dataset.index;
        if (index === undefined) {
            return;
        }
        this.currentIndex = parseInt(index, 10);
        this.startTimer();
    }
}