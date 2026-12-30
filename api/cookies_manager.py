"""
平台 Cookies 管理模块
支持通过环境变量或 cookies 目录为各平台提供可选的 Netscape cookies 文件。
"""

import logging
import os
from pathlib import Path
from typing import Dict, Optional

logger = logging.getLogger(__name__)


class CookiesManager:
    """轻量级平台 Cookies 管理器"""

    def __init__(self, cookies_dir: Optional[str] = None):
        self.cookies_dir = Path(cookies_dir or os.getenv("COOKIES_DIR", "cookies"))

    def get_cookies_file(self, platform: str) -> Optional[str]:
        """获取指定平台可用的 cookies 文件路径，不存在时返回 None"""
        if not platform:
            return None

        env_key = f"{platform.upper()}_COOKIES_PATH"
        env_path = os.getenv(env_key)
        if env_path and os.path.isfile(env_path):
            return env_path

        candidates = (
            self.cookies_dir / f"{platform}.txt",
            self.cookies_dir / f"{platform}.netscape.txt",
            self.cookies_dir / f"{platform}_cookies.txt",
        )
        for path in candidates:
            if path.is_file():
                return str(path)

        return None

    def setup_platform_cookies(self, platform: str) -> Dict[str, str]:
        """为指定平台构建 yt-dlp cookies 选项"""
        cookies_file = self.get_cookies_file(platform)
        if cookies_file:
            logger.info("为平台 %s 加载 cookies 文件: %s", platform, cookies_file)
            return {"cookiefile": cookies_file}
        return {}


cookies_manager = CookiesManager()
