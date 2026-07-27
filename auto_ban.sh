#!/bin/bash
# 老白说：这是自动门卫

# 1. 用你昨天学的“传送带”抓出最近5分钟失败超过3次的IP
sudo journalctl -u ssh --since "5 minutes ago" --no-pager | \
grep "Failed password" | \
grep -oP 'from \K[0-9.]+' | \
sort | uniq -c | \
while read count ip; do
    # 2. 如果尝试次数大于等于3次
    if [ $count -ge 3 ]; then
        # 3. 检查这个IP是不是已经在UFW黑名单里（避免重复添加报错）
        if ! sudo ufw status | grep -q "$ip"; then
            echo "$(date): 自动封禁 $ip (失败 $count 次)" >> auto_ban.log
            sudo ufw deny from $ip
        fi
    fi
done