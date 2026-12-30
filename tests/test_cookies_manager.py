import os
import sys
import tempfile
import types
import unittest
from pathlib import Path
from unittest import mock

# Stub yt_dlp if not installed in the test environment so module import can be verified
if "yt_dlp" not in sys.modules:
    sys.modules["yt_dlp"] = types.ModuleType("yt_dlp")


class TestCookiesManagerAndVideoProcessorImport(unittest.TestCase):
    def test_video_processor_imports_cleanly(self):
        from api.video_processor import VideoProcessor

        processor = VideoProcessor()
        self.assertIsNotNone(processor)

    def test_cookies_manager_missing_and_env_and_dir(self):
        from api.cookies_manager import CookiesManager

        with tempfile.TemporaryDirectory() as tmpdir:
            manager = CookiesManager(cookies_dir=tmpdir)
            self.assertIsNone(manager.get_cookies_file("douyin"))
            self.assertEqual(manager.setup_platform_cookies("douyin"), {})

            # File in cookies directory
            cookie_file = Path(tmpdir) / "douyin.txt"
            cookie_file.write_text("# Netscape HTTP Cookie File\n", encoding="utf-8")
            self.assertEqual(manager.get_cookies_file("douyin"), str(cookie_file))
            self.assertEqual(
                manager.setup_platform_cookies("douyin"),
                {"cookiefile": str(cookie_file)},
            )

            # Env var takes precedence
            env_file = Path(tmpdir) / "custom_yt.txt"
            env_file.write_text("# Netscape HTTP Cookie File\n", encoding="utf-8")
            with mock.patch.dict(os.environ, {"YOUTUBE_COOKIES_PATH": str(env_file)}):
                self.assertEqual(manager.get_cookies_file("youtube"), str(env_file))
                self.assertEqual(
                    manager.setup_platform_cookies("youtube"),
                    {"cookiefile": str(env_file)},
                )

    def test_get_optimized_opts_youtube_and_douyin(self):
        from api.video_processor import VideoProcessor

        processor = VideoProcessor()
        yt_opts = processor._get_optimized_opts(
            "https://www.youtube.com/watch?v=dQw4w9WgXcQ", processor.base_opts
        )
        self.assertIn("http_headers", yt_opts)

        dy_opts = processor._get_optimized_opts(
            "https://www.douyin.com/video/123456", processor.base_opts
        )
        self.assertIn("http_headers", dy_opts)


if __name__ == "__main__":
    unittest.main()
