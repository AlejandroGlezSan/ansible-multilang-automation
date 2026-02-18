#!/bin/bash
# Script de backup incremental con rsync

ORIGEN="/home/datos"
DESTINO="/mnt/backup"
FECHA=$(date +%Y%m%d)

rsync -av --delete "$ORIGEN" "$DESTINO/backup_$FECHA"
echo "Backup completado en $DESTINO/backup_$FECHA"