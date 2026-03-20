public class LabBookingTriggerHandler {
  public static void handleBeforeUpsert(
      List<Lab_Booking__c> newList, Map<Id, Lab_Booking__c> oldMap) {
    validateTimeOrder(newList);
    checkForClashes(newList, oldMap);
  }

  private static void validateTimeOrder(List<Lab_Booking__c> newList) {
    for (Lab_Booking__c b : newList) {
      if (b.Status__c == 'Cancelled') continue;
      if (b.End_Time__c != null && b.Start_Time__c != null)
        if (b.End_Time__c <= b.Start_Time__c)
          b.End_Time__c.addError('End Time must be after Start Time.');
    }
  }

  private static void checkForClashes(
      List<Lab_Booking__c> newList, Map<Id, Lab_Booking__c> oldMap) {
    Set<Id>   labIds = new Set<Id>();
    Set<Date> dates  = new Set<Date>();
    for (Lab_Booking__c b : newList) {
      if (b.Status__c == 'Cancelled') continue;
      labIds.add(b.Lab__c);
      dates.add(b.Booking_Date__c);
    }
    if (labIds.isEmpty()) return;
    List<Lab_Booking__c> existing = [
      SELECT Id, Lab__c, Class__r.Name,
             Booking_Date__c, Start_Time__c, End_Time__c
      FROM   Lab_Booking__c
      WHERE  Lab__c IN :labIds
      AND    Booking_Date__c IN :dates
      AND    Status__c != 'Cancelled'
    ];
    Map<String, List<Lab_Booking__c>> bMap =
      new Map<String, List<Lab_Booking__c>>();
    for (Lab_Booking__c ex : existing) {
      String k = ex.Lab__c + '_' + ex.Booking_Date__c;
      if (!bMap.containsKey(k))
        bMap.put(k, new List<Lab_Booking__c>());
      bMap.get(k).add(ex);
    }
    for (Lab_Booking__c b : newList) {
      if (b.Status__c == 'Cancelled') continue;
      String k = b.Lab__c + '_' + b.Booking_Date__c;
      List<Lab_Booking__c> slot = bMap.get(k);
 if (slot == null) continue;
      for (Lab_Booking__c ex : slot) {
        if (ex.Id == b.Id) continue;
        if (b.Start_Time__c < ex.End_Time__c &&
            ex.Start_Time__c < b.End_Time__c) {
          b.addError('CLASH DETECTED: ' + ex.Lab__r?.Name +
            ' is booked by ' + (ex.Class__r?.Name ?? 'another class') +
            ' from ' + ex.Start_Time__c + ' to ' + ex.End_Time__c + '.');
          break;
        }
      }
    }
  }
}
