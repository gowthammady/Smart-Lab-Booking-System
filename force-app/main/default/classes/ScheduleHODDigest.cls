global class ScheduleHODDigest implements Schedulable {

    global void execute(SchedulableContext sc) {

        HODDailyDigestSender.sendDigest();

    }

}