<p align="center">
  <img src="web/icons/Icon-512.png" width="160" alt="Debuggarden 마스코트 Chomp">
</p>

<h1 align="center">Debuggarden</h1>

<p align="center">
  <em>Your commits grow a garden. Bugs are fertilizer.</em><br>
  GitHub 유저명을 입력하면, 그 사람의 공개 활동으로 자라난<br>
  버그 먹는 식충식물 <b>Chomp</b>를 픽셀 캐릭터로 보여주는 웹사이트
</p>

<p align="center">
  <a href="#english">English</a> · <a href="#어떤-서비스인가요">한국어</a>
</p>

---

## English

**Debuggarden** turns a GitHub profile into a pixel-art, bug-eating plant named **Chomp**.

- **Just a username**: no login or token. It uses only the public, unauthenticated GitHub REST API.
- **Grows with activity**: commits set the growth stage, recent pushes set its mood, stars grow flowers (up to a golden aura), followers add vines, account age adds moss and roots, and the main language picks the color breed.
- **Shareable**: `?user=<name>` links open a result directly, and the card can be saved as a PNG (or shared on mobile).
- **On your GitHub profile**: a GitHub Action redraws your Chomp as an SVG card every day for your profile README. See [GitHub 프로필에 Chomp 띄우기](#github-프로필에-chomp-띄우기) for the workflow.
- **Code-drawn art**: every sprite is a character grid drawn with `CustomPainter`, with no image assets. Built with Flutter Web, with no backend and no database.

```bash
flutter pub get
flutter run -d chrome     # dev
flutter build web         # deploy build/web/ to any static host
```

Data limits: unauthenticated requests are limited to 60 per hour per IP, and each lookup uses 4, so results are cached in the browser for 1 hour. Commit counts come from the search API and are approximate. The UI is in Korean.

---

## 어떤 서비스인가요

- 유저명 하나만 입력하면 됩니다. 로그인이나 토큰은 필요 없습니다.
- 커밋, 스타, 팔로워, 최근 푸시, 주 언어, 계정 나이를 바탕으로 Chomp의 모습이 정해집니다.
- `?user=유저명` 링크로 결과를 바로 공유할 수 있습니다.
- 식물과 스탯이 담긴 카드를 PNG로 저장할 수 있습니다. 모바일에서는 공유 시트로 사진 앱에 저장할 수 있습니다.
- 결과 화면의 "Chomp는 이렇게 자랐어요" 패널에서 각 모습이 왜 정해졌는지, 다음 단계까지 무엇이 남았는지 볼 수 있습니다.

## Chomp는 이렇게 자라요

> 아래 수치는 초안입니다. 실제 기준은 [`lib/domain/evolution_rules.dart`](lib/domain/evolution_rules.dart) 한 파일에만 있습니다.

| 속성 | 기준 | 모습 |
|---|---|---|
| **성장 단계** | 총 커밋 수: 0 / 20 / 100 / 500 / 2000 | 씨앗 → 새싹 → 어린 파리지옥 → 성체 식충식물 → 전설의 괴물 식물 |
| **컨디션** | 마지막 푸시: 7일 이내 / 30일 이내 / 90일 이내 / 그 이상 | 활기참(움직이며 벌레를 노림) · 보통 · 처짐(눈꺼풀, 색 바램) · 시듦(감은 눈, 갈색) |
| **꽃** | 스타 합계: 1 / 10 / 100 / 1000 | 꽃봉오리 → 꽃 → 꽃가루 → 황금 오라 |
| **덩굴** | 팔로워: 0 / 10 / 100 | 1개 · 2개 · 3개 |
| **계정 나이** | 1년 / 5년 | 이끼 · 굵은 뿌리 |
| **품종(색)** | 주 언어 | Dart 청록 · Python 노랑 · JS/TS 주황 · Rust 녹슨 철색 · Go 하늘색 · 그 외 초록 |
| **희귀도** | `단계×10 + 스타÷20(최대 1000) + 팔로워÷10(최대 500)` | 일반 · 희귀(30) · 에픽(45) · 전설(60) |

- 커밋 수를 불러오지 못하면 공개 저장소 수로 단계를 정하고, 화면에 "근사치"라고 표시합니다.
- 스타와 주 언어는 포크가 아닌 저장소만 셉니다.

## 데이터와 한계

인증 없이 호출할 수 있는 GitHub REST API만 씁니다. 백엔드와 데이터베이스는 없습니다.

| 용도 | 엔드포인트 |
|---|---|
| 프로필 | `GET /users/{username}` |
| 저장소 (스타, 언어, `pushed_at`) | `GET /users/{username}/repos?per_page=100&type=owner` |
| 커밋 수 (근사치) | `GET /search/commits?q=author:{username}` |
| 최근 푸시 | `GET /users/{username}/events/public` |

- **호출 제한**: 인증 없는 요청은 IP당 시간당 60회, 검색은 분당 10회입니다. 한 번 조회하는 데 4회를 씁니다.
  - 결과는 브라우저에 1시간 동안 캐싱합니다. 일부 호출이 실패한 결과는 5분만 캐싱합니다.
  - 제한에 걸리면 언제 풀리는지 안내합니다.
- **최근 활동**: 이벤트 API는 최근 30일치만 줍니다. 그래서 본인 저장소의 `pushed_at`을 보조 기준으로 함께 씁니다.
- **커밋 수**: 검색 API가 세는 값이라 근사치입니다. 복제된 저장소가 많은 계정은 실제보다 크게 나올 수 있습니다.
- **저장소 100개 초과**: 첫 100개만 집계하고, 화면에 그 사실을 표시합니다.
- **공유 미리보기**: Flutter Web은 링크 공유 시 유저별 미리보기 이미지(OG 이미지)를 만들 수 없습니다. 대신 PNG 저장 기능을 제공합니다.

## GitHub 프로필에 Chomp 띄우기

GitHub Actions가 매일 Chomp 카드(SVG)를 새로 그려 프로필 README에 보여줍니다. 서버도 토큰도 필요 없습니다. 카드는 웹과 같은 스프라이트로 그리고, 활기참일 때는 움직입니다.

1. 내 유저명과 같은 이름의 프로필 저장소(예: `octocat/octocat`)에 `.github/workflows/debuggarden.yml`을 만듭니다.

   ```yaml
   name: Debuggarden

   on:
     schedule:
       - cron: "0 0 * * *" # 매일 09:00 (KST)
     workflow_dispatch: # Actions 탭에서 바로 실행

   permissions:
     contents: write # 만든 카드를 커밋하기 위해

   jobs:
     chomp:
       runs-on: ubuntu-latest
       steps:
         - uses: actions/checkout@v6

         - uses: hyun0914/debuggarden@main
           with:
             username: ${{ github.repository_owner }}
             output: debuggarden.svg

         - name: Commit card
           run: |
             git config user.name "github-actions[bot]"
             git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
             git add debuggarden.svg
             if git diff --cached --quiet; then
               echo "변경 없음"
             else
               git commit -m "chore: Chomp 카드 갱신"
               git push
             fi
   ```

2. Actions 탭에서 **Debuggarden** 워크플로를 한 번 직접 실행합니다.
3. 프로필 `README.md`에 카드를 넣습니다.

   ```markdown
   [![내 Chomp](./debuggarden.svg)](https://github.com/hyun0914/debuggarden)
   ```

알아둘 점:

- 카드는 하루에 한 번 갱신됩니다. 모습이 바뀌지 않은 날은 커밋하지 않습니다.
- 생성 스크립트도 웹과 마찬가지로 토큰 없이 공개 API를 부릅니다. 워크플로의 `contents: write` 권한은 카드를 커밋할 때만 씁니다.
- 실행 환경의 IP가 호출 제한에 걸려 일부 데이터(커밋 수 등)를 못 불러오면, 이미 있는 카드를 근사치로 덮어쓰지 않고 그대로 둡니다. 프로필 자체를 못 불러오면 그날 실행은 실패로 끝납니다.
- 로컬에서 만들어 보려면:

  ```bash
  flutter test tool/generate_readme_card.dart \
    --dart-define=GITHUB_USER=octocat --dart-define=OUTPUT=debuggarden.svg
  ```

## 실행하기

Flutter(stable, Dart 3.13 이상)가 필요합니다. 이 프로젝트는 웹 전용입니다.

```bash
flutter pub get
flutter run -d chrome        # 개발 서버
flutter build web            # 배포용 빌드 → build/web/
```

### 테스트와 점검

```bash
flutter analyze
flutter test
```

### 디버그 스프라이트 갤러리

디버그 빌드에서 첫 화면의 **"스프라이트 갤러리 (디버그)"** 버튼을 누르거나 주소에 `?gallery`를 붙이면 열립니다. 단계, 컨디션, 품종, 장식의 모든 조합을 한눈에 볼 수 있습니다. 릴리스 빌드에서는 보이지 않습니다.

### 아이콘 다시 만들기

캐릭터 그림은 이미지 파일 없이 코드로만 그립니다. 파비콘과 앱 아이콘도 같은 스프라이트로 생성합니다. 스프라이트나 팔레트를 바꿨다면 아래 명령으로 다시 만드세요.

```bash
flutter test tool/generate_icons.dart   # web/favicon.png, web/icons/*.png 를 덮어씀
```

## 배포

`build/web/`을 정적 호스팅(GitHub Pages, Netlify, Firebase Hosting 등)에 올리면 됩니다.

- 주소의 경로는 항상 `/`이고 쿼리(`?user=`)만 바뀝니다. 그래서 서버에 SPA rewrite 설정을 하지 않아도 됩니다.
- 하위 경로에 올릴 때는 그 경로를 `--base-href`로 지정합니다.

  ```bash
  # 예: https://<계정>.github.io/debuggarden/
  flutter build web --base-href /debuggarden/
  ```

## 프로젝트 구조

```
lib/
  main.dart                 # 의존성 연결, path URL 전략
  domain/                   # 순수 Dart: 모델, 진화 규칙 (UI·HTTP와 분리)
    github_stats.dart       #   입력 모델 + 저장소 집계
    plant_traits.dart       #   출력 모델 (단계, 컨디션, 장식, 희귀도 …)
    evolution_rules.dart    #   모든 기준 숫자와 규칙 함수
  data/                     # GitHub 클라이언트, 오류·제한 처리, 캐시
  ui/
    painter/                # 스프라이트 격자, 팔레트, 장면 합성, CustomPainter
    home/  result/          # 입력 화면, 결과 화면(카드, 성장 기록)
    export/                 # PNG 캡처, 웹 다운로드·공유, README용 SVG 카드
    debug/                  # 스프라이트 갤러리
tool/generate_icons.dart    # 아이콘 생성기
tool/generate_readme_card.dart  # 프로필 README용 SVG 카드 생성기
action.yml                  # 위 생성기를 돌리는 GitHub Action
test/                       # 도메인·데이터·UI 테스트
```

- **상태 관리**: `ChangeNotifier` 하나로 처리합니다.
- **라우팅**: Navigator 1.0의 named route를 씁니다.
- **외부 패키지**: `http`와 `shared_preferences` 두 개뿐입니다.
- **스프라이트**: 문자 격자로 정의합니다. 예를 들어 `'..OLGGO..'`에서 문자 하나가 팔레트 역할 하나입니다. 품종별 색은 팔레트만 바꿔서 만듭니다.

## 앞으로 (v2 아이디어)

- 열린 이슈 수만큼 날아다니는 벌레 애니메이션
- 두 유저 대결 모드, 도감
- 실제 데이터를 바탕으로 진화 기준과 희귀도 임계값 조정
