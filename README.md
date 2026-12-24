# Snoopy 家庭动态壁纸

完整 65 个场景，连续播放并自动循环。视频约 6.45 GB，时长 36 分 8 秒，分辨率 2880 × 1620。

**安装前**　确认使用 macOS 26 或更高版本，并预留至少 14 GB 空间。请先阅读[使用边界](#安全与使用边界)。安装脚本需要登录 GitHub，登录步骤本身不限制附件的访问范围。

## 一键安装

请先确认设备和账号符合下方要求，再在 Mac 终端执行以下命令。

```bash
curl -fsSL https://raw.githubusercontent.com/leeguooooo/mac-snoopy-wallpaper-installer/main/install.sh | bash
```

脚本会自动：

1. 安装或检查 GitHub CLI 与 Phosphene。
2. 引导登录 GitHub，并检查仓库读取权限。
3. 从 GitHub Release 下载 4 个分卷，校验后重组完整视频。
4. 导入 Phosphene，并打开系统壁纸设置。

最后在“Phosphene — Video Wallpapers”中点击 `Snoopy-All-65-Scenes` 一次。

如果首次安装提示壁纸扩展尚未生效，请退出登录 macOS、重新登录，再执行同一条命令。扩展检查发生在视频下载前，不会因此重复下载 6.45 GB。

## 要求

- macOS 26 或更高版本。
- 至少 14 GB 可用空间。
- 安装脚本使用 GitHub CLI，需要登录有读取权限的账号。

## 安全与使用边界

- 视频作为 Release 附件存放，安装器仓库只包含安装入口。
- 安装器不保存 GitHub Token；登录由 GitHub CLI 处理。
- 仅供本人和家庭设备使用。请勿转售、公开转载或二次分发。
- Snoopy 与 macOS 相关素材的权利归各自权利人所有。
