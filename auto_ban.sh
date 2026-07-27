#!/bin/bash
# 老白优化版 v3.0 - 只翻最近1分钟流水账，不扫全库

# 1. 配置阈值：最近1分钟内失败3次就封（你测试时可以临时改成1次）
FAIL_LIMIT=3

# 2. 直接读系统总日志（不加 -u 限制），时间范围设为最近1分钟
#    这行命令比 v2.0 的 grep 全文件要快 100 倍（因为 journalctl 有索引）
sudo journalctl --since "1 minute ago" --no-pager | \
grep "Failed password" | \
grep -oP 'from \K[0-9.]+' | \
sort | uniq -c | \
while read count ip; do
    # 3. 加一层保护：如果 ip 变量是空的就跳过（防报错）
    if [ -z "$ip" ]; then
        continue
    fi

    # 4. 判断尝试次数
    if [ "$count" -ge "$FAIL_LIMIT" ]; then
        # 5. 再次确认这个 IP 不在已有的黑名单里（避免重复执行命令报错）
        if ! sudo ufw status | grep -q "$ip"; then
            echo "$(date): 【优化版】封禁 $ip (最近1分钟失败 $count 次)" >> auto_ban.log
            sudo ufw deny from $ip
        fi
    fi
done