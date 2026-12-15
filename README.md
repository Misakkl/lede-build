# LEDE ZTE 自动编译

自动跟随上游 [coolsnowwolf/lede](https://github.com/coolsnowwolf/lede) 编译 ZTE **ZX279132 / ZX279133** 固件（即 QWRT 发布的那套 ZTE 固件）。

## 工作方式

1. **每天 3 次自动检查上游**（北京时间 02:00 / 10:00 / 18:00）
2. 上游有新提交 → 自动编译全部 16 个机型（一次编完，共享包编译；每个机型独立 rootfs）
3. 上游无更新 → 十几秒结束，不浪费额度
4. 编译成功 → 发布 Release，标签为 `lede-<提交前 8 位>`
5. **每个 Release 都保留**，可随时下载历史版本

## 下载固件

到 [Releases](../../releases) 页面，下载对应版本：

- `*-squashfs-sysupgrade.bin` —— 刷机用（按机型名选）
- `*-initramfs.itb` —— 内存引导测试（`zte_f7615mv3`、`zte_g7715v5` 只有 initramfs，RAM 启动）
- `profiles.json` / `config.buildinfo` / `feeds.buildinfo` / `version.buildinfo` / `source-revision.txt` —— 构建信息
- `*.manifest` —— 每个机型安装的软件包清单
- `sha256sums` —— 校验

## 支持的机型（16 个）

```
cmdc_hx5-9salite      skyworth_sk-d840n     skyworth_sk-d849n-cu
star_sg350h           zte_f7005mv3          zte_f7005tv3
zte_f7015tv3          zte_f7015uv3b         zte_f7615mv3
zte_f7615uv3b         zte_g7615             zte_g7615av5
zte_g7615v2           zte_g7715v5           zte_zxslc-sr1010
zte_zxslc-sr1010-max
```

## 手动触发

Actions → **Build LEDE ZTE Firmware** → Run workflow

| 参数 | 说明 |
| --- | --- |
| `force` | 勾上则上游无更新也强制重新编译（用于验证或上游无改动但想重出包） |

## 构建说明

- runner：`ubuntu-24.04`，timeout 360 分钟；单次全机型编译约 1.5~3 小时。
- 配置由工作流生成（不用仓库里的 `.config`）：`CONFIG_TARGET_zte=y`、`CONFIG_TARGET_zte_zx279133=y`、`MULTI_PROFILE=y`、`ALL_PROFILES=y`、`PER_DEVICE_ROOTFS=y`、`ROOTFS_INITRAMFS=y`、`INITRAMFS_SEPARATE=y`、`SQUASHFS=y`、`JSON_OVERVIEW_IMAGE_INFO=y`、`USE_APK=y`。
- 关键点：`ROOTFS_KEY: 'mkfs_packages_id=$(DEVICE_NAME)'` —— 默认包集哈希会让包列表相同的机型共享 rootfs，这里强制每个机型各自独立。
- 编译后会校验：`.config` 与 `target/linux/zte/image/**/*.mk` 的 `TARGET_DEVICES` 清单一致、`sha256sums`、`profiles.json` 设备表、每个机型的 manifest 含关键包（`kmod-zte-npu-pon`、`zte-pon-tools`、`luci-app-zte-pon`、`kmod-zte-npu`、`kmod-zte-fnoffload`、`npu-qos` 等）、initramfs 与 sysupgrade 镜像存在。
- 与 [zwrt-build](../zwrt-build) 的区别：那是 `fxfall/ZWRT` 基座，这个是 `coolsnowwolf/lede` 基座；上游用 Linux 7.3（generic 补丁栈完整），构建方式沿用其官方 `build-zte-zx279133.yml`。

## 注意

- 仓库为 Public，Actions 时长不受私有 2000 分钟/月限制。
- 上游 coolsnowwolf/lede 每天都有提交；只在上游 SHA 没编过时才触发。
