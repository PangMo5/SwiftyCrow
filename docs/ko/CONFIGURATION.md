<!-- LANGUAGE-LINKS:START -->
[English](../CONFIGURATION.md) · [한국어](CONFIGURATION.md) · [日本語](../ja/CONFIGURATION.md) · [简体中文](../zh-Hans/CONFIGURATION.md) · [繁體中文](../zh-Hant/CONFIGURATION.md)
<!-- LANGUAGE-LINKS:END -->

<a id="configuration"></a>
# 설정

이 문서는 `main` 브랜치를 기준으로 작성했어요. 설치한 버전의 설정을 확인하려면 [릴리스 태그 목록](https://github.com/PangMo5/SwiftyCrow/tags)에서 해당 버전을 선택한 뒤 이 파일을 여세요.

기본 설정 파일은 다음 위치에 있어요.

```
~/.config/SwiftyCrow/config.toml
```

`$XDG_CONFIG_HOME` 환경 변수를 설정했다면 파일 위치는 `$XDG_CONFIG_HOME/SwiftyCrow/config.toml`예요. 처음 실행할 때 설정 파일을 만들고 앱에서 설정을 바꿀 때마다 저장해요. 앱을 실행한 상태에서 파일을 직접 편집해도 변경 내용이 반영돼요.

설정 파일은 앱의 설정 화면에 맞춰 항목별로 나뉘어요.

- **`[capture]`** 영역 캡처 시점
- **`[languages]`** 원문 언어와 번역 언어
- **`[overlay]`** 실시간 번역 표시 방식
- **`[shortcuts]`** 전역 단축키와 캡처 창 단축키
- **`[translation]`** 번역 방식과 글자 인식
- **`[updates]`** 업데이트 자동 확인

마지막으로 선택한 번역 영역은 설정 파일과 별도로 저장해요.

- 영역의 위치와 크기는 `~/Library/Application Support/SwiftyCrow/overlay-frame.json`에서 확인할 수 있어요.

<a id="shortcut-syntax"></a>
## 단축키 표기법

단축키는 skhd 형식으로 적어요. 보조 키를 `+`로 연결한 뒤 ` - ` 다음에 사용할 키를 적으세요. 보조 키가 없으면 키 이름만 적으면 돼요.

```
cmd + shift - c
ctrl + alt - space
cmd + ctrl + shift + alt - z
```

보조 키로는 `cmd`, `ctrl`, `alt`(Option), `shift`를 쓸 수 있어요. 그 뒤에는 영문자, 숫자, `tab`, `return`, `space`, 방향키(`left`, `right`, `up`, `down`), 문장 부호 등을 적으세요. 단축키를 해제하려면 빈 문자열을 입력하세요.

실시간 번역 중에는 화면이 바뀔 때 더 자주 캡처하고, 그대로일 때는 캡처 간격을 늘려요. 내용이 같으면 기존 인식 결과를 다시 쓰고, 스크롤을 멈추면 바로 화면을 확인해요. 예전 `[capture].interval` 설정은 더 이상 사용하지 않으며 다음에 파일을 저장할 때 삭제돼요.

<a id="capture"></a>
## `[capture]`

|키|유형|기본값|설명|
| --- | --- | --- | --- |
|`freezeBeforeSelection`|bool|`false`|기본적으로 드래그를 마칠 때 선택한 영역을 캡처해요. 설정 → 일반에서 **영역 선택 중 화면 고정**을 켜면 영역을 선택하기 전에 모든 디스플레이를 캡처해요. 메뉴나 팝오버가 닫혀도 선택할 수 있어요. 창 선택과 실시간 번역은 계속 현재 화면을 사용해요.|

<a id="languages"></a>
## `[languages]`

원문 언어와 번역 언어를 각각 별도 테이블에 지정해요. `code`에는 BCP 47 언어 태그를 입력하세요. 원문 언어는 자동으로 감지할 수도 있어요. 두 언어 모두 Mac에서 번역을 지원해야 하고, 원문 언어는 글자 인식도 지원해야 해요. 선택한 번역 방식에 필요한 언어 모델을 다운로드하세요.

```toml
[languages.source]
code = "auto"

[languages.target]
code = "ko-KR"
```

|키|유형|기본값|설명|
| --- | --- | --- | --- |
|`source.code`|string|`"auto"`|**원문 언어**를 설정해요. 기본값인 `"auto"`로 두면 줄마다 언어를 감지해요. 원문 언어를 고정하려면 `"en-US"`처럼 언어 코드를 입력하세요.|
|`target.code`|string|시스템 언어|**번역 언어**를 설정해요. 기본값은 Mac에서 가장 우선순위가 높은 언어예요.|

<a id="overlay"></a>
## `[overlay]`

메뉴 막대에서 **실시간 번역**을 선택하거나 `liveOverlay` 단축키를 누른 뒤 영역이나 창을 선택하세요. 같은 버튼을 다시 누르면 다른 영역을 고를 수 있어요. 번역문 위를 클릭하면 원래 앱을 조작할 수 있어요. 제어 버튼이나 크기를 조절하는 가장자리, 열려 있는 안내 창을 누르면 SwiftyCrow가 반응해요. **실시간** 버튼을 누르면 번역을 일시 정지하거나 다시 시작해요. 종료하려면 닫기 버튼(×)을 누르세요.

영역을 선택한 뒤에는 `toggleLiveOverlay` 단축키나 **번역 표시** 스위치로 번역문을 숨기거나 다시 표시할 수 있어요. 숨기면 캡처와 번역이 멈추고, 다시 켜면 같은 영역에서 이어서 번역해요. 영역을 선택하기 전에는 스위치와 단축키를 쓸 수 없어요.

|키|유형|기본값|설명|
| --- | --- | --- | --- |
|`hideOnHover`|bool|`false`|번역문 위에 마우스 포인터를 올리면 원문을 읽을 수 있도록 번역문을 잠시 숨겨요.|
|`liveMode`|string|`"inPlace"`|`inPlace`로 설정하면 원문 위에 번역문을 표시해요. `window`로 설정하면 선택한 영역에 얇은 테두리만 남기고 별도 창에 번역문을 표시해요.|

<a id="shortcuts"></a>
## `[shortcuts]`

단축키는 위의 skhd 형식으로 입력하세요. 설정 항목을 생략하면 캡처 번역에는 ⇧⌘1, 실시간 번역 영역 선택에는 ⇧⌘2가 적용돼요. 직접 지정한 단축키는 그대로 유지돼요. 빈 문자열을 입력하면 기본 단축키도 해제할 수 있어요.

**전역 단축키**는 다른 앱을 사용 중일 때도 동작해요.

|키|동작|
| --- | --- |
|`selectRegion`|드래그해서 영역을 캡처해요. 창 전체를 캡처하려면 Space를 누른 뒤 창을 클릭하세요.|
|`liveOverlay`|실시간으로 번역할 영역이나 창을 선택해요. 다시 누르면 다른 곳을 선택할 수 있어요.|
|`toggleLiveOverlay`|**마지막으로 선택한 영역**의 번역을 숨기거나 다시 시작해요. 숨기면 캡처와 번역이 멈춰요.|
|`toggleLive`|화면에 번역문을 남겨 둔 채 실시간 번역을 잠시 멈추거나 다시 시작해요.|
|`toggleLiveMode`|‘원문 위에 표시’와 ‘별도 창’ 사이에서 전환해요.|

**캡처 창 단축키**는 캡처 창이 활성화되어 있을 때만 쓸 수 있어요. 기본 단축키는 아래 표에서 확인하세요.

|키|동작|기본값|
| --- | --- | --- |
|`regionSave`|이미지 저장|`cmd - s`|
|`regionCopyImage`|이미지 복사|`cmd - c`|
|`regionCopyOriginal`|원문 복사|`cmd - o`|
|`regionCopyTranslation`|번역문 복사|`cmd - t`|

```toml
[shortcuts]
selectRegion = "cmd + shift - c"
liveOverlay = "cmd + shift - o"
toggleLiveOverlay = "cmd + shift - k"
toggleLive = "cmd + shift - l"
toggleLiveMode = "cmd + shift - m"
```

> **2.6.0부터** `toggleOverlay` 키의 이름이 `liveOverlay`로 바뀌었어요. 기존 `toggleOverlay` 값은 적용되지 않으니 `liveOverlay`에 단축키를 다시 지정하세요.

<a id="translation"></a>
## `[translation]`

|키|유형|기본값|설명|
| --- | --- | --- | --- |
|`strategy`|string|`"lowLatency"`|`lowLatency`는 ‘빠르게’, `highFidelity`는 ‘자연스럽게’에 해당해요. ‘자연스럽게’는 macOS 26.4 이상에서 Apple Intelligence가 준비돼 있어야 쓸 수 있어요. 선택한 모델을 사용할 수 없어도 다른 방식으로 자동 전환하지 않아요.|
|`keepOCRReady`|bool|`false`|오랜만에 번역할 때 대기 시간을 줄이도록 앱에 내장된 예시 문구를 읽어요. 약 10분마다 한 번씩, 화면이 다시 켜질 때도 실행해요. 최근에 글자를 인식했거나 화면이 꺼져 있을 때는 건너뛰어요. 저전력 모드이거나 발열이 심할 때, 메모리가 부족할 때도 실행하지 않아요. 화면을 캡처하지 않으며 전력 소모가 늘 수 있어요.|

<a id="updates"></a>
## `[updates]`

|키|유형|기본값|설명|
| --- | --- | --- | --- |
|`automaticChecks`|bool|`true`|백그라운드에서 새 버전을 주기적으로 확인해요.|
|`checkInterval`|string|`"daily"`|업데이트 확인 주기를 `hourly`, `daily`, `weekly` 중에서 선택하세요.|
