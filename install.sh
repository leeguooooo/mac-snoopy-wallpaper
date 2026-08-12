#!/bin/bash
set -euo pipefail

REPOSITORY="${SNOOPY_REPOSITORY:-leeguooooo/snoopy-family-wallpaper}"
RELEASE_TAG="${SNOOPY_RELEASE_TAG:-v1.0.0}"
VIDEO_NAME="Snoopy-All-65-Scenes.mov"
VIDEO_TITLE="Snoopy-All-65-Scenes"
EXPECTED_SHA256="9ea6cdd4646b267458c9505d5bfa53806728d11f75e06046041e967fbbb7bf5e"
EXPECTED_SIZE="6450515221"
EXPECTED_DURATION="2168.167"
EXPECTED_FPS="24"
EXPECTED_WIDTH="2880"
EXPECTED_HEIGHT="1620"

say() {
  printf '%s\n' "$*"
}

fail() {
  printf '错误：%s\n' "$*" >&2
  exit 1
}

[[ "$(uname -s)" == "Darwin" ]] || fail "此安装器只支持 macOS。"

MACOS_MAJOR="$(sw_vers -productVersion | cut -d. -f1)"
(( MACOS_MAJOR >= 26 )) || fail "Phosphene 需要 macOS 26 或更高版本。"

if ! command -v gh >/dev/null 2>&1; then
  command -v brew >/dev/null 2>&1 \
    || fail "未找到 Homebrew。请先从 https://brew.sh 安装。"
  say "正在安装 GitHub CLI…"
  brew install gh
fi

if ! gh auth status >/dev/null 2>&1; then
  say "需要登录 GitHub。浏览器打开后，请使用已获家庭仓库权限的账号登录…"
  gh auth login --hostname github.com --git-protocol https --web </dev/tty
fi

gh api "repos/$REPOSITORY" >/dev/null 2>&1 \
  || fail "当前 GitHub 账号无权读取 $REPOSITORY。请让仓库管理员先添加协作者并接受邀请。"

if [[ ! -d "/Applications/Phosphene.app" ]]; then
  if command -v brew >/dev/null 2>&1; then
    say "正在安装 Phosphene…"
    brew install --cask phosphene
  else
    fail "未找到 Phosphene。请先从 https://github.com/kageroumado/phosphene/releases 安装。"
  fi
fi

codesign --verify --deep --strict "/Applications/Phosphene.app" >/dev/null 2>&1 \
  || fail "Phosphene 签名验证失败，请重新安装官方版本。"

open -a Phosphene >/dev/null 2>&1 || true
sleep 3
PHOSPHENE_EXTENSION="/Applications/Phosphene.app/Contents/Extensions/PhospheneExtension.appex"
pluginkit -a "$PHOSPHENE_EXTENSION"
pluginkit -e use -i glass.kagerou.phosphene.extension
killall pkd >/dev/null 2>&1 || true
sleep 3
pluginkit -m -A -D -p com.apple.wallpaper | grep -q 'glass.kagerou.phosphene.extension' \
  || fail "Phosphene 已安装，但壁纸扩展尚未持久生效。请退出登录 macOS、重新登录，再运行同一条安装命令。"

LIBRARY_ROOT="$HOME/Library/Containers/glass.kagerou.phosphene.extension/Data/Documents/videos"
mkdir -p "$LIBRARY_ROOT"

while IFS= read -r existing_video; do
  if [[ "$(stat -f '%z' "$existing_video")" == "$EXPECTED_SIZE" ]] \
    && [[ "$(shasum -a 256 "$existing_video" | awk '{print $1}')" == "$EXPECTED_SHA256" ]]; then
    say "完整合集已经安装，无需重复下载。"
    open -a Phosphene >/dev/null 2>&1 || true
    open 'x-apple.systempreferences:com.apple.Wallpaper-Settings.extension' >/dev/null 2>&1 || true
    exit 0
  fi
done < <(find "$LIBRARY_ROOT" -maxdepth 2 -type f -name "$VIDEO_NAME" 2>/dev/null)

TEMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/snoopy-wallpaper.XXXXXX")"
CREATED_ENTRY_DIR=""
cleanup() {
  find "$TEMP_DIR" -depth -delete 2>/dev/null || true
  if [[ -n "$CREATED_ENTRY_DIR" && -d "$CREATED_ENTRY_DIR" ]]; then
    find "$CREATED_ENTRY_DIR" -depth -delete 2>/dev/null || true
  fi
}
trap cleanup EXIT INT TERM

AVAILABLE_KB="$(df -Pk "${TMPDIR:-/tmp}" | awk 'NR == 2 { print $4 }')"
REQUIRED_KB="$((14 * 1024 * 1024))"
(( AVAILABLE_KB >= REQUIRED_KB )) \
  || fail "可用空间不足。安装前至少需要 14 GB，当前约 $((AVAILABLE_KB / 1024 / 1024)) GB。"

say "正在从私有 GitHub Release 下载 4 个分卷（总计约 6.45 GB）…"
gh release download "$RELEASE_TAG" \
  --repo "$REPOSITORY" \
  --pattern 'Snoopy-All-65-Scenes.mov.part-*' \
  --pattern 'SHA256SUMS.parts' \
  --dir "$TEMP_DIR"

PART_COUNT="$(find "$TEMP_DIR" -maxdepth 1 -type f -name 'Snoopy-All-65-Scenes.mov.part-*' | wc -l | tr -d ' ')"
[[ "$PART_COUNT" == "4" ]] || fail "应下载 4 个分卷，实际得到 $PART_COUNT 个。"

say "正在校验分卷…"
(
  cd "$TEMP_DIR"
  shasum -a 256 -c SHA256SUMS.parts
)

ASSEMBLED_VIDEO="$TEMP_DIR/$VIDEO_NAME"
say "正在重组视频…"
/bin/cat "$TEMP_DIR"/Snoopy-All-65-Scenes.mov.part-* > "$ASSEMBLED_VIDEO"

ACTUAL_SIZE="$(stat -f '%z' "$ASSEMBLED_VIDEO")"
[[ "$ACTUAL_SIZE" == "$EXPECTED_SIZE" ]] \
  || fail "重组后大小不符：期望 $EXPECTED_SIZE，实际 $ACTUAL_SIZE。"

ACTUAL_SHA256="$(shasum -a 256 "$ASSEMBLED_VIDEO" | awk '{print $1}')"
[[ "$ACTUAL_SHA256" == "$EXPECTED_SHA256" ]] \
  || fail "最终视频 SHA-256 校验失败。"

ENTRY_ID="$(uuidgen)"
ENTRY_DIR="$LIBRARY_ROOT/$ENTRY_ID"
mkdir -p "$ENTRY_DIR"
CREATED_ENTRY_DIR="$ENTRY_DIR"

say "正在导入 Phosphene（约需额外 6.45 GB 磁盘空间）…"
cp "$ASSEMBLED_VIDEO" "$ENTRY_DIR/$VIDEO_NAME"

DATE_ADDED="$(awk -v now="$(date +%s)" 'BEGIN { printf "%.6f", now - 978307200 }')"
printf '{"filename":"%s","id":"%s","duration":%s,"fps":%s,"resolution":[%s,%s],"name":"%s","dateAdded":%s}\n' \
  "$VIDEO_NAME" "$ENTRY_ID" "$EXPECTED_DURATION" "$EXPECTED_FPS" \
  "$EXPECTED_WIDTH" "$EXPECTED_HEIGHT" "$VIDEO_TITLE" "$DATE_ADDED" \
  > "$ENTRY_DIR/metadata.json"

THUMB_DIR="$TEMP_DIR/thumbnail"
mkdir -p "$THUMB_DIR"
qlmanage -t -s 640 -o "$THUMB_DIR" "$ENTRY_DIR/$VIDEO_NAME" >/dev/null 2>&1 || true
THUMB_PNG="$THUMB_DIR/$VIDEO_NAME.png"
if [[ -f "$THUMB_PNG" ]]; then
  sips -s format jpeg "$THUMB_PNG" --out "$ENTRY_DIR/thumbnail.jpg" >/dev/null 2>&1 || true
fi

CREATED_ENTRY_DIR=""

open -a Phosphene >/dev/null 2>&1 || true
killall WallpaperAgent >/dev/null 2>&1 || true
sleep 2
open 'x-apple.systempreferences:com.apple.Wallpaper-Settings.extension' >/dev/null 2>&1 || true

say ""
say "安装完成。"
say "请在“Phosphene — Video Wallpapers”中点击 Snoopy-All-65-Scenes。"
say "视频包含 65 个完整故事，时长 36 分 8 秒，播放完自动循环。"
