#!/bin/bash

ROOT_SCRIPT="RhoDis.C"
DATA_DIR="/project/femtoscopy/data/EPOS3_AuAu_200GeV"
TXT_FILE="__CHUNK_NAME__"   # 占位符，会被替换成具体的 txt

while read -r file_name; do
    full_path="$DATA_DIR/$file_name"
    echo "▶ Processing: $full_path"

    file_id=$(echo "$file_name" | grep -oP '\d+(?=\.root$)')
    root -l -q -b "$ROOT_SCRIPT(\"$full_path\", $file_id)"
done < "$TXT_FILE"

