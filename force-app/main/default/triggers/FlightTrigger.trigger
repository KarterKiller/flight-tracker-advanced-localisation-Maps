trigger FlightTrigger on Flight__c (after update) {
    FlightTriggerHandler.handleAfterUpdate(
        Trigger.new, 
        Trigger.oldMap
    );
}