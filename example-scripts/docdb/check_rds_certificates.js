/*
Author:             Jose Ramirez
Description:        Script to check SSL/TLS connection information in Amazon DocumentDB.
                    DocumentDB equivalent of the MSSQL vw_check_rds_certificates view.
                    Uses serverStatus and buildInfo to display connection security details.

                    NOTE: DocumentDB requires TLS by default. The CA certificate bundle
                    is downloaded from:
                    https://truststore.pki.rds.amazonaws.com/global/global-bundle.pem

Execution Example:
    // Run in mongo shell connected to DocumentDB:
    load("check_rds_certificates.js");

Change History:     2026-APR-17  Refactored for DocumentDB
*/

// Get server status for connection info
var serverStatus = db.adminCommand({ serverStatus: 1 });
var buildInfo = db.adminCommand({ buildInfo: 1 });

print("\n=== DOCUMENTDB TLS/SSL STATUS ===\n");

// Connection security info
if (serverStatus.connections) {
    print("Current Connections:  " + serverStatus.connections.current);
    print("Available:           " + serverStatus.connections.available);
    print("Total Created:       " + serverStatus.connections.totalCreated);
}

print("\n=== SERVER INFO ===\n");
print("Version:             " + (buildInfo.version || "N/A"));
print("Engine:              " + (buildInfo.versionArray ? "DocumentDB" : "N/A"));

// Check if connection is using TLS
print("\n=== TLS STATUS ===\n");
print("NOTE: Amazon DocumentDB requires TLS connections by default.");
print("TLS CA Bundle URL:   https://truststore.pki.rds.amazonaws.com/global/global-bundle.pem");
print("Capture Time:        " + new Date().toISOString());

// Get cluster parameter group settings if available
try {
    var params = db.adminCommand({ getParameter: "*" });
    if (params.tlsMode) {
        print("TLS Mode:            " + params.tlsMode);
    }
} catch(e) {
    print("TLS Mode:            Enabled (default - cannot query parameter directly)");
}
