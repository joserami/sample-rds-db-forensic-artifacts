/*
Author:             Jose Ramirez
Description:        Script to check replica set health status in Amazon DocumentDB.
                    DocumentDB equivalent of the MSSQL vw_check_ag_hadr_health_status view.
                    Uses replSetGetStatus to monitor cluster replication health.

Execution Example:
    // Run in mongo shell connected to DocumentDB:
    load("check_replicaset_health.js");

Change History:     2026-APR-17  Refactored for DocumentDB
*/

// Get replica set status
var rsStatus = db.adminCommand({ replSetGetStatus: 1 });

print("\n=== REPLICA SET HEALTH STATUS ===\n");
print("Set Name:     " + rsStatus.set);
print("Date:         " + rsStatus.date);
print("My State:     " + rsStatus.myState);
print("---");

print("\n=== MEMBER DETAILS ===\n");

rsStatus.members.forEach(function(member) {
    var lagSeconds = 0;
    if (member.optimeDate && rsStatus.members[0].optimeDate) {
        lagSeconds = (rsStatus.members[0].optimeDate - member.optimeDate) / 1000;
    }

    print("Name:              " + member.name);
    print("State:             " + member.stateStr + " (code: " + member.state + ")");
    print("Health:            " + (member.health === 1 ? "UP" : "DOWN"));
    print("Uptime (sec):      " + (member.uptime || "N/A"));
    print("Optime:            " + JSON.stringify(member.optime || {}));
    print("OptimeDate:        " + (member.optimeDate || "N/A"));
    print("Replication Lag:   " + lagSeconds.toFixed(1) + " seconds");
    print("Last Heartbeat:    " + (member.lastHeartbeat || "N/A"));
    print("Last Heartbeat Recv: " + (member.lastHeartbeatRecv || "N/A"));
    print("Ping (ms):         " + (member.pingMs || "N/A"));
    print("Sync Source:       " + (member.syncSourceHost || "N/A"));
    print("Self:              " + (member.self || false));
    print("---");
});

// Summary
print("\n=== CLUSTER SUMMARY ===\n");
var primaryCount = 0;
var secondaryCount = 0;
var downCount = 0;
rsStatus.members.forEach(function(m) {
    if (m.stateStr === "PRIMARY") primaryCount++;
    else if (m.stateStr === "SECONDARY") secondaryCount++;
    if (m.health !== 1) downCount++;
});
print("Primary nodes:   " + primaryCount);
print("Secondary nodes: " + secondaryCount);
print("Down nodes:      " + downCount);
print("Total members:   " + rsStatus.members.length);
