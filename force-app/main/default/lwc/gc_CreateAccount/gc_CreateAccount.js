import { LightningElement } from 'lwc';

import GC_CreateAccount from '@salesforce/label/c.GC_CreateAccount';
import GP_First_Name from '@salesforce/label/c.GP_First_Name';
import GP_Last_Name from '@salesforce/label/c.GP_Last_Name';
import GC_BusinessName from '@salesforce/label/c.GC_BusinessName';
import GP_Email_Addr from '@salesforce/label/c.GP_Email_Addr';
import GC_MobilePhone from '@salesforce/label/c.GC_MobilePhone';
import GC_Code from '@salesforce/label/c.GC_Code';
import GP_Cancel from '@salesforce/label/c.GP_Cancel';
import GC_Continue from '@salesforce/label/c.GC_Continue';
import GC_LegalStmt1 from '@salesforce/label/c.GC_LegalStmt1';
import GC_LegalStmt2 from '@salesforce/label/c.GC_LegalStmt2';
import GC_LegalAgree1 from '@salesforce/label/c.GC_LegalAgree1';
import GC_LegalAgree2 from '@salesforce/label/c.GC_LegalAgree2';
import GC_LegalAgree3 from '@salesforce/label/c.GC_LegalAgree3';
import GC_LegalAgree4 from '@salesforce/label/c.GC_LegalAgree4';
import GC_LegalAgree5 from '@salesforce/label/c.GC_LegalAgree5';
import GC_LegalAgree6 from '@salesforce/label/c.GC_LegalAgree6';
import GC_CA_Complete_Field_Error from '@salesforce/label/c.GC_CA_Complete_Field_Error';
import GC_InvalidEmail from '@salesforce/label/c.GC_InvalidEmail';

import createAccountFromLwc from '@salesforce/apex/GC_B2C_SigninController.createAccountFromLwc';
import getDefaultPhoneCountryIso2 from '@salesforce/apex/GC_B2C_SigninController.getDefaultPhoneCountryIso2';
import { loadScript, loadStyle } from 'lightning/platformResourceLoader';
import LIB_PHONE_NUMBER from '@salesforce/resourceUrl/libphonenumberjsmax';
import GC_Login_Home from '@salesforce/resourceUrl/GC_Login_Home';

const MSG_REQUIRED = GC_CA_Complete_Field_Error;
const MSG_EMAIL_INVALID = GC_InvalidEmail;

/** Suffix for input placeholders so they match required-field label styling. */
const PH_REQUIRED = '*';

export default class Gc_CreateAccount extends LightningElement {
    labels = {
        GC_CreateAccount,
        GP_First_Name,
        GP_Last_Name,
        GC_BusinessName,
        GP_Email_Addr,
        GC_MobilePhone,
        GC_Code,
        GP_Cancel,
        GC_Continue,
        GC_LegalStmt1,
        GC_LegalStmt2,
        GC_LegalAgree1,
        GC_LegalAgree2,
        GC_LegalAgree3,
        GC_LegalAgree4,
        GC_LegalAgree5,
        GC_LegalAgree6,
        placeholderFirstName: `${GP_First_Name}${PH_REQUIRED}`,
        placeholderLastName: `${GP_Last_Name}${PH_REQUIRED}`,
        placeholderBusinessName: `${GC_BusinessName}${PH_REQUIRED}`,
        placeholderEmail: `${GP_Email_Addr}${PH_REQUIRED}`,
        placeholderCountryCode: `US (+1)${PH_REQUIRED}`
    };

    form = {
        firstName: '',
        lastName: '',
        businessName: '',
        email: '',
        phoneCode: 'US (+1)',
        mobile: '',
        termsAccepted: false
    };

    errors = {
        firstName: null,
        lastName: null,
        businessName: null,
        email: null
    };

    backendEmailError = null;
    isSubmitting = false;

    ui = {
        firstName: { labelClass: 'gc-ca-label', inputClass: 'gc-ca-input gc-ca-input--empty gc-ca-input--required' },
        lastName: { labelClass: 'gc-ca-label', inputClass: 'gc-ca-input gc-ca-input--empty gc-ca-input--required' },
        businessName: { labelClass: 'gc-ca-label', inputClass: 'gc-ca-input gc-ca-input--empty gc-ca-input--required' },
        email: { labelClass: 'gc-ca-label', inputClass: 'gc-ca-input gc-ca-input--empty gc-ca-input--required' },
        mobile: { labelClass: 'gc-ca-label', inputClass: 'gc-ca-input gc-ca-input--empty' }
    };

    countryCodeOptions = [{ label: 'US (+1)', value: 'US (+1)' }];

    get wrapperClass() {
        return 'gc-ca-wrapper slds-grid slds-grid_align-center slds-grid_vertical-align-start slds-p-around_large';
    }

    get cardClass() {
        // Mobile: full width. Medium+: 5/12. Large (1024px+): keep 5/12 so 1028–1300px layouts do not crush the button row.
        // X-large (1440px+): narrow card again for very wide desktops.
        return 'gc-ca-card slds-col slds-small-size_12-of-12 slds-medium-size_5-of-12 slds-large-size_5-of-12 slds-x-large-size_3-of-12 ';
    }

    connectedCallback() {
        loadStyle(this, `${GC_Login_Home}/gc_AccountSignIn.css`).catch(() => {
            // eslint-disable-next-line no-console
            console.warn('Could not load gc_AccountSignIn.css');
        });
        loadScript(this, LIB_PHONE_NUMBER)
            .then(() => getDefaultPhoneCountryIso2())
            .then((iso2) => {
                this.buildCountryCodeOptions(iso2);
            })
            .catch(() => {
                // eslint-disable-next-line no-console
                console.error('Could not load libphonenumber or phone codes');
            });
    }

    /**
     * Same pattern as GC_Login.page fillPhoneCodes(): libphonenumber.getCountries() + getCountryCallingCode.
     */
    buildCountryCodeOptions(defaultCountryIso2) {
        // eslint-disable-next-line no-undef
        if (typeof libphonenumber === 'undefined') {
            return;
        }
        const options = [];
        // eslint-disable-next-line no-undef
        const countriesList = libphonenumber.getCountries();
        countriesList.forEach((item) => {
            // eslint-disable-next-line no-undef
            const callingCode = libphonenumber.getCountryCallingCode(item);
            const labelValue = `${item} (+${callingCode})`;
            options.push({ label: labelValue, value: labelValue });
        });

        let defaultValue = 'US (+1)';
        if (defaultCountryIso2) {
            try {
                // eslint-disable-next-line no-undef
                const cc = libphonenumber.getCountryCallingCode(defaultCountryIso2);
                defaultValue = `${defaultCountryIso2} (+${cc})`;
            } catch (e) {
                defaultValue = 'US (+1)';
            }
        }

        const match = options.find((o) => o.value === defaultValue);
        this.countryCodeOptions = options;
        this.form = {
            ...this.form,
            phoneCode: match ? defaultValue : options.length ? options[0].value : defaultValue
        };
    }

    get disableContinue() {
        if (this.isSubmitting) {
            return true;
        }

        const hasRequired =
            this.hasText(this.form.firstName) &&
            this.hasText(this.form.lastName) &&
            this.hasText(this.form.businessName) &&
            this.hasText(this.form.email);

        const noClientErrors =
            !this.errors.firstName &&
            !this.errors.lastName &&
            !this.errors.businessName &&
            !this.errors.email;

        return !(
            hasRequired &&
            noClientErrors &&
            this.isValidEmail(this.form.email) &&
            this.form.termsAccepted
        );
    }

    handleInputChange(event) {
        const field = event.target.dataset.field;
        if (!field) {
            return;
        }

        let value = event.target.value;
        if (field === 'mobile') {
            value = value.replace(/\D/g, '');
        }

        this.form = { ...this.form, [field]: value };

        if (field === 'email') {
            this.backendEmailError = null;
        }

        this.syncUi(field);
        // Email validation should happen on blur (not while typing).
        if (field !== 'email') {
            this.validateField(field);
        }
    }

    handleComboboxChange(event) {
        const field = event.target.dataset.field;
        if (!field) {
            return;
        }

        const value = event.detail?.value ?? event.target.value;
        this.form = { ...this.form, [field]: value };
        this.syncUi(field);
        this.validateField(field);
    }

    handleBlur(event) {
        const field = event.target.dataset.field;
        if (!field) {
            return;
        }
        this.syncUi(field);
        this.validateField(field);
    }

    handleTermsChange(event) {
        this.form = { ...this.form, termsAccepted: event.target.checked };
    }

    handleCancel() {
        const insideCreateAccountModal = !!this.template.host?.closest('.gc-create-account-modal');
        if (insideCreateAccountModal) {
            this.dispatchEvent(
                new CustomEvent('modalclose', {
                    bubbles: true,
                    composed: true
                })
            );
            return;
        }
        if (window.history && window.history.length > 1) {
            window.history.back();
        }
    }

    handleContinue() {
        ['firstName', 'lastName', 'businessName', 'email'].forEach((f) => {
            this.syncUi(f);
            this.validateField(f);
        });

        if (this.disableContinue) {
            return;
        }

        this.isSubmitting = true;
        this.backendEmailError = null;

        createAccountFromLwc({
            firstName: this.form.firstName,
            lastName: this.form.lastName,
            businessName: this.form.businessName,
            email: this.form.email,
            phoneCode: this.form.phoneCode,
            phoneNumber: this.form.mobile
        })
            .then((res) => {
                 console.log('res', res);
                if (res?.fieldErrors?.EmailAddress) {
                    console.log('res.fieldErrors.EmailAddress', res.fieldErrors.EmailAddress);
                    this.backendEmailError = this.normalizeBackendMessage(res.fieldErrors.EmailAddress);
                    console.log('this.backendEmailError', this.backendEmailError);
                    return;
                }
                if (res?.success && res?.redirectUrl) {
                    window.location.assign(res.redirectUrl);
                }
            })
            .catch((e) => {
                // eslint-disable-next-line no-console
                console.error(e);
            })
            .finally(() => {
                this.isSubmitting = false;
            });
    }

    validateField(field) {
        const next = { ...this.errors };

        if (field === 'firstName') {
            next.firstName = this.hasText(this.form.firstName) ? null : MSG_REQUIRED;
        } else if (field === 'lastName') {
            next.lastName = this.hasText(this.form.lastName) ? null : MSG_REQUIRED;
        } else if (field === 'businessName') {
            next.businessName = this.hasText(this.form.businessName) ? null : MSG_REQUIRED;
        } else if (field === 'email') {
            if (!this.hasText(this.form.email)) {
                next.email = MSG_REQUIRED;
            } else if (!this.isValidEmail(this.form.email)) {
                next.email = MSG_EMAIL_INVALID;
            } else {
                next.email = null;
            }
        }

        this.errors = next;
    }

    syncUi(field) {
        const value = this.form[field];
        const hasValue = this.hasText(value);
        const isRequired = ['firstName', 'lastName', 'businessName', 'email'].includes(field);

        const nextUi = { ...this.ui };
        if (!nextUi[field]) {
            return;
        }

        nextUi[field] = {
            labelClass: hasValue ? 'gc-ca-label gc-ca-label--active' : 'gc-ca-label',
            inputClass: hasValue
                ? 'gc-ca-input'
                : isRequired
                    ? 'gc-ca-input gc-ca-input--empty gc-ca-input--required'
                    : 'gc-ca-input gc-ca-input--empty'
        };
        this.ui = nextUi;
    }

    hasText(v) {
        return v !== null && v !== undefined && String(v).trim().length > 0;
    }

    isValidEmail(value) {
        if (!value) {
            return false;
        }
        // Require at least 2 chars in the final TLD (e.g., ".com", ".cl"). Rejects ".c".
        const re = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
        return re.test(String(value).trim());
    }

    normalizeBackendMessage(message) {
        if (!message) {
            return message;
        }
        const msg = String(message).trim();
        // Strip leading backend codes: "MCF-000004: ", "MCF00004 - ", etc. Leave text unchanged if no prefix.
        return msg.replace(/^[A-Z]{3}(?:-\d+|\d{5,})\s*[-:]\s*/u, '');
    }
}