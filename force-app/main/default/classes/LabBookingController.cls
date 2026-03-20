public with sharing class LabBookingController {

  @AuraEnabled(cacheable=true)
  public static List<Lab__c> getAvailableLabs() {
    return [SELECT Id, Name, Lab_Code__c, Capacity__c, Location__c
            FROM   Lab__c
            WHERE  Is_Active__c = true
            ORDER BY Name];
  }

  @AuraEnabled(cacheable=true)
  public static List<Branch__c> getBranches() {
    return [SELECT Id, Name, Department__c, Section__c
            FROM   Branch__c
            ORDER BY Name];
  }

  @AuraEnabled(cacheable=true)
  public static List<Lab_Booking__c> checkClash(
      Id labId, Date bookingDate, Time startTime,
      Time endTime, Id excludeId) {
    List<Lab_Booking__c> clashes = [
      SELECT Id, Class__r.Name, Start_Time__c, End_Time__c
      FROM   Lab_Booking__c
      WHERE  Lab__c          = :labId
      AND    Booking_Date__c = :bookingDate
      AND    Status__c      != 'Cancelled'
AND    Id             != :excludeId
      AND    Start_Time__c  <  :endTime
      AND    End_Time__c    >  :startTime
    ];
    return clashes;
  }

  @AuraEnabled
  public static Lab_Booking__c createBooking(
      Id labId, Id classId, Date bookingDate,
      Time startTime, Time endTime, String subject,
      String faculty, String bookingType) {
    // Server-side clash re-check (safety net)
    List<Lab_Booking__c> clashes = checkClash(
      labId, bookingDate, startTime, endTime, null);
    if (!clashes.isEmpty())
      throw new AuraHandledException(
        'CLASH DETECTED: Slot is occupied by another booking.');
    Lab_Booking__c booking = new Lab_Booking__c(
      Lab__c              = labId,
      Class__c            = classId,
      Booking_Date__c     = bookingDate,
      Start_Time__c       = startTime,
      End_Time__c         = endTime,
      Subject__c          = subject,
      Faculty__c          = faculty,
      Booking_Type__c     = bookingType,
      Status__c           = 'Confirmed'
    );
    insert booking;
    return booking;
  }

  @AuraEnabled
  public static void cancelBooking(Id bookingId) {
    Lab_Booking__c b = [SELECT Id, Status__c
                        FROM   Lab_Booking__c
                        WHERE  Id = :bookingId LIMIT 1];
    b.Status__c = 'Cancelled';
    update b;
  }
}