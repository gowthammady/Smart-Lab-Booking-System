public class BookingCompletionHandler {

    // Called from a scheduled job
    // Finds all Confirmed bookings with past dates and marks them Completed
    public static void markPastBookingsCompleted() {

        Date today = Date.today();

        List<Lab_Booking__c> toComplete = [
            SELECT Id, Status__c, Booking_Date__c
            FROM Lab_Booking__c
            WHERE Status__c = 'Confirmed'
            AND Booking_Date__c < :today
        ];

        for (Lab_Booking__c b : toComplete) {
            b.Status__c = 'Completed';
        }

        if (!toComplete.isEmpty()) {
            update toComplete;
        }
    }

    // Prevent editing completed bookings
    public static void preventEditOnCompleted(
        List<Lab_Booking__c> newList,
        Map<Id, Lab_Booking__c> oldMap
    ) {

        for (Lab_Booking__c b : newList) {

            Lab_Booking__c old = oldMap.get(b.Id);

            if (old != null && old.Status__c == 'Completed') {
                b.addError('Completed bookings cannot be edited.');
            }
        }
    }
}