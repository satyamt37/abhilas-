import {
    LightningElement,
    api,
    wire
} from "lwc";

import {
    getRecord
} from "lightning/uiRecordApi";

import {
    isEmpty,
    reduceErrors
} from "c/insGlobalUtils";

// Constants
const DEFAULT_OBJECT_API_NAME = "Claim";
const DEFAULT_FIELD_PATH = `${DEFAULT_OBJECT_API_NAME}.Id`;
const MS_PER_SECOND = 1000;
const SECONDS_PER_MINUTE = 60;
const MINUTES_PER_HOUR = 60
const HOURS_PER_DAY = 24;
const MS_PER_MINUTE = MS_PER_SECOND * SECONDS_PER_MINUTE
const MS_PER_HOUR = MS_PER_MINUTE * MINUTES_PER_HOUR
const MS_PER_DAY = MS_PER_HOUR * HOURS_PER_DAY

export default class InsSlaCountdownTimer extends LightningElement {

    // Defaults
    isLoading = true;
    isRendered = false;
    iconDataName = 'icon';
    isTimeRemaining = false;
    _errorMessage;
    recordData;
    recordFields;
    intervalId;
    _formattedTime;

    // Public properties
    @api recordId;
    @api objectApiName = DEFAULT_OBJECT_API_NAME;
    @api countdownFieldApiName;
    @api pauseCountdownFieldApiName;
    @api pauseCountdown = false;
    @api cardHeaderLabel = "Milestones";
    @api cardSubHeaderLabel = "Resolution Time";
    @api iconName = "standard:case_milestone";
    @api iconColor;

    /**
     * @description Returns the reactive record Id for wire service.
     * 
     * @return {string} The record Id to be used reactively.
     */
    get reactiveRecordId() {
        return this.recordId;
    }

    /**
     * @description Returns the CSS class to apply based on icon color.
     * 
     * @return {string} The CSS class name if 'iconColor' is not empty, otherwise, an empty string.
     */
    get iconClass() {
        return !isEmpty(this.iconColor) ? "card-header__icon-img" : "";
    }

    /**
     * @description Retrieves the formatted countdown time string.
     *
     * @return {string} The formatted time string (e.g., '5 day(s), 4 hr(s), 15 min(s), 30 sec(s)').
     */
    get formattedTime() {
        return this._formattedTime;
    }

    /**
     * @description Returns the appropriate SLDS text color class based on whether time is remaining. 
     *
     * @return {string} A SLDS utility class name: 
     *                  - 'slds-text-color_weak' if 'isTimeRemaining' is true
     *                  - 'slds-text-color_error' if 'isTimeRemaining' is false
     */
    get statusTextClass() {
        return this.isTimeRemaining ? "slds-text-color_weak" : "slds-text-color_error";
    }

    /**
     * @description Returns the variant to apply to the progress ring based on whether time is remaining. 
     *
     * @return {string} The variant for the progress ring: 
     *                  - 'base' if 'isTimeRemaining' is true
     *                  - 'expired' if 'isTimeRemaining' is false
     */
    get progressRingVariant() {
        return this.isTimeRemaining ? "base" : "expired";
    }

    /**
     * @description Retrieves the current error message.
     * 
     * @return {string} The current error message value.
     */
    get errorMessage() {
        return this._errorMessage;
    }

    /**
     * @description Indicates whether the error message should be displayed.
     * 
     * @return {boolean} true if the error message should be displayed, otherwise false.
     */
    get showErrorMessage() {
        return !isEmpty(this._errorMessage);
    }

    /**
     * @description Determines if the spinner should be displayed
     * 
     * @return {boolean} true if the isLoading flag is true, otherwise false.
     */
    get showSpinner() {
        return this.isLoading;
    }

    /**
     * @description Wired method to retrieve record details using the reactive record Id and specified fields.
     */
    @wire(getRecord, {
        recordId: "$reactiveRecordId",
        fields: "$recordFields"
    })
    wiredSlaInformation({ error, data }) {
        if (!isEmpty(data)) {
            // Clear any previous error
            this._errorMessage = null;

            // Store the retrieved SLA-related data into the recordData property for further processing
            this.recordData = data;

            // Start the countdown timer
            this.startCountdown();
        } else if (!isEmpty(error)) {
            // Extract and update the _errorMessage property if an error occurs
            this._errorMessage = reduceErrors(error);

            // Hide the spinner to indicate that loading is complete
            this.isLoading = false;
        }
    } // End of wiredSlaInformation method

    /**
     * @description Lifecycle hook that runs when the component is inserted into the DOM.
     *              Used to set up field paths for Lightning Data Service (LDS).
     */
    connectedCallback() {
        // Check if a valid Object API name is provided
        if (!isEmpty(this.objectApiName)) {
            let fullCountdownFieldPath;
            let fullPauseCountdownFieldPath;

            // Check if a countdown DateTime field API name is provided
            if (!isEmpty(this.countdownFieldApiName)) {
                // Build the full countdown DateTime field path in the format 'ObjectApiName.FieldApiName'
                fullCountdownFieldPath = `${this.objectApiName}.${this.countdownFieldApiName}`;
            }

            // Check if a pause DateTime field API name is provided
            if (!isEmpty(this.pauseCountdownFieldApiName)) {
                // Build the full pause DateTime field path in the format 'ObjectApiName.FieldApiName'
                fullPauseCountdownFieldPath = `${this.objectApiName}.${this.pauseCountdownFieldApiName}`;
            }

            // Populate the recordFields property with the full paths 
            // for countdown and pause Datetime fields,
            // along with the object's 'Id' field, and filter out any null or undefined values
            this.recordFields = [
                fullCountdownFieldPath,
                fullPauseCountdownFieldPath,
                `${this.objectApiName}.Id`
            ].filter(Boolean); // Remove any null or undefined values
        } else {
            // Otherwise, use a default field path to ensure recordFields property is not null or empty
            this.recordFields = [DEFAULT_FIELD_PATH];
        }
    } // End of connectedCallback method

    /**
     * @description Lifecycle hook fires when a component is removed or hidden from the DOM.
     *              Used to cleanup the countdown timer when the component is destroyed.
     */
    disconnectedCallback() {
        clearInterval(this.intervalId); // Stop the countdown interval to prevent further execution
    } // End of disconnectedCallback method

    /**
     * @description This method is invoked each time this component's template is rendered or re-rendered
     *              and is used to perform post-rendering logic, i.e., apply dynamic styling.
     */
    renderedCallback() {
        // Check if iconColor is not empty and isRendered flag is false
        if (!isEmpty(this.iconColor) && !this.isRendered) {
            // Add a slight delay to ensure CSS variable update
            setTimeout(() => {
                // Apply the icon color using a CSS custom property
                this.updateGlobalCSSVariable("--icon-color", this.iconColor, this.iconDataName);

                // Set isRendered flag to prevent reapplying styles on future renders
                this.isRendered = true;
            }, 0);
        }
    } // End of renderedCallback method

    /**
     * @description Updates the value of a global CSS variable.
     * 
     * @param {string} variableName - The name of the CSS variable to update, including the '--' prefix (e.g., '--icon-color').
     * @param {string} value - The new value to assign to the CSS variable.
     * @param {string} dataName - The value of the 'data-name' attribute used to locate the target element within the template.
     */
    updateGlobalCSSVariable(variableName, value, dataName) {
        // Check that all parameters are provided and not empty
        if (!isEmpty(variableName) && !isEmpty(value) && !isEmpty(dataName)) {
            // Find the element in the template with the matching data-name attribute
            const icon = this.template.querySelector(`[data-name="${dataName}"]`);

            // If the element is found, set the CSS variable to the new value
            if (icon) {
                icon.style.setProperty(variableName, value);
            }
        }
    } // End of updateGlobalCSSVariable method

    /**
     * @description Starts the countdown loop, running the countdown logic every second.
     * 
     * @return {Promise<void>}
     */
    async startCountdown() {
        try {
            // Run countdown once to validate data 
            // and catch any errors before starting the interval
            await this.runCountdown(this.recordData);

            // Only start the countdown interval if pauseCountdown flag is false
            if (!this.pauseCountdown) {
                // Start a repeating interval that runs the countdown logic every 1 second
                this.intervalId = setInterval(() => {
                    this.runCountdown(this.recordData);
                }, MS_PER_SECOND);
            }
        } catch (error) {
            // Extract and update _errorMessage property if an error occurs
            this._errorMessage = this._errorMessage || reduceErrors(error);

            // Stop the countdown interval to prevent further execution
            clearInterval(this.intervalId);
        } finally {
            // Hide the spinner to indicate that loading is complete
            this.isLoading = false;
        }
    } // End of startCountdown method

    /**
     * @description Calculates the remaining time until a target date from the record data.
     * 
     * @param {Object} recordData - The record data containing the target datetime field.
     * @return {Promise<void>}
     * @throws {Error} - Throws an error if the countdown date is missing, invalid, or if an error occurs during processing.
     */
    async runCountdown(recordData) {
        // Destructure the 'fields' property from the record data
        // defaulting to an empty object if it's missing or null
        const { fields = {} } = recordData || {};

        try {
            // Check if fields object is not empty
            if (!isEmpty(fields)) {
                const now = new Date().getTime(); // Get the current timestamp in milliseconds

                // Extract the value of the countdown field using its API name
                const countdownValue = fields[this.countdownFieldApiName?.trim()]?.value || null;

                // Convert the extracted datetime string to a timestamp
                const dueTime = countdownValue ? new Date(countdownValue).getTime() : null;

                let pauseDatetime;

                // Check if countdown is paused and pauseCountdownFieldApiName is not empty
                if (this.pauseCountdown && !isEmpty(this.pauseCountdownFieldApiName)) {
                    // Extract the value of the pause countdown field using its API name
                    const pauseCountdownValue = fields[this.pauseCountdownFieldApiName?.trim()]?.value || null;

                    // Convert the extracted datetime string to a timestamp
                    pauseDatetime = pauseCountdownValue ? new Date(pauseCountdownValue).getTime() : null;
                }

                // Validate extracted datetime values
                const isDueTimeConditionValid = dueTime && !isNaN(dueTime);
                const isPauseTimeConditionValid = !this.pauseCountdown || (pauseDatetime && !isNaN(pauseDatetime));

                // Check if both due datetime and pause datetime (if applicable) are valid
                if (isDueTimeConditionValid && isPauseTimeConditionValid) {
                    // Calculate the time difference in milliseconds based on whether countdown is paused
                    const referenceTime = this.pauseCountdown ? pauseDatetime : now;
                    const timeDifference = dueTime - referenceTime;

                    // Set the isTimeRemaining flag indicating whether time is remaining
                    this.isTimeRemaining = timeDifference > 0;

                    // Format the time difference into a readable string
                    this._formattedTime = this.getFormattedTime(timeDifference);
                } else {
                    // If either the due time or pause time is invalid, reset the isTimeRemaining flag
                    // and throw an error to be handled by the calling method
                    this.isTimeRemaining = false;
                    const errorMessage = !isDueTimeConditionValid && !isPauseTimeConditionValid
                        ? "Both countdown and pause dates are missing or invalid."
                        : !isDueTimeConditionValid
                            ? "Countdown date is missing or invalid."
                            : "Pause date is missing or invalid.";
                    throw new Error(errorMessage);
                }
            } else {
                // If fields are missing, reset the isTimeRemaining flag
                // and throw an error to be handled by the calling method
                this.isTimeRemaining = false;
                throw new Error("Failed to retrieve record details.");
            }
        } catch (error) {
            // On any error, reset the isTimeRemaining flag
            // and throw an error to be handled by the calling method
            this.isTimeRemaining = false;
            throw error;
        }
    } // End of runCountdown method

    /**
     * @description Converts a time difference in milliseconds into a readable string.
     *              Returns a string showing days, hours, minutes, and seconds,
     *              with 'overdue' included if time has expired.
     *
     * @param {number} timeDifference - The time difference in milliseconds.
     * @return {string} A formatted time string (e.g., '5 day(s), 4 hr(s), 15 min(s), 30 sec(s) overdue').
     */
    getFormattedTime(timeDifference) {
        // Return an empty string if timeDifference is missing or not a number
        if (isEmpty(timeDifference) || typeof timeDifference !== "number") {
            return "";
        }

        // Calculate the days from the time difference
        const days = Math.abs(Math.floor(timeDifference / MS_PER_DAY));

        // Calculate the remaining hours after extracting days
        const hours = Math.abs(Math.floor((timeDifference % MS_PER_DAY) / MS_PER_HOUR));

        // Calculate the remaining minutes after extracting hours
        const minutes = Math.abs(Math.floor((timeDifference % MS_PER_HOUR) / MS_PER_MINUTE));

        // Calculate the remaining seconds after extracting minutes
        const seconds = Math.abs(Math.floor((timeDifference % MS_PER_MINUTE) / MS_PER_SECOND));

        // Append 'overdue' if time has expired
        const overdue = this.isTimeRemaining ? "" : "overdue";

        // Return the formatted string
        return `${days} day(s), ${hours} hr(s), ${minutes} min(s), ${seconds} sec(s) ${overdue}`;
    } // End of getFormattedTime method
}