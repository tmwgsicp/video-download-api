# 视频下载API - DEV分支

## 🌿 开发分支说明

这是包含 **YouTube 机器人检测问题修复** 的开发分支。

### 🔧 与主分支的区别

- **默认端口**: 8001 (避免与生产服务冲突)
- **YouTube 修复**: 包含完整的反机器人检测配置
- **增强配置**: 支持代理、Cookies 等高级配置选项

### 🚀 快速启动

#### 方法1: 使用部署脚本
```bash
deploy_fix.bat
```

#### 方法2: 手动启动
```bash
python start.py
```

### 🌐 服务地址

- **API服务**: http://localhost:8001
- **文档界面**: http://localhost:8001/docs
- **健康检查**: http://localhost:8001/api/health

### 🧪 测试 YouTube 修复

#### 快速测试
```bash
python test_youtube_fix.py
```

#### 测试远程服务器
```bash
python test_youtube_fix.py http://your-server:8001
```

#### 使用完整测试套件
```bash
python test_all_scenarios.py --url "https://www.youtube.com/watch?v=dQw4w9WgXcQ" --server "http://localhost:8001"
```

### ⚙️ 高级配置

#### 代理配置
```bash
set VIDEO_PROXY_URL=http://proxy:port
python start.py
```

#### YouTube Cookies
```bash
set YOUTUBE_COOKIES_PATH=C:\path\to\youtube_cookies.txt
python start.py
```

#### 调整请求参数
```bash
set REQUEST_SLEEP_INTERVAL=3
set MAX_REQUEST_SLEEP_INTERVAL=15
set MAX_RETRIES=5
python start.py
```

### 📊 修复内容

✅ **真实浏览器模拟**
- Chrome User-Agent
- 完整HTTP请求头
- Sec-Fetch-* 头部

✅ **YouTube 平台优化**
- 移动端客户端模式
- 特殊请求头配置
- 跳过检测格式

✅ **网络增强**
- 增加重试机制
- 请求间隔控制
- 超时时间优化

✅ **高级配置支持**
- 环境变量配置
- 代理服务器支持
- Cookies 文件支持

### 🔄 部署到生产环境

当测试通过后，可以将更改合并到主分支：

```bash
# 切换到主分支
git checkout main

# 合并dev分支的更改
git merge dev

# 修改端口配置回8000
# 然后推送到生产环境
```

### 📝 注意事项

1. **端口冲突**: dev分支使用8001端口，不会与生产服务(8000)冲突
2. **配置文件**: 新增的`api/config.py`需要一起部署
3. **环境变量**: 高级配置通过环境变量设置，可选使用
4. **向后兼容**: 所有更改都向后兼容，不影响现有功能
