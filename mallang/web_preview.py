"""mweb 용: 백엔드 API 와 Flutter 웹 빌드를 같은 주소에서 함께 띄운다 (미리보기 전용, 저장소 코드 수정 없음)."""
import os
import sys

sys.path.insert(0, "/home/ubuntu/Mallang_brain")

from fastapi.middleware.cors import CORSMiddleware  # noqa: E402
from fastapi.staticfiles import StaticFiles  # noqa: E402

from backend.app.main import create_app  # noqa: E402

app = create_app()
app.add_middleware(CORSMiddleware, allow_origins=["*"], allow_methods=["*"], allow_headers=["*"])
app.mount("/", StaticFiles(directory=os.environ["WEB_DIR"], html=True), name="web")
