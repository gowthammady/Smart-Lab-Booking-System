import { LightningElement, track, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getAvailableLabs  from '@salesforce/apex/LabBookingController.getAvailableLabs';
import getBranches       from '@salesforce/apex/LabBookingController.getBranches';
import checkClash        from '@salesforce/apex/LabBookingController.checkClash';
import createBooking     from '@salesforce/apex/LabBookingController.createBooking';
import getActiveUsers from '@salesforce/apex/LabBookingController.getActiveUsers';

export default class LabBookingForm extends LightningElement {
  @track currentStep  = 1;
  @track selectedLab;
  @track selectedClass;
  @track bookingDate;
  @track startTime;
  @track endTime;
  @track subject      = '';
  @track faculty;
  facultyOptions = [];
  facultyName;
  @track bookingType  = 'Regular';
  @track clashChecked = false;
  @track hasClash     = false; 
  @track clashMessage = '';
  @track isSaving     = false;
  @track labList      = [];
  @track classList    = [];
  @track localToastMessage = '';
  @track localToastVariant = '';
  @track email;
  userOptions = [];
    selectedUser;
     maxDate;

     connectedCallback() {
        const today = new Date();
        this.maxDate = today.toISOString().split('T')[0];
    }
    

    /*validateTimes() {
        if (this.startTime && this.endTime && this.endTime < this.startTime) {
            this.endTime = null;
            alert('End Time cannot be earlier than Start Time');
        }
    }*/

    validateTimes() {
    //const startCombo = this.template.querySelector('lightning-combobox[data-id="startTime"]');
    const endCombo = this.template.querySelector('lightning-combobox[data-id="endTime"]');

    if (this.startTime && this.endTime && this.endTime <= this.startTime) {
        this.endTime = null;
        endCombo.setCustomValidity("End Time cannot be earlier than Start Time");
    } else {
        endCombo.setCustomValidity("");
    }

    endCombo.reportValidity();
}


 @wire(getAvailableLabs)
  wiredLabs({ data, error }) {
    if (data) this.labList = data;
  }

  @wire(getBranches)
  wiredClasses({ data, error }) {
    if (data) this.classList = data;
  }

    @wire(getActiveUsers)
    wiredUsers({ error, data }) {
        if (data) {
            this.facultyOptions = data.map(user => ({
                label: `${user.FirstName} ${user.LastName}`,
                value: user.Id
            }));
        } else if (error) {
            console.error(error);
        }
    }

    get timeStartOptions() {
        return [
            { label: '08:45', value: '08:45' },
            { label: '09:35', value: '09:35' },
            { label: '10:45', value: '10:45' },
            { label: '11:35', value: '11:35' },
            { label: '01:25', value: '01:25' },
            { label: '02:15', value: '02:15' },
            { label: '03:25', value: '03:25' },
        ];
    }

get timeEndOptions() {
        return [
            { label: '09:35', value: '09:35' },
            { label: '10:25', value: '10:25' },
            { label: '11:35', value: '11:35' },
            { label: '12:25', value: '12:25' },
            { label: '02:15', value: '02:15' },
            { label: '03:05', value: '03:05' },
            { label: '04:15', value: '04:15' },
        ];
    }
  get labOptions() {
    return this.labList.map(l => ({ label: l.Name, value: l.Id }));
  }
  get classOptions() {
    return this.classList.map(c => ({ label: c.Name, value: c.Id }));
  }
  get selectedLabName() {
    const found = this.labList.find(l => l.Id === this.selectedLab);
    return found ? found.Name : '';
  }
  get selectedClassName() {
    const found = this.classList.find(c => c.Id === this.selectedClass);
    return found ? found.Name : '';
  }
  selectedFacultyName() {
    const selectedOption = this.facultyOptions.find(opt => opt.value === this.faculty);
    this.facultyName = selectedOption ? selectedOption.label : '';
  }

  get bookingTypeOptions() {
    return [
      { label: 'Regular',     value: 'Regular' },
      { label: 'Extra Class', value: 'Extra Class' },
      { label: 'Makeup Class',value: 'Makeup Class' },
      { label: 'Exam',        value: 'Exam' }
    ];
  }
  get isStep1()     { return this.currentStep === 1; }
  get isStep2()     { return this.currentStep === 2; }
  get isStep3()     { return this.currentStep === 3; }
  get step1Invalid(){ return !this.selectedLab || !this.selectedClass; }
  get step2Invalid(){ return !this.bookingDate || !this.startTime || !this.endTime || !this.subject; }
  get slotAvailable(){ return this.clashChecked && !this.hasClash; }
  get steps() {
    return [
      { num: '1. ', label: 'Lab & Class',   cssClass: 'step-item' + (this.currentStep >= 1 ? ' active' : '') },
      { num: '2. ', label: 'Date & Time',   cssClass: 'step-item' + (this.currentStep >= 2 ? ' active' : '') },
      { num: '3. ', label: 'Review',        cssClass: 'step-item' + (this.currentStep >= 3 ? ' active' : '') }
    ];
  }

  handleLabChange(e)         { this.selectedLab  = e.detail.value; }
  handleClassChange(e)       { this.selectedClass = e.detail.value; }
  handleDateChange(e)        { this.bookingDate  = e.detail.value; this.resetClash(); }
  handleStartTimeChange(e)   { this.startTime    = e.detail.value; this.resetClash(); this.validateTimes();}
  handleEndTimeChange(e)     { this.endTime      = e.detail.value; this.resetClash(); this.validateTimes(); }
  handleSubjectChange(e)     { this.subject      = e.detail.value; }
  handleFacultyChange(e)     { this.faculty      = e.detail.value; this.selectedFacultyName(); }
  handleBookingTypeChange(e) { this.bookingType  = e.detail.value; }
  handleEmailChange(e)       { this.email        = e.detail.value; }

  resetClash() {
    this.clashChecked = false;
    this.hasClash     = false;
    this.clashMessage = '';
 }

  goToStep1() { this.currentStep = 1; }
  goToStep2() { this.currentStep = 2; }
  goToStep3() { this.currentStep = 3; }

  checkAvailability() {

    checkClash({
      labId:       this.selectedLab,
      bookingDate: this.bookingDate,
      startTime:   this.converttoms(this.startTime),
      endTime:     this.converttoms(this.endTime),
      excludeId:   null
    })
    .then(result => {
      this.clashChecked = true;
      
      if (result && result.length > 0) {
        this.hasClash     = true;
        const b = result[0];
        this.clashMessage = b.Branch__r.Name + ' is booked from '
          + this.msToTime(b.Start_Time__c) + ' to ' + this.msToTime(b.End_Time__c);
      } else {
        this.hasClash = false;
      }
    })
    .catch(error => {
      this.dispatchEvent(new ShowToastEvent({
        title: 'Error', message: error.body.message, variant: 'error'
      }));
    });
  }

  confirmBooking() {
    this.isSaving = true;
    createBooking({
      labId:       this.selectedLab,
      classId:     this.selectedClass,
      bookingDate: this.bookingDate,
      startTime:   this.converttoms(this.startTime),
      endTime:     this.converttoms(this.endTime),
      faculty:     this.faculty,
      subject:     this.subject,
      bookingType: this.bookingType,
      email:       this.email
    })
    .then(newBooking => {
      this.isSaving = false;
      //alert(`Booking created successfully for ${this.selectedLabName} on ${this.bookingDate}`);
      this.showLocalToast(`Booking Request has been created successfully and Submitted for Approval to ${this.faculty}`, 'success');
      this.dispatchEvent(new CustomEvent('bookingsaved', {
        detail: { bookingName: newBooking.Name }
      }));
    })
    .catch(error => {
  this.isSaving = false;
  console.error('Error:', JSON.stringify(error));
  //alert(`Booking failed: ${JSON.stringify(error.message)}`);
  this.showLocalToast('Booking failed: ' + JSON.stringify(error.body.message), 'error');
});

  }

  converttoms(datetime){
    const date = new Date(`1970-01-01T${datetime}Z`); 
    const millis = date.getTime();
    return millis;
  }

  msToTime(ms) {
    const hours = Math.floor(ms / (1000 * 60 * 60));
    const minutes = Math.floor((ms % (1000 * 60 * 60)) / (1000 * 60));
    const seconds = Math.floor((ms % (1000 * 60)) / 1000);
    const milliseconds = ms % 1000;

    const h = String(hours).padStart(2, '0');
    const m = String(minutes).padStart(2, '0');
    const s = String(seconds).padStart(2, '0');
    const msStr = String(milliseconds).padStart(3, '0');

    return `${h}:${m}:${s}.${msStr}`;
}

  showLocalToast(message, variant) {
    this.localToastMessage = message;
    this.localToastVariant = variant;
  }

  get toastClass() {
  return this.localToastVariant === 'success' ? 'toast-success' : 'toast-error';
}
}