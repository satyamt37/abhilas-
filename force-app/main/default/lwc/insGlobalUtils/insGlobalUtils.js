/**====================================================================
* @name: insGlobalUtils 
* @author: Toluwani Aina-Badejo
* @date: 14th March 2025
* @description: Component for managing constants and utility functions. 
*
* Date  Modified   Modified By            Description of the update
  14 Mar 2025      Toluwani Aina-Badejo   Created
=======================================================================*/

import {
    ShowToastEvent
} from "lightning/platformShowToastEvent";

// Constants

// An object containing various alert types
export const ALERT_TYPE = Object.freeze({
    INFO: "Info",
    WARNING: "Warning",
    ERROR: "Error",
    SUCCESS: "Success"
});

// Functions

/**
 * @description Checks if a given value is considered 'empty'.
 * 
 * @param {*} val - The value to check (can be of any type).
 * @return {boolean} true if the value is empty; else false.
 */
export const isEmpty = (val) => {
    // Checks if the value is null or undefined
    if (val === null || val === undefined) {
        return true;
    }

    // If the value is a string, trim whitespace and check if it"s an empty string
    if (typeof val === "string") {
        return val.trim() === "";
    }

    // If the value is an array, check if it has no elements
    if (Array.isArray(val)) {
        return val.length === 0;
    }

    // If the value is an object, check if it has no own properties
    if (typeof val === "object" && val !== null) {
        return Object.keys(val).length === 0;
    }

    return false;
} // End of isEmpty function

/**
 * @description - Dispatches a custom event.
 * 
 * @param {Object} self - The context object ('this') from which the event will be dispatched. Typically a 'LightningElement'.
 * @param {string} eventName - The name of the custom event to dispatch.
 * @param {Object} [payload={}] - The data to include with the custom event. Defaults to an empty object if not provided.
 */
export const dispatchCustomEvent = (self, eventName, payload = {}) => {
    if (self && typeof self === "object" && typeof self.dispatchEvent === "function") {
        // Create a custom event with the specified event name
        const customEvent = new CustomEvent(eventName, {
            detail: payload
        });
        // Dispatches the custom event
        self.dispatchEvent(customEvent);
    }
} //End of dispatchCustomEvent function

/**
 * @description Retrieves a multiple elements from the template based on the data-name attribute.
 * 
 * @param {Object} self - The context object ('this') to query the template from. Typically a 'LightningElement'.
 * @param {string} dataName - The value of the data-name to match.
 * @return {HTMLElement[]|null} An array of elements with the specified 'data-name' attribute, or null if not found.
 */
export const getElementsByDataName = (self, dataName) => {
    if (self && typeof self === "object" && typeof dataName === "string") {
        // Selects all elements in the template with the specified data-name attribute
        return self.template.querySelectorAll(`[data-name="${dataName}"]`);
    }
    return null;
} // End of getElementsByDataName function

/**
 * @description Recursive method that retrieves a nested value from an object based on a dot-separated path.
 * 
 * @param {Object} obj - The object from which to retrieve the value.
 * @param {string} path - The path to follow to find the value. Each step is separated by a dot ('.').
 * @return {*} The value retrieved from the object, or undefined if the path does not exist.
 */
export const getObjValue = (obj, path) => {
    if (!path) return obj;
    const properties = path.split(".");
    return getObjValue(obj[properties.shift()], properties.join("."));
} // End of getObjValue function

/**
 * @description Appends a period ('.') to the input string if it does not already end with one.
 * 
 * @param {string} inputString - The string to check for a missing period.
 * @return {string} The input string with a period appended if it was missing.
 */
export const appendPeriodIfMissing = (inputString) => {
    // Trim trailing spaces, check if the last character is a period
    if (inputString && !inputString.trim().endsWith(".")) {
        // Append a period if missing.
        return inputString.trim() + ".";
    }
    // Return the original string if it already ends with a period
    return inputString;
} // End of appendPeriodIfMissing function

/**
 * @description Capitalizes the first letter of each word in the given string.
 * 
 * @param {string|null} inputString -  The string to be capitalized, or null.
 * @return {string|null} A new string with each word capitalized, or null if the input is null or undefined.
 */
export const capitalizeSentence = (inputString) => {
    return inputString?.replace(/\b(\w)(\w*)/g, (_, first, rest) => first.toUpperCase() + rest.toLowerCase());
} // End of capitalizeSentence function

/**
 * @description Compares two objects deeply to check if they are equal.
 * 
 * @param {Object} obj1 - The first object to compare.
 * @param {Object} obj2 - The second object to compare.
 * @return {boolean} true if both objects are deeply equal; else false.
 */
export const areObjectsEqual = (obj1, obj2) => {
    // Check for reference equality
    if (obj1 === obj2) {
        return true;
    }

    // Check if either object is null or not of type 'object'
    if (obj1 === null || obj2 === null || typeof obj1 !== "object" || typeof obj2 !== "object") {
        return false;
    }

    // Get the keys of both objects
    const keys1 = Object.keys(obj1);
    const keys2 = Object.keys(obj2);

    // Check if they have the same number of keys
    if (keys1.length !== keys2.length) {
        return false;
    }

    // Check if all keys and their corresponding values are the same
    for (const key of keys1) {
        const val1 = obj1[key];
        const val2 = obj2[key];

        // Recursively check if the values are deeply equal
        if (!areObjectsEqual(val1, val2)) {
            return false;
        }
    }

    return true;
} // End of areObjectsEqual function

/**
 * @description Displays Success Toast Information.
 * 
 * @param {Object} self - The context object ('this') on which to dispatch the toast event. Typically a 'LightningElement'.
 * @param {string} message - The message content of the toast.
 * @param {string} title - The title of the toast message.
 * @param {string} mode - Determines how persistent the toast is.
 */
export const showSuccessToast = (self, message, title, mode) => {
    if (self && typeof self === "object" && typeof self.dispatchEvent === "function") {
        self.dispatchEvent(
            new ShowToastEvent({
                title: !isEmpty(title) ? title : "Success",
                message: message,
                variant: "Success",
                mode: !isEmpty(mode) ? mode : "dismissible"
            })
        );
    }
} // End of showSuccessToast function

/**
 * @description Displays Warning Toast Information.
 * 
 * @param {Object} self - The context object ('this') on which to dispatch the toast event. Typically a 'LightningElement'.
 * @param {string} message - The message content of the toast.
 * @param {string} title - The title of the toast message.
 * @param {string} mode - Determines how persistent the toast is.
 */
export const showWarningToast = (self, message, title, mode) => {
    if (self && typeof self === "object" && typeof self.dispatchEvent === "function") {
        self.dispatchEvent(
            new ShowToastEvent({
                title: !isEmpty(title) ? title : "Warning!",
                message: message,
                variant: "Warning",
                mode: !isEmpty(mode) ? mode : "dismissible"
            })
        );
    }
} // End of showWarningToast function

/**
 * @description Displays Error Toast Information.
 * 
 * @param {Object} self - The context object ('this') on which to dispatch the toast event. Typically a 'LightningElement'.
 * @param {FetchResponse|FetchResponse[]} errorObject - Single error or errors[].
 * @param {string} title - The title of the toast message.
 * @param {string} resultMessage - The message content of the toast.
 * @param {string} mode - Determines how persistent the toast is.
 */
export const showErrorToast = (self, errorObject, title, resultMessage, mode) => {
    if (self && typeof self === "object" && typeof self.dispatchEvent === "function") {
        self.dispatchEvent(
            new ShowToastEvent({
                title: !isEmpty(title) ? title : "Error!",
                message: !isEmpty(resultMessage) ? resultMessage : reduceErrors(errorObject),
                variant: "Error",
                mode: !isEmpty(mode) ? mode : "dismissible"
            })
        );
    }
} // End of showErrorToast function

/**
 * @description Reduces one or more LDS errors into a string of dot separated error messages.
 * 
 * @param {FetchResponse|FetchResponse[]} errors - single error or errors[].
 * @return {string} dot separated error messages.
 */
export const reduceErrors = (errors) => {
    if (Array.isArray(errors) === false) {
        errors = [errors];
    }

    return (
        errors
            // Remove null/undefined items
            .filter(error => !!error)
            // Extract an error message
            .map(error => {
                // UI API read errors
                if (Array.isArray(error.body)) {
                    return error.body.map(e => e.message);
                }
                // UI API DML, Apex and network errors
                else if (error.body && error.body.pageErrors && Array.isArray(error.body.pageErrors)) {
                    return error.body.pageErrors.map(e => e.message);
                }
                // UI API DML, Apex and network errors
                else if (error.body && typeof error.body.message === "string") {
                    return error.body.message;
                }
                // JS errors
                else if (typeof error.message === "string") {
                    return error.message;
                }
                // Unknown error shape so try HTTP status text
                return error.statusText;
            })
            // Flatten
            .flat()
            // Remove empty strings
            .filter(message => !!message)
            // Convert errors[] to the dot separated {String}
            .join(". ")
    );
} // End of reduceErrors function