@isTest
public class LabBookingTestSuite {
  static Lab__c     testLab1, testLab2;
  static Branch__c cls1, cls2;

  @TestSetup
  static void setup() {
    testLab1 = new Lab__c(Name='Programming Lab',
      Lab_Code__c='PL-01', Is_Active__c=true, Capacity__c=30);
    testLab2 = new Lab__c(Name='Database Lab',
      Lab_Code__c='DB-01', Is_Active__c=true, Capacity__c=30);
    insert new List<Lab__c>{ testLab1, testLab2 };
    cls1 = new Branch__c(Name='CSE A',
      Department__c='Computer Science', Section__c='A', Strength__c=60);
    cls2 = new Branch__c(Name='CSE B',
      Department__c='Computer Science', Section__c='B', Strength__c=60);
    insert new List<Branch__c>{ cls1, cls2 };
  }

  // Helper: builds a booking without inserting
  static Lab_Booking__c makeBooking(
      Id labId, Id classId, Date d,
      Integer startH, Integer endH, String status) {
    return new Lab_Booking__c(
      Lab__c          = labId,
      Class__c        = classId,
      Booking_Date__c = d,
      Start_Time__c   = Time.newInstance(startH,0,0,0),
      End_Time__c     = Time.newInstance(endH,0,0,0),
      Subject__c      = 'Test Subject',
      Booking_Type__c = 'Regular',
      Status__c       = status
    );
  }

  @isTest static void test_NoClash_SameLab_DifferentTimes() {
    Lab__c       l = [SELECT Id FROM Lab__c WHERE Lab_Code__c='PL-01'];
    Branch__c c = [SELECT Id FROM Branch__c WHERE Name='CSE A'];
    Date d = Date.today().addDays(1);
    insert makeBooking(l.Id, c.Id, d, 9, 11, 'Confirmed');
    Test.startTest();
    insert makeBooking(l.Id, c.Id, d, 13, 15, 'Confirmed');
    Test.stopTest();
    System.assertEquals(2, [SELECT COUNT() FROM Lab_Booking__c]);
  }

  @isTest static void test_FullClash_SameLab_SameTime() {
    Lab__c       l  = [SELECT Id FROM Lab__c WHERE Lab_Code__c='PL-01'];
    Branch__c c1 = [SELECT Id FROM Branch__c WHERE Name='CSE A'];
    Branch__c c2 = [SELECT Id FROM Branch__c WHERE Name='CSE B'];
    Date d = Date.today().addDays(1);
    insert makeBooking(l.Id, c1.Id, d, 9, 11, 'Confirmed');
    try {
      insert makeBooking(l.Id, c2.Id, d, 9, 11, 'Confirmed');
      System.assert(false, 'Expected clash exception');
    } catch (DmlException e) {
      System.assert(e.getMessage().contains('CLASH DETECTED'));
    }
  }

  @isTest static void test_CancelledBooking_DoesNotBlock() {
    Lab__c       l  = [SELECT Id FROM Lab__c WHERE Lab_Code__c='PL-01'];
    Branch__c c1 = [SELECT Id FROM Branch__c WHERE Name='CSE A'];
    Branch__c c2 = [SELECT Id FROM Branch__c WHERE Name='CSE B'];
    Date d = Date.today().addDays(1);
    insert makeBooking(l.Id, c1.Id, d, 9, 11, 'Cancelled');
    Test.startTest();
    insert makeBooking(l.Id, c2.Id, d, 9, 11, 'Confirmed');
    Test.stopTest();
    System.assertEquals(2, [SELECT COUNT() FROM Lab_Booking__c]);
  }

  @isTest static void test_GetAvailableLabs() {
    List<Lab__c> labs = LabBookingController.getAvailableLabs();
    System.assertEquals(2, labs.size());
  }

  @isTest static void test_CreateBooking_Success() {
    Lab__c       l = [SELECT Id FROM Lab__c WHERE Lab_Code__c='PL-01'];
    Branch__c c = [SELECT Id FROM Branch__c WHERE Name='CSE A'];
    Date d = Date.today().addDays(2);
    Test.startTest();
    Lab_Booking__c b = LabBookingController.createBooking(
      l.Id, c.Id, d,
      Time.newInstance(10,0,0,0),
      Time.newInstance(12,0,0,0),
      'Java Lab', 'Prof. Smith', 'Regular'
    );
    Test.stopTest();
    System.assertNotEquals(null, b.Id);
  }
}
