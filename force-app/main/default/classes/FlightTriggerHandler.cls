public with sharing class FlightTriggerHandler {

    public static void handleAfterUpdate(
        List<Flight__c> newFlights, 
        Map<Id, Flight__c> oldMap) {
        
        List<WorkOrder> workOrdersToCreate = new List<WorkOrder>();
        List<Id> flightIdsToNotify = new List<Id>();
        
        for (Flight__c flight : newFlights) {
            Flight__c oldFlight = oldMap.get(flight.Id);
            
            if (oldFlight.Status__c == 'On Ground 🛬' && 
                flight.Status__c == 'In Flight ✈️') {
                
                WorkOrder wo = new WorkOrder();
                wo.Subject = '✈️ Flight departed — Prepare arrival: ' + flight.FlightNumber__c;
                wo.Description = 'Flight ' + flight.FlightNumber__c + 
                                 '\nCompany: ' + flight.Compagny__c +
                                 '\nRoute: ' + flight.Origin__c + ' → ' + flight.Destination__c +
                                 '\nAircraft: ' + flight.Aircraft_type__c +
                                 '\n\nTasks:\n' +
                                 '☐ Prepare gate\n' +
                                 '☐ Prepare ground equipment\n' +
                                 '☐ Notify baggage handling team\n' +
                                 '☐ Prepare passenger assistance';
                wo.Status = 'New';
                wo.Priority = 'High';
                workOrdersToCreate.add(wo);
                flightIdsToNotify.add(flight.Id);
            }
        }
        
        if (!workOrdersToCreate.isEmpty()) {
            insert workOrdersToCreate;
            
            List<WorkOrderLineItem> lineItems = new List<WorkOrderLineItem>();
            for (WorkOrder wo : workOrdersToCreate) {
                lineItems.add(new WorkOrderLineItem(
                    WorkOrderId = wo.Id,
                    Subject = 'Prepare gate',
                    Status = 'New'
                ));
                lineItems.add(new WorkOrderLineItem(
                    WorkOrderId = wo.Id,
                    Subject = 'Prepare ground equipment',
                    Status = 'New'
                ));
                lineItems.add(new WorkOrderLineItem(
                    WorkOrderId = wo.Id,
                    Subject = 'Notify baggage handling team',
                    Status = 'New'
                ));
                lineItems.add(new WorkOrderLineItem(
                    WorkOrderId = wo.Id,
                    Subject = 'Prepare passenger assistance',
                    Status = 'New'
                ));
            }
            insert lineItems;
            sendNotifications(newFlights, flightIdsToNotify);
        }  // ← accolade fermante du if
    }  // ← accolade fermante de handleAfterUpdate
    
    private static void sendNotifications(
        List<Flight__c> flights, 
        List<Id> flightIds) {
        
        CustomNotificationType notifType = [
            SELECT Id 
            FROM CustomNotificationType 
            WHERE DeveloperName = 'Flight_Departure_Alert'
            LIMIT 1
        ];
        
        for (Flight__c flight : flights) {
            if (flightIds.contains(flight.Id)) {
                
                Messaging.CustomNotification notification = 
                    new Messaging.CustomNotification();
                
                notification.setTitle('✈️ Flight Departed: ' + flight.FlightNumber__c);
                notification.setBody(
                    flight.Origin__c + ' → ' + flight.Destination__c + 
                    ' | Prepare arrival at ' + flight.Destination__c
                );
                notification.setNotificationTypeId(notifType.Id);
                notification.setTargetId(flight.Id);
                
                try {
                    notification.send(new Set<String>{ UserInfo.getUserId() });
                } catch(Exception e) {
                    System.debug('Notification error: ' + e.getMessage());
                }
            }
        }
    }  
}  