#!/bin/bash

ROOT_SCRIPT="RhoDis"
#ECM_LIST=("7.7" "9.2" "11.5" "14.5" "19.6" "27.0" "39.0" "62.4" "130.0" "200.0")

#ECM_LIST=("14.5" "19.6" "27.0" "39.0" "62.4")
#ECM_LIST=("14.5" "19.6" "27.0" "62.4" "130.0" "200.0")
#ECM_LIST=("7.7" "19.6" "200.0")
#ECM_LIST=("200.0")
ECM_LIST=("9.2" "11.5" "14.5" "27.0" "39.0" "62.4" "130.0")


#NEVTS_LIST=(70 100 130 170 190) 
#NEVTS_LIST=(1) 
#NEVTS_LIST=(200 250 400) 
#NEVTS_LIST=(70 130 120 180 170 190) 

# 根据能量范围设置 TARGET_NEVTS
get_target_nevts() {
    local ecm=$1
    if (( $(echo "$ecm >= 7.7 && $ecm <= 14.5" | bc -l) )); then
        echo "150 170 190"
    elif (( $(echo "$ecm >= 19.6 && $ecm <= 62.6" | bc -l) )); then
        echo "120 150 180"
        #echo "170 190"
    elif (( $(echo "$ecm >= 130.0 && $ecm <= 200.0" | bc -l) )); then
        echo "70 100 130"
    else
        echo ""   # 其它能量点不跑
    fi
}

# 每group_size个 Nevts 为一组
NevtsPerJob=2 #defaut 5. for single enrgy, single Nevts, this is 1


: <<'EOF'
# 自动生成 NEVTS_LIST
NEVTS_LIST=()
for i in $(seq 0 10 400); do
    if [[ "$i" -ne 0 ]]; then
        NEVTS_LIST+=("$i")
    fi
done

#NEVTS_LIST=(1 "${NEVTS_LIST[@]}")

echo "NEVTS_LIST = ${NEVTS_LIST[@]}"
EOF


TMP_DIR="run_temp"
mkdir -p "$TMP_DIR"
mkdir -p logs
#didrectory for list files
LIST_DIR="newlist"



for Ecm in "${ECM_LIST[@]}"; do
    NEVTS_LIST=($(get_target_nevts "$Ecm"))
    LIST_FILE="${LIST_DIR}/${Ecm}GeV_list.dat"
    echo "List file path: $LIST_FILE"
    if [[ ! -f "$LIST_FILE" ]]; then
        echo "Warning: Missing file: $LIST_FILE"
        continue
    fi

    Ecm_tag=${Ecm//./_}
    Nevts_count=${#NEVTS_LIST[@]}

    for ((i = 0; i < Nevts_count; i += NevtsPerJob)); do
        iJob=$((i / NevtsPerJob))
        firstNevts="${NEVTS_LIST[$i]}"
        last_index=$((i + NevtsPerJob - 1))
        [[ $last_index -ge $Nevts_count ]] && last_index=$((Nevts_count - 1))
        lastNevts="${NEVTS_LIST[$last_index]}"

        JOB_SCRIPT="${TMP_DIR}/job_${Ecm_tag}_${iJob}_n${firstNevts}-${lastNevts}.sh"
        LOG_FILE="logs/log_${Ecm_tag}_${iJob}_n${firstNevts}-${lastNevts}.txt"

        has_job=false   

        cat > "$JOB_SCRIPT" <<EOF
#!/bin/bash
# Job script for √s = $Ecm, Nevts = ${Nevts_group[*]}

EOF

       for ((j = 0; j < NevtsPerJob && i + j < Nevts_count; j++)); do
            Nevts="${NEVTS_LIST[i + j]}"
            echo "=== Processing energy: √s = $Ecm GeV with Nevts = $Nevts ==="
            TMP_SCRIPT="${TMP_DIR}/run_tmp_${Ecm_tag}_${Nevts}.C"
            #mkdir -p temp
            printf '#include "../RhoDis.C"\n' > "$TMP_SCRIPT"
            echo "void run_tmp_${Ecm_tag}_${Nevts}() {" >> "$TMP_SCRIPT"
            echo "std::vector<std::string> files;" >> "$TMP_SCRIPT"
            echo "std::vector<int> fileIDs;" >> "$TMP_SCRIPT"

            while read -r file_name; do
                full_path="$file_name"
                file_id=$(echo "$file_name" | grep -oP '\d+(?=\.root$)')
                #echo " Queued file: $full_path with ID: $file_id"
                echo "files.push_back(\"$full_path\");" >> "$TMP_SCRIPT"
                echo "fileIDs.push_back($file_id);" >> "$TMP_SCRIPT"
            done < "$LIST_FILE"

            echo "$ROOT_SCRIPT(files, fileIDs, $Ecm, $Nevts);" >> "$TMP_SCRIPT"
            echo "}" >> "$TMP_SCRIPT"

            echo "root -l -q -b $TMP_SCRIPT" >> "$JOB_SCRIPT"
            sleep 1
        done

        chmod +x "$JOB_SCRIPT"
        sbatch --job-name=job_${Ecm_tag}_${i} --output="$LOG_FILE" "$JOB_SCRIPT"
    done
done
