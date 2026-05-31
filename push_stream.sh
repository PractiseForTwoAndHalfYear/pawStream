#!/data/data/com.termux/files/usr/bin/bash
# PawStream — 旧手机推流脚本
# 在 Termux 中运行：bash push_stream.sh
#
# 首次使用前安装依赖：
#   pkg update && pkg install ffmpeg

# ─── 配置区（修改这里）───────────────────────────────────────
SERVER_IP="your.server.ip"      # 云服务器公网 IP
STREAM_KEY="pawstream"          # 推流路径，与 mediamtx.yml 中一致
RTMP_URL="rtmp://${SERVER_IP}/live/${STREAM_KEY}"

# 视频参数
WIDTH=1280
HEIGHT=720
FPS=24
BITRATE=1000k   # 上行带宽不足时降至 500k

# 摄像头索引（0 = 后摄，1 = 前摄；某些设备可能相反）
CAMERA_INDEX=0
# ─────────────────────────────────────────────────────────────

echo "======================================"
echo "  PawStream 推流启动"
echo "  服务器: ${SERVER_IP}"
echo "  推流地址: ${RTMP_URL}"
echo "  分辨率: ${WIDTH}x${HEIGHT} @ ${FPS}fps"
echo "======================================"
echo ""
echo "播放地址："
echo "  HLS (通用):   http://${SERVER_IP}:8888/${STREAM_KEY}/index.m3u8"
echo "  WebRTC (低延迟): http://${SERVER_IP}:8889/${STREAM_KEY}"
echo ""
echo "按 Ctrl+C 停止推流"
echo ""

# 推流主命令
# -f android_camera  使用 Android 摄像头（Termux 环境）
# -i 0:0             摄像头索引:音频索引
# -vcodec libx264    H.264 编码（兼容性最好）
# -preset ultrafast  最快编码速度，降低 CPU 占用
# -tune zerolatency  零延迟调优
# -b:v               视频码率
# -r                 帧率
# -vf scale          分辨率缩放
# -acodec aac        AAC 音频
# -ar 44100          音频采样率
# -ab 64k            音频码率（宠物监控音频要求不高）
# -f flv             RTMP 需要 FLV 封装

ffmpeg \
  -f android_camera \
  -camera_index ${CAMERA_INDEX} \
  -i "" \
  -vcodec libx264 \
  -preset ultrafast \
  -tune zerolatency \
  -b:v ${BITRATE} \
  -r ${FPS} \
  -vf "scale=${WIDTH}:${HEIGHT}" \
  -acodec aac \
  -ar 44100 \
  -ab 64k \
  -f flv \
  "${RTMP_URL}" \
  2>&1 | grep -E "(error|Error|frame=|fps=|bitrate=|speed=)"

# 如果上面的摄像头命令不工作，尝试以下备用方案：
#
# 方案 B：使用 v4l2（某些 Android 设备）
# ffmpeg -f v4l2 -i /dev/video0 \
#   -vcodec libx264 -preset ultrafast -tune zerolatency \
#   -b:v ${BITRATE} -f flv "${RTMP_URL}"
#
# 方案 C：测试用 —— 推送测试图案（验证服务器连通性，不需要摄像头权限）
# ffmpeg -re -f lavfi -i testsrc=size=${WIDTH}x${HEIGHT}:rate=${FPS} \
#   -f lavfi -i sine=frequency=440 \
#   -vcodec libx264 -preset ultrafast -tune zerolatency \
#   -b:v ${BITRATE} -acodec aac -f flv "${RTMP_URL}"
