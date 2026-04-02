#!/bin/bash

ROOT_SCRIPT="RhoDis.C"
#ECM_LIST=("7.7" "9.2" "11.5" "14.5" "19.6" "27" "62.4" "130" "200") 
ECM_LIST=("7.7") 
Nevts=5
#DATA_DIR="/project/femtoscopy/data/EPOS3_AuAu_200GeV"

for Ecm in "${ECM_LIST[@]}"; do
    LIST_FILE="${Ecm}_list.dat"
	if [[ ! -f "$LIST_FILE" ]]; then
		echo "List file not found: $LIST_FILE"
		continue
	fi

	echo "=== Processing energy: √s = $Ecm GeV ==="


	while read -r file_name; do
	    full_path="$file_name"
	    echo "▶ Processing file: $full_path"
	    file_id=$(echo "$file_name" | grep -oP '\d+(?=\.root$)')
	    root -l -q -b "$ROOT_SCRIPT(\"$full_path\", $file_id, $Ecm, $Nevts)"
	    break;#test run for the first file
	done < "$LIST_FILE"
done


