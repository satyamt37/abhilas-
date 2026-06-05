import { LightningElement, wire, track } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation'; 
// //Labels
import GC_CVA_Effective_Date from "@salesforce/label/c.GC_CVA_CVA_Effective_Date";
import GC_CVA_Current_Hours from "@salesforce/label/c.GC_CVA_Current_Hours";
import GC_CVA_Machine_Status_TimeStamp from "@salesforce/label/c.GC_CVA_Machine_Status_TimeStamp";
import GC_CVA_Expected_Termination_Date from "@salesforce/label/c.GC_CVA_Expected_Termination_Date";
import GC_CVA_Next_Fulfillment from "@salesforce/label/c.GC_CVA_Next_Service_Interval";
import GC_CVA_Completed from "@salesforce/label/c.GC_CVA_All_Service_Intervals_Completed";
import GC_CVA_Past_Due from "@salesforce/label/c.GC_CVA_Past_Due";

// apex 
import getAsset from "@salesforce/apex/GC_CVA_TimeLineController.getAsset";
 

export default class Gc_CVA_TimeLine extends LightningElement {
    urlId = null;
    isLoading = true;
    effectiveDate = null;
    machineStatusTimeStamp = null;
    expectedTerminationDate = null;
    currentHours = 0;
    nextServiceInterval = 0;
    overdueSequence = 0;
    progressBarCurrentPercentage = 0;
    currentTimeWidth = 0;
    nextServiceIntervalWidth = 0;
    overdueSequenceWidth = 0;
    completed = false;

    labels = {
        GC_CVA_Effective_Date,
        GC_CVA_Current_Hours,
        GC_CVA_Machine_Status_TimeStamp,
        GC_CVA_Expected_Termination_Date,
        GC_CVA_Next_Fulfillment,
        GC_CVA_Completed,
        GC_CVA_Past_Due
    };

    connectedCallback() {
        getAsset({recordId: this.urlId})
            .then((result) => {
                this.isLoading = false;
                this.effectiveDate = result.effectiveDate;
                this.machineStatusTimeStamp = result.machineStatusTimeStamp;
                this.currentHours = result.currentHours;
                this.expectedTerminationDate = result.expectedTerminationDate;
                this.nextServiceInterval = result.nextInterval;
                this.overdueSequence = result.overdueSequence;

                // If no next service interval is provided we will consider all complete and show 100 % progress
                if (this.nextServiceInterval === 0) {
                    this.progressBarCurrentPercentage = 100;
                    this.completed = true;
                }else{
                    this.setInitialValues();
                    this.setMarkers();
                    this.recalculateSpaceforOverdue();
                }
            })  
            .catch(error => {
                this.error = error;
                this.isLoading = false;
            });

        }

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.urlStateParameters = currentPageReference.state;
            this.setParametersBasedOnUrl();
        }
    }

    setParametersBasedOnUrl() {
        this.urlId = this.urlStateParameters.Id || null;
     }

    setInitialValues() {
        this.progressBarCurrentPercentage = this.calculateProgressPercentage(this.effectiveDate, this.expectedTerminationDate, this.machineStatusTimeStamp) + 2;
    }

    setMarkers() {
        this.setCurrentTimeMarker();
        this.setNextServiceMarker();
        this.setOverdueMarker();   
    }

    calculateProgressPercentage(effectiveDate, expectedTerminationDate, current) {
        // Convert dates to Date objects
        const startDate = new Date(effectiveDate);
        const endDate = new Date(expectedTerminationDate);
        const currentDate = new Date(current);
    
        // Calculate total time difference in milliseconds
        const totalTimeDifference = endDate.getTime() - startDate.getTime();
    
        // Calculate current time difference in milliseconds
        const currentTimeDifference = currentDate.getTime() - startDate.getTime();
    
        // Calculate progress percentage
        let progressPercentage = (currentTimeDifference / totalTimeDifference) * 100;
    
        // Ensure the percentage is within the range [0, 100]
        progressPercentage = Math.min(100, Math.max(0, progressPercentage));
        /// now lets check the boundries to avoid Date Label overlap
        return progressPercentage = this.checkBoundries(progressPercentage);
    }

    recalculateSpaceforOverdue() {
        // if the overdue sequence is greater than 0 we need to recalculate the space for the overdue bubble
        if (this.overdueSequence > 0) {
            this.currentTimeWidth = this.currentTimeWidth - this.overdueSequenceWidth;
        }
    }

    // the following method will check the boundries of the dates to avoid overlap
    checkBoundries(value) {
        if (Math.round(value) > 80) {
            return 80;
        } else if (Math.round(value) < 15) {
            return 15;
        } else {
            return Math.round(value);
        }
    }

    setCurrentTimeMarker() {
        // This is the offset we need to align the arrow of the pin to the bar progress indicator
        const offset = 2;
        // This is the minimum position for the pin to avoid crashing with the overdue and next service bubbles
        const minimunPosition = 15;
        // Calculate the position of the pin
        let position = (  Math.round(this.progressBarCurrentPercentage) + offset ) < minimunPosition ? minimunPosition :  Math.round(this.progressBarCurrentPercentage) + offset;
        this.currentTimeWidth = position;
    }

    setOverdueMarker() {
        // Minimum and maximum position percentages
        const minimumPositionPercentage = 6; // 6% is the minimum position for the overdue sequence marker
        const maximumPositionPercentage = 100; 
        // calculate percentage range
        const percentageRange = maximumPositionPercentage - minimumPositionPercentage;
        
        // get the percentage available from 0 to currentHours marker
        this.overdueSequenceWidth = (this.overdueSequence / this.currentHours) * percentageRange;
        
        // get the final width for the overdue sequence marker
        this.overdueSequenceWidth = (this.overdueSequenceWidth * this.progressBarCurrentPercentage) / 100;
    }

    setNextServiceMarker() {
        // Minimum and maximum position percentages
        const minimumPositionPercentage = 6 + this.progressBarCurrentPercentage ;
        const maximumPositionPercentage = 100;
        // calculate percentage range
        const percentageRange = maximumPositionPercentage - minimumPositionPercentage;
      
        // get the percentage available from 0 to currentHours marker
        this.nextServiceIntervalWidth = (this.nextServiceInterval / this.currentHours) * percentageRange;
        // get the final width for the overdue sequence marker
        this.nextServiceIntervalWidth = (this.nextServiceIntervalWidth * this.progressBarCurrentPercentage) / 100;
        // keep the maximum width to 100
        this.nextServiceIntervalWidth = this.nextServiceIntervalWidth > 15 ? 15 : this.nextServiceIntervalWidth;
    }

    // method that recieve date and return the formatted date in short format
    shortformatDate(dateValue) {
        const date = new Date(dateValue);
        // get month and add 1 since it is 0 based
        const month = date.getMonth() + 1;
        // get last two digits of the year
        const year = date.getFullYear().toString().slice(-2); 
        return `${month.toString().padStart(2, '0')}/${year}`;
    }

    get currentTimeMarker() {
        return `width: ${ this.currentTimeWidth }%;`;
    }

    get nextServiceMarker() {
        return `width: ${ this.nextServiceIntervalWidth }%;`;
    }

    get overdueMarker() {
        return `width: ${ this.overdueSequenceWidth }%;`;
    }

    get currentHoursFormatted() {
        return this.currentHours.toFixed(0);
    }

    get effectiveDateFormatted() {
        return this.shortformatDate(this.effectiveDate);
    }

    get machineStatusTimeStampFormatted() {
        return this.shortformatDate(this.machineStatusTimeStamp);
    }

    get expectedTerminationDateFormatted() {
        return this.shortformatDate(this.expectedTerminationDate);
    }

    get overdueSequenceFormatted() {
        return this.overdueSequence.toFixed(0);
    }

    get nextServiceIntervalFormatted() {
        return this.nextServiceInterval.toFixed(0);
    }

    get displayOverdue() {
        // if the overdue sequence is greater than 0 we need to display the overdue bubble only if completed is false
        return this.overdueSequence > 0 && !this.completed;
    }

    get displayNextService() {
        return this.nextServiceInterval > 0 && !this.completed;
    }

    get displayCurrentTime() {
        return this.currentHours > 0 && !this.completed;
    }
  
    
    get displayMachineTimeStamp(){
        return this.machineStatusTimeStamp != null && !this.completed;
    }

    get machineStatusTimeStampPercentage() {
        return this.progressBarCurrentPercentage;
    }

    get machineStatusTimeStampStyle() {
        // Decrease the width by 2% to aling the small date format to the current time marker
        return `width: ${this.machineStatusTimeStampPercentage - 2 }%;`;
    }

    get errorOrMissingData() {
        if (this.progressBarCurrentPercentage === 100) {
            return false;
        } else{
            return this.error || !this.effectiveDate || !this.machineStatusTimeStamp || !this.expectedTerminationDate || !this.currentHours;
        }
    }

}