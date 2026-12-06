# PetFocus

**落地页（WebGL / PWA）：<https://aispin.github.io/petfocus/>**


macOS 菜单栏番茄钟：专注时它几乎不存在，休息时用一只动物的影像接管所有屏幕。

## 安装（Apple Silicon / macOS 13+）

```bash
curl -fsSL https://aispin.github.io/petfocus/releases/latest/install.sh | bash
```

默认安装到 `/Applications/PetFocus.app`，不可写时回退 `~/Applications`。
当前为公测版，ad-hoc 签名、未公证；首次打开若被阻止，右键 → 打开，或：

```bash
xattr -dr com.apple.quarantine /Applications/PetFocus.app
```

手动下载：[`releases/0.6.2/PetFocus-0.6.2-arm64.zip`](releases/0.6.2/PetFocus-0.6.2-arm64.zip)

## 它做什么

- 住在菜单栏，不占 Dock；点开即开始一段专注
- 时间到，所有显示器全屏变成宠物影像（照片或循环视频）
- 标准档需按住 3 秒才能结束休息；严格档需要 4 位密码
- 二十四节气：应时短语 + 雨/花/萤/叶/雪粒子层
- 专注期网站拦截（hosts 标记块，休息/退出自动还原）
- 统计：今日指标、近 7 / 30 天趋势、CSV 导出，本地存储

## 宠物包

猫 · 狗 · 卡皮巴拉 · 熊猫 · 兔。内置影像来自 [Pexels](https://www.pexels.com)（Pexels License，可商用、免署名）。

## 状态

0.7.0 公测。未上架 App Store，不需要账号，不采集使用数据。

源码仓库为私有；问题与反馈请在本仓库开 Issue。
