global class LabUtilizationBatch
    implements Database.Batchable<SObject>,
               Database.Stateful {

  private Date firstOfLastMonth;
  private Date lastOfLastMonth;
  private String summaryBody = '';

  global LabUtilizationBatch() {

    Date today = Date.today();
    firstOfLastMonth = today.addMonths(-1).toStartOfMonth();
    lastOfLastMonth = today.toStartOfMonth().addDays(-1);

  }

  global Database.QueryLocator start(Database.BatchableContext bc) {

    return Database.getQueryLocator([
      SELECT Id,
             Lab__r.Name,
             Class__r.Name,
             Booking_Date__c,
             Start_Time__c,
             End_Time__c,
             Subject__c,
             Status__c
      FROM Lab_Booking__c
      WHERE Booking_Date__c >= :firstOfLastMonth
      AND Booking_Date__c <= :lastOfLastMonth
      AND Status__c != 'Cancelled'
    ]);

  }

  global void execute(Database.BatchableContext bc,
      List<Lab_Booking__c> scope) {

    Map<String,Integer> labCount = new Map<String,Integer>();
    Map<String,Integer> classCount = new Map<String,Integer>();

    for (Lab_Booking__c b : scope) {

      String labKey = b.Lab__r.Name;
      String classKey = b.Class__r.Name;

      labCount.put(labKey,
        (labCount.containsKey(labKey) ? labCount.get(labKey) : 0) + 1);

      classCount.put(classKey,
        (classCount.containsKey(classKey) ? classCount.get(classKey) : 0) + 1);

    }

    for (String lab : labCount.keySet()) {

      summaryBody += lab + ' : ' + labCount.get(lab) + ' sessions\n';

    }

  }

  global void finish(Database.BatchableContext bc) {

    Messaging.SingleEmailMessage mail =
      new Messaging.SingleEmailMessage();

    mail.setToAddresses(
      new List<String>{'hod@mcadept.edu'}
    );

    mail.setSubject(
      'Monthly Lab Utilization Report — ' +
      firstOfLastMonth.month() + '/' +
      firstOfLastMonth.year()
    );

    mail.setPlainTextBody(summaryBody);

    Messaging.sendEmail(
      new List<Messaging.SingleEmailMessage>{mail}
    );

  }
}