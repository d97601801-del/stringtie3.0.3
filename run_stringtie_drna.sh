#!/usr/bin/env bash
set -euo pipefail

# 用法：run_stringtie_drna.sh 排序后的BAM 参考GTF 输出目录 [线程数] [样本名]
if (( $# < 3 )); then
    echo '用法：run_stringtie_drna.sh BAM GTF OUT [THREADS] [SAMPLE]' >&2
    exit 1
fi
BAM=$1
GTF=$2
OUT=$3
THREADS=${4:-8}
SAMPLE=${5:-sample}

mkdir -p "$OUT"

# 运行前记录版本和命令，便于回查。
run_logged() {
    printf 'command=%s\n' "$*" >> "$OUT/run_info.txt"
    "$@"
}
printf 'tool=stringtie\nversion=%s\nimage=%s\nstarted=%s\n' \
    "$(stringtie --version)" "${MM_IMAGE_TAG:-unspecified}" "$(date -u +%FT%TZ)" > "$OUT/run_info.txt"

# 用参考注释引导长读长组装，输出转录本 GTF 和基因丰度表。
run_logged stringtie "$BAM" \
    -L \
    -G "$GTF" \
    -p "$THREADS" \
    -o "$OUT/stringtie.gtf" \
    -A "$OUT/gene_abundance.tsv" \
    -l "$SAMPLE" \
    -v

test -s "$OUT/stringtie.gtf"
date -u +finished=%FT%TZ >> "$OUT/run_info.txt"
