#!/usr/bin/env bash
# 镜像入口：用与本项目 benchmark 完全相同的参数运行 StringTie 3.0.3（bulk ONT 直接 RNA）。
#
# 参数来源：yuqian 框架 core10.py 为 stringtie 生成的命令（nt30_alltools_v2_20261020），
#   我们 2026-10-21 全量运行时实际执行的是：
#   stringtie <BAM> -L -G <注释GTF> -p 8 -o stringtie.gtf -A gene_abundance.tsv -l <样本名> -v
#     -L   长读长模式（关闭短读长专用的启发式规则）
#     -G   用参考注释引导组装（输出的已知转录本会带参考 ID）
#     -p   线程数
#     -o   转录本结构 GTF（benchmark 用的就是这个）
#     -A   基因丰度表
#     -l   新转录本 ID 前缀（用样本名，便于区分来源）
#     -v   详细日志
#   输入 BAM 必须是用 dRNA 参数比对的：minimap2 -ax splice -uf -k14 -G 200000 --secondary=no
#
# 用法：run_stringtie_drna.sh <排序并建索引的 BAM> <参考注释 GTF> <输出目录> [线程数，默认 8] [样本名，默认 sample]
# 输出：<输出目录>/stringtie.gtf、gene_abundance.tsv、run_info.txt（版本与实际命令，便于复现）
set -euo pipefail
if [ $# -lt 3 ]; then
  sed -n '2,20p' "$0"; exit 1
fi
BAM=$1; GTF=$2; OUT=$3; T=${4:-8}; LABEL=${5:-sample}
mkdir -p "$OUT"
CMD=(stringtie "$BAM" -L -G "$GTF" -p "$T" -o "$OUT/stringtie.gtf" -A "$OUT/gene_abundance.tsv" -l "$LABEL" -v)

# 记录版本和实际命令
{ echo "tool=stringtie"; echo "version=$(stringtie --version)"; echo "image=$MM_IMAGE_TAG"
  echo "started=$(date -u +%FT%TZ)"; echo "command=${CMD[*]}"; } > "$OUT/run_info.txt"

"${CMD[@]}"
test -s "$OUT/stringtie.gtf"          # 与原框架一致：必须真的产生结果文件
echo "finished=$(date -u +%FT%TZ)" >> "$OUT/run_info.txt"
