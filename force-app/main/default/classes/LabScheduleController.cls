public with sharing class LabScheduleController {

  @AuraEnabled(cacheable=true)
  public static List<Lab_Booking__c> getWeekBookings(Integer weekOffset) {
    Integer offset = (weekOffset == null) ? 0 : weekOffset;
    Date baseDate  = Date.today().addDays(offset * 7);
    Date monday    = baseDate.toStartOfWeek().addDays(1);
    Date saturday  = monday.addDays(5);
    return [SELECT Id, Lab__c, Lab__r.Name,
                   Class__c, Class__r.Name,
                   Booking_Date__c, Start_Time__c, End_Time__c,
                   Subject__c, Status__c, Booking_Type__c
            FROM   Lab_Booking__c
            WHERE  Booking_Date__c >= :monday
            AND    Booking_Date__c <= :saturday
            AND    Status__c != 'Cancelled'
            ORDER BY Booking_Date__c, Start_Time__c];
  }
}
