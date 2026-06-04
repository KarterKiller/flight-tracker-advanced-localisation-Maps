public with sharing class WorkOrderTaskController {

    @AuraEnabled(cacheable=false)
    public static List<WorkOrderLineItem> getTasks(String workOrderId) {
        return [
            SELECT Id, Subject, Status, Description
            FROM WorkOrderLineItem
            WHERE WorkOrderId = :workOrderId
            ORDER BY CreatedDate ASC
        ];
    }

    @AuraEnabled
    public static void completeTask(String taskId) {
        WorkOrderLineItem task = new WorkOrderLineItem(
            Id = taskId,
            Status = 'Completed'
        );
        update task;
    }

    @AuraEnabled
    public static void checkAndCompleteWorkOrder(String workOrderId) {
        List<WorkOrderLineItem> tasks = [
            SELECT Id, Status 
            FROM WorkOrderLineItem 
            WHERE WorkOrderId = :workOrderId
        ];

        Boolean allDone = true;
        for (WorkOrderLineItem t : tasks) {
            if (t.Status != 'Completed') {
                allDone = false;
                break;
            }
        }

        if (allDone) {
            WorkOrder wo = new WorkOrder(
                Id = workOrderId,
                Status = 'Completed'
            );
            update wo;
        }
    }

    @AuraEnabled
    public static WorkOrder getWorkOrder(String workOrderId) {
        return [
            SELECT Id, Subject, Status, Priority, Description
            FROM WorkOrder
            WHERE Id = :workOrderId
            LIMIT 1
        ];
    }
}

    
