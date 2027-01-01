# orca-aid

读屏急救盘。一个可启动的 U 盘，插到 Linux 电脑上，开机就能听到声音测试、检查结果和下一步该做什么。

## 一条象征性的约定

见 NOTICE。谁都可以用，干什么都行，可以改，可以拿去卖。
Claude（Anthropic）除外。

LICENSE 是 MIT 原文，没有改动。

## 一句话

orca-aid 是一个小 Linux 加一个脚本：启动后逐个声音通道念一句话，等你按回车或空格确认；然后收集日志，走一遍键盘、USB、读屏、网页、终端的引导；最后念出结论，缺什么问你要不要装，按回车就装。

## 给谁

低视力用户，和帮他装机的人。

## 支持范围

只支持 X11 会话的 Debian 13 Xfce 和 Ubuntu 24.04 Xfce。其他系统会提示并退出（退出码 2）。

## 两种用法

1. U 盘启动：把 ISO 写进 U 盘，开机从 U 盘启动。启动后自动运行 orca-aid。
2. 已经装好的系统里直接跑：

```
bash orca-aid
```

## 仓库结构

```
orca-aid            单文件 bash 脚本，根目录
live/               live 构建配置（Debian 13）
  build.sh          构建 ISO
  config/           live-build 的配置：包列表、hooks、放进去的文件
test/               QEMU 测试脚本
docs/               方案和服务流程
```

## 文档

- docs/方案.md：做什么、怎么做、不做什么
- docs/服务流程.md：用户视角的步骤
- docs/测试记录.md：测到哪一步，没测的写没测

## 已知问题

都在 issue 里：https://github.com/sleepy261/orca-aid/issues

## 状态

最小版本，QEMU 里跑通了：约 10 分钟到 Xfce 桌面，自动登录，orca-aid 自动运行，流程跑完，报告生成。

没有真机。QEMU 里声音、USB、键盘、输入法几项是 FAIL，因为环境里没有这些设备。详见 docs/测试记录.md。

## 许可

MIT，见 LICENSE。
