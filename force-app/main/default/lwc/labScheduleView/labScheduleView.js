import { LightningElement, track, wire } from 'lwc';
import getWeekBookings from '@salesforce/apex/LabScheduleController.getWeekBookings';

const DAY_NAMES = ['Sun','Mon','Tue','Wed','Thu','Fri','Sat'];

export default class LabScheduleView extends LightningElement {
  @track weekOffset     = 0;
  @track allBookings    = [];
  @track selectedClass  = 'ALL';
  @track isLoading      = true;
  @track uniqueLabs     = [];

  classFiltersData = [
    { label: 'All Classes', value: 'ALL' },
    { label: 'I MCA A',     value: 'I MCA A' },
    { label: 'I MCA B',     value: 'I MCA B' },
    { label: 'II MCA A',    value: 'II MCA A' },
    { label: 'II MCA B',    value: 'II MCA B' }
  ];

  @wire(getWeekBookings, { weekOffset: '$weekOffset' })
  wiredBookings({ data, error }) {
    if (data) {
      this.allBookings = data;
      this.isLoading   = false;
      // Extract unique labs
      const labMap = {};
      data.forEach(b => { labMap[b.Lab__c] = b.Lab__r.Name; });
      this.uniqueLabs = Object.keys(labMap).map(id => ({
        labId: id, labName: labMap[id]
      }));
    }
    if (error) { this.isLoading = false; }
  }

  get weekLabel() {
    const today = new Date();
    today.setDate(today.getDate() + this.weekOffset * 7);
    const monday = new Date(today);
    monday.setDate(today.getDate() - today.getDay() + 1);
    const friday = new Date(monday);
    friday.setDate(monday.getDate() + 5);
    return monday.toLocaleDateString() + ' — ' + friday.toLocaleDateString();
  }
get weekDays() {
    const today = new Date();
    today.setDate(today.getDate() + this.weekOffset * 7);
    const monday = new Date(today);
    monday.setDate(today.getDate() - today.getDay() + 1);
    return Array.from({ length: 6 }, (_, i) => {
      const d = new Date(monday);
      d.setDate(monday.getDate() + i);
      return {
        name: DAY_NAMES[d.getDay()],
        date: d.toISOString().slice(0, 10)
      };
    });
  }

  get filteredBookings() {
    if (this.selectedClass === 'ALL') return this.allBookings;
    return this.allBookings.filter(b => b.Class__r.Name === this.selectedClass);
  }

  get hasFilteredBookings() { return this.filteredBookings.length > 0; }

  get labRows() {
    return this.uniqueLabs.map(lab => ({
      labId:    lab.labId,
      labName:  lab.labName,
      dayCells: this.weekDays.map(day => ({
        date: day.date,
        bookings: this.filteredBookings.filter(b =>
          b.Lab__c === lab.labId && b.Booking_Date__c === day.date
        )
      }))
    }));
  }

  get classFilters() {
    return this.classFiltersData.map(cf => ({
      ...cf,
      cssClass: 'class-tab-btn' +
        (cf.value === this.selectedClass ? ' active-tab' : '')
    }));
  }

  prevWeek()       { this.weekOffset -= 1; this.isLoading = true; }
  nextWeek()       { this.weekOffset += 1; this.isLoading = true; }
  goToThisWeek()   { this.weekOffset  = 0; this.isLoading = true; }
  handleClassFilter(e) { this.selectedClass = e.target.dataset.value; }
}