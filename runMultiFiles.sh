#!/bin/bash

ROOT_SCRIPT="RhoDis"
ECM_LIST=("7.7")
#ECM_LIST=("7.7" "9.2" "11.5" "14.5" "19.6" "27" "62.4" "130" "200") 
Nevts=35

for Ecm in "${ECM_LIST[@]}"; do
    LIST_FILE="${Ecm}_list.dat"
    if [[ ! -f "$LIST_FILE" ]]; then
        echo "List file not found: $LIST_FILE"
        continue
    fi

    echo "=== Processing energy: √s = $Ecm GeV ==="

    TMP_SCRIPT="run_tmp.C"
    printf '#include "RhoDis.C"\n' > "$TMP_SCRIPT"
    echo "void run_tmp() {" >> "$TMP_SCRIPT"
    echo "std::vector<std::string> files;" >> "$TMP_SCRIPT"
    echo "std::vector<int> fileIDs;" >> "$TMP_SCRIPT"

    while read -r file_name; do
        full_path="$file_name"
        file_id=$(echo "$file_name" | grep -oP '\d+(?=\.root$)')
        echo " Queued file: $full_path with ID: $file_id"

        echo "files.push_back(\"$full_path\");" >> "$TMP_SCRIPT"
        echo "fileIDs.push_back($file_id);" >> "$TMP_SCRIPT"
    done < "$LIST_FILE"

    echo "$ROOT_SCRIPT(files, fileIDs, $Ecm, $Nevts);" >> "$TMP_SCRIPT"
    echo "}" >> "$TMP_SCRIPT"

    root -l -q -b "$TMP_SCRIPT"
done
