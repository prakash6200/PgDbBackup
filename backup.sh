real backup timer ho sakta h

#!/bin/bash

# ==============================
# AWS SERVER & DB CONFIG
# ==============================
PEM_FILE="Flexy.pem"
SERVER_USER="ubuntu"
SERVER_IP="ec2-3-9-171-48.eu-west-2.compute.amazonaws.com"

DB_HOST="localhost"
DB_USER="fib_user"
DB_PASSWORD="fib_password"
DB_NAME="fib_db"
DB_PORT="5432"

# ==============================
# BACKUP FILE (LOCAL LAPTOP)
# ==============================
BACKUP_FILE="backup_$(date +%Y-%m-%d_%H-%M).sql"

echo "-----------------------------------------"
echo "🚀 PostgreSQL Remote Backup Starting..."
echo "-----------------------------------------"
echo "🔌 Step 1: Connecting to server..."
sleep 1

# Test SSH connection
ssh -i "$PEM_FILE" -o ConnectTimeout=5 $SERVER_USER@$SERVER_IP "echo 'connected'" &> /dev/null
if [[ $? -ne 0 ]]; then
  echo "❌ ERROR: Server connection failed. Check PEM or IP."
  exit 1
fi
echo "✅ Connected with server!"

echo "🗄️ Step 2: Checking DB connection..."
sleep 1

# Test DB Connection
ssh -i "$PEM_FILE" $SERVER_USER@$SERVER_IP "export PGPASSWORD=$DB_PASSWORD && psql -h $DB_HOST -p $DB_PORT -U $DB_USER -d $DB_NAME -c '\q'" &>/dev/null
if [[ $? -ne 0 ]]; then
  echo "❌ ERROR: Database connection failed!"
  exit 1
fi
echo "📀 Connected with DB! DB connection success!"

echo "📦 Step 3: DB dump started..."
sleep 1

# Show fake progress bar for user feedback
for P in 1 5 10 15 20 25 30 40 50 60 70 80 90 95 100
do
  echo "⏳ Dumping Data: $P%"
  sleep 0.3
done

# ACTUAL DUMP PROCESS
ssh -i "$PEM_FILE" $SERVER_USER@$SERVER_IP \
"export PGPASSWORD=$DB_PASSWORD && pg_dump -h $DB_HOST -p $DB_PORT -U $DB_USER $DB_NAME" \
> "$BACKUP_FILE"

if [[ $? -eq 0 ]]; then
  echo "🎉 DB dumped successfully!"
  echo "📁 Backup saved to your laptop as: $BACKUP_FILE"
else
  echo "❌ ERROR: Dump failed. Please re-check credentials & connectivity."
  exit 1
fi

echo "-----------------------------------------"
echo "🎯 Backup Completed Successfully!"
echo "📍 Location: $(pwd)/$BACKUP_FILE"
echo "-----------------------------------------"