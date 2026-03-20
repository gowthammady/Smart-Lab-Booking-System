public class HODDailyDigestSender {

    public static void sendDigest() {

        Date today = Date.today();

        List<Lab_Booking__c> todayBkgs = [
            SELECT Id, Lab__c, Lab__r.Name,
                   Class__c, Subject__c,
                   Start_Time__c, End_Time__c,
                   Faculty__c, Status__c
            FROM Lab_Booking__c
            WHERE Booking_Date__c = :today
            AND Status__c != 'Cancelled'
            ORDER BY Lab__r.Name, Start_Time__c
        ];

        if(todayBkgs.isEmpty()) return;

        String body = 'MCA LAB BOOKING - DAILY DIGEST\n\n';
        body += 'Date : ' + today + '\n';
        body += 'Total Sessions : ' + todayBkgs.size() + '\n\n';

        String currentLab = '';

        for(Lab_Booking__c b : todayBkgs){

            if(currentLab != b.Lab__r.Name){
                currentLab = b.Lab__r.Name;
                body += '\n' + currentLab + '\n';
                body += '-----------------------\n';
            }

            body += b.Start_Time__c + ' - ' + b.End_Time__c;
            body += ' | ' + b.Class__c;
            body += ' | ' + b.Subject__c;
            body += ' | ' + (b.Faculty__c != null ? b.Faculty__c : 'N/A') + '\n';
        }

        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();

        mail.setToAddresses(new String[] {'hod@mcadept.edu'});
        mail.setSubject('Lab Booking Daily Digest - ' + today);
        mail.setPlainTextBody(body);

        Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{mail});
    }
}
