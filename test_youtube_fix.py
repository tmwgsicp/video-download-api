#!/usr/bin/env python3
"""
YouTube 修复测试脚本
快速测试 YouTube 视频下载是否正常工作
"""

import requests
import time
import sys

def test_youtube_fix(server_url="http://localhost:8001", test_video="https://www.youtube.com/watch?v=dQw4w9WgXcQ"):
    """测试 YouTube 修复是否生效"""
    
    print("🧪 YouTube 修复测试")
    print("=" * 50)
    print(f"服务器: {server_url}")
    print(f"测试视频: {test_video}")
    print()
    
    # 1. 检查服务器状态
    print("📡 检查服务器状态...")
    try:
        response = requests.get(f"{server_url}/api/health", timeout=5)
        if response.status_code == 200:
            print("✅ 服务器运行正常")
        else:
            print(f"❌ 服务器状态异常: {response.status_code}")
            return False
    except Exception as e:
        print(f"❌ 无法连接服务器: {e}")
        return False
    
    # 2. 提交测试任务
    print("\n📤 提交 YouTube 视频处理任务...")
    try:
        response = requests.post(
            f"{server_url}/api/process",
            json={
                "url": test_video,
                "extract_audio": True,
                "keep_video": False  # 只测试音频提取，更快
            },
            timeout=30
        )
        response.raise_for_status()
        task_data = response.json()
        task_id = task_data.get("task_id")
        print(f"✅ 任务提交成功: {task_id}")
    except Exception as e:
        print(f"❌ 任务提交失败: {e}")
        return False
    
    # 3. 监控任务状态
    print("\n🔄 监控任务状态...")
    status_url = f"{server_url}/api/status/{task_id}"
    
    max_wait = 120  # 最多等待2分钟
    start_time = time.time()
    
    while True:
        if time.time() - start_time > max_wait:
            print("⏰ 任务超时")
            return False
            
        try:
            status_response = requests.get(status_url, timeout=10)
            status_response.raise_for_status()
            status_data = status_response.json()
            
            status = status_data.get("status")
            progress = status_data.get("progress", 0)
            message = status_data.get("message", "")
            
            print(f"📊 {status} ({progress}%): {message}")
            
            if status == "completed":
                print("\n🎉 测试成功！YouTube 修复生效！")
                
                # 显示结果详情
                files = status_data.get("files", {})
                video_info = status_data.get("video_info", {})
                
                print(f"📹 视频标题: {video_info.get('title', '未知')}")
                print(f"⏱️  视频时长: {video_info.get('duration', 0)} 秒")
                print(f"👤 上传者: {video_info.get('uploader', '未知')}")
                
                if files.get('audio'):
                    print(f"🎵 音频文件: {files['audio']}")
                
                return True
                
            elif status == "error":
                error = status_data.get("error", "未知错误")
                print(f"\n💥 任务失败: {error}")
                
                # 分析错误类型
                if "Sign in to confirm" in error or "bot" in error.lower():
                    print("\n🔍 错误分析:")
                    print("这仍然是 YouTube 机器人检测错误。可能的解决方案:")
                    print("1. 配置代理服务器: set VIDEO_PROXY_URL=http://proxy:port")
                    print("2. 配置 YouTube Cookies: set YOUTUBE_COOKIES_PATH=path\\to\\cookies.txt")
                    print("3. 等待几分钟后重试")
                elif "网络" in error or "timeout" in error.lower():
                    print("\n🔍 错误分析: 网络连接问题，请检查网络环境")
                else:
                    print(f"\n🔍 错误分析: 其他错误 - {error}")
                
                return False
            
            time.sleep(3)
            
        except Exception as e:
            print(f"❌ 状态查询失败: {e}")
            return False

def main():
    if len(sys.argv) > 1:
        server_url = sys.argv[1]
    else:
        server_url = "http://localhost:8001"
    
    if len(sys.argv) > 2:
        test_video = sys.argv[2]
    else:
        # 使用一个稳定的测试视频
        test_video = "https://www.youtube.com/watch?v=dQw4w9WgXcQ"
    
    success = test_youtube_fix(server_url, test_video)
    
    print("\n" + "=" * 50)
    if success:
        print("🎊 YouTube 修复测试通过！")
        print("你的 API 现在应该可以正常下载 YouTube 视频了。")
    else:
        print("😞 YouTube 修复测试失败。")
        print("请查看上面的错误分析和建议的解决方案。")
    
    sys.exit(0 if success else 1)

if __name__ == "__main__":
    main()
