import { LightningElement, track, wire } from 'lwc';
import getTodayBookings   from '@salesforce/apex/LabDashboardController.getTodayBookings';
import getWeeklyStats     from '@salesforce/apex/LabDashboardController.getWeeklyStats';
import getUpcomingBookings from '@salesforce/apex/LabDashboardController.getUpcomingBookings';
import getLabUtilization  from '@salesforce/apex/LabDashboardController.getLabUtilization';
import { NavigationMixin } from 'lightning/navigation';

export default class LabDashboard extends LightningElement {
  @track todayBookings  = [];
  @track weeklyStats    = {};
  @track upcomingBookings = [];
  @track labUtilization = [];

  @wire(getTodayBookings)
  wiredToday({ data }) {
    if (data) {
      this.todayBookings = data.map(booking => ({
        ...booking,
        statusClass: this.getStatusClass(booking.Status__c)
      }));
    }
  }

  @wire(getWeeklyStats)
  wiredWeekly({ data }) {
    if (data) this.weeklyStats = data;
  }

  @wire(getUpcomingBookings)
  wiredUpcoming({ data }) {
    if (data) this.upcomingBookings = data;
  }

  @wire(getLabUtilization)
  wiredUtil({ data }) {
    if (data) {
      this.labUtilization = data.map(lab => ({
        Id: lab.labId,
        Name: lab.labName,
        pct: lab.utilizationPct || 0,
        barStyle: `width:${lab.utilizationPct || 0}%;background:#1B4F8A`
      }));
    }
  }

  get todayCount()  { return this.todayBookings.length; }
  get weekCount()   { return this.weeklyStats.totalBookings || 0; }
  get totalLabs()   { return this.weeklyStats.activeLabs || 0; }
  get utilizationPct() {
    const vals = this.labUtilization.map(l => l.pct);
    if (!vals.length) return 0;
    return Math.round(vals.reduce((a, b) => a + b, 0) / vals.length);
  }
  get hasTodayBookings() { return this.todayBookings.length > 0; }
  get hasUpcoming()      { return this.upcomingBookings.length > 0; }

  getStatusClass(status) {
    switch(status) {
      case 'Confirmed':
        return 'status-confirmed';
      case 'Cancelled':
        return 'status-cancelled';
      case 'Pending':
        return 'status-pending';
      default:
        return '';
    }
  }
}