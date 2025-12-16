cat exec.sh 
#!/bin/bash

ROUTER_HOST="< Load Balancer IP"    # or your router-VM IP or hostname
ROUTER_PORT_RW="6446"          # Router read-write port
USER="app"                     # username
PASS="App@321" 
DB="< DB name >"
TABLE="< Table Name >"
CSV_FILE="script.csv"

# One-time setup (idempotent)
mysql -h "$ROUTER_HOST" -P "$ROUTER_PORT_RW" -u "$USER" -p"$PASS" -e "CREATE DATABASE IF NOT EXISTS \`$DB\`;"
mysql -h "$ROUTER_HOST" -P "$ROUTER_PORT_RW" -u "$USER" -p"$PASS" -D "$DB" -e "
CREATE TABLE IF NOT EXISTS \`$TABLE\` (
    id INT AUTO_INCREMENT PRIMARY KEY,
    value VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
"

echo "Starting insert loop from $CSV_FILE ... CTRL+C to stop."
echo

while true; do
  while IFS= read -r line || [[ -n "$line" ]]; do
    [[ -z "$line" || "$line" =~ ^[[:space:]]*# ]] && continue
    val=$(echo "$line" | tr -d '\r')  # remove CR if any

    # keep retrying until insert succeeds
    while true; do
      mysql -h "$ROUTER_HOST" -P "$ROUTER_PORT_RW" -u "$USER" -p"$PASS" -D "$DB" \
        -e "INSERT INTO \`$TABLE\` (value) VALUES ('${val//\'/\\\'}');" >/dev/null 2>&1
      if [[ $? -eq 0 ]]; then
        echo "Inserted: $val"
        break
      else
        printf "something wrong"  
        sleep 2
      fi
    done

    sleep 0.5
  done < "$CSV_FILE"
done