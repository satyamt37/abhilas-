import {
	LightningElement,
	api,
	track
} from 'lwc';
import payoffQuoteDetails from "@salesforce/label/c.GC_PayOffQuoteDetails";
import payoffQuotePoint1 from "@salesforce/label/c.GC_PayoffQuoteDetailsPoint1";
import payoffQuotePoint2 from "@salesforce/label/c.GC_PayoffQuoteDetailsPoint2";
import payoffQuotePoint3 from "@salesforce/label/c.GC_PayoffQuoteDetailsPoint3";
export default class Gc_PayOffQuoteDetails extends LightningElement {
labels = {
        payoffQuoteDetails,
        payoffQuotePoint1,
        payoffQuotePoint2,
        payoffQuotePoint3
      };
}