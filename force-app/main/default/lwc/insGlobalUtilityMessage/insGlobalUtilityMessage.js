import {
    LightningElement,
    api
} from "lwc";

import {
    isEmpty,
    capitalizeSentence,
    ALERT_TYPE
} from "c/insGlobalUtils";

// Constants
const DEFAULT_ALERT_ICON = "utility:info";
const DEFAULT_ALERT_TYPE = "Info";

export default class InsGlobalUtilityMessage extends LightningElement {

    // Defaults
    _alertType;

    // Public properties
    @api alertMessage;
    @api alertTitle;

    // Setter for 'alertType' property
    set alertType(val) {
        const alertType = capitalizeSentence(val);
        this._alertType = !isEmpty(alertType) && Object.values(ALERT_TYPE).includes(alertType) ?
            alertType :
            DEFAULT_ALERT_TYPE;
    }

    // Getter for 'alertType' property
    @api get alertType() {
        return this._alertType;
    }

    /**
     * @description Determines the appropriate icon name for the current alert type.
     * 
     * @return {string} The name of the icon corresponding to the alert type, or a default icon if the type is unrecognised.
     */
    get alertIcon() {
        // Capitalize the current alert type for comparison
        const alertType = capitalizeSentence(this._alertType);

        // Determine the icon based on the alert type
        switch (alertType) {
            case ALERT_TYPE.INFO:
                return "utility:info"; // Icon for informational alerts

            case ALERT_TYPE.WARNING:
                return "utility:warning"; // Icon for warning alerts

            case ALERT_TYPE.ERROR:
                return "utility:error"; // Icon for error alerts

            case ALERT_TYPE.SUCCESS:
                return "utility:success"; // Icon for success alerts

            default:
                // Return the default icon if the alert type does not match defined cases
                return DEFAULT_ALERT_ICON;
        }
    }

    /**
     * @description Determines the alert title to display.
     * 
     * @return {string} The "alertTitle" value if it is not empty; otherwise, it returns the "alertType" value.
     */
    get title() {
        return !isEmpty(this.alertTitle) ?
            this.alertTitle :
            this._alertType;
    }

    /**
     * @description Determines whether the component should be displayed.
     * @return {boolean} true if 'alertTitle' or 'alertMessage' is not empty; else false.
     */
    get showComponent() {
        return !isEmpty(this.alertTitle) || !isEmpty(this.alertMessage);
    }
}