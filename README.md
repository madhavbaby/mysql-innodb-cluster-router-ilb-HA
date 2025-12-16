# MySQL InnoDB Cluster with High Availability (HA)

This document explains how to deploy a **3-node MySQL InnoDB Cluster** with **2 MySQL Router nodes**, configure **GTID-based Group Replication**, and validate **automatic failover and read/write splitting**.

---

##  Why MySQL InnoDB Cluster?

MySQL InnoDB Cluster is a **native HA solution** provided by MySQL that combines:

* **MySQL Group Replication** (synchronous replication)
* **MySQL Shell** (administration & automation)
* **MySQL Router** (traffic routing & read/write splitting)

### Key Benefits

* **High Availability with automatic failover**
* **Synchronous replication** (no data loss)
* **Automatic read/write splitting** via MySQL Router
* **Zero-downtime primary switchovers**
* **InnoDB storage engine** for transactions, indexing, and durability

---

## Key Concepts (Must Know Before Starting)

### GTID Mode (Global Transaction Identifier)

GTID assigns a **globally unique ID** to every transaction.

**Why GTID is mandatory?**

* With GTID → replication is **reliable, trackable, and automation-friendly**
* Without GTID → replicas must guess transaction positions → **replication conflicts**

GTID ensures **error-free replication and clean failover**.

---

## Architecture Overview

* **3 MySQL Server nodes** (InnoDB Cluster)
* **2 MySQL Router nodes**
* **Single Primary / Multiple Secondary model**
* Clients connect **only via MySQL Router**

---

## Step-by-Step Deployment

## Step 1 — Install Required Packages (All DB Nodes)

Install the following on **all 3 MySQL nodes**:

* MySQL Server
* MySQL Shell (`mysqlsh`)
* MySQL Router

---

## Step 2 — Login to MySQL Shell

```bash
mysqlsh
```

Connect as root (local instance):

```text
\connect root@localhost
```

---

## Step 3 — Prepare MySQL Instances

Run the configuration wizard:

```text
dba.configure_local_instance()
```

### Important Choices

* Choose **Option 2**:
  **“Create admin account for InnoDB Cluster”**
* Example user: `ic`
* Use **same username & password on all 3 nodes**

    **Root user cannot be used** for cluster operations.

Repeat this step on **all 3 servers**.

---

## Step 4 — Connect Using Cluster Admin User

Connect using the newly created cluster admin user:

```text
\connect ic@localhost
```

This user:

* Creates clusters
* Communicates between nodes
* Manages replication

---

## Step 5 — Validate GTID & Configuration

Check required values:

```sql
SELECT @@binlog_transaction_dependency_tracking,
       @@gtid_mode,
       @@server_id;
```

Validate instance configuration:

```text
dba.check_instance_configuration()
```

Expected output:

```json
{
  "status": "ok"
}
```

Repeat this check on **all nodes**.

---

## Step 6 — Create InnoDB Cluster (VM1)

Create the cluster from **Node 1**:

```text
dba.create_cluster("idb-cluster")
```

Verify cluster:

```text
herc = dba.get_cluster()
herc.status()
```

---

## Step 7 — Add Other Nodes to Cluster

Add Node 2:

```text
herc.add_instance('ic@<node2-ip>')
```

* Choose **Clone → C** when prompted

Repeat for Node 3:

```text
herc.add_instance('ic@<node3-ip>')
```

Check cluster status:

```text
herc.status()
```

All 3 nodes should appear as **ONLINE**.

---

## Internal Cluster Validation

Switch to SQL mode:

```text
\sql
```

Check metadata:

```sql
SHOW SCHEMAS;
USE mysql_innodb_cluster_metadata;
SHOW TABLES;
```

Check replication status:

```sql
USE performance_schema;
SELECT * FROM replication_group_members;
```

---

## Step 8 — MySQL Router Installation & Configuration

### Install Router

```bash
sudo apt install mysql-router -y
```

### Create Router Directory

```bash
mkdir ~/data
```

### Bootstrap Router (IMPORTANT)

```bash
sudo mysqlrouter --bootstrap ic@192.168.30.37:3306 \
--directory /home/madhav/data \
--user=madhav
```

 **Why bootstrap is required?**

* Automatically discovers cluster topology
* Generates routing configuration
* Enables automatic failover awareness

Without bootstrap → Router does **not know about the cluster**.

---

### Start MySQL Router

```bash
mysqlrouter -c /home/madhav/data/mysqlrouter.conf
```

---

## 🔌 Router Endpoints

After successful bootstrap, Router exposes:

### MySQL Classic Protocol

* **Read/Write** → `localhost:6446`
* **Read Only** → `localhost:6447`

### MySQL X Protocol

* **Read/Write** → `localhost:6448`
* **Read Only** → `localhost:6449`

   Applications should connect **only via Router**, never directly to MySQL nodes.

---

## Final Outcome

* ✔ 3-node InnoDB Cluster running
* ✔ GTID-based Group Replication enabled
* ✔ Automatic primary failover tested
* ✔ MySQL Router handling read/write split
* ✔ Zero-downtime database availability

---

## Summary

This setup provides a **production-grade MySQL HA architecture** using native MySQL components, without external load balancers or manual failover scripts.

It is ideal for:

* Mission-critical databases
* Cloud & VM-based deployments
* DevOps & SRE environments

---

 **End of README**
