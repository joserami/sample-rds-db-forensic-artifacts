/*
Author:             Jose Ramirez
Description:        Script to check current operations in Amazon DocumentDB.
                    DocumentDB equivalent of the MSSQL sp_check_openqueries stored procedure.
                    Uses currentOp to display active operations with elapsed time and blocking info.

Execution Example:
    // Run in mongo shell connected to DocumentDB:
    load("check_current_operations.js");

    // Or run directly:
    // mongo --host <endpoint> --port 27017 --username <user> --password <pass> --eval 'load("check_current_operations.js")'

Change History:     2026-APR-17  Refactored for DocumentDB
*/

// Get all current operations
var ops = db.adminCommand({ currentOp: 1, "$all": true });

print("\n=== ACTIVE OPERATIONS ===\n");
print("Total operations: " + ops.inprog.length);
print("---");

ops.inprog.forEach(function(op) {
    if (op.active) {
        var elapsedSec = op.microsecs_running ? (op.microsecs_running / 1000000).toFixed(2) : "N/A";
        var days = Math.floor(elapsedSec / 86400);
        var hours = Math.floor((elapsedSec % 86400) / 3600);
        var minutes = Math.floor((elapsedSec % 3600) / 60);
        var seconds = Math.floor(elapsedSec % 60);
        var timeLapsed = days + ":" +
            String(hours).padStart(2, '0') + ":" +
            String(minutes).padStart(2, '0') + ":" +
            String(seconds).padStart(2, '0');

        print("OpID:        " + op.opid);
        print("Active:      " + op.active);
        print("Operation:   " + (op.op || "N/A"));
        print("Namespace:   " + (op.ns || "N/A"));
        print("Client:      " + (op.client || "N/A"));
        print("AppName:     " + (op.appName || "N/A"));
        print("Elapsed:     " + timeLapsed + " (" + elapsedSec + " seconds)");
        print("WaitingLock: " + (op.waitingForLock || false));
        print("Command:     " + JSON.stringify(op.command || op.query || {}).substring(0, 200));
        print("---");
    }
});

// Summary of operations by type
print("\n=== OPERATION SUMMARY ===\n");
var summary = {};
ops.inprog.forEach(function(op) {
    var opType = op.op || "unknown";
    if (!summary[opType]) summary[opType] = { count: 0, active: 0 };
    summary[opType].count++;
    if (op.active) summary[opType].active++;
});

Object.keys(summary).forEach(function(key) {
    print(key + ": total=" + summary[key].count + ", active=" + summary[key].active);
});
