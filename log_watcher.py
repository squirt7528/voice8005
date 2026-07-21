#!/usr/bin/env python3
# 老白说：这第一行是告诉系统“用 Python 来跑我”，相当于门牌号。

import os   # 老白说：这是“系统调令模块”，让你能跟 Ubuntu 底层对话。
import re   # 老白说：这是“正则搜索模块”，相当于在文本里玩“找不同”的放大镜。

# 1. 定义我们要盯梢的“案发现场”（Ubuntu 的认证日志）
log_file = "/var/log/auth.log"

# 2. 检查这个日志文件存不存在（有些新系统可能路径不同）
if not os.path.exists(log_file):
    print(f"老白提醒：没找到 {log_file}，试试改成 /var/log/secure（红帽系）")
    exit()

# 3. 定义一个“黑名单捕捉器”（正则表达式，专门抓“密码错误”的记录）
pattern = re.compile(r"Failed password for .* from (\d+\.\d+\.\d+\.\d+)")

# 4. 开始“翻阅案卷”
failed_ips = []
with open(log_file, "r", encoding="utf-8", errors="ignore") as f:
    for line in f:
        match = pattern.search(line)
        if match:
            ip = match.group(1)  # 把括号里匹配到的 IP 地址摘出来
            failed_ips.append(ip)

# 5. 统计并汇报“战果”
if failed_ips:
    print(f"⚠️ 发现 {len(failed_ips)} 次非法登录尝试！")
    # 去重并显示前 5 个最活跃的“不速之客”
    from collections import Counter
    counter = Counter(failed_ips)
    print("最可疑的 IP 地址（尝试次数）：")
    for ip, count in counter.most_common(5):
        print(f"  {ip} : {count} 次")
else:
    print("✅ 暂时安全，没发现暴力破解痕迹。")