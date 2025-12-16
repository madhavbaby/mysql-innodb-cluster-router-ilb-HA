# What is an Unmanaged Instance Group (UIG)

An Unmanaged Instance Group is a collection of individually created VM instances that you manually add to a group.

Here we used unmanaged instance group for allocating this particular VM's is the backend for internal load balancer and avoinding autoscaling.

# Step 1: Create an Unmanaged Instance Group in GCP

    Step 1: Go to Google Cloud Console.

    Step 2: Navigate to Compute Engine.

    Step 3: Click on Instance groups.

    Step 4: Create the Unmanaged Instance Group

    Step 5: Click Create instance group.

        Enter Name: ( Enter an Name)

        Select Location: ( Same location of VM's )

        Select Zone: Same zone where your VM instances are running.

        Select Instance group type: Unmanaged instance group.

        Click Create

   *** Add VM Instances to the Group: ***

        From the Instance groups list, click app-unmanaged-group.

        Click Add instances.

        Select the required VM instances from the list

        Click add

   *** Verify ***

        Confirm that the selected VM instances appear in the instance group.


# Step 2: Create an Internal Passthrough Load Balancer

*** Why We Use an Internal Load Balancer in This Architecture ***

 // In this setup, we are running a high-availability MySQL InnoDB Cluster with multiple MySQL Router instances. While MySQL Router already handles database-level failover (Primary ↔ Secondary), it does not protect us if a Router VM itself goes down. //

To solve this problem, we introduce a GCP Internal Load Balancer in front of the MySQL Router layer.

Step 1: Choose Network load balancer (TCP/UDP/SSL)

Step 2: Passthrough load balancer

Step 3: Public facing or internal -> Internal

Step 4: Create internal passthrough network load balancer

    Load Balancer Name: ( Enter an name)

    Region: Choose VM's Region

    Network: Choose VM's Network

   *** Backend Configuration ***

    Backend type: Instance Group

    Protocol: TCP

    Health Check:

        Name: Enter an name to Network

        Scope: Region

        Protocol: TCP

        Port: 6446 (R/W)

        Region: Same region of VM's


   *** Frontend configuration ***

    Name: Name for front-end

    Protocol: TCP

    IP : IPv4

    Subnetwork: choose appropriate subnetwork

    Internal IP purpose: Shared

    IP Address: Choose ephemeral IP or attach an static IP

    Ports: Single


Check: The user can able to login the mysql using internal load balancer IP instead of using router VM-IP, Because The internal load balacner ip is used to do the process as part of disaster recovery.

