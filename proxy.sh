#!/bin/bash

# 代理设置脚本
# 使用方法: proxy 或 noproxy

# 设置代理函数
set_proxy() {
    # 读取IP地址，默认127.0.0.1
    read -p "请输入IP地址 [默认: 127.0.0.1]: " ip
    ip=${ip:-127.0.0.1}
    
    # 读取端口号，默认7897
    read -p "请输入端口号 [默认: 7897]: " port
    port=${port:-7897}
    
    # 构建代理地址
    proxy_url="http://${ip}:${port}"
    
    # 设置代理环境变量
    export http_proxy="$proxy_url"
    export https_proxy="$proxy_url"
    export HTTP_PROXY="$proxy_url"
    export HTTPS_PROXY="$proxy_url"
    export all_proxy="$proxy_url"
    export ALL_PROXY="$proxy_url"
    
    # 显示设置结果
    echo "✅ 代理已设置: $proxy_url"
    echo "当前代理设置:"
    echo "  http_proxy=$http_proxy"
    echo "  https_proxy=$https_proxy"
    echo "  all_proxy=$all_proxy"
}

# 移除代理函数
remove_proxy() {
    unset http_proxy
    unset https_proxy
    unset HTTP_PROXY
    unset HTTPS_PROXY
    unset all_proxy
    unset ALL_PROXY
    
    echo "✅ 代理已移除"
    echo "当前代理设置:"
    echo "  http_proxy=${http_proxy:-未设置}"
    echo "  https_proxy=${https_proxy:-未设置}"
    echo "  all_proxy=${all_proxy:-未设置}"
}

# 主逻辑
case "$1" in
    proxy)
        set_proxy
        ;;
    noproxy)
        remove_proxy
        ;;
    *)
        echo "使用方法:"
        echo "  proxy    - 设置代理"
        echo "  noproxy  - 移除代理"
        exit 1
        ;;
esac
