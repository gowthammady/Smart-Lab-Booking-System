public class TimetableConflictHandler {
 
  public static void checkTimetableConflicts(
      List<Timetable__c> newList,
      Map<Id, Timetable__c> oldMap) {
 
    Set<Id> labIds = new Set<Id>();
    Set<String> daySet = new Set<String>();
 
    for (Timetable__c t : newList) {
      if (!t.Is_Active__c) continue;
      labIds.add(t.Lab__c);
      daySet.add(t.Day_of_Week__c);
    }
 
    if (labIds.isEmpty()) return;
 
    List<Timetable__c> existing = [
      SELECT Id, Lab__c, Day_of_Week__c,
             Start_Time__c, End_Time__c
      FROM Timetable__c
      WHERE Lab__c IN :labIds
      AND Day_of_Week__c IN :daySet
      AND Is_Active__c = true
    ];
 
    Map<String, List<Timetable__c>> slotMap =
      new Map<String, List<Timetable__c>>();
 
    for (Timetable__c ex : existing) {
      String key = ex.Lab__c + '_' + ex.Day_of_Week__c;
 
      if (!slotMap.containsKey(key)) {
        slotMap.put(key, new List<Timetable__c>());
      }
 
      slotMap.get(key).add(ex);
    }
 
    for (Timetable__c t : newList) {
      if (!t.Is_Active__c) continue;
 
      String key = t.Lab__c + '_' + t.Day_of_Week__c;
      List<Timetable__c> slots = slotMap.get(key);
 
      if (slots == null) continue;
 
      for (Timetable__c ex : slots) {
        if (ex.Id == t.Id) continue;
 
        if (t.Start_Time__c < ex.End_Time__c &&
            ex.Start_Time__c < t.End_Time__c) {
 
          t.addError(
            'TIMETABLE CONFLICT: This lab already has a class scheduled on ' +
            ex.Day_of_Week__c +
            ' from ' + ex.Start_Time__c +
            ' to ' + ex.End_Time__c + '.'
          );
 
          break;
        }
      }
    }
  }
}
