global class DailyBookingCompletion implements Schedulable {

    global void execute(SchedulableContext sc) {

        BookingCompletionHandler.markPastBookingsCompleted();

    }

    // Helper method to schedule this class
    public static void scheduleDaily() {

        String cronExp = '0 59 23 * * ?'; // Every day at 11:59 PM

        System.schedule(
            'Daily Booking Completion Job',
            cronExp,
            new DailyBookingCompletion()
        );
    }
}