# Create MySQL Innodb Cluster

A MySQL InnoDB Cluster is a high-availability database setup where multiple MySQL servers work together as one system.

# configure local instance
# Why do we need to configure the local instance?

A normal MySQL server cannot join a cluster by default.

command : " dba.configure_local_instance() " prepares this server to join the InnoDB Cluster by:

    *    Enabling GTID Mode

    *    Enabling Binary Logging

    *    Configuring server_id

    *    Setting replication settings

    *    Creating an admin user for cluster communication

    *    Ensuring the MySQL instance meets all cluster requirements

    *    Restarting MySQL if needed

# How the configuration works?

On each node (Node1, Node2, Node3) you must:

    *    Login to MySQL Shell

    *    Connect as root

    *    Run the configuration command

    *    Select option to create a cluster admin user

    *    Use the same username & password across all nodes

# open MySQL Shell

command : mysqlsh

# connect as root

MySQL PY: \connect root@localhost

Troubleshoot: Getting password related issue 

    create an password for mysql root user then connect mysql shell with root user and enter the new root password.

# Configure this MySQL instance to be cluster-ready

MySQL PY: dba.configure_local_instance()

*** After authentication you should get this kind of screen: ***


# Responses to those questions with the following answers:

During this command:

    Choose optin 2 : Create a new admin account for InnoDB cluster with minimal required grants.

    Give username: ( username ) 

    Give password: ( password ) 

Note: This username and password used in the remaining nodes as well.

   *** Enabling GTID Mode settings before cluster creation ***

    Do you want to perform the required configuration changes?: y

    Do you want to restart the instance after configuring it?: y


# Step 2 — Verify required settings before cluster creation

command:

   *** Login as cluster admin user (NOT root) ***

    \connect <username>@localhost

    For check : \sql select @@binlog_transaction_dependency_tracking, @@gtid_mode, @@server_id;


   *** Checks the server is ready for InnoDB cluster ***

   command: dba.check_instance_configuration()

   Response:
    
    Instance configuration is compatible with InnoDB cluster
    {
    "status": "ok"
    }


# Step 3 — Create the InnoDB Cluster (on Node 1 only)

Here initialize the InnoDB Cluster on the first node. This makes the node the first (primary) member of the group replication cluster, creates the internal metadata schema, and starts the cluster control plane

   *** What does “creating the cluster” mean? ***

Creating the cluster means:

    *    You are initializing the first node as the PRIMARY database.

    *    You are starting a Group Replication group, which other nodes will join later.

    *    You are creating the cluster metadata database (mysql_innodb_cluster_metadata) inside MySQL.

    *    You establish the cluster name (example: idb-cluster).

   *** 3.1 Connect to MySQL Shell as cluster admin ***

Why: must be connected as the ic ( new admin user) user (not root) because cluster operations use the cluster-admin account.

   *** 3.2 open MySQL Shell (interactive) ***
    mysqlsh

   *** 3.3 inside mysqlsh connect as cluster admin (replace password when prompted) ***

    \connect ic@localhost

Expected: you are now in mysqlsh connected as ic. Prompt shows ic@localhost / JS (or PY depending on mode).


   *** 3.4 Create the cluster object ***

Why: dba.createCluster("idb-cluster") initializes the cluster — creates metadata tables, sets up group replication on this node, and marks this node as the first PRIMARY.

    MySQL PY: dba.create_cluster("idb-cluster")

   *** 3.5 Verify cluster was created ***

    MySQL PY: dba.get_cluster()

" This retrieves the cluster object and shows basic info "

   *** 3.6 Store cluster in a variable ***

    MySQL PY: herc = dba.get_cluster()

herc = variable name (you can use any name like cluster, myCluster, etc.)
Stores the cluster object for easy access
       
   *** 3.6 Check detailed cluster status *** 
    
    MySQL PY: herc.status()

# Step 4 — Add Other Nodes to Cluster

Here, It does NOT create separate clusters. It adds instances (nodes) to the SAME cluster to form a group replication setup.

Note: Before doing these steps make sure node-02 and node-03 set up was successfully completed.

   *** 4.1 Add second instance/node to the cluster ***

    MySQL PY: herc.add_instance('ic@<hostname>')
    
    ```
    - Replace `<hostname>` with actual hostname like `vm2` or IP like `192.168.1.102`
    - Example: `herc.add_instance('ic@vm2')`

    **2. Select recovery method when prompted:**
    ```

    MySQL PY: Select: Clone -> C
    
Description:
        Clone copies data from existing member to new member
        Press C and Enter
        This automatically syncs the new node with the cluster

   *** Add third instance (repeat the same process) ***

    MySQL PY: herc.add_instance('ic@<hostname>')

    Select Clone → C again

   *** Check cluster status (shows all 3 nodes) ***

   MySQL PY: herc.status()

Description: 
        The output shows all three instances/members with their status (ONLINE, PRIMARY, SECONDARY)
        The output shows cluster topology and health


# Step 5 — Verify Cluster Metadata and Replication Status (Optional but Recommended) 

Description: 
After creating the cluster, we can check the internal metadata and replication status to confirm that:

    *    The metadata database was created successfully

    *    Cluster information is stored correctly

    *    Group Replication is running

    *    Node1 is registered as a cluster member

   *** 5.1 Switch to SQL mode inside MySQL Shell ***

    MySQL PY:\sql

   *** 5.2 Show available databases  ***

   show schemas;

   *** 5.3 Check InnoDB Cluster metadata ***

   use mysql_innodb_cluster_metadata;
   show tables;

Note: This schema contains the cluster configuration, nodes information, replication details, etc.

   *** 5.4 Check replication information  ***
   
   use performance_schema;
   show tables;

Note: performance_schema contains low-level replication and monitoring information.

   *** 5.5 Check Group Replication members ***

   select * from replication_group_members;

Note: Confirms whether VM1 is part of the replication group and shows


# Step 6 - create an application user on node-01.
# Note: The same application user is used end-to-end — through the Internal Load Balancer, through any Router VM, and finally authenticated by the MySQL cluster.

step 1: mysqlsh

# create an user with password.
step2: create user app@'%' identified by 'App@321';

# Grant permission to the user.
step3: grant all on *.* to app@'%';

# Execute privilege
step 4: flush privileges;                       

# Try to log in vm and check whether is working or not.

cmd: mysql -h (hostname or ip ) -u (username) -P RW/RO -p 
