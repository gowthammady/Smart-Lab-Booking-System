public class LabMaintenanceLockHandler {
 
  public static void checkLabActiveStatus(
      List<Lab_Booking__c> newList) {
 
    // Collect all lab IDs referenced in new bookings
    Set<Id> labIds = new Set<Id>();
    for (Lab_Booking__c b : newList) {
      if (b.Lab__c != null) {
        labIds.add(b.Lab__c);
      }
    }
 
    // Query lab active status
    Map<Id, Lab__c> labMap = new Map<Id, Lab__c>([
      SELECT Id, Name, Is_Active__c
      FROM Lab__c
      WHERE Id IN :labIds
    ]);


    
 
    // Block bookings on inactive labs
    for (Lab_Booking__c b : newList) {
      if (b.Status__c == 'Cancelled') continue;
 
      Lab__c lab = labMap.get(b.Lab__c);
 
      if (lab != null && !lab.Is_Active__c) {
        b.addError(
          lab.Name +
          ' is currently inactive (under maintenance). ' +
          'Please choose a different lab or contact the Lab In-Charge.'
        );
      }
    }
  }
}