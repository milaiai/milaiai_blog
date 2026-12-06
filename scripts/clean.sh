#!/usr/bin/env bash
# 清理构建产物
#   - 主产物目录在 Google Drive 同步盘之外（BUILD_DIR，默认 C:/Home/Produced/milaiai_blog）
#   - 同时清掉项目内历史残留的 public/ public_test/ resources/
#     （它们在同步盘里会被 Drive 反复上传，产生 "Can't upload some files" 与 xxx (1).html 副本）
set -u

BUILD_DIR="${BUILD_DIR:-C:/Home/Produced/milaiai_blog}"

if [ -e "$BUILD_DIR" ]; then
    rm -rf "$BUILD_DIR" && echo "已删除产物目录 $BUILD_DIR"
else
    echo "产物目录不存在，跳过：$BUILD_DIR"
fi

for d in public public_test resources; do
    if [ -e "$d" ]; then
        rm -rf "$d" && echo "已删除项目内旧残留 $d/"
    fi
done

echo "✅ 清理完成"
