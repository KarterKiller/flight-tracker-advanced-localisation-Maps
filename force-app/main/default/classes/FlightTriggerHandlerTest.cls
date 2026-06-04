@isTest
public class FlightTriggerHandlerTest {

    @TestSetup
    static void setup() {
        Flight__c flight = new Flight__c();
        flight.Name = 'EK789';
        flight.FlightNumber__c = 'EK789';
        flight.Compagny__c = 'Emirates';
        flight.Aircraft_type__c = 'Boeing 777';
        flight.Origin__c = 'DXB';
        flight.Destination__c = 'GVA';
        flight.DepartureDate__c = Date.today();
        flight.Status__c = 'On Ground 🛬';
        insert flight;
    }

    @isTest
    static void testStatusChangeCreatesWorkOrder() {
        Flight__c flight = [SELECT Id FROM Flight__c WHERE FlightNumber__c = 'EK789' LIMIT 1];
        
        Test.startTest();
        flight.Status__c = 'In Flight ✈️';
        update flight;
        Test.stopTest();
        
        List<WorkOrder> workOrders = [
            SELECT Id, Subject 
            FROM WorkOrder 
            WHERE Subject LIKE '%EK789%'
        ];
        
        System.assertEquals(1, workOrders.size(), 'Should create 1 Work Order');
        System.assert(
            workOrders[0].Subject.contains('EK789'), 
            'Subject should contain flight number'
        );
    }

    @isTest
    static void testNoWorkOrderWhenStatusUnchanged() {
        Flight__c flight = [SELECT Id FROM Flight__c WHERE FlightNumber__c = 'EK789' LIMIT 1];
        
        Test.startTest();
        flight.Compagny__c = 'Emirates Updated';
        update flight;
        Test.stopTest();
        
        List<WorkOrder> workOrders = [
            SELECT Id FROM WorkOrder WHERE Subject LIKE '%EK789%'
        ];
        
        System.assertEquals(0, workOrders.size(), 'Should not create Work Order');
    }
}