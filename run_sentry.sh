#!/bin/bash
# 老白说：这行是告诉系统“用Bash来跑我”

# 1. 先走到项目根目录（防止Cron找不到路）
cd /home/hardhat/桌面/我的第一个仓库 || exit

# 2. 激活独立灶台（虚拟环境）
source .venv/bin/activate

# 3. 启动哨兵，并把所有输出（包括报错）都追加到日志记录本里
python3 log_watcher.py >> sentry_reports.log 2>&1