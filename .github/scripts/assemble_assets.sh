#!/usr/bin/env bash
set -euo pipefail
# ============================================
# 初始化
# ============================================
SHA_DIR=".github/sync/sha"
VERSIONS_FILE="$SHA_DIR/versions.json"
HAS_UPDATE="false"
UPDATED_PATHS_FILE=$(mktemp) # 用于记录所有发生更新的文件/目录路径
mkdir -p "$SHA_DIR" downloads
if [ ! -f "$VERSIONS_FILE" ]; then
  echo '{}' > "$VERSIONS_FILE"
fi

# ============================================
# 辅助函数
# ============================================

github_json() {
  curl -fsSL --retry 3 --connect-timeout 30 \
    -H "Authorization: Bearer $GITHUB_TOKEN" \
    -H "Accept: application/vnd.github+json" \
    -H "X-GitHub-Api-Version: 2022-11-28" "$1"
}

# 获取最新版本哈希
# 参数: check_type, repo, ref, asset_name
get_latest_hash() {
  local check_type=$1 repo=$2 ref=$3 asset_name=$4
  local api_url
  if [ "$check_type" = "commit" ]; then
    github_json "https://api.github.com/repos/$repo/commits/$ref" \
      | jq -er '.sha'
  elif [ "$check_type" = "release_asset" ]; then
    if [ "$ref" = "latest" ]; then
      api_url="https://api.github.com/repos/$repo/releases/latest"
    else
      api_url="https://api.github.com/repos/$repo/releases/tags/$ref"
    fi
    # 优先获取资产的 digest (sha256)
    # 回退机制：使用资产 ID、更新时间和大小
    github_json "$api_url" | jq -er --arg name "$asset_name" '
      [.assets[] | select(.name == $name)] |
      if length != 1 then error("Expected exactly one matching release asset")
      else .[0] | if (.digest // "") != "" then .digest
      else "asset:\(.id):\(.updated_at):\(.size)" end end'
  else
    echo "Unsupported asset type: $check_type" >&2
    return 1
  fi
}

process_asset() {
  local name=$1 check_type=$2 repo=$3 ref=$4 asset_name=$5
  local download_url=$6 dest_path=$7 type=$8
  local excludes=${9:-""} sub_dir=${10:-""} # 允许指定从压缩包中只提取特定的子目录
  local latest_version last_version cached_file extract_dir
  local target_dir entry_count source_dir single_entry temp_json
  echo "::group::Asset: $name"
  latest_version=$(get_latest_hash "$check_type" "$repo" "$ref" "$asset_name")
  last_version=$(jq -r --arg k "$name" '.[$k] // empty' "$VERSIONS_FILE")
  # 缓存文件路径 (避免文件名冲突)
  cached_file="downloads/${name}_$(basename "$download_url")"
  # Pin branch archives to the commit just checked.
  if [ "$check_type" = "commit" ]; then
    download_url="https://github.com/$repo/archive/$latest_version.zip"
  fi
  if [[ "$latest_version" == sha256:* ]] && [ -f "$cached_file" ]; then
    if ! printf '%s  %s\n' "${latest_version#sha256:}" "$cached_file" | sha256sum -c - >/dev/null 2>&1; then
      rm -f "$cached_file"
    fi
  fi
  if [ "$latest_version" = "$last_version" ] && [ "$CACHE_HIT" = "true" ] && [ -s "$cached_file" ]; then
    echo "Using cached download: $name"
  else
    curl -fsSL --retry 3 --connect-timeout 30 -o "$cached_file.part" "$download_url"
    mv "$cached_file.part" "$cached_file"
  fi
  if [[ "$latest_version" == sha256:* ]]; then
    printf '%s  %s\n' "${latest_version#sha256:}" "$cached_file" | sha256sum -c -
  fi
  if [ "$type" = "extract" ]; then
    extract_dir=$(mktemp -d)
    if ! unzip -o "$cached_file" -d "$extract_dir" > /dev/null; then
      file "$cached_file"
      rm -rf "$extract_dir"
      exit 1
    fi
    target_dir="${dest_path%/}"
    # 不删除原有目录，避免覆盖用户自定义文件
    mkdir -p "$target_dir"
    # 智能判断解压内容结构
    entry_count=$(find "$extract_dir" -maxdepth 1 -mindepth 1 | wc -l)
    source_dir="$extract_dir"
    # 处理 GitHub 源码包常见的“外层包了一个文件夹”的情况
    if [ "$entry_count" -eq 1 ]; then
      single_entry=$(find "$extract_dir" -maxdepth 1 -mindepth 1)
      if [ -d "$single_entry" ]; then
        source_dir="$single_entry"
      elif [ -z "$sub_dir" ]; then
        cp -a "$single_entry" "$target_dir/"
        source_dir="" # 标记已处理，后续跳过
      fi
    fi
    # 如果指定了要提取的子目录，并且之前没有直接处理完毕
    if [ -n "$source_dir" ]; then
      if [ -n "$sub_dir" ]; then
        if [ ! -d "$source_dir/$sub_dir" ]; then
          echo "::error::Missing archive subdirectory: $sub_dir"
          exit 1
        fi
        source_dir="$source_dir/$sub_dir"
      fi
      cp -a "$source_dir"/. "$target_dir/"
    fi
    rm -rf "$extract_dir"
    # 清理不需要的文件夹
    if [ -n "$excludes" ]; then
      IFS=',' read -ra EXCLUDE_ARRAY <<< "$excludes"
      for excl in "${EXCLUDE_ARRAY[@]}"; do
        rm -rf "$target_dir/$excl"
      done
    fi
  else
    mkdir -p "$(dirname "$dest_path")"
    # 使用 cp 而不是 mv，以保留 downloads 里的缓存文件
    cp -f "$cached_file" "$dest_path"
  fi
  # 只有当版本变化时，才更新记录文件并收集路径
  if [ "$latest_version" != "$last_version" ]; then
    temp_json=$(mktemp)
    jq --arg k "$name" --arg v "$latest_version" '.[$k] = $v' "$VERSIONS_FILE" > "$temp_json"
    mv "$temp_json" "$VERSIONS_FILE"
    HAS_UPDATE="true"
    # 记录更新的路径供后续 Rclone 强制上传使用
    echo "${dest_path%/}" >> "$UPDATED_PATHS_FILE"
  fi
  echo "::endgroup::"
}

# ============================================
# 执行下载任务
# ============================================
# 1. 下载 momo 仓库 main 分支中的 dicts-pro 目录内容 -> shared/dicts/
process_asset \
  "momo-dicts-pro" "commit" "yuanz-12/momo" "main" "" \
  "https://github.com/yuanz-12/momo/archive/refs/heads/main.zip" \
  "shared/dicts/" "extract" "" "dicts-pro"

# 将 zian 系列词库独立分离到 dicts_zian 目录
# 创建需要的目录
TARGET_ZIAN_DIR="shared/dicts_zian"
mkdir -p "$TARGET_ZIAN_DIR"
shopt -s nullglob
zian_files=(shared/dicts/*.zian.pro.dict.yaml)
if [ "${#zian_files[@]}" -gt 0 ]; then
  mv "${zian_files[@]}" "$TARGET_ZIAN_DIR/"
  # 同步更新机制：如果 shared/dicts 触发了更新，把 dicts_zian 也加入强制上传队列
  if grep -Fxq "shared/dicts" "$UPDATED_PATHS_FILE"; then
    echo "$TARGET_ZIAN_DIR" >> "$UPDATED_PATHS_FILE"
  fi
fi
shopt -u nullglob

# 2. wanxiang-lts-zh-hans.gram -> shared/
process_asset \
  "wanxiang-lts-zh-hans.gram" "release_asset" "amzxyz/RIME-LMDG" "LTS" \
  "wanxiang-lts-zh-hans.gram" \
  "https://github.com/amzxyz/RIME-LMDG/releases/download/LTS/wanxiang-lts-zh-hans.gram" \
  "shared/wanxiang-lts-zh-hans.gram" "file"
# 3. rime-wanxiang-moqi-fuzhu.zip -> wanxiang/ (排除 dicts, custom)
process_asset \
  "rime-wanxiang-moqi-fuzhu" "release_asset" "amzxyz/rime-wanxiang" "latest" \
  "rime-wanxiang-moqi-fuzhu.zip" \
  "https://github.com/amzxyz/rime-wanxiang/releases/latest/download/rime-wanxiang-moqi-fuzhu.zip" \
  "wanxiang/" "extract" "dicts,custom"
# 4. wanxiang_yoemin 仓库 -> yoemin/
process_asset \
  "wanxiang_yoemin" "commit" "yuanz-12/wanxiang_yoemin" "main" "" \
  "https://github.com/yuanz-12/wanxiang_yoemin/archive/refs/heads/main.zip" \
  "yoemin/" "extract" "wan.extended.dict.yaml"

# 恢复用户仓库中的自定义文件
# 1. 备份 versions.json，防止 git reset 将其恢复为旧版
versions_backup=$(mktemp)
cp "$VERSIONS_FILE" "$versions_backup"
# 2. 强制重置工作区到 HEAD，恢复所有被跟踪的用户文件
git reset --hard HEAD
mkdir -p "$SHA_DIR"
# 3. 将备份的最新 versions.json 恢复回去
cp "$versions_backup" "$VERSIONS_FILE"
rm -f "$versions_backup"

# Check the generated images after restoring tracked files, before WebDAV or ZIP.
node .github/scripts/generate_bamboo_keycaps.mjs --check

# Assemble fonts after restoring tracked configuration.
FONT_RESULT=$(mktemp)
python3 .github/scripts/sync_fonts.py \
  --versions-file "$VERSIONS_FILE" --result "$FONT_RESULT"
if jq -e '.changed == true' "$FONT_RESULT" >/dev/null; then
  HAS_UPDATE="true"
  echo "themes/fonts" >> "$UPDATED_PATHS_FILE"
fi
rm -f "$FONT_RESULT"

# PR builds assemble assets without touching WebDAV, commits or releases.
if [[ "${VALIDATE_ONLY:-false}" == true ]]; then
  rm -f "$UPDATED_PATHS_FILE"
  exit 0
fi
# Refuse production writes outside main, even on manual dispatch.
if [[ "${GITHUB_REF:-}" != refs/heads/main ]]; then
  echo "::error::Production sync requires main."
  exit 1
fi

# ============================================
# 判断是否需要执行 WebDAV 同步
# ============================================
# 如果缓存没命中，说明刚才重新下载了资产填充工作区，需要同步一次以防万一
NEED_SYNC="false"
if [ "$HAS_UPDATE" = "true" ] || [ "$TRIGGER_EVENT" = "push" ] || \
   [ "$TRIGGER_EVENT" = "workflow_dispatch" ] || [ "$CACHE_HIT" != "true" ]; then
  NEED_SYNC="true"
fi
# ============================================
# 推送到 WebDAV 并提交哈希记录
# ============================================
if [ "$NEED_SYNC" = "true" ]; then
  if [ -z "$WEBDAV_URL$WEBDAV_USERNAME$WEBDAV_PASSWORD" ]; then
    echo "::notice::WebDAV secrets are not configured; building the release without WebDAV sync."
  else
    : "${WEBDAV_URL:?Missing WEBDAV_URL}"
    : "${WEBDAV_USERNAME:?Missing WEBDAV_USERNAME}"
    : "${WEBDAV_PASSWORD:?Missing WEBDAV_PASSWORD}"
    # 1. 配置 rclone
    mkdir -p ~/.config/rclone
    # rclone 需要密码被 obscure 加密
    OBSCURED_PASS=$(rclone obscure "$WEBDAV_PASSWORD")
    cat > ~/.config/rclone/rclone.conf <<EOF
[webdav]
type = webdav
url = $WEBDAV_URL
vendor = other
user = $WEBDAV_USERNAME
pass = $OBSCURED_PASS
EOF
    chmod 600 ~/.config/rclone/rclone.conf
    # 2. 优先处理确定有更新的路径，进行强制覆写 (绕过体积校验)
    if [ -s "$UPDATED_PATHS_FILE" ]; then
      # 去重后逐行读取
      while IFS= read -r upath; do
        if [ -n "$upath" ] && [ -e "$upath" ]; then
          if [ -d "$upath" ]; then
            rclone copy "$upath" "webdav:BambooIME/$upath" --ignore-times -v
          else
            rclone copyto "$upath" "webdav:BambooIME/$upath" --ignore-times -v
          fi
        fi
      done < <(sort -u "$UPDATED_PATHS_FILE")
    fi
    # 3. 使用 rclone sync 将当前目录文件同步到 WebDAV 的 BambooIME 文件夹
    # 这一步负责接管常规上传和清理远端被删除的旧文件
    # Sync generated fonts and their upstream notices.
    rclone sync . webdav:BambooIME \
      --exclude ".git/**" --exclude ".github/**" \
      --exclude ".gitignore" --exclude "README.md" \
      --exclude "*.zip" --exclude "*.sha256" \
      --exclude "/downloads/**" -v
    rm -f ~/.config/rclone/rclone.conf
  fi
fi

# ============================================
# 如果版本有更新，提交哈希记录到 Git
# ============================================
if [ "$HAS_UPDATE" = "true" ]; then
  # 配置机器人的身份
  git config user.name "github-actions[bot]"
  git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
  # 获取当前所在分支
  CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)
  # 添加版本记录文件并提交 (如果没有改动则跳过，防止报错)
  git add -- "$VERSIONS_FILE"
  if ! git diff --staged --quiet; then
    git commit -m "chore: sync asset versions [skip ci]"
    # 直接推送到当前触发的分支
    git push origin "$CURRENT_BRANCH"
  fi
fi
rm -f "$UPDATED_PATHS_FILE"
