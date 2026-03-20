public class BookingConfirmationQueueable implements Queueable {

    private Id bookingId;

    public BookingConfirmationQueueable(Id bookingId) {
        this.bookingId = bookingId;
    }

    public void execute(QueueableContext ctx) {

        Lab_Booking__c b = [
            SELECT Id, Name,
                   Lab__r.Name,
                   Class__r.Name,
                   Booking_Date__c,
                   Start_Time__c,
                   End_Time__c,
                   Subject__c
            FROM Lab_Booking__c
            WHERE Id = :bookingId
            LIMIT 1
        ];

        Messaging.SingleEmailMessage mail =
            new Messaging.SingleEmailMessage();

        mail.setSubject('Booking Confirmed: ' + b.Name);

        mail.setPlainTextBody(
            'Booking ID : ' + b.Name + '\n' +
            'Lab : ' + b.Lab__r.Name + '\n' +
            'Class : ' + b.Class__r.Name + '\n' +
            'Date : ' + b.Booking_Date__c + '\n' +
            'Time : ' + b.Start_Time__c + ' to ' + b.End_Time__c
        );

        Messaging.sendEmail(
            new List<Messaging.SingleEmailMessage>{mail}
        );
    }
}