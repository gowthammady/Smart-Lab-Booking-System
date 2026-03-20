public with sharing class LabDashboardController {

  @AuraEnabled(cacheable=true)
  public static List<Lab_Booking__c> getTodayBookings() {
    Date today = Date.today();
    return [SELECT Id, Lab__r.Name, Class__r.Name,
                   Subject__c, Start_Time__c, End_Time__c, Status__c
            FROM   Lab_Booking__c
            WHERE  Booking_Date__c = :today
            AND    Status__c      != 'Cancelled'
            ORDER BY Start_Time__c];
  }

  @AuraEnabled(cacheable=true)
  public static Map<String,Integer> getWeeklyStats() {
    Date startOfWeek = Date.today().toStartOfWeek();
    Date endOfWeek   = startOfWeek.addDays(6);
    Integer total = [SELECT COUNT() FROM Lab_Booking__c
                     WHERE Booking_Date__c >= :startOfWeek
                     AND   Booking_Date__c <= :endOfWeek
                     AND   Status__c != 'Cancelled'];
    Integer activeLabs = [SELECT COUNT() FROM Lab__c WHERE Is_Active__c = true];
    return new Map<String,Integer>{
      'totalBookings' => total,
      'activeLabs'    => activeLabs
    };
  }

  @AuraEnabled(cacheable=true)
  public static List<Lab_Booking__c> getUpcomingBookings() {
    Date today   = Date.today();
    Date in7Days = today.addDays(7);
    return [SELECT Id, Lab__r.Name, Class__r.Name,
                   Booking_Date__c, Subject__c,
                   Start_Time__c, End_Time__c
            FROM   Lab_Booking__c
            WHERE  Booking_Date__c >  :today
            AND    Booking_Date__c <= :in7Days
            AND    Status__c != 'Cancelled'
            ORDER BY Booking_Date__c, Start_Time__c
            LIMIT 10];
  }

  @AuraEnabled(cacheable=true)
  public static List<AggregateResult> getLabUtilization() {
    Date startOfWeek = Date.today().toStartOfWeek();
    Date endOfWeek   = startOfWeek.addDays(6);
    return [SELECT Lab__c labId, Lab__r.Name labName,
                   COUNT(Id) bookingCount
            FROM   Lab_Booking__c
            WHERE  Booking_Date__c >= :startOfWeek
            AND    Booking_Date__c <= :endOfWeek
            AND    Status__c != 'Cancelled'
            GROUP BY Lab__c, Lab__r.Name
            ORDER BY COUNT(Id) DESC];
  }
}
