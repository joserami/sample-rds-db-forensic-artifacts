/*
  DocumentDB equivalent of MSSQL get_mem_cnt_by_component.sql
  Shows memory usage from serverStatus.
*/
var status = db.adminCommand({ serverStatus: 1 });

print("\n=== MEMORY USAGE ===\n");

if (status.mem) {
    print("Resident Memory (MB):  " + (status.mem.resident || "N/A"));
    print("Virtual Memory (MB):   " + (status.mem.virtual || "N/A"));
    print("Mapped Memory (MB):    " + (status.mem.mapped || "N/A"));
}

if (status.connections) {
    print("\n=== CONNECTIONS ===\n");
    print("Current:     " + status.connections.current);
    print("Available:   " + status.connections.available);
    print("Total Created: " + status.connections.totalCreated);
}

if (status.opcounters) {
    print("\n=== OPERATION COUNTERS ===\n");
    Object.keys(status.opcounters).forEach(function(key) {
        print(key + ": " + status.opcounters[key]);
    });
}

print("\nCapture Time: " + new Date().toISOString());
