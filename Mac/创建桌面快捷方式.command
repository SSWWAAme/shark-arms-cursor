#!/bin/sh
set -eu

# 接受安装时选定的 .app 路径，也可直接双击，查找常用应用程序目录。
application=${1:-}
if [ -z "$application" ]; then
    for candidate in /Applications/*[Mm]ousecape*.app "$HOME"/Applications/*[Mm]ousecape*.app; do
        [ -f "$candidate/Contents/Info.plist" ] || continue
        if [ -n "$application" ]; then
            echo "找到了多个 Mousecape。请在访达中按住 Option 和 Command，把要用的 Mousecape 拖到桌面。"
            exit 1
        fi
        application=$candidate
    done
fi
if [ -z "$application" ] || [ ! -f "$application/Contents/Info.plist" ]; then
    echo "请先安装 Mousecape，再创建桌面快捷方式。"
    exit 1
fi
application=$(cd "$application" && pwd -P)
shortcut="$HOME/Desktop/鲨臂子.app"
if [ -L "$shortcut" ] && [ "$(readlink "$shortcut")" = "$application" ]; then
    echo "桌面已有鲨臂子快捷方式。"
    exit 0
fi
if [ -e "$shortcut" ] || [ -L "$shortcut" ]; then
    echo "桌面已有同名项目。请保留需要的项目并改名，再运行本文件。"
    exit 1
fi
ln -s "$application" "$shortcut"
echo "桌面已创建鲨臂子快捷方式，双击即可打开 Mousecape。"
