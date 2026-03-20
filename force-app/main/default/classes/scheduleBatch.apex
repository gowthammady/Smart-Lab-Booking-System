String cron = '0 0 8 1 * ?';

System.schedule(
'Monthly Lab Utilization Report',
cron,
new LabUtilizationBatch()
);