/**
 * @description       : Child to Custom Stepchart Component         
 * @author            : Vicky Madankar
 * @group             : Perficient
 * @last modified on  : 24-11-2025
 * @last modified by  : Vicky Madankar
 * Modifications Log 
 * Ver   Date         Author                               Modification
 * 1.0   21-11-2025  Vicky Madankar      Initial Version
 * 1.1   24-11-2025   Vicky Madankar     Add Navigation in for navigate to other page
**/

import omniscriptStepChartItems from 'c/omniscriptStepChartItems';
import { OmniscriptBaseMixin } from 'c/omniscriptBaseMixin';
import Tractor_Icon from '@salesforce/resourceUrl/INS_PD_TractorIcon';
import tmpl from './iNS_PD_StepChartItem.html';

 export default class INS_PD_StepChartItem extends OmniscriptBaseMixin(omniscriptStepChartItems) {
    
        svgUrl = `${Tractor_Icon}#tractorIcon`;

        render() {
            return tmpl;
        }
    
        handleStepClick(event) {
            event.preventDefault();
            // gets index of selected step.....
            const selectedIndex = parseInt(event.target.getAttribute('data-index'), 10) || parseInt(event.target.value, 10) || 0;
            const eventContent = {
                bubbles: true,
                cancelable: true,
                composed: true,
                detail: {
                    currIndex: selectedIndex,
                    prevIndex: selectedIndex - 1 || 0,
                },
            };
            this.dispatchEvent(new CustomEvent('omnistepchart', eventContent));
        }
    
}