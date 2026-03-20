trigger LabBookingTrigger on Lab_Booking__c
(before insert, before update) {

  // Phase 3: Clash detection
  LabBookingTriggerHandler.handleBeforeUpsert(
    Trigger.new, Trigger.oldMap
  );

  // Phase 8: Prevent editing completed bookings
  if (Trigger.isUpdate) {
    BookingCompletionHandler.preventEditOnCompleted(
      Trigger.new, Trigger.oldMap
    );
  }

  // Phase 8: Block bookings on inactive/maintenance labs
  if (Trigger.isInsert || Trigger.isUpdate) {
    LabMaintenanceLockHandler.checkLabActiveStatus(
      Trigger.new
    );
  }
}