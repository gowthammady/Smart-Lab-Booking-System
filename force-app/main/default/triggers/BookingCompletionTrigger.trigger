trigger BookingCompletionTrigger on Lab_Booking__c (before update) {
    // One Trigger per Object: keep logic in handler, guard by context
    if (Trigger.isBefore && Trigger.isUpdate) {
        // Use Trigger.new and Trigger.oldMap; both are available in before update
        BookingCompletionHandler.preventEditOnCompleted(
            Trigger.new,
            Trigger.oldMap
        );
    }
}
