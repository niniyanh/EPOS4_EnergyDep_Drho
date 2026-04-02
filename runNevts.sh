#!/bin/bash

ROOT_SCRIPT="RhoDis"
ECM_LIST=("200.0")
#ECM_LIST=("7.7" "9.2" "11.5" "14.5" "19.6" "27" "62.4" "130" "200") 
#NEVTS_LIST=("20" "25" "30" "40" "45" "55" "60" "70" "80" "90" "100" "200")
#NEVTS_LIST=("100" "110" "120" "130" "150" "170" "190" "200")
#NEVTS_LIST=("5" "10" "15" "100" "110" "120" "130" "150" "170" "190" "200")
NEVTS_LIST=()
for i in $(seq 50 5 50); do
    if [[ "$i" -ne 0 ]]; then
        NEVTS_LIST+=("$i")
    fi
done

echo "${NEVTS_LIST[@]}"



TMP_DIR="temp"
mkdir -p "$TMP_DIR"

for Ecm in "${ECM_LIST[@]}"; do
    LIST_FILE="${Ecm}_list.dat"
    if [[ ! -f "$LIST_FILE" ]]; then
        echo "List file not found: $LIST_FILE"
        continue
    fi

    for Nevts in "${NEVTS_LIST[@]}"; do
        echo "=== Processing energy: √s = $Ecm GeV with Nevts = $Nevts ==="

        Ecm_tag=${Ecm//./_}
        TMP_SCRIPT="${TMP_DIR}/run_tmp_${Ecm_tag}_${Nevts}.C"
        printf '#include "../RhoDis.C"\n' > "$TMP_SCRIPT"
        echo "void run_tmp_${Ecm_tag}_${Nevts}() {" >> "$TMP_SCRIPT"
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
done
