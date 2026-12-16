<!-- LANGUAGE-LINKS:START -->
[English](../../README.md) · [한국어](README.md) · [日本語](../ja/README.md) · [简体中文](../zh-Hans/README.md) · [繁體中文](../zh-Hant/README.md)
<!-- LANGUAGE-LINKS:END -->

<!--
SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
SPDX-License-Identifier: MPL-2.0 OR AGPL-3.0-only
-->

<a id="swiftycrow"></a>
# SwiftyCrow <img src="../../Resources/Marketing/app-icon.png" align="right" height="128" />

[![최신 릴리스](https://img.shields.io/github/v/release/PangMo5/SwiftyCrow?sort=semver)](https://github.com/PangMo5/SwiftyCrow/releases/latest) [![다운로드](https://img.shields.io/github/downloads/PangMo5/SwiftyCrow/total)](https://github.com/PangMo5/SwiftyCrow/releases) ![macOS 26+](https://img.shields.io/badge/macOS-26%2B-blue) [![라이선스: AGPL-3.0-only](https://img.shields.io/badge/License-AGPL--3.0--only-blue.svg)](../../LICENSE)

화면 속 글자를 Mac에서 바로 번역하는 앱이에요.

번역할 영역이나 창을 선택하세요. 한 번 캡처해서 번역 결과를 저장하거나, 실시간 번역을 켜고 바뀌는 내용을 바로 읽을 수 있어요. SwiftyCrow는 글자 인식과 번역을 모두 Mac에서 처리해요. 계정이나 클라우드 API는 필요 없어요.

<a id="see-swiftycrow-in-action"></a>
## SwiftyCrow 사용 예시

[![출발 부두가 바뀌면 실시간 번역이 어떻게 달라지는지 보기](../../DemoLab/Edits/media/ko/tour.jpg)](https://swiftycrow.pangmo5.dev/ko/#demo-tour)

마지막 배가 출발하는 부두가 바뀌었어요. 안내판을 한 번만 선택하면 변경된 내용도 자동으로 번역돼요. 번역된 ‘서쪽 부두’ 버튼을 눌러 걸어가는 길을 확인해 보세요.

<a id="why-swiftycrow"></a>
## SwiftyCrow를 언제 쓰면 좋을까요?

이미지나 영상 자막처럼 드래그해서 복사할 수 없는 글도 있어요. SwiftyCrow는 화면 속 글자를 직접 읽어 번역해요. 다른 앱으로 옮겨 갈 필요가 없어요.

- **화면에서 바로 번역** 파일을 저장하거나 다른 앱에 글을 붙여 넣을 필요 없이 원하는 부분만 선택하면 돼요.
- **캡처 번역과 실시간 번역** 한 화면을 번역해 두고 볼 때는 캡처 번역을, 내용이 계속 바뀔 때는 실시간 번역을 쓰세요.
- **저장과 복사** 번역된 이미지를 저장하거나 복사할 수 있어요. 원문이나 번역문만 따로 복사할 수도 있어요.

<a id="features"></a>
## 주요 기능

<a id="capture-and-reuse"></a>
### 캡처 번역

<a href="https://swiftycrow.pangmo5.dev/ko/#demo-capture"><img align="right" src="../../DemoLab/Edits/media/ko/capture.jpg" width="160" alt="" /></a>

- **영역이나 창 선택** 원하는 부분을 드래그하세요. 창 전체를 캡처하려면 **Space**를 누른 뒤 창을 클릭하세요.
- **캡처 창에서 읽기** 원래 이미지의 배치에 맞춰 번역문을 보여 줘요.
- **확대와 창에 맞추기** 작은 글자를 확대하거나 이미지 전체를 창에 맞춰 보세요. 배율이 100%일 때는 이미지의 한 픽셀이 화면의 한 픽셀과 일치해요.
- **저장과 복사** 번역된 이미지를 PNG로 저장하거나 이미지, 원문, 번역문 중 하나를 복사하세요. 이미지는 확대하거나 옮겨 놓아도 전체가 원래 해상도로 저장되고 복사돼요.

<br clear="right" />

<a id="read-a-shared-screen"></a>
### 공유 화면 속 표 읽기

<a href="https://swiftycrow.pangmo5.dev/ko/#demo-work"><img align="right" src="../../DemoLab/Edits/media/ko/work.jpg" width="160" alt="" /></a>

- **표 캡처** 회의 중 공유된 화면에서 글자를 선택할 수 없어도 표가 보이는 영역을 캡처하면 돼요. 한 행에서 작업과 담당 팀, 진행 상태를 함께 확인하세요.

<br clear="right" />

<a id="follow-changing-content"></a>
### 실시간 번역

<a href="https://swiftycrow.pangmo5.dev/ko/#demo-live"><img align="right" src="../../DemoLab/Edits/media/ko/live.jpg" width="160" alt="" /></a>

- **실시간 번역** 영역이나 창을 한 번만 선택하면 바뀐 내용도 자동으로 번역돼요.
- **원래 앱 사용** 번역문 위를 클릭하거나 스크롤하면 원래 앱에서 그대로 동작해요.
- **일시 정지와 다시 시작** 번역을 잠시 멈추거나 다시 시작하려면 **실시간** 버튼을 누르세요. 종료하려면 닫기 버튼(×)을 누르세요.
- **이전 영역 다시 보기** 번역을 숨기면 화면 캡처와 번역이 멈춰요. 다시 켜면 같은 영역에서 번역을 시작해요. 전에 본 내용은 기존 번역문을 다시 쓸 수 있어요.

<br clear="right" />

<a id="keep-the-original-in-view"></a>
#### 번역 표시 방식

<a href="https://swiftycrow.pangmo5.dev/ko/#demo-compare"><img align="right" src="../../DemoLab/Edits/media/ko/compare.jpg" width="160" alt="" /></a>

- **표시 위치 선택** 원문 위에 번역문을 표시하거나 별도 창에서 읽을 수 있어요.
- **게임 대사를 별도 창에서 읽기** 게임 화면을 가리지 않고 옆에 띄운 창에서 새 대사를 바로 읽을 수 있어요. 영상에서는 설정 → 단축키에서 직접 지정한 ⌃⌥M으로 표시 방식을 바꿨어요.

<br clear="right" />

<a id="read-images-and-documents"></a>
### 이미지와 문서 읽기

<a href="https://swiftycrow.pangmo5.dev/ko/#demo-layout"><img align="right" src="../../DemoLab/Edits/media/ko/layout.jpg" width="160" alt="" /></a>

- **읽는 순서** 세로로 쓴 일본어와 중국어, 여러 단으로 나뉜 글을 읽는 순서대로 인식해요.
- **문서 구조** 제목과 본문, 사진 설명, 별도 상자 안의 글을 구분해요.
- **원문 복사** 잡지에서 마음에 드는 구절을 복사해 메모에 붙여 넣으세요. 세로로 쓴 일본어도 오른쪽 열부터 읽는 순서대로 옮겨져요.

<br clear="right" />

<a id="languages-and-translation"></a>
### 언어와 번역

- **언어 선택** macOS에서 지원하는 언어 중 원문 언어와 번역 언어를 고르고 필요한 모델을 다운로드하세요. 원문 언어를 **자동 감지**로 설정하면 여러 언어가 섞인 화면에서도 줄마다 언어를 구분해요.
- **번역 방식 선택** 속도가 중요하면 **빠르게**를 선택하세요. macOS 26.4 이상에서 Apple Intelligence를 사용할 수 있는 Mac이라면 **자연스럽게**도 선택할 수 있어요.

<a id="interface-and-settings"></a>
### 화면과 설정

- **메뉴 막대** 캡처 번역과 실시간 번역을 시작할 수 있어요. 자주 쓰는 기능은 설정에서 단축키를 지정하세요.
- **자동 실행과 업데이트** 로그인할 때 앱을 실행할지, 얼마나 자주 업데이트를 확인할지 정할 수 있어요.
- **설정 파일** 앱에서 바꾼 설정은 TOML 파일에 저장돼요. 파일을 직접 편집해도 앱에 반영돼요.

<a id="install"></a>
## 설치

**macOS 26 이상**이 필요해요.

**Homebrew로 설치하기** (권장)

```sh
brew install --cask PangMo5/tap/swiftycrow
```

**직접 다운로드** [릴리스 페이지](https://github.com/PangMo5/SwiftyCrow/releases/latest)에서 최신 `.dmg` 파일을 내려받아 여세요. SwiftyCrow를 응용 프로그램 폴더로 드래그하면 설치돼요. 같은 페이지에서 해당 버전의 소스 코드도 받을 수 있어요.

처음 실행하면 ‘빠른 시작’에서 화면 기록 권한 설정부터 언어 다운로드, 첫 캡처까지 안내해요. 시스템 설정을 열기 전에 진행 단계와 선택한 언어를 저장해 두기 때문에 앱이 다시 열려도 이어서 설정할 수 있어요. 화면 기록 권한은 설정 → 일반 → 권한에서 확인하세요.

<a id="usage"></a>
## 사용 방법

1. 설정(`⌘,`) → 언어에서 **원문 언어**와 **번역 언어**를 선택하세요.
2. 메뉴 막대에서 **캡처 번역**을 선택하거나 단축키를 누르세요. 번역할 영역을 드래그하거나 **Space**를 누른 뒤 창을 클릭하세요. 캡처 창을 옮기려면 제목 막대를 드래그하세요. 단축키로 확대(`⌘+`)하거나 축소(`⌘−`)할 수 있어요. 창에 맞추려면 배율을 클릭하거나 `⌘0`을 누르세요. 저장(`⌘S`), 이미지 복사(`⌘C`), 원문 복사(`⌘O`), 번역문 복사(`⌘T`), 닫기(`Esc`)도 단축키로 할 수 있어요. 이미지를 저장하거나 복사하면 캡처한 영역 전체가 원래 해상도로 담겨요.
3. **실시간 번역**을 누르고 영역이나 창을 선택하세요. 같은 버튼을 다시 누르면 다른 영역을 선택할 수 있어요. **실시간** 버튼으로 번역을 잠시 멈추거나 다시 시작하세요. 번역문 전체를 복사하려면 `⌘C`를 누르세요. 종료하려면 닫기 버튼(×)을 누르세요.
4. 영역을 선택하면 **실시간 번역** 옆의 **번역 표시** 스위치를 쓸 수 있어요. 끄면 캡처와 번역이 멈추고, 다시 켜면 같은 영역에서 번역을 계속해요.

처음 설치하면 ⇧⌘1로 캡처 번역을 시작하고 ⇧⌘2로 실시간 번역 영역을 선택할 수 있어요. 두 단축키는 ‘빠른 시작’에서 바꿀 수 있어요. 저장과 복사를 포함한 모든 단축키는 설정 → 단축키에서 변경하세요.

<a id="troubleshooting"></a>
## 문제 해결

<a id="unable-to-translate-or-a-missing-model-hint"></a>
### 번역 오류 또는 모델 미설치 안내

**번역할 수 없어요**라는 안내가 나오면 상세 내용을 확인하세요. **빠르게**를 선택했다면 필요한 언어를 모두 다운로드했는지, **자연스럽게**를 선택했다면 Apple Intelligence를 사용할 준비가 됐는지 확인해 주세요.

**‘빠르게’에 필요한 언어 다운로드**

1. **시스템 설정** → **일반** → **언어 및 지역**을 열어 주세요.
2. 아래로 스크롤해서 **번역 언어**를 선택하세요.
3. 원문 언어와 번역 언어 옆의 **다운로드**를 각각 누르세요. **자동 감지**를 쓴다면 화면에 나올 수 있는 원문 언어를 모두 다운로드하세요.
4. SwiftyCrow를 다시 열고 번역해 보세요.

오류 안내는 캡처 창이나 메뉴 막대에서 확인하세요. 실시간 번역 중에는 경고 아이콘을 클릭하세요. **언어 및 지역 설정 열기**를 누르면 Mac에서 번역할 언어를 다운로드하거나 필요 없는 언어를 삭제할 수 있어요. **설정 열기**를 누르면 SwiftyCrow에서 번역 방식을 바꿀 수 있어요.

자세한 내용은 [docs/LANGUAGE_MODELS.md](LANGUAGE_MODELS.md)를 참고해 주세요.

<a id="configuration"></a>
## 설정

설정은 `~/.config/SwiftyCrow/config.toml`에 저장돼요. 앱의 설정 항목에 따라 `[languages]`, `[overlay]`, `[shortcuts]`, `[translation]`, `[updates]` 테이블로 나뉘어요. 앱에서 설정을 바꾸거나 파일을 직접 편집하면 양쪽에 모두 반영돼요.

모든 설정 항목과 기본값, 단축키 표기법은 [설정 안내](CONFIGURATION.md)에서 확인하세요.

<a id="development"></a>
## 개발

<a id="requirements"></a>
### 필수 환경

- Swift 6.4.2와 macOS 27.2 SDK가 포함된 Xcode 27.2
- [mise](https://mise.jdx.dev) (`.mise.toml`로 SwiftFormat과 빌드 작업 관리)
- 버전 관리를 위한 [Jujutsu](https://docs.jj-vcs.dev) (`jj`)

<a id="building-from-source"></a>
### 소스로 빌드하기

```sh
export SWIFTYCROW_DEVELOPMENT_IDENTITY="Apple Development: YOUR_NAME (CERTIFICATE_ID)"
mise install               # installs the pinned SwiftFormat version
mise run generate          # resolves SPM dependencies
mise run build             # builds and signs the Debug app
mise run test              # runs the app tests through SwiftPM
open Package.swift         # opens the package in Xcode
```

`.xcode-version`에 지정된 Xcode 27.2를 사용해요. mise는 시스템 전체의 Xcode 설정을 바꾸지 않고 이 프로젝트에만 `DEVELOPER_DIR`를 설정해요. 셸에서 mise가 자동으로 실행되지 않으면 `mise exec -- swift ...` 형식으로 명령을 실행하세요. 선택한 Xcode의 SDK로 빌드하며 최소 지원 버전은 macOS 26.0이에요.

`mise run format`을 실행하면 Airbnb 스타일로 코드를 정리하고, `mise run format:check`를 실행하면 서식을 검사해요. 원본 설정의 버전은 `.swiftformat`에 기록돼 있어요.

<a id="version-control"></a>
### 버전 관리

Git과 같은 작업 디렉터리에서 `jj`를 사용해요. 기존 Git 이력과 GitHub 원격 저장소 설정은 그대로 유지돼요. 저장소를 새로 복제했다면 `jj git init --colocate`을 한 번 실행한 뒤 `jj bookmark track main@origin`를 실행하세요. `jj status`와 `jj diff`로 변경 내용을 확인하고, `jj new -m "description"`로 새 작업을 시작해요. 작업용 북마크 이름 앞에는 `pangmo5/`를 붙이세요. 원격 변경 사항은 `jj git fetch`로 가져와요.

Debug 빌드에는 Apple Development 인증서를 사용해요. `SWIFTYCROW_DEVELOPMENT_IDENTITY`에 개발 인증서의 이름이나 지문을 지정하세요. Debug용 번들 ID를 따로 두고 같은 인증서로 서명하면 다시 빌드한 뒤에도 화면 기록 권한을 유지할 수 있어요. 설정은 셸 프로필이나 로컬 `.mise.local.toml` 파일에 저장하세요.

```toml
[env]
SWIFTYCROW_DEVELOPMENT_IDENTITY = "Apple Development: YOUR_NAME (CERTIFICATE_ID)"
# Optional when several distribution certificates are installed:
# SWIFTYCROW_DISTRIBUTION_IDENTITY = "Developer ID Application: YOUR_NAME (TEAM_ID)"
```

`App/Info.plist`의 공개 키로 공식 업데이트를 검증해요. 포크한 앱에는 별도의 업데이트 피드가 필요해요. 앱을 패키징할 때 `SWIFTYCROW_SPARKLE_PUBLIC_ED_KEY`에 해당 피드의 공개 키를 지정하세요. 서명용 개인 키는 저장소 밖에서 관리하세요.

앱과 웹사이트는 모두 `VERSION`에서 버전 번호를 읽어요. `mise run build release`를 실행하면 arm64와 x86_64를 지원하고 Developer ID로 서명한 유니버설 앱이 만들어져요. Debug 빌드는 `DerivedData/Build/Products/Debug`에, Release 빌드는 `DerivedData/Build/Products/Release`에 저장돼요.

<a id="localization-and-site-previews"></a>
### 현지화와 웹 미리보기

용어와 문체는 [docs/LOCALIZATION.md](../LOCALIZATION.md)를 참고하세요. 앱, 문서, 웹사이트 모두 같은 5개 언어를 지원해요. 앱을 빌드할 때마다 생성된 파일이 번역 카탈로그와 일치하는지 검사해요.

```sh
swift run --package-path Tools swiftycrow-tools check
swift run --package-path Tools swiftycrow-tools docs
swift run --package-path Tools swiftycrow-tools site --output DerivedData/Site
swift run --package-path Tools swiftycrow-tools serve --output DerivedData/Site --port 8085
```

<a id="tech-stack"></a>
### 기술 구성

- **Swift Package Manager**로 앱 모듈, 의존성, 테스트를 관리해요. Xcode 프로젝트 없이 Apple의 도구로 앱을 패키징하고 서명해요.
- 앱과 캡처 상태는 **TCA** (`swift-composable-architecture`)로 관리하고, 의존성은 `@DependencyClient`로 연결해요.
- **swift-sharing**의 `fileStorage`로 설정을 저장하고 **swift-toml**로 TOML 파일을 읽고 써요.
- **Magnet**으로 전역 단축키를 등록해요. 키 조합은 앱에서 직접 만든 입력란에서 설정할 수 있어요.
- 앱 내 업데이트에는 **Sparkle**을 사용해요.
- 글자 인식에는 **Apple Vision**, 번역에는 **Apple Translation**, 화면 캡처에는 **ScreenCaptureKit**을 사용해요.
- `.swiftformat`의 [Airbnb SwiftFormat](https://github.com/airbnb/swift) 설정으로 소스 코드 서식을 맞춰요.

<a id="support-development"></a>
## 개발 후원

SwiftyCrow가 도움이 됐다면 커피 한 잔으로 개발을 후원할 수 있어요.

<a href="https://buymeacoffee.com/pangmo5"><img src="https://pangmo5.dev/buy-me-a-coffee.png" alt="Buy Me a Coffee" width="144"></a>

<a id="license"></a>
## 라이선스

[GNU Affero General Public License v3.0 only](../../LICENSE) (`AGPL-3.0-only`). Copyright (C) 2021-2026 PangMo5.

수정한 버전을 배포하면 해당 소스 코드를 같은 라이선스로 제공해야 해요. 제13조에 따라 네트워크를 통해 사용되는 수정 버전은 원격 사용자에게도 해당 소스 코드를 제공해야 해요.

이 README와 `docs/LANGUAGE_MODELS.md`에는 MPL-2.0으로 기여된 이전 문서 내용이 포함되어 있어요. 각 파일에 표시된 대로 [MPL-2.0](https://www.mozilla.org/MPL/2.0/) 또는 AGPL-3.0-only 중 하나를 선택해 이용할 수 있어요. 프로젝트는 2021년에 MIT 라이선스로 시작했고, 2026년에 MPL-2.0을 거쳐 AGPL-3.0-only로 변경됐어요.

사용한 패키지별 라이선스와 정확한 소스 버전은 [THIRD_PARTY_NOTICES.md](../../THIRD_PARTY_NOTICES.md)에 기록돼 있어요. 이 문서와 라이선스는 배포하는 앱에도 포함돼요.
