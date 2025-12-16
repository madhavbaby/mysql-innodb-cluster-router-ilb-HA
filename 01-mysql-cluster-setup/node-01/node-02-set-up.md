# open MySQL Shell

command : mysqlsh

# connect as root

MySQL PY: \connect root@localhost

Note: Enter the same root password entered in the first node-01.


# Configure this MySQL instance to be cluster-ready

MySQL PY: dba.configure_local_instance()

*** After authentication you should get this kind of screen: ***
<img>

# Responses to those questions with the following answers:

During this command:

    Choose optin 2 : Create a new admin account for InnoDB cluster with minimal required grants.

    Give username: same username used in the node-01.

    Give password: same password used in the node-01.


   *** Enabling GTID Mode settings before cluster creation ***

    Do you want to perform the required configuration changes?: y

    Do you want to restart the instance after configuring it?: y


# For check the Instance Configuration:

step 1: mysqlsh

step 2: connect using newly created user

    MySQL PY: /connect ic(username)@localhost 

step 3: check the instance configuration:

    MySQL PY: dba.checkInstanceConfiguration()
    
 *** Response ***
    
    Instance configuration is compatible with InnoDB cluster
    {
    "status": "ok"
    }
