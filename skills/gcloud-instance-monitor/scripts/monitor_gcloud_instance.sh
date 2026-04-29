#!/bin/bash

# ============================================
# GCloud 实例监控脚本
# 功能：监控前缀为 texttovideo-task 的实例
# - 实例不存在：程序结束
# - 实例运行中：等待300秒后重新检测
# - 实例已停止：启动实例，等待300秒后重新检测
# ============================================

PREFIX="texttovideo-task"
WAIT_TIME=300

echo "🔍 开始监控 GCloud 实例（前缀: $PREFIX）..."

while true; do
    echo ""
    echo "📋 检查实例列表..."
    
    # 获取前缀匹配的所有实例
    INSTANCES=$(gcloud compute instances list --filter="name~'^$PREFIX'" --format="value(name,status,zone)" 2>/dev/null)
    
    # 检查是否存在匹配的实例
    if [ -z "$INSTANCES" ]; then
        echo "❌ 未检测到前缀为 '$PREFIX' 的实例，程序结束"
        exit 0
    fi
    
    # 解析实例信息
    INSTANCE_NAME=$(echo "$INSTANCES" | awk '{print $1}' | head -1)
    INSTANCE_STATUS=$(echo "$INSTANCES" | awk '{print $2}' | head -1)
    INSTANCE_ZONE=$(echo "$INSTANCES" | awk '{print $3}' | head -1)
    
    echo "✅ 检测到实例: $INSTANCE_NAME"
    echo "📊 当前状态: $INSTANCE_STATUS"
    echo "📍 所在区域: $INSTANCE_ZONE"
    
    case "$INSTANCE_STATUS" in
        RUNNING)
            echo "✅ 实例正在运行，等待 $WAIT_TIME 秒后重新检测..."
            sleep $WAIT_TIME
            ;;
        STOPPED|TERMINATED|STOPPING)
            echo "🛑 实例已停止（状态: $INSTANCE_STATUS），尝试启动..."
            gcloud compute instances start "$INSTANCE_NAME" --zone="$INSTANCE_ZONE" 2>/dev/null
            
            if [ $? -eq 0 ]; then
                echo "✅ 启动命令执行成功"
            else
                echo "⚠️ 启动命令执行失败或出错"
            fi
            
            echo "⏱️ 等待 $WAIT_TIME 秒后重新检测..."
            sleep $WAIT_TIME
            ;;
        *)
            echo "⚠️ 未知状态: $INSTANCE_STATUS，等待 $WAIT_TIME 秒后重新检测..."
            sleep $WAIT_TIME
            ;;
    esac
done
