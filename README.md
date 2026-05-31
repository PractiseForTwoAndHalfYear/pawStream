# PawStream — 阶段一：推流测试

本目录包含推流验证所需的全部文件，按步骤操作即可在 10–15 分钟内看到实时画面。

---

## 文件说明

```
pawstream-streaming/
├── mediamtx.yml      # 媒体服务器配置
├── docker-compose.yml # 一键启动服务器
├── push_stream.sh    # 旧手机推流脚本（在 Termux 中运行）
├── viewer.html       # 网页播放器（直接用浏览器打开）
└── README.md         # 本文件
```

---

## 第一步：启动云端媒体服务器

**前提**：一台有公网 IP 的 Linux 服务器，已安装 Docker。

```bash
# 克隆/上传本目录到服务器
cd pawstream-streaming

# 启动媒体服务器
docker compose up -d

# 确认运行正常
docker compose logs -f mediamtx
```

开放防火墙端口：
| 端口 | 协议 | 用途 |
|------|------|------|
| 1935 | TCP | RTMP 推流（旧手机 → 服务器） |
| 8888 | TCP | HLS 播放（浏览器拉流） |
| 8889 | TCP | WebRTC 播放（低延迟） |
| 9997 | TCP | API（可选，查询流状态） |

---

## 第二步：旧手机推流

### 方法 A：Termux + ffmpeg（推荐，无需安装 App）

1. 在旧 Android 手机安装 [Termux](https://github.com/termux/termux-app/releases)
2. 打开 Termux，执行：

```bash
pkg update && pkg install ffmpeg
```

3. 将 `push_stream.sh` 上传到手机（或直接在 Termux 中创建），修改脚本顶部的 `SERVER_IP`

4. 授予摄像头权限（首次运行时 Termux 会提示）：

```bash
termux-camera-info  # 查看可用摄像头
```

5. 运行推流：

```bash
bash push_stream.sh
```

看到类似 `frame= 100 fps= 24` 的输出即推流成功。

### 方法 B：测试图案（验证服务器连通，无需摄像头权限）

```bash
# 推送一个彩色测试图案，确认服务器工作正常
ffmpeg -re -f lavfi -i testsrc=size=1280x720:rate=24 \
  -f lavfi -i sine=frequency=440 \
  -vcodec libx264 -preset ultrafast -tune zerolatency \
  -b:v 1000k -acodec aac \
  -f flv rtmp://YOUR_SERVER_IP/live/pawstream
```

---

## 第三步：浏览器查看

1. 用浏览器打开 `viewer.html`（本地直接双击打开即可）
2. 填入服务器 IP
3. 选择播放模式（HLS 兼容性好，WebRTC 延迟更低）
4. 点击「开始播放」

也可以直接访问：
- HLS：`http://服务器IP:8888/pawstream/index.m3u8`（用 VLC 或支持 HLS 的播放器）
- WebRTC：`http://服务器IP:8889/pawstream`（浏览器直接打开）

---

## 常见问题

### 推流命令报错 "No such device"
- 旧手机没有给 Termux 摄像头权限
- 尝试 `termux-camera-photo -c 0 /sdcard/test.jpg` 测试权限

### 浏览器打开 HLS 地址没有画面
- 确认旧手机推流成功（看到 frame= 输出）
- 检查服务器防火墙是否放开了 8888 端口
- 查看 mediamtx 日志：`docker compose logs mediamtx`

### HLS 延迟太高（> 10 秒）
- `mediamtx.yml` 中已配置 LL-HLS（低延迟 HLS），延迟应在 1–3 秒
- 如果仍然高，切换到 WebRTC 模式

### WebRTC 连不上
- 检查 8889 端口是否开放
- 如果服务器在 NAT 后面，需要在 `mediamtx.yml` 中配置 STUN/TURN 服务器

---

## 验证通过后

推流链路验证完成后，下一步（阶段二）将搭建信令服务器，实现喂食指令的下发链路。
详见 PawStream 架构设计文档。
