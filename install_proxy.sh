#!/bin/bash

# 安装代理设置函数到shell配置文件

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_DIR="$HOME/.terminal_proxy"
FUNCTIONS_FILE="$INSTALL_DIR/proxy_functions.sh"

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

# 创建安装目录
mkdir -p "$INSTALL_DIR"

# 定义要安装的文件列表
FILES_TO_INSTALL=(
    "proxy_functions.sh"
    "proxy"
    "noproxy"
    "proxy.sh"
)

# 检查是否已经安装
IS_UPDATE=false
BACKUP_DIR=""
SHELL_RC_BACKUP=""
if grep -q ".terminal_proxy/proxy_functions.sh" "$SHELL_RC" 2>/dev/null; then
    IS_UPDATE=true
    echo "ℹ️  检测到代理函数已安装，正在更新..."
    
    # 创建备份目录
    if [ -d "$INSTALL_DIR" ] && [ "$(ls -A "$INSTALL_DIR" 2>/dev/null)" ]; then
        BACKUP_DIR="${INSTALL_DIR}.backup.$(date +%Y%m%d_%H%M%S)"
        echo "📦 正在备份旧文件到 $BACKUP_DIR..."
        
        # 备份整个安装目录
        cp -r "$INSTALL_DIR" "$BACKUP_DIR" 2>/dev/null
        if [ $? -eq 0 ]; then
            echo "✅ 备份完成"
        else
            echo "❌ 备份失败，取消更新"
            exit 1
        fi
    else
        echo "⚠️  安装目录为空，跳过备份"
        BACKUP_DIR=""
    fi
    
    # 备份配置文件
    SHELL_RC_BACKUP="${SHELL_RC}.backup.$(date +%Y%m%d_%H%M%S)"
    if [ -f "$SHELL_RC" ]; then
        cp "$SHELL_RC" "$SHELL_RC_BACKUP" 2>/dev/null
        if [ $? -eq 0 ]; then
            echo "✅ 配置文件已备份: $SHELL_RC_BACKUP"
        else
            echo "⚠️  配置文件备份失败，继续更新..."
        fi
    fi
    
    # 移除旧的配置
    if [[ "$OSTYPE" == "darwin"* ]]; then
        sed -i '' '/.terminal_proxy\/proxy_functions.sh/d' "$SHELL_RC"
        sed -i '' '/# 代理设置函数/d' "$SHELL_RC"
    else
        sed -i '/.terminal_proxy\/proxy_functions.sh/d' "$SHELL_RC"
        sed -i '/# 代理设置函数/d' "$SHELL_RC"
    fi
    # 清理可能产生的空行
    if [[ "$OSTYPE" == "darwin"* ]]; then
        sed -i '' -e :a -e '/^\n*$/{$d;N;ba' -e '}' "$SHELL_RC"
    else
        sed -i -e :a -e '/^\n*$/{$d;N;ba' -e '}' "$SHELL_RC"
    fi
else
    echo "📦 正在安装代理函数..."
fi

# 复制文件到安装目录
echo "📦 正在复制文件到 $INSTALL_DIR..."
COPY_SUCCESS=true
for file in "${FILES_TO_INSTALL[@]}"; do
    if [ -f "$SCRIPT_DIR/$file" ]; then
        cp "$SCRIPT_DIR/$file" "$INSTALL_DIR/" 2>/dev/null
        if [ $? -ne 0 ]; then
            echo "❌ 复制 $file 失败"
            COPY_SUCCESS=false
        fi
    fi
done

# 设置执行权限
chmod +x "$INSTALL_DIR"/*.sh "$INSTALL_DIR/proxy" "$INSTALL_DIR/noproxy" 2>/dev/null || true

# 验证关键文件是否存在
if [ ! -f "$INSTALL_DIR/proxy_functions.sh" ]; then
    echo "❌ 关键文件 proxy_functions.sh 复制失败"
    COPY_SUCCESS=false
fi

# 如果是更新操作，根据复制结果决定是否恢复备份
if [ "$IS_UPDATE" = true ] && [ -n "$BACKUP_DIR" ] && [ -d "$BACKUP_DIR" ]; then
    if [ "$COPY_SUCCESS" = true ]; then
        # 删除旧文件中不在新文件列表中的文件
        echo "🧹 清理多余的文件..."
        for file in "$INSTALL_DIR"/*; do
            if [ -f "$file" ]; then
                filename=$(basename "$file")
                found=false
                for install_file in "${FILES_TO_INSTALL[@]}"; do
                    if [ "$filename" = "$install_file" ]; then
                        found=true
                        break
                    fi
                done
                if [ "$found" = false ]; then
                    rm -f "$file"
                    echo "  ✓ 已删除多余文件: $filename"
                fi
            fi
        done
        
        # 删除备份
        rm -rf "$BACKUP_DIR"
        if [ -f "$SHELL_RC_BACKUP" ]; then
            rm -f "$SHELL_RC_BACKUP"
        fi
        echo "✅ 更新成功，备份已删除"
    else
        # 恢复备份
        echo "❌ 文件复制失败，正在恢复备份..."
        
        # 恢复文件目录
        if [ -n "$BACKUP_DIR" ] && [ -d "$BACKUP_DIR" ]; then
            rm -rf "$INSTALL_DIR"
            mv "$BACKUP_DIR" "$INSTALL_DIR" 2>/dev/null
            if [ $? -eq 0 ]; then
                echo "✅ 文件目录已恢复"
            else
                echo "❌ 恢复文件目录失败，请手动检查 $INSTALL_DIR 目录"
            fi
        fi
        
        # 恢复配置文件
        if [ -f "$SHELL_RC_BACKUP" ]; then
            cp "$SHELL_RC_BACKUP" "$SHELL_RC" 2>/dev/null
            if [ $? -eq 0 ]; then
                rm -f "$SHELL_RC_BACKUP"
                echo "✅ 配置文件已恢复"
            else
                echo "❌ 恢复配置文件失败，备份文件: $SHELL_RC_BACKUP"
            fi
        fi
        
        echo "✅ 已恢复到更新前的状态"
        exit 1
    fi
fi

# 如果是首次安装但复制失败
if [ "$IS_UPDATE" = false ] && [ "$COPY_SUCCESS" = false ]; then
    echo "❌ 安装失败"
    exit 1
fi

# 添加配置到shell rc文件（只有在文件复制成功时才添加）
if [ "$COPY_SUCCESS" = true ]; then
    echo "" >> "$SHELL_RC"
    echo "# 代理设置函数" >> "$SHELL_RC"
    echo "source \"$FUNCTIONS_FILE\"" >> "$SHELL_RC"
    
    if [ "$IS_UPDATE" = true ]; then
        echo "✅ 代理函数已更新到 $INSTALL_DIR"
        echo "✅ 配置已更新到 $SHELL_RC"
    else
        echo "✅ 代理函数已安装到 $INSTALL_DIR"
        echo "✅ 配置已添加到 $SHELL_RC"
    fi
    echo ""
    echo "请运行以下命令使配置生效:"
    echo "  source $SHELL_RC"
    echo ""
    echo "或者重新打开终端，然后就可以使用:"
    echo "  proxy    - 设置代理"
    echo "  noproxy  - 移除代理"
else
    echo "❌ 配置未更新，因为文件复制失败"
    exit 1
fi
