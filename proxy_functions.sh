# 代理设置函数
# 使用方法: source proxy_functions.sh
# 然后就可以使用 proxy 和 noproxy 命令

# 获取shell配置文件路径
_get_shell_rc() {
    if [ -n "$ZSH_VERSION" ]; then
        echo "$HOME/.zshrc"
    elif [ -n "$BASH_VERSION" ]; then
        echo "$HOME/.bashrc"
    elif [ -n "$SHELL" ]; then
        case "$SHELL" in
            *zsh*) echo "$HOME/.zshrc" ;;
            *bash*) echo "$HOME/.bashrc" ;;
            *) echo "$HOME/.zshrc" ;;
        esac
    else
        echo "$HOME/.zshrc"
    fi
}

proxy() {
    # 兼容zsh和bash的read命令
    local ip port save
    
    # 在zsh中，read命令需要明确指定从终端读取
    if [ -n "$ZSH_VERSION" ]; then
        # zsh方式：使用read从/dev/tty读取（最可靠的方法）
        printf "请输入IP地址 [默认: 127.0.0.1]: "
        read -r "ip" < /dev/tty
        ip=${ip:-127.0.0.1}
        
        printf "请输入端口号 [默认: 7897]: "
        read -r "port" < /dev/tty
        port=${port:-7897}
    else
        # bash方式
        printf "请输入IP地址 [默认: 127.0.0.1]: "
        read -r ip
        ip=${ip:-127.0.0.1}
        
        printf "请输入端口号 [默认: 7897]: "
        read -r port
        port=${port:-7897}
    fi
    
    # 构建代理地址
    proxy_url="http://${ip}:${port}"
    
    # 设置代理环境变量（当前会话）
    export http_proxy="$proxy_url"
    export https_proxy="$proxy_url"
    export HTTP_PROXY="$proxy_url"
    export HTTPS_PROXY="$proxy_url"
    export all_proxy="$proxy_url"
    export ALL_PROXY="$proxy_url"
    
    # 询问是否持久化
    if [ -n "$ZSH_VERSION" ]; then
        printf "是否保存到配置文件以便新终端也生效? (y/n) [默认: y]: "
        read -r "save" < /dev/tty
        save=${save:-y}
    else
        printf "是否保存到配置文件以便新终端也生效? (y/n) [默认: y]: "
        read -r save
        save=${save:-y}
    fi
    
    if [ "$save" = "y" ] || [ "$save" = "Y" ]; then
        SHELL_RC=$(_get_shell_rc)
        
        # 移除旧的代理配置
        if [ -f "$SHELL_RC" ]; then
            if [[ "$OSTYPE" == "darwin"* ]]; then
                sed -i '' '/# 终端代理设置/,/# 终端代理设置结束/d' "$SHELL_RC"
            else
                sed -i '/# 终端代理设置/,/# 终端代理设置结束/d' "$SHELL_RC"
            fi
        fi
        
        # 添加新的代理配置
        {
            echo ""
            echo "# 终端代理设置"
            echo "export http_proxy=\"$proxy_url\""
            echo "export https_proxy=\"$proxy_url\""
            echo "export HTTP_PROXY=\"$proxy_url\""
            echo "export HTTPS_PROXY=\"$proxy_url\""
            echo "export all_proxy=\"$proxy_url\""
            echo "export ALL_PROXY=\"$proxy_url\""
            echo "# 终端代理设置结束"
        } >> "$SHELL_RC"
        
        echo "✅ 代理已保存到 $SHELL_RC"
        echo "   新打开的终端将自动使用此代理设置"
    fi
    
    # 显示设置结果
    echo "✅ 代理已设置: $proxy_url"
    echo "当前代理设置:"
    echo "  http_proxy=$http_proxy"
    echo "  https_proxy=$https_proxy"
    echo "  all_proxy=$all_proxy"
}

noproxy() {
    # 移除代理环境变量（当前会话）
    unset http_proxy
    unset https_proxy
    unset HTTP_PROXY
    unset HTTPS_PROXY
    unset all_proxy
    unset ALL_PROXY
    
    # 询问是否从配置文件移除
    if [ -n "$ZSH_VERSION" ]; then
        printf "是否从配置文件移除代理设置? (y/n) [默认: y]: "
        read -r "remove" < /dev/tty
        remove=${remove:-y}
    else
        printf "是否从配置文件移除代理设置? (y/n) [默认: y]: "
        read -r remove
        remove=${remove:-y}
    fi
    
    if [ "$remove" = "y" ] || [ "$remove" = "Y" ]; then
        SHELL_RC=$(_get_shell_rc)
        
        if [ -f "$SHELL_RC" ]; then
            if [[ "$OSTYPE" == "darwin"* ]]; then
                sed -i '' '/# 终端代理设置/,/# 终端代理设置结束/d' "$SHELL_RC"
            else
                sed -i '/# 终端代理设置/,/# 终端代理设置结束/d' "$SHELL_RC"
            fi
            echo "✅ 代理设置已从 $SHELL_RC 中移除"
        fi
    fi
    
    echo "✅ 代理已移除"
    echo "当前代理设置:"
    echo "  http_proxy=${http_proxy:-未设置}"
    echo "  https_proxy=${https_proxy:-未设置}"
    echo "  all_proxy=${all_proxy:-未设置}"
}
