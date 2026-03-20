import { LightningElement, track, api } from 'lwc';

export default class LabBookingApp extends LightningElement {
  @api title; // exposed to match js-meta.xml property
  @track currentView = 'dashboard';
  @track showToast = false;
  @track toastMessage = '';
  @track toastType = 'success';

  get isDashboard() { return this.currentView === 'dashboard'; }
  get isBooking()   { return this.currentView === 'booking'; }
  get isSchedule()  { return this.currentView === 'schedule'; }

  get dashboardClass() {
    return this.isDashboard ? 'nav-btn nav-btn-active' : 'nav-btn';
  }
  get bookingClass() {
    return this.isBooking  ? 'nav-btn nav-btn-active' : 'nav-btn';
  }
  get scheduleClass() {
    return this.isSchedule ? 'nav-btn nav-btn-active' : 'nav-btn';
  }
  get toastClass() {
    return `toast toast-${this.toastType}`;
  }

  showDashboard() { this.currentView = 'dashboard'; }
  showBooking()   { this.currentView = 'booking'; }
showSchedule()  { this.currentView = 'schedule'; }

  handleBookingSaved(event) {
    this.toastMessage = 'Booking confirmed: ' + event.detail.bookingName;
    this.toastType    = 'success';
    this.showToast    = true;
    this.currentView  = 'dashboard';
    setTimeout(() => { this.showToast = false; }, 4000);
  }

  closeToast() { this.showToast = false; }
}