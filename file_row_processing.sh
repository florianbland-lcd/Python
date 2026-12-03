#!/usr/bin/env bash
# ============================================================
# 作业 5 —— 文件行处理
# 从 rows.txt 读取要处理的行号，从 mobydick.txt 中提取对应行并显示，
# 同时统计处理的行数，结果写入 post_processing_file.txt。
# 运行方式：bash file_row_processing.sh
# ============================================================

# 1. 开启错误处理：任一命令返回非零退出码时脚本立即终止
set -euo pipefail

# 2. 定义并使用题目要求的三个变量
input_text=mobydick.txt
rows_file=rows.txt
output_file=post_processing_file.txt

# 检查输入文件是否存在（缺失时给出明确提示后退出）
if [ ! -f "$input_text" ]; then
    echo "错误：找不到输入文件 $input_text" >&2
    exit 1
fi
if [ ! -f "$rows_file" ]; then
    echo "错误：找不到行号文件 $rows_file" >&2
    exit 1
fi

total_lines=$(wc -l < "$input_text")
echo "输入文件 $input_text 共 $total_lines 行"

# 清空/创建输出文件
: > "$output_file"

# 3. 逐行读取行号，提取对应行并写入结果文件
count=0
while IFS= read -r line_no || [ -n "$line_no" ]; do
    # 去掉 Windows 风格的 \r 和首尾空白
    line_no=${line_no//$'\r'/}
    line_no=$(printf '%s' "$line_no" | tr -d '[:space:]')

    # 跳过空行与 # 开头的注释行
    if [ -z "$line_no" ]; then
        continue
    fi
    case "$line_no" in
        \#*) continue ;;
    esac

    # 行号必须是正整数，且不能超出文件总行数
    if ! [[ "$line_no" =~ ^[0-9]+$ ]]; then
        echo "跳过非法行号：$line_no" >&2
        continue
    fi
    if [ "$line_no" -lt 1 ] || [ "$line_no" -gt "$total_lines" ]; then
        echo "跳过超出范围的行号（1-$total_lines）：$line_no" >&2
        continue
    fi

    # 提取第 line_no 行
    line=$(sed -n "${line_no}p" "$input_text")
    printf '%s\n' "$line"            # 显示提取到的行
    printf '%s\n' "$line" >> "$output_file"
    count=$(( count + 1 ))
done < "$rows_file"

echo "共处理 $count 行，结果已写入 $output_file"
