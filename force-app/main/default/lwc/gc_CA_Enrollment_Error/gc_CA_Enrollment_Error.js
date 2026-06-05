import { LightningElement, wire, api, track } from 'lwc';
import {CurrentPageReference} from 'lightning/navigation';
import { NavigationMixin } from "lightning/navigation";

import menu_header from "@salesforce/label/c.GC_CA_MenuHeader";

export default class gc_CA_Enrollment_Error extends NavigationMixin(LightningElement) {

  labels = {
    menu_header
  }





}