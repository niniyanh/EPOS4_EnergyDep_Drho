#!/bin/bash

base_dir="/project/femtoscopy/data/EPOS4_AuAu_minbias/x3ff"
outdir="newlist"
for dir in "$base_dir"/*GeV; do
    if [ -d "$dir" ]; then
        dirname=$(basename "$dir")
        ecm_raw="${dirname%GeV}"            # 去掉 GeV → 27
        ecm=$(printf "%.1f" "$ecm_raw")
        outfile="$outdir/${ecm}GeV_list.dat"


        output_dir="$dir/output"
        if [ -d "$output_dir" ]; then
            # 查找符合 z-prueba_EOS2_*.root 的文件，写入文件列表
           # find "$output_dir" -maxdepth 1 -type f -name "z-prueba_EOS2_*.root" > "$outfile"
           find "$output_dir" -maxdepth 1 -type f -name "z-prueba_EOS2_*.root" | sort -V > "$outfile" 
	    echo "已生成文件列表：$outfile"
        else
            echo "警告：未找到目录 $output_dir"
        fi
    fi
done

