import { LightningElement } from 'lwc';
import getFooterData from '@salesforce/apex/GC_LoginFooterController.getFooterData';
import facebookIcon from '@salesforce/resourceUrl/GC_Facebook_Icon';
import twitterIcon from '@salesforce/resourceUrl/GC_Twitter_Icon';
import youtubeIcon from '@salesforce/resourceUrl/GC_Youtube_Icon';
import weChatIcon from '@salesforce/resourceUrl/WeChatIcon';

import labelCookieNotice from '@salesforce/label/c.GC_CookieNotice';
import labelManagePersonalInfo from '@salesforce/label/c.GC_Footer_Personal_Information';
import labelLegalTerms from '@salesforce/label/c.GC_LegalTerms';
import labelMarketingPreferences from '@salesforce/label/c.GC_My_Marketing_Preferences';
import labelPrivacy from '@salesforce/label/c.GC_Privacy';
import labelLocalPrivacy from '@salesforce/label/c.GC_LocalPrivacy';
import labelGiveFeedback from '@salesforce/label/c.GC_Give_Feedback';
import labelCatCopyright from '@salesforce/label/c.GC_CatCopyright';

export default class Gc_Login_Footer extends LightningElement {
    data;
    _retryIntervalId;

    facebookIcon = facebookIcon;
    twitterIcon = twitterIcon;
    youtubeIcon = youtubeIcon;
    weChatIcon = weChatIcon;

    facebookUrl = 'https://www.facebook.com/caterpillarinc';
    twitterUrl = 'https://twitter.com/caterpillarinc';
    youtubeUrl = 'https://www.youtube.com/catproducts';
    weChatUrl = 'http://weixin.qq.com/r/rnW3uAHEPD9DhxDbnyCK';

    label = {
        cookieNotice: labelCookieNotice,
        managePersonalInfo: labelManagePersonalInfo,
        legalTerms: labelLegalTerms,
        marketingPreferences: labelMarketingPreferences,
        privacy: labelPrivacy,
        localPrivacy: labelLocalPrivacy,
        giveFeedback: labelGiveFeedback,
        catCopyright: labelCatCopyright
    };

    connectedCallback() {
        const queryLocale = this.getQueryParamFromKeys(['locale', 'userLocale']);
        const queryLanguage = this.getQueryParamFromKeys(['selectedLanguage', 'selectedLanguageLabel', 'selectedLanguageName', 'language', 'lang', 'userLang']);
        const userLocale = queryLocale || this.getCookieValueFromKeys(['userLocale', 'apex__userLocale']);
        const userLanguage = queryLanguage || this.getCookieValueFromKeys(['userLang', 'apex__userLang']);

        getFooterData({
            localeSelect: userLocale,
            selectedLanguage: userLanguage
        })
            .then((result) => {
                this.data = result;
            })
            .catch((error) => {
                // Keep the component non-blocking on metadata issues.
                // eslint-disable-next-line no-console
                console.error('Unable to load login footer data', error);
                this.data = { showFooter: false };
            });
    }

    disconnectedCallback() {
        if (this._retryIntervalId) {
            window.clearInterval(this._retryIntervalId);
        }
    }

    get showFooter() {
        return this.data && this.data.showFooter;
    }

    get copyrightText() {
        if (!this.data) {
            return '';
        }

        return this.label.catCopyright.replace('{0}', this.data.currentYear);
    }

    handleCookieSettingsClick(event) {
        if (this.tryOpenCookieSettings(event)) {
            return;
        }

        // Some pages load OneTrust async after first paint.
        let attempts = 0;
        const maxAttempts = 6;
        this._retryIntervalId = window.setInterval(() => {
            attempts += 1;
            if (this.tryOpenCookieSettings(event)) {
                window.clearInterval(this._retryIntervalId);
                return;
            }

            if (attempts >= maxAttempts) {
                window.clearInterval(this._retryIntervalId);
                // eslint-disable-next-line no-console
                console.warn('OneTrust cookie settings handler is not available on this page.');
            }
        }, 500);
    }

    isLegacyVfUrl(url) {
        const normalizedUrl = String(url).toLowerCase();
        return normalizedUrl.includes('/apex/') || normalizedUrl.includes('gc_login');
    }

    tryOpenCookieSettings(event) {
        const windowsToTry = this.getAccessibleWindows();

        for (let i = 0; i < windowsToTry.length; i += 1) {
            if (this.invokeOneTrustApi(windowsToTry[i])) {
                return true;
            }
        }

        for (let i = 0; i < windowsToTry.length; i += 1) {
            if (this.clickCookieTrigger(windowsToTry[i], event)) {
                return true;
            }
        }

        return false;
    }

    getAccessibleWindows() {
        const candidates = [window, window.parent, window.top];
        const accessible = [];

        for (let i = 0; i < candidates.length; i += 1) {
            const candidate = candidates[i];
            if (!candidate) {
                continue;
            }

            try {
                // Accessing document may throw in cross-origin frames.
                // eslint-disable-next-line no-unused-expressions
                candidate.document;
                if (!accessible.includes(candidate)) {
                    accessible.push(candidate);
                }
            } catch (err) {
                // Ignore inaccessible frame window.
            }
        }

        return accessible;
    }

    invokeOneTrustApi(targetWindow) {
        try {
            if (targetWindow.OneTrust && typeof targetWindow.OneTrust.ToggleInfoDisplay === 'function') {
                targetWindow.OneTrust.ToggleInfoDisplay();
                return true;
            }

            if (targetWindow.Optanon && typeof targetWindow.Optanon.ToggleInfoDisplay === 'function') {
                targetWindow.Optanon.ToggleInfoDisplay();
                return true;
            }
        } catch (err) {
            return false;
        }

        return false;
    }

    clickCookieTrigger(targetWindow, event) {
        const selectors = ['#onetrust-pc-btn-handler', '#ot-sdk-btn', '[data-testid="cookie-preferences"]'];

        for (let i = 0; i < selectors.length; i += 1) {
            const element = targetWindow.document.querySelector(selectors[i]);
            if (!element || typeof element.click !== 'function') {
                continue;
            }

            if (event && element === event.currentTarget) {
                continue;
            }

            // Never click links/buttons that navigate to legacy VF pages.
            const targetHref = (element.getAttribute && element.getAttribute('href')) || '';
            if (this.isLegacyVfUrl(targetHref)) {
                continue;
            }

            element.click();
            return true;
        }

        return false;
    }

    handleLanguageClick() {
        // Construct the Login page URL from the current site context.
        // LWR Experience sites follow the pattern: {origin}/{sitePath}/s/{pageName}
        const match = window.location.href.match(/^(https?:\/\/[^/]+\/[^/]+)\/s\//i);
        if (match) {
            window.location.assign(match[1] + '/s/login');
        } else {
            window.location.assign('/login');
        }
    }

    get displayLanguage() {
        if (!this.data) {
            return '';
        }

        const rawValue = (this.data.selectedLanguage || this.data.localeSelect || '').trim();
        if (!rawValue) {
            return '';
        }

        const languageCode = this.extractLanguageCode(rawValue);
        if (!languageCode) {
            return rawValue;
        }

        try {
            if (typeof Intl !== 'undefined' && Intl.DisplayNames) {
                const languageName = new Intl.DisplayNames(['en'], { type: 'language' }).of(languageCode);
                if (languageName) {
                    return languageName;
                }
            }
        } catch (error) {
            // Fall back to a lightweight map when browser locale APIs are unavailable.
        }

        const fallbackMap = {
            en: 'English',
            es: 'Spanish',
            fr: 'French',
            de: 'German',
            it: 'Italian',
            pt: 'Portuguese',
            zh: 'Chinese',
            ja: 'Japanese',
            ko: 'Korean'
        };

        return fallbackMap[languageCode] || rawValue;
    }

    extractLanguageCode(value) {
        const match = String(value).trim().match(/^([a-z]{2,3})(?:[-_][a-z0-9]{2,8})?$/i);
        if (!match) {
            return null;
        }

        return match[1].toLowerCase();
    }

    getCookieValue(name) {
        const key = `${name}=`;
        const cookieText = `; ${document.cookie}`;
        const parts = cookieText.split(`; ${key}`);

        if (parts.length === 2) {
            return decodeURIComponent(parts.pop().split(';').shift());
        }

        return null;
    }

    getCookieValueFromKeys(names) {
        for (let i = 0; i < names.length; i += 1) {
            const value = this.getCookieValue(names[i]);
            if (value) {
                return value;
            }
        }

        return null;
    }

    getQueryParamFromKeys(names) {
        try {
            const params = new URLSearchParams(window.location.search || '');
            for (let i = 0; i < names.length; i += 1) {
                const value = (params.get(names[i]) || '').trim();
                if (value) {
                    return value;
                }
            }
        } catch (error) {
            return null;
        }

        return null;
    }
}