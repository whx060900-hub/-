# iOS AVPlayer Objective-C Demo

一个用 Objective-C 编写的最小可扩展播放器示例，目标是先做出接近常见 ijkplayer 使用体验的基础版：

- AVPlayer 播放 MP4 / HLS
- 播放 / 暂停
- 进度条拖动
- 当前时间 / 总时长
- 缓冲状态提示
- 播放结束自动重播
- 全屏按钮预留回调

## 文件结构

- `PlayerViewController.h/.m`：示例页面控制器
- `HXPlayerView.h/.m`：播放器视图和控制层

## 接入方式

1. 新建 iOS UIKit Objective-C 项目
2. 把这些 `.h/.m` 文件拖进项目
3. 链接 `AVFoundation`、`UIKit`
4. 用 `PlayerViewController` 作为入口控制器，或把 `HXPlayerView` 集成到你自己的页面里

## 默认播放地址

示例里用了 Apple 官方 HLS 测试流，可直接替换成你自己的 MP4/HLS 地址。

```objc
NSURL *url = [NSURL URLWithString:@"https://devstreaming-cdn.apple.com/videos/streaming/examples/img_bipbop_adv_example_ts/master.m3u8"];
```

## 后续可继续加

- 手势亮度/音量/快进
- 横竖屏切换
- 缩略图预览
- 清晰度切换
- 边播边缓存
- 试看逻辑
- 字幕
- AirPlay / PiP
