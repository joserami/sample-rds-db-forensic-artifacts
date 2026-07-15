import time
import pymysql
import psycopg2
import pymssql
import oracledb
import ibm_db
from pymongo import MongoClient

class DatabaseConnector:
    """Unified database connector supporting multiple engines"""
    
    def __init__(self, engine, host, port, username, password):
        self.engine = engine
        self.host = host
        self.port = port
        self.username = username
        self.password = password
        self.connection = None
        self.connect()
    
    def connect(self):
        """Establish database connection based on engine type"""
        
        if 'mysql' in self.engine or 'mariadb' in self.engine:
            self.connection = pymysql.connect(
                host=self.host,
                port=self.port,
                user=self.username,
                password=self.password,
                connect_timeout=30
            )
            self.db_type = 'mysql'
            
        elif 'postgres' in self.engine:
            self.connection = psycopg2.connect(
                host=self.host,
                port=self.port,
                user=self.username,
                password=self.password,
                database='postgres',
                connect_timeout=30
            )
            self.db_type = 'postgres'
            
        elif 'sqlserver' in self.engine:
            self.connection = pymssql.connect(
                server=self.host,
                port=self.port,
                user=self.username,
                password=self.password,
                timeout=30,
                login_timeout=30
            )
            self.db_type = 'sqlserver'
            
        elif 'oracle' in self.engine:
            self.connection = oracledb.connect(
                user=self.username,
                password=self.password,
                host=self.host,
                port=self.port,
                service_name='ORCL'
            )
            self.db_type = 'oracle'
            
        elif 'db2' in self.engine:
            conn_str = f"DATABASE=BLUDB;HOSTNAME={self.host};PORT={self.port};PROTOCOL=TCPIP;UID={self.username};PWD={self.password};"
            self.connection = ibm_db.connect(conn_str, "", "")
            self.db_type = 'db2'
            
        elif 'docdb' in self.engine:
            self.connection = MongoClient(
                host=self.host,
                port=self.port,
                username=self.username,
                password=self.password,
                tls=True,
                tlsAllowInvalidCertificates=True,
                serverSelectionTimeoutMS=30000
            )
            self.db_type = 'docdb'
            
        else:
            raise ValueError(f"Unsupported engine: {self.engine}")
    
    def execute_script(self, script):
        """Execute SQL script and return results"""
        
        start_time = time.time()
        
        if self.db_type == 'docdb':
            result = self._execute_mongo(script)
        elif self.db_type == 'db2':
            result = self._execute_db2(script)
        else:
            result = self._execute_sql(script)
        
        duration = time.time() - start_time
        result['duration'] = round(duration, 3)
        
        return result
    
    def _execute_sql(self, script):
        """Execute SQL for standard SQL databases"""
        from datetime import datetime, date
        from decimal import Decimal
        from uuid import UUID

        cursor = self.connection.cursor()
        cursor.execute(script)
        
        columns = [desc[0] for desc in cursor.description] if cursor.description else []
        rows = cursor.fetchall()
        
        # Convert non-serializable types to strings
        data = []
        for row in rows:
            row_dict = {}
            for col, val in zip(columns, row):
                if isinstance(val, (datetime, date)):
                    row_dict[col] = val.isoformat()
                elif isinstance(val, bytes):
                    row_dict[col] = '0x' + val.hex()
                elif isinstance(val, UUID):
                    row_dict[col] = str(val)
                elif isinstance(val, Decimal):
                    row_dict[col] = float(val)
                else:
                    row_dict[col] = val
            data.append(row_dict)
        
        cursor.close()
        return {'columns': columns, 'data': data}
    
    def _execute_db2(self, script):
        """Execute SQL for DB2"""
        stmt = ibm_db.exec_immediate(self.connection, script)
        
        columns = [ibm_db.field_name(stmt, i) for i in range(ibm_db.num_fields(stmt))]
        
        data = []
        row = ibm_db.fetch_assoc(stmt)
        while row:
            data.append(dict(row))
            row = ibm_db.fetch_assoc(stmt)
        
        return {'columns': columns, 'data': data}
    
    def _execute_mongo(self, script):
        """Execute MongoDB command (expects JSON format)"""
        import json
        
        command = json.loads(script)
        db_name = command.get('db', 'admin')
        collection_name = command.get('collection')
        operation = command.get('operation', 'find')
        query = command.get('query', {})
        
        db = self.connection[db_name]
        
        if operation == 'find':
            collection = db[collection_name]
            results = list(collection.find(query))
            
            for doc in results:
                if '_id' in doc:
                    doc['_id'] = str(doc['_id'])
            
            return {
                'columns': list(results[0].keys()) if results else [],
                'data': results
            }
        else:
            raise ValueError(f"Unsupported MongoDB operation: {operation}")
    
    def get_postgres_databases(self):
        """Get list of non-template, non-system databases for PostgreSQL"""
        if self.db_type != 'postgres':
            return []
        cursor = self.connection.cursor()
        cursor.execute(
            "SELECT datname FROM pg_database "
            "WHERE datistemplate = false AND datname NOT IN ('rdsadmin') "
            "ORDER BY datname"
        )
        dbs = [row[0] for row in cursor.fetchall()]
        cursor.close()
        return dbs

    def reconnect_to_database(self, dbname):
        """Close current connection and reconnect to a specific database (PostgreSQL)"""
        if self.db_type != 'postgres':
            return
        self.close()
        self.connection = psycopg2.connect(
            host=self.host,
            port=self.port,
            user=self.username,
            password=self.password,
            database=dbname,
            connect_timeout=30
        )

    def close(self):
        """Close database connection"""
        if self.connection:
            if self.db_type == 'db2':
                ibm_db.close(self.connection)
            elif self.db_type == 'docdb':
                self.connection.close()
            else:
                self.connection.close()
