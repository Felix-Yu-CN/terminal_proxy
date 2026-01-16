#!/bin/bash

# 卸载代理设置函数

INSTALL_DIR="$HOME/.terminal_proxy"

# 检测shell类型
# 优先检查 $SHELL 环境变量，然后检查配置文件是否存在
if [ -n "$SHELL" ]; then
    case "$SHELL" in
        *zsh*)
            SHELL_RC="$HOME/.zshrc"
            SHELL_NAME="zsh"
            ;;
        *bash*)
            SHELL_RC="$HOME/.bashrc"
            SHELL_NAME="bash"
            ;;
        *)
            # 如果无法从 $SHELL 判断，检查配置文件
            if [ -f "$HOME/.zshrc" ]; then
                SHELL_RC="$HOME/.zshrc"
                SHELL_NAME="zsh"
            elif [ -f "$HOME/.bashrc" ]; then
                SHELL_RC="$HOME/.bashrc"
                SHELL_NAME="bash"
            else
                # 默认使用 zsh（macOS 默认）
                SHELL_RC="$HOME/.zshrc"
                SHELL_NAME="zsh"
            fi
            ;;
    esac
else
    # 如果 $SHELL 未设置，检查配置文件
    if [ -f "$HOME/.zshrc" ]; then
        SHELL_RC="$HOME/.zshrc"
        SHELL_NAME="zsh"
    elif [ -f "$HOME/.bashrc" ]; then
        SHELL_RC="$HOME/.bashrc"
        SHELL_NAME="bash"
    else
        # 默认使用 zsh（macOS 默认）
        SHELL_RC="$HOME/.zshrc"
        SHELL_NAME="zsh"
    fi
fi

# 检查是否已安装
if ! grep -q ".terminal_proxy/proxy_functions.sh" "$SHELL_RC" 2>/dev/null; then
    echo "⚠️  未检测到代理函数安装记录"
    # 检查安装目录是否存在
    if [ -d "$INSTALL_DIR" ]; then
        echo "⚠️  但发现安装目录 $INSTALL_DIR 存在"
        read -p "是否删除安装目录? (y/n): " delete_dir
        if [ "$delete_dir" == "y" ]; then
            rm -rf "$INSTALL_DIR"
            echo "✅ 已删除安装目录 $INSTALL_DIR"
        fi
    fi
    exit 0
fi

# 确认卸载
echo "即将从 $SHELL_RC 中移除代理函数配置"
if [ -d "$INSTALL_DIR" ]; then
    echo "安装目录: $INSTALL_DIR"
fi
read -p "确认卸载? (y/n): " confirm
if [ "$confirm" != "y" ]; then
    echo "已取消卸载"
    exit 0
fi

# 创建备份
BACKUP_FILE="${SHELL_RC}.bak.$(date +%Y%m%d_%H%M%S)"
cp "$SHELL_RC" "$BACKUP_FILE"
echo "✅ 已创建备份: $BACKUP_FILE"

# 移除配置行
if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS 使用 BSD sed
    sed -i '' '/.terminal_proxy\/proxy_functions.sh/d' "$SHELL_RC"
    sed -i '' '/# 代理设置函数/d' "$SHELL_RC"
else
    # Linux 使用 GNU sed
    sed -i '/.terminal_proxy\/proxy_functions.sh/d' "$SHELL_RC"
    sed -i '/# 代理设置函数/d' "$SHELL_RC"
fi

# 清理空行（移除连续的空行，只保留一个）
if [[ "$OSTYPE" == "darwin"* ]]; then
    sed -i '' -e :a -e '/^\n*$/{$d;N;ba' -e '}' "$SHELL_RC"
else
    sed -i -e :a -e '/^\n*$/{$d;N;ba' -e '}' "$SHELL_RC"
fi

echo "✅ 代理函数已从 $SHELL_RC 中移除"

# 询问是否删除安装目录
if [ -d "$INSTALL_DIR" ]; then
    read -p "是否删除安装目录 $INSTALL_DIR? (y/n): " delete_dir
    if [ "$delete_dir" == "y" ]; then
        rm -rf "$INSTALL_DIR"
        echo "✅ 已删除安装目录 $INSTALL_DIR"
    else
        echo "ℹ️  安装目录 $INSTALL_DIR 已保留"
    fi
fi

echo ""
echo "请运行以下命令使配置生效:"
echo "  source $SHELL_RC"
echo ""
echo "或者重新打开终端"
