#!/bin/bash

# 2025-1-15 23:12:41 [Trae] 创建后端Python服务的启动脚本
# 该脚本用于启动Python后端服务

# 检查是否安装了Python
if ! command -v python3 &> /dev/null
then
    echo "未找到Python3，请先安装Python3"
    exit 1
fi

# 检查是否安装了pip
if ! command -v pip3 &> /dev/null
then
    echo "未找到pip3，请先安装pip3"
    exit 1
fi

# 创建虚拟环境（如果不存在）
if [ ! -d "venv" ]; then
    echo "创建虚拟环境..."
    python3 -m venv venv
fi

# 激活虚拟环境
echo "激活虚拟环境..."
source venv/bin/activate

# 安装依赖
echo "安装依赖..."
pip install -r requirements.txt

# 启动应用
echo "启动AI助手后端服务..."
echo "API文档地址: http://localhost:8000/docs"
uvicorn app:app --host 0.0.0.0 --port 8000 --reload