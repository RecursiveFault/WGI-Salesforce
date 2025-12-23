@isTest
public class TravelLogisticService_Test {
  @testSetup
  static void setup() {
    WordpressTestHelper.turnOffIntegration();

    //Create Contact record
    Contact contact = new Contact(
      FirstName = 'Joe',
      LastName = 'Test',
      npe01__HomeEmail__c = 'joetest@email.com'
    );
    insert contact;

    //Create Event record
    Season__c season = new Season__c(
      Name = 'Season',
      Start_Date__c = Date.today().addYears(-2),
      End_Date__c = Date.today().addYears(-1)
    );
    insert season;
    Event__c event = new Event__c(Name = 'Test Event', Season__c = season.Id);
    insert event;

    //Create two show records with lookup to Event. Show one is a 'Prelims' by Sub Type.
    Show__c show1 = new Show__c(
      Name = 'Test Show One',
      Show_Date__c = Date.today().addDays(14),
      Event__c = event.Id,
      Sub_Type__c = 'Prelims'
    );
    Show__c show2 = new Show__c(
      Name = 'Test Show Two',
      Show_Date__c = Date.today().addDays(14),
      Event__c = event.Id
    );
    insert show1;
    insert show2;
  }

  @isTest
  static void testTravelLogisticInsertOneShow() {
    //Query from setup
    Contact contact = [
      SELECT Id
      FROM Contact
      WHERE FirstName = 'Joe' AND LastName = 'Test'
      LIMIT 1
    ];
    Event__c event = [
      SELECT Id
      FROM Event__c
      WHERE Name = 'Test Event'
      LIMIT 1
    ];
    Show__c show1 = [
      SELECT Id
      FROM Show__c
      WHERE Name = 'Test Show One'
      LIMIT 1
    ];

    //Create show personnel record with lookup to show 1
    Show_Personnel__c show_personnel = new Show_Personnel__c(
      Contact__c = contact.id,
      Show__c = show1.id
    );
    insert show_personnel;

    //Create travel logistic record with lookup to contact and lookup to event
    Travel_Logistic__c travelLogistic = new Travel_Logistic__c(
      Contact__c = String.valueOf(contact.Id),
      Event__c = String.valueOf(event.Id)
    );
    insert travelLogistic;

    //Requery travelLogistic
    Travel_Logistic__c updatedTravelLogistic = [
      SELECT Id, Show_Personnel__c
      FROM Travel_Logistic__c
      WHERE Id = :travelLogistic.Id
      LIMIT 1
    ];

    System.AssertEquals(
      show_personnel.Id,
      updatedTravelLogistic.Show_Personnel__c
    );
  }

  @isTest
  static void testTravelLogisticInsertNoShows() {
    //Query from setup
    Contact contact = [
      SELECT Id
      FROM Contact
      WHERE FirstName = 'Joe' AND LastName = 'Test'
      LIMIT 1
    ];
    Event__c event = [
      SELECT Id
      FROM Event__c
      WHERE Name = 'Test Event'
      LIMIT 1
    ];

    //Create travel logistic record with lookup to contact and lookup to event
    Travel_Logistic__c travelLogistic = new Travel_Logistic__c(
      Contact__c = String.valueOf(contact.Id),
      Event__c = String.valueOf(event.Id)
    );
    insert travelLogistic;

    //Requery travelLogistic
    Travel_Logistic__c updatedTravelLogistic = [
      SELECT Id, Show_Personnel__c
      FROM Travel_Logistic__c
      WHERE Id = :travelLogistic.Id
      LIMIT 1
    ];

    System.AssertEquals(null, updatedTravelLogistic.Show_Personnel__c);
  }

  @isTest
  static void testTravelLogisticInsertTwoShows() {
    //Query from setup
    Contact contact = [
      SELECT Id
      FROM Contact
      WHERE FirstName = 'Joe' AND LastName = 'Test'
      LIMIT 1
    ];
    Event__c event = [
      SELECT Id
      FROM Event__c
      WHERE Name = 'Test Event'
      LIMIT 1
    ];
    Show__c show1 = [
      SELECT Id
      FROM Show__c
      WHERE Name = 'Test Show One'
      LIMIT 1
    ];
    Show__c show2 = [
      SELECT Id
      FROM Show__c
      WHERE Name = 'Test Show Two'
      LIMIT 1
    ];

    //Create show personnel record with lookup to show 1
    Show_Personnel__c show_personnel1 = new Show_Personnel__c(
      Contact__c = contact.id,
      Show__c = show1.id
    );
    insert show_personnel1;

    //Create show personnel record with lookup to show 2
    Show_Personnel__c show_personnel2 = new Show_Personnel__c(
      Contact__c = contact.id,
      Show__c = show2.id
    );
    insert show_personnel2;

    //Create travel logistic record with lookup to contact and lookup to event
    Travel_Logistic__c travelLogistic = new Travel_Logistic__c(
      Contact__c = String.valueOf(contact.Id),
      Event__c = String.valueOf(event.Id)
    );
    insert travelLogistic;

    //Requery travelLogistic
    Travel_Logistic__c updatedTravelLogistic = [
      SELECT Id, Show_Personnel__c
      FROM Travel_Logistic__c
      WHERE Id = :travelLogistic.Id
      LIMIT 1
    ];

    //Assert: travel logistic has lookup to show personnel record _one_, which has the sub type 'Prelims'
    System.AssertEquals(
      show_personnel1.Id,
      updatedTravelLogistic.Show_Personnel__c
    );
  }

  @isTest
  static void testTravelLogisticUpdate() {
    //Query from setup
    Contact contact = [
      SELECT Id
      FROM Contact
      WHERE FirstName = 'Joe' AND LastName = 'Test'
      LIMIT 1
    ];
    Event__c event = [
      SELECT Id
      FROM Event__c
      WHERE Name = 'Test Event'
      LIMIT 1
    ];
    Show__c show1 = [
      SELECT Id
      FROM Show__c
      WHERE Name = 'Test Show One'
      LIMIT 1
    ];

    //Create show personnel record with lookup to show 1
    Show_Personnel__c show_personnel = new Show_Personnel__c(
      Contact__c = contact.id,
      Show__c = show1.id
    );
    insert show_personnel;

    //Create travel logistic record with lookup to contact and lookup to event
    Travel_Logistic__c travelLogistic = new Travel_Logistic__c();
    insert travelLogistic;

    //Test some bad data
    travelLogistic.Contact__c = 'abc';
    travelLogistic.Contact__c = 'def';

    update travelLogistic;

    travelLogistic.Contact__c = String.valueOf(contact.Id);
    travelLogistic.Event__c = String.valueOf(event.Id);

    update travelLogistic;

    //Requery travelLogistic
    Travel_Logistic__c updatedTravelLogistic = [
      SELECT Id, Show_Personnel__c
      FROM Travel_Logistic__c
      WHERE Id = :travelLogistic.Id
      LIMIT 1
    ];

    System.AssertEquals(
      show_personnel.Id,
      updatedTravelLogistic.Show_Personnel__c
    );
  }
}