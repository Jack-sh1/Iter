# Iter - 智能旅行规划应用

<div align="center">
  <img src="https://img.shields.io/badge/Platform-iOS-blue.svg" alt="Platform">
  <img src="https://img.shields.io/badge/Swift-5.0+-orange.svg" alt="Swift">
  <img src="https://img.shields.io/badge/SwiftUI-3.0+-green.svg" alt="SwiftUI">
  <img src="https://img.shields.io/badge/License-MIT-lightgrey.svg" alt="License">
</div>

## 📱 应用简介

Iter 是一款专为旅行爱好者设计的智能旅行规划应用，帮助用户轻松制定、管理和追踪旅行计划。无论是短途周末游还是长途海外旅行，Iter 都能为您提供全方位的旅行规划支持。

## ✨ 核心功能

### 🎯 旅行规划
- **智能行程创建**：根据目的地自动生成个性化任务清单
- **日期管理**：灵活设置出发和返回日期
- **预算规划**：设置旅行预算并追踪花费
- **人数管理**：支持个人或团体旅行规划

### 📋 任务管理
- **智能任务生成**：基于目的地特色自动生成相关任务
- **进度追踪**：实时显示准备进度和完成状态
- **任务分类**：按优先级和类型组织任务
- **离线支持**：支持离线查看和编辑任务

### 👤 用户系统
- **账户管理**：安全的用户注册和登录系统
- **个人资料**：自定义用户信息和偏好设置
- **数据同步**：跨设备同步旅行数据

### 🎨 用户体验
- **现代化界面**：采用 SwiftUI 构建的原生 iOS 界面
- **主题支持**：支持浅色和深色主题切换
- **动画效果**：流畅的界面动画和交互反馈
- **响应式设计**：适配不同尺寸的 iOS 设备

## 🏗️ 技术架构

### 前端技术栈
- **SwiftUI**：现代化的 iOS 用户界面框架
- **Combine**：响应式编程和数据绑定
- **Swift Concurrency**：异步编程和并发处理

### 数据管理
- **Core Data**：本地数据持久化
- **UserDefaults**：用户偏好设置存储
- **JSON Encoding/Decoding**：数据序列化

### 网络层
- **URLSession**：网络请求处理
- **RESTful API**：与后端服务通信
- **离线缓存**：支持离线模式操作

### 架构模式
- **MVVM**：Model-View-ViewModel 架构
- **ObservableObject**：状态管理
- **Dependency Injection**：依赖注入

## 📁 项目结构

```
Iter/
├── Models/                 # 数据模型
│   ├── Trip.swift         # 旅行模型
│   ├── Task.swift         # 任务模型
│   ├── User.swift         # 用户模型
│   ├── TripStore.swift    # 旅行数据管理
│   ├── UserStore.swift    # 用户状态管理
│   └── NetworkManager.swift # 网络请求管理
├── Views/                  # 用户界面
│   ├── HomeView.swift     # 主页面
│   ├── CreateTripView.swift # 创建旅行
│   ├── TripAxisView.swift # 旅行详情
│   ├── ProfileView.swift  # 个人中心
│   └── LoginView.swift    # 登录注册
├── Services/              # 服务层
│   ├── DataSyncManager.swift # 数据同步
│   ├── CacheManager.swift    # 缓存管理
│   └── ErrorHandler.swift   # 错误处理
└── Assets.xcassets/       # 资源文件
```

## 🚀 快速开始

### 环境要求
- iOS 15.0+
- Xcode 14.0+
- Swift 5.7+

### 安装步骤

1. **克隆项目**
   ```bash
   git clone https://github.com/yourusername/iter.git
   cd iter
   ```

2. **打开项目**
   ```bash
   open Iter.xcodeproj
   ```

3. **配置依赖**
   - 确保所有 Swift Package 依赖已正确加载
   - 检查项目设置中的 Bundle Identifier

4. **运行应用**
   - 选择目标设备或模拟器
   - 按 `Cmd + R` 运行项目

## 🔧 配置说明

### API 配置
在 `NetworkManager.swift` 中配置后端 API 地址：

```swift
private let baseURL = "https://api.iter-app.com/v1"
```

### 主题配置
在 `ThemeManager.swift` 中自定义应用主题：

```swift
// 支持的主题模式
enum ThemeMode {
    case light
    case dark
    case system
}
```

## 📱 功能截图

### 主要界面
- **登录注册**：安全的用户认证系统
- **行程列表**：清晰展示所有旅行计划
- **创建行程**：智能的行程创建向导
- **任务管理**：直观的任务进度追踪
- **个人中心**：完整的用户管理功能

### 特色功能
- **智能推荐**：基于历史数据的目的地推荐
- **进度可视化**：圆形进度条显示准备状态
- **上下文菜单**：长按操作快速访问功能
- **下拉刷新**：实时同步最新数据

## 🛠️ 开发指南

### 代码规范
- 遵循 Swift 官方编码规范
- 使用有意义的变量和函数命名
- 添加适当的注释和文档

### 提交规范
```
feat: 新功能
fix: 修复问题
docs: 文档更新
style: 代码格式调整
refactor: 代码重构
test: 测试相关
chore: 构建过程或辅助工具的变动
```

### 分支管理
- `main`: 主分支，稳定版本
- `develop`: 开发分支
- `feature/*`: 功能分支
- `hotfix/*`: 紧急修复分支

## 🤝 贡献指南

1. Fork 本项目
2. 创建功能分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 创建 Pull Request

## 📄 许可证

本项目采用 MIT 许可证 - 查看 [LICENSE](LICENSE) 文件了解详情。

## 📞 联系方式

- **开发者**：zhetaoWang
- **邮箱**：your.email@example.com
- **项目链接**：https://github.com/yourusername/iter

## 🙏 致谢

感谢所有为 Iter 项目做出贡献的开发者和用户！

---

<div align="center">
  <p>让每次旅行都充满期待 ✨</p>
  <p>Made with ❤️ by zhetaoWang</p>
</div>