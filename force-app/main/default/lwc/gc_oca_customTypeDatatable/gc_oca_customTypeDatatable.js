import LightningDatatable from "lightning/datatable";
import { LightningElement } from 'lwc';
import pickListTypeTemplate from "./pickListType.html";

export default class Gc_oca_customTypeDatatable extends LightningDatatable {

    static customTypes = {
        pickListType: {
            template: pickListTypeTemplate,
            standardCellLayout: true,
            typeAttributes: ["options","context","typeName","placeholder"],
        },
    
    // Other types here
    };
    
}