# Snoopy 家庭动态壁纸

完整 65 个场景，连续播放并自动循环。视频约 6.45 GB，时长 36 分 8 秒，分辨率 2880 × 1620。

## 一键安装

先让仓库管理员把你的 GitHub 账号加入私有仓库，然后在 Mac 的“终端”执行：

```bash
curl -fsSL https://raw.githubusercontent.com/leeguooooo/snoopy-family-wallpaper-installer/main/install.sh | bash
```

脚本会自动：

1. 安装或检查 GitHub CLI 与 Phosphene。
2. 引导登录 GitHub，并检查私有仓库读取权限。
3. 从私有 Release 下载 4 个分卷，校验后重组完整视频。
4. 导入 Phosphene，并打开系统壁纸设置。

最后在“Phosphene — Video Wallpapers”中点击 `Snoopy-All-65-Scenes` 一次。

如果首次安装提示壁纸扩展尚未生效，请退出登录 macOS、重新登录，再执行同一条命令。扩展检查发生在视频下载前，不会因此重复下载 6.45 GB。

## 要求

- macOS 26 或更高版本。
- 至少 14 GB 可用空间。
- 一个已获 `leeguooooo/snoopy-family-wallpaper` 只读权限的 GitHub 账号。

## 安全与使用边界

- 视频只存放在私有 GitHub Release，不进入 Git 历史，也不放在公开安装器仓库。
- 安装器不保存 GitHub Token；登录由 GitHub CLI 处理。
- 仅供本人和家庭设备使用。不要公开仓库、转售、公开转载或二次分发。
- Snoopy 与 macOS 相关素材的权利归各自权利人所有。
