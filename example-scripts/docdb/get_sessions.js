/*
  DocumentDB equivalent of MSSQL get_sessions.sql
  Shows active operations with elapsed time and resource usage.
*/
var ops = db.adminCommand({ currentOp: 1, "$all": false });

print("\n=== ACTIVE USER SESSIONS ===\n");

ops.inprog.forEach(function(op) {
    if (op.active && op.op !== 'none') {
        var elapsedSec = op.microsecs_running ? (op.microsecs_running / 1000000).toFixed(2) : 0;
        var days = Math.floor(elapsedSec / 86400);
        var hours = Math.floor((elapsedSec % 86400) / 3600);
        var minutes = Math.floor((elapsedSec % 3600) / 60);
        var seconds = Math.floor(elapsedSec % 60);

        print("OpID:        " + op.opid);
        print("Operation:   " + (op.op || "N/A"));
        print("Namespace:   " + (op.ns || "N/A"));
        print("D:HH:MM:SS:  " + days + ":" +
            String(hours).padStart(2, '0') + ":" +
            String(minutes).padStart(2, '0') + ":" +
            String(seconds).padStart(2, '0'));
        print("Client:      " + (op.client || "N/A"));
        print("AppName:     " + (op.appName || "N/A"));
        print("WaitingLock: " + (op.waitingForLock || false));
        print("Command:     " + JSON.stringify(op.command || op.query || {}).substring(0, 300));
        print("---");
    }
});
