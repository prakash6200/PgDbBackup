#!/bin/bash

PEM_FILE="{{PEM_FILE}}"
SERVER_USER="{{SERVER_USER}}"
SERVER_IP="{{SERVER_IP}}"

DB_HOST="{{DB_HOST}}"
DB_USER="{{DB_USER}}"
DB_PASSWORD="{{DB_PASSWORD}}"
DB_NAME="{{DB_NAME}}"
DB_PORT="{{DB_PORT}}"
BACKUP_PATH="{{BACKUP_PATH}}"

mkdir -p "$BACKUP_PATH"
BACKUP_FILE="$BACKUP_PATH/backup_$(date +%Y-%m-%d_%H-%M).sql"

echo "🚀 Backup starting..."
ssh -i "$PEM_FILE" -o ConnectTimeout=5 $SERVER_USER@$SERVER_IP "echo 'connected'" || exit 1
ssh -i "$PEM_FILE" $SERVER_USER@$SERVER_IP "export PGPASSWORD=$DB_PASSWORD && psql -h $DB_HOST -p $DB_PORT -U $DB_USER -d $DB_NAME -c '\q'" || exit 1

ssh -i "$PEM_FILE" $SERVER_USER@$SERVER_IP \
"export PGPASSWORD=$DB_PASSWORD && pg_dump -h $DB_HOST -p $DB_PORT -U $DB_USER $DB_NAME" > "$BACKUP_FILE"

echo "🎯 Backup Completed: $BACKUP_FILE"
