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
  <a href="https://hyun0914.github.io/debuggarden/"><b>🌱 바로 써 보기 → hyun0914.github.io/debuggarden</b></a>
</p>

<p align="center">
  <a href="#내-github-프로필에-chomp-띄우기">내 프로필에 띄우기</a> · <a href="#english">English</a> · <a href="#어떤-서비스인가요">한국어</a>
</p>

## 내 GitHub 프로필에 Chomp 띄우기

<p align="center">
  <img src="https://raw.githubusercontent.com/hyun0914/hyun0914/main/debuggarden.svg" width="480" alt="Chomp 카드 예시"><br>
  <sub>예시 카드입니다. 아래대로 하면 <b>내 유저명과 내 활동</b>으로 그려진 카드가 나옵니다.</sub>
</p>

GitHub 프로필 README에 내 Chomp 카드를 띄울 수 있습니다. 로그인이나 토큰은 필요 없습니다. 먼저 [웹사이트](https://hyun0914.github.io/debuggarden/)에서 유저명을 넣어 내 Chomp가 어떻게 생겼는지 볼 수 있습니다.

> **링크 한 줄로 끝나지 않는 이유**: Git Animals 같은 서비스는 서버가 그때그때 그림을 그려 줍니다. Debuggarden은 서버가 없어서, **GitHub Actions가 매일 카드 파일(`debuggarden.svg`)을 만들어 내 저장소에 넣어 줍니다.** 그래서 워크플로 파일 하나를 먼저 추가해야 합니다. 한 번만 하면 그 뒤로는 알아서 갱신됩니다.

### 1. 워크플로 파일 추가

**내 프로필 저장소**(내 유저명과 같은 이름의 공개 저장소)에서 **Add file → Create new file**을 누릅니다. 파일 이름을 `.github/workflows/debuggarden.yml`로 하고, 아래 내용을 붙여 넣고 커밋합니다.

- 예를 들어 유저명이 `octocat`이면 프로필 저장소는 `octocat/octocat`이고, 아래 주소로 바로 열 수 있습니다. **`octocat` 두 군데를 내 유저명으로 바꿔서** 여세요.

  ```
  https://github.com/octocat/octocat/new/main?filename=.github/workflows/debuggarden.yml
  ```

  기본 브랜치가 `master`라면 주소의 `main`을 `master`로 바꾸세요.
- 프로필 저장소가 없다면 [새 저장소](https://github.com/new)를 내 유저명과 같은 이름, **Public**으로 만들고 **Add a README file**을 체크하세요.
- **YAML은 고칠 곳이 없습니다.** 내 유저명은 저장소 주인 이름(`github.repository_owner`)으로 자동으로 들어갑니다. `uses: hyun0914/debuggarden@main`은 카드를 그리는 Action의 위치라서 바꾸면 안 됩니다.
- 들여쓰기가 중요하니 통째로 복사해서 붙여 넣으세요.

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

      - uses: hyun0914/debuggarden@main # 그대로 두세요 (카드를 그리는 Action)
        with:
          username: ${{ github.repository_owner }} # 내 유저명이 자동으로 들어감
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

### 2. 한 번 실행

**Actions** 탭 → 왼쪽의 **Debuggarden** → **Run workflow**를 누릅니다. 1~2분 뒤 초록 체크가 뜨면 저장소에 `debuggarden.svg`가 생깁니다.

### 3. README에 카드 넣기

내 프로필 `README.md`의 원하는 위치에 아래를 **그대로** 넣습니다. 고칠 곳은 없습니다.

- `./debuggarden.svg`는 2번에서 내 저장소에 만들어진 **내 카드 파일**입니다.
- 링크는 카드를 누르면 열리는 Debuggarden 웹사이트입니다.
- (선택) 링크 끝에 `?user=내유저명`을 붙이면, 카드를 누른 사람이 바로 내 Chomp 화면을 봅니다. 예: `https://hyun0914.github.io/debuggarden/?user=octocat`

```html
<a href="https://hyun0914.github.io/debuggarden/">
  <img src="./debuggarden.svg" width="480" alt="내 Chomp">
</a>
```

> 2번을 하기 전에는 카드가 `?`나 깨진 이미지로 보입니다. 정상이고, 첫 실행이 끝나면 보입니다.

카드가 어떻게 자라는지는 [Chomp는 이렇게 자라요](#chomp는-이렇게-자라요), 자세한 동작은 [프로필 카드: 알아둘 점](#프로필-카드-알아둘-점)을 보세요.

---

## English

**Debuggarden** turns a GitHub profile into a pixel-art, bug-eating plant named **Chomp**. Try it at **[hyun0914.github.io/debuggarden](https://hyun0914.github.io/debuggarden/)**.

- **Just a username**: no login or token. It uses only the public, unauthenticated GitHub REST API.
- **Grows with activity**: commits set the growth stage, recent pushes set its mood, stars grow flowers (up to a golden aura), followers add vines, account age adds moss and roots, and the main language picks the color breed.
- **Shareable**: `?user=<name>` links open a result directly, and the card can be saved as a PNG (or shared on mobile).
- **On your GitHub profile**: a GitHub Action redraws your Chomp as an SVG card every day for your profile README (see below).
- **Code-drawn art**: every sprite is a character grid drawn with `CustomPainter`, with no image assets. Built with Flutter Web, with no backend and no database.

### Put Chomp on your GitHub profile

Debuggarden has no image server, so a GitHub Action draws `debuggarden.svg` every day and commits it to your profile repo. No login or token is needed.

1. In **your** profile repo (named after your username, e.g. `octocat/octocat`), create `.github/workflows/debuggarden.yml` with the [workflow above](#1-워크플로-파일-추가). Copy it as is: your username is filled in automatically from `github.repository_owner`, and `hyun0914/debuggarden@main` is where the Action lives, so keep it.
2. Open **Actions → Debuggarden → Run workflow** once. After 1–2 minutes, `debuggarden.svg` appears in the repo.
3. Add the card to your profile `README.md` as is. `./debuggarden.svg` is your own card file, and the link points to this project:

   ```html
   <a href="https://hyun0914.github.io/debuggarden/"><img src="./debuggarden.svg" width="480" alt="My Chomp"></a>
   ```

The image looks broken until the first run finishes. The card is refreshed daily at 00:00 UTC, and only changes are committed.

### Run the web app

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
| **품종(색)** | 주 언어 | Dart 청록 · Python 노랑 · JS/TS 주황 · Rust 녹슨 철색 · Go 하늘색 · Kotlin 보라 · Swift 주홍 · Java 빨강 · C/C++/C# 강철 회색 · PHP 라벤더 · 그 외 초록 |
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

## 프로필 카드: 알아둘 점

- 카드는 하루에 한 번(09:00 KST) 갱신됩니다. 모습이 바뀌지 않은 날은 커밋하지 않습니다. 바로 갱신하려면 **Run workflow**를 다시 누르세요.
- 생성 스크립트도 웹과 마찬가지로 토큰 없이 공개 API를 부릅니다. 워크플로의 `contents: write` 권한은 카드를 커밋할 때만 씁니다.
- 실행 환경의 IP가 호출 제한에 걸려 일부 데이터(커밋 수 등)를 못 불러오면, 이미 있는 카드를 근사치로 덮어쓰지 않고 그대로 둡니다. 프로필 자체를 못 불러오면 그날 실행은 실패로 끝나고 GitHub가 메일로 알려줍니다.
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

`main`에 푸시하면 [`.github/workflows/deploy.yml`](.github/workflows/deploy.yml)이 `flutter analyze`와 `flutter test`를 통과한 뒤 GitHub Pages(`/debuggarden/`)에 자동으로 배포합니다. 문서(`.md`)만 바뀐 푸시는 건너뛰고, Actions 탭에서 **Deploy web → Run workflow**로 직접 배포할 수도 있습니다.

다른 정적 호스팅(Netlify, Firebase Hosting 등)에 올릴 때는 `build/web/`을 올리면 됩니다.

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
.github/workflows/deploy.yml  # GitHub Pages 자동 배포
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
