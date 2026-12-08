import { LightningElement, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import getWorkload from '@salesforce/apex/TechnicianWorkloadController.getWorkload';

const COLUMNS = [
    { label: 'Technician', fieldName: 'name', type: 'text' },
    { label: 'Service Center', fieldName: 'serviceCenter', type: 'text' },
    { label: 'Skills', fieldName: 'skills', type: 'text' },
    { label: 'Open Visits', fieldName: 'openVisits', type: 'number', cellAttributes: { alignment: 'left' } },
    { label: 'Load', fieldName: 'loadLevel', type: 'text' }
];

export default class TechnicianWorkload extends LightningElement {
    columns = COLUMNS;
    rows = [];
    error;
    loaded = false;
    wiredResult;

    @wire(getWorkload)
    wiredWorkload(result) {
        this.wiredResult = result;
        if (result.data) {
            this.rows = result.data;
            this.error = undefined;
            this.loaded = true;
        } else if (result.error) {
            this.rows = [];
            this.error = result.error.body ? result.error.body.message : 'Could not load the workload.';
            this.loaded = true;
        }
    }

    get hasRows() {
        return this.rows.length > 0;
    }

    get isEmpty() {
        return this.loaded && !this.error && this.rows.length === 0;
    }

    handleRefresh() {
        return refreshApex(this.wiredResult);
    }
}
