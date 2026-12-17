[English](README.md) | [한국어](README.ko.md)

# dotfiles

Tailscale로 묶어 둔 머신 4대의 설정 백업입니다.

- **clarinet** — MacBook Pro 14 (M1 Pro, macOS) — 메인 노트북
- **freerpcos** — HP ProBook (Ubuntu 26.04 + Hyprland) — 리눅스 노트북
- **home** — OCI Ubuntu (ARM64) — 24시간 허브 (Atuin 동기화 서버, Beszel, 모니터링)
- **dorm** — 기숙사 홈랩 서버 (Ubuntu x86_64)

맥이랑 리눅스를 옮겨 다녀도 키보드 감각이 최대한 비슷하게 유지되도록 맞췄고, 4대 머신의 터미널 히스토리는 외부 클라우드 대신 `home` 서버에 직접 올려서 암호화 동기화합니다.

## 폴더 구조

```text
common/           공용 설정 (LazyVim, tmux, Herdr, Atuin 클라이언트)
macos/            AeroSpace, SketchyBar, Karabiner, Hammerspoon, 셸, macOS defaults, 스크립트
ubuntu-hyprland/  Hyprland, Waybar, fuzzel, mako, fcitx5, 셸, install.sh
infra/            home / dorm / probook용 Docker Compose (시크릿 제외)
```

## macOS (`clarinet`)

### 창 관리 & 상단 바
- **AeroSpace** (`macos/.aerospace.toml`): 우분투 Hyprland와 `Alt` 기반 단축키를 맞춘 타일링 창 관리자입니다. 워크스페이스 1~9를 물리 모니터별로 고정했고, 카카오톡은 메인 창만 타일링·채팅방은 플로팅으로 분리했습니다. `Option+Shift+O`를 누르면 `restore-desk-layout.py`와 `desk-window-geometry.swift`가 3모니터 데스크 배치를 한 번에 복원합니다.
- **SketchyBar** (`macos/sketchybar/`): 기본 Dock은 봉인(`autohide-delay 1000`)하고 기본 메뉴바는 자동 숨김으로 뒀습니다. SketchyBar는 맥북 노치 크기(`높이 41pt`, `노치 폭 237pt`)에 딱 맞춰 퓨어 블랙(`#000000`)으로 올려서 mini-LED 패널에서 노치 경계가 안 보이게 했습니다.
  - 왼쪽: 창이 열려 있거나 활성화된 워크스페이스 + 실행 앱 아이콘(`sketchybar-app-font`), 현재 활성 앱 이름.
  - 오른쪽: 원격 서버 3대 생존 상태(`home`/`dorm`/`freerpcos`), 실시간 네트워크 속도, CPU·메모리 pressure 실시간 미니 그래프, 볼륨, 배터리, `EN`/`한` 실시간 입력기 표시(이벤트 구독, 폴링 0%), 시계.
  - `plugins/display_filter.sh`가 태블릿 가상 화면(`SideScreen`, `GalaxyTabS9`)에서는 SketchyBar를 자동으로 끄고, AeroSpace도 해당 화면 `outer.top = 0`으로 맞춰 줍니다.
- **macOS 기본값** (`macos/macos-defaults.sh`): 빠른 키 반복(`KeyRepeat=2`, `InitialKeyRepeat=15`), 특수문자 팝업 끄기, `Ctrl+Cmd+드래그`로 창 아무 곳이나 이동, 창 모서리 직각화(`NSConvolutionOverride1/2 = 0.01`).

### 키보드 & 자동화
- **Karabiner-Elements** (`macos/karabiner/karabiner.json`):
  - `Caps Lock` 홀드 = Hyper (`Ctrl+Opt+Cmd+Shift`), 단타 = Caps Lock.
  - `우측 Option + H/J/K/L` = 방향키 (`Shift`/`Cmd`/`Ctrl` 조합 지원, Homerow와 충돌 없음).
  - `우측 Cmd` (외장 `hfd.cn` 키보드에선 `우측 Option`) = `F19` 한영 즉시 전환.
  - `Fn+J` / `Fn+K` = Page Down / Page Up.
  - 외장 볼륨 노브(`hfd.cn`): 모니터 포커스 전환, 밝기, 브라우저 줌.
- **Hammerspoon** (`macos/hammerspoon/init.lua`):
  - Safari Vim 바인딩(`Vifari`).
  - `Cmd+Tab` 앱 스위처 열린 상태에서 `h/j/k/l` 이동.
  - `Hyper + T/B/O/K/D/M`으로 `cmux`, `Chrome`, `Obsidian`, `카카오톡`, `Discord`, `Token Monitor` 즉시 호출.

### 데스크 레이아웃 복원 헬퍼 빌드

`Option+Shift+O`는 `/opt/homebrew/bin`의 `aerospace`·`python3`와 AeroSpace 손쉬운 사용(Accessibility) 권한이 필요합니다.

```bash
mkdir -p "$HOME/.config/aerospace"
cp macos/aerospace/restore-desk-layout.py "$HOME/.config/aerospace/"
sdk="$(xcrun --sdk macosx --show-sdk-path)"
xcrun --sdk macosx swiftc -sdk "$sdk" -O macos/aerospace/desk-window-geometry.swift \
  -o "$HOME/.config/aerospace/desk-window-geometry"
```

### 기타 macOS 메모
- **`Fn+E` 이모지**: *시스템 설정 → 키보드 → 🌐 키 누름 → 동작 안 함*으로 두면 macOS 기본 `Fn+E`가 바로 먹힙니다.
- **태블릿 세컨 모니터** (`macos/scripts/tablet-display`): Galaxy Tab S9용 BetterDisplay 16:10 가상 화면을 켜고 해당 `displayID`를 Sunshine에 자동 연결하는 토글 스크립트입니다 (`tablet-display on|off|status`).

## 셸 & CLI (macOS + Ubuntu 공통)

`clarinet`(`macos/.zshrc`)과 `freerpcos`(`ubuntu-hyprland/shell/.bashrc`, `.zshrc`) 모두 같은 CLI 흐름으로 맞췄습니다.

- **Atuin** (`common/atuin/config.toml`, `infra/oci-home/atuin/docker-compose.yml`): `home` 서버(Tailscale 전용)를 통해 4대 머신의 셸 히스토리를 암호화 동기화합니다. `Ctrl+R`은 전체 머신 검색, `↑`는 현재 폴더 기준 검색입니다.
- **zoxide** (`z`, `zi`) & **direnv**: 자주 가는 폴더 순간이동과 프로젝트 `.envrc` 자동 로드/언로드.
- **Yazi** (`y`): 터미널 파일 매니저. 탐색 후 `q`로 나오면 마지막에 보고 있던 폴더로 셸 경로가 그대로 이동합니다.
- **eza** + **fzf-tab** + **bat** (`bcat`): 아이콘·git 상태 포함 `ls`/`ll`/`lt`, `cd`/`z` 이동 시 자동 목록 출력, `Tab` 퍼지 자동완성 프리뷰.
- **sesh** (셸에서 `t`, tmux 안에서 `C-a T`): 실행 중인 tmux 세션과 zoxide 폴더를 한 번에 검색해서 바로 진입.
- **lazydocker** (`ld`), **git-delta** (Nord 테마, `rerere`, `autoSetupRemote`), `vim` → `nvim`, `del` → 휴지통 안전 삭제(`trash` / `gio trash`).

## Ubuntu 26.04 빠른 복원

```bash
chmod +x ubuntu-hyprland/install.sh
./ubuntu-hyprland/install.sh
```
