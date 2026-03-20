import { LightningElement, track } from 'lwc';

export default class LabRequestForm extends LightningElement {

    staffName = '';
    deptName = '';
    labName = '';
    purpose = '';
    bookingDate = '';
    startTime = '';
    endTime = '';

    @track showPopup = false;

    handleChange(event){

        const field = event.target.dataset.field;
        const value = event.target.value;

        this[field] = value;

    }

    handleSubmit(){

        if(
            this.staffName &&
            this.deptName &&
            this.labName &&
            this.purpose &&
            this.bookingDate &&
            this.startTime &&
            this.endTime
        ){

            this.showPopup = true;

        }else{

            alert("Please fill all fields");

        }

    }

    closePopup(){

        this.showPopup = false;

        this.staffName = '';
        this.deptName = '';
        this.labName = '';
        this.purpose = '';
        this.bookingDate = '';
        this.startTime = '';
        this.endTime = '';

    }

}