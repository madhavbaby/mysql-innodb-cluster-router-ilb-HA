# What is MySQL Router?

*** MySQL Router is a smart proxy that sits between applications and the MySQL InnoDB Cluster. ***

Instead of applications connecting directly to database nodes, they connect to MySQL Router, and Router decides:

    *    Which node is Primary (Read/Write)

    *    Which nodes are Read-Only

    *    Where to send traffic during failover

# Why MySQL Router is Required in InnoDB Cluster?

*** In an InnoDB Cluster: ***

    *    The Primary node can change automatically

    *    Applications cannot track this change

    *    Hard-coding IPs leads to downtime

*** MySQL Router solves this by: ***

    *    Watching cluster metadata

    *    Automatically routing traffic

    *    Handling failovers without app changes

# Create Router Data Directory in the VM

cmd: mkdir -p /home/madhav/data

# What Is MySQL Router Bootstrap and Why Do We Use It?

MySQL Router is a lightweight middleware that sits between:

    * Application  →  MySQL Router  →  InnoDB Cluster
    
Its job is to:

    *    Accept database connections from applications

    *    Automatically forward them to the correct MySQL node

    *    Hide cluster complexity from the application

# Run the Bootstrap command:

    cmd: sudo mysqlrouter --bootstrap ic@< node-01-ip >:3306 --directory /<path-of-dir>/data --user=madhav

Response:

    # MySQL Router configured for the InnoDB Cluster 'idb-cluster'

    After this MySQL Router has been started with the generated configuration

    $ mysqlrouter -c /home/madhav/data/mysqlrouter.conf

    InnoDB Cluster 'idb-cluster' can be reached by connecting to:

    ## MySQL Classic protocol

    - Read/Write Connections: localhost:6446
    - Read/Only Connections:  localhost:6447

    ## MySQL X protocol

    - Read/Write Connections: localhost:6448
    - Read/Only Connections:  localhost:6449


# Check the port listen or not

    cmd: netstat -tulpn

Note: If the port are not listening run the "start.sh" script residing on the /data dir of mysqlrouter.

    cmd: /start.sh


