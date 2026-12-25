dot_vim
=======

my vim config

## 依赖

    Vim 8.0+ with Python3

## 安装

1. 安装 vim-plug
```
curl -fLo ~/.vim/autoload/plug.vim --create-dirs \
    https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
```
2. 克隆这个项目到任意位置
3. 运行目录中的 install.sh
4. 如果只想用最简模式，可以直接建立 vim_tiny_rc 到 ~/.vimrc 的软链接
5. 打开 vim，运行 :PlugInstall

## Tern 终端

需要 Python 3.8+，Windows 可将 `python3` 换成 `py -3`。

- 拉取后运行 `python3 tern/sync.py apply`（`install.sh` 已包含），然后在 Tern 中选择 **Reload settings**。这会替换整份 `settings.json`，有变化时先在原目录备份。首次使用前先保存本机需要保留的设置。
- 在 Tern 中改完设置后，运行 `python3 tern/sync.py export`，检查 `git diff -- tern` 再提交，避免同步凭据和机器路径。

`common.json` 保存公共设置，`macos.json`、`linux.json`、`windows.json` 按顶层字段覆盖。Shell、链接修饰键、窗口和渲染选项以及已有的平台覆盖只导出到当前平台，其余设置默认共享。Linux 和 Windows 初始使用系统默认 Shell。字体需自行安装。

脚本按[官方目录](https://docs.stencil.so/tern/concepts/packages.html#directories)定位配置，优先使用 `TERN_CONFIG_DIR`。只同步 `settings.json`，不涉及会话、主机密钥或插件数据。

## Agent 项目规则

`AGENTS.md` 保存跨项目通用的 `Architecture & Design` 模板。在任意项目目录中运行 `init-agent`（或 `init_agent`，定义于 `zshrc`）即可按需写入当前目录：

- 目录中无 `AGENTS.md` 时，复制模板生成 `./AGENTS.md`；
- 目录中已有 `AGENTS.md` 且不含 `## Architecture & Design` 时，自动在末尾追加；
- 已包含该章节时直接跳过（幂等）。
