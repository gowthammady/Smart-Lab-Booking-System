trigger TimetableTrigger on Timetable__c
(before insert, before update) {

    TimetableConflictHandler.checkTimetableConflicts(
        Trigger.new,
        Trigger.oldMap
    );

}