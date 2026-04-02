#!/bin/bash

JOBS_DIR="jobs"
TEMPLATE="run_temp.sh"

# 创建 jobs 文件夹（如果不存在）
mkdir -p "$JOBS_DIR"

# 清理旧的 job 文件
rm -f "$JOBS_DIR"/chunk_*.txt "$JOBS_DIR"/startscript*.sh

# 拆分 name.txt 为每10行一个文件，放入 jobs 目录
split -l 10 -d Merge200_010.txt "$JOBS_DIR/chunk_"

# 获取 chunk 文件列表
chunks=($JOBS_DIR/chunk_*)
count=0

for chunk_file in "${chunks[@]}"; do
    # 生成 job 脚本名
    script_name=$(printf "startscript%02d.sh" "$count")
    script_path="$JOBS_DIR/$script_name"

    # 用模板生成脚本文件，替换 chunk 名
    sed "s|__CHUNK_NAME__|$chunk_file|" "$TEMPLATE" > "$script_path"
    chmod +x "$script_path"

    echo "▶ Submitting $script_path ..."
   # sbatch -p hpc2019 -n 1 "$script_path"
    sbatch -p hpc2019 -n 1 -o "$JOBS_DIR/slurm-%j.out" "$script_path"
    ((count++))
done

