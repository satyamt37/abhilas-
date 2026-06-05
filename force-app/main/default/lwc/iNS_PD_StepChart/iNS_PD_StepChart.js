/**
 * @description       :This Custom Stepchart Overrides Omniscript Standard Stepchart It has
 *                     custom labelling and custom icons works with navigation in between steps. 
 * @author            : Vicky Madankar
 * @group             : Perficient
 * @last modified on  : 24-11-2025
 * @last modified by  : Vicky Madankar
 * Modifications Log 
 * Ver   Date         Author                               Modification
 * 1.0   21-11-2025  Vicky Madankar      Initial Version
 * 1.1   24-11-2025   Vicky Madankar     Add Navigation in for navigate to other page
**/

import omniscriptStepChart from 'c/omniscriptStepChart';
import { OmniscriptBaseMixin } from 'c/omniscriptBaseMixin';
import omniscriptStepChartItems from 'c/omniscriptStepChartItems'
import tmpl from './iNS_PD_StepChart.html';

import { loadStyle } from 'lightning/platformResourceLoader';
import CUSTOM_OMNI_CSS from '@salesforce/resourceUrl/customOmniEditBlockStyleV53';

export default class INS_PD_StepChart extends  OmniscriptBaseMixin(omniscriptStepChart,omniscriptStepChartItems) {
    
    isVertical;
    processedStepData;
    connectedCallback() {
        this.isVertical = false;
        loadStyle(this, CUSTOM_OMNI_CSS)
            .then(() => {
                console.log('Custom Omni CSS loaded successfully');
            })
            .catch(error => {
                console.error('Error loading custom CSS:', error);
            });

    }

    render() {
        //Below code adds aproperty to step element, if the step is conditionally rendered, .....
        // it considers that value, else if the step does not render conditionally, it makes the step visible
        console.log("JSONDEF  ", this.jsonDef);
        if (!this.jsonDef || !this.jsonDef.children) {
            return;
        }

        let clonedJson = JSON.parse(JSON.stringify(this.jsonDef));
        const stepJsondata = clonedJson.children;
        console.log("STEPJSON DATA  ", stepJsondata);
        stepJsondata.forEach(data => {
            if (!data.hasOwnProperty('bShow') && data.isStep) {
                data['bShow'] = true;
            }
        });
        console.log('UPDATED STEP JSON DATA:::', stepJsondata);
        this.processedStepData = stepJsondata;
        return tmpl;
    }
    
}