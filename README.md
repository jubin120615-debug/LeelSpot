# Leel Spot

눌러서 줍는 퀘스트 물건 위에 르엘 분홍 이름표와 진행도(3/8)를, 주울 시체에는 반짝 상자를 띄워요.
르엘 UI 없이 혼자 돌아가고, 르엘 UI가 있으면 설정은 르엘 허브의 Leel Spot 칸에서 해요.

- 미니맵 단추: 왼쪽 클릭 = 켜기/끄기 · 오른쪽 클릭 = 설정
  (다른 르엘 단독 애드온과 같이 깔면 르엘 토끼 단추 하나로 모여요)
- 미니맵 나침반 단추의 애드온 목록에도 있어요

Pink Leel name tags with quest progress over clickable quest objects, and a sparkle box on lootable corpses.
Works on its own; with Leel UI installed, settings live in the Leel hub.

## 개발 메모

- `main`에 올라오면 `LeelSpot.toc`의 버전으로 태그를 만들고 CurseForge(1852475)에 올려요
- 아이콘: `python tools/make_icon.py <LeelUI media/icon.tga> star media/icon.tga`
  (통합판 토끼 그대로 + 오른쪽 아래 배지 · `media/leel.tga`는 배지 없는 통합판 토끼)
- `Libs/LeelLauncher-1.0`: 르엘 단독 애드온들이 같이 쓰는 미니맵 단추 (LibStub, 가장 새 판 하나만 돌아요)
