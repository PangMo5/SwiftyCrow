// SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
// SPDX-License-Identifier: AGPL-3.0-only

import Foundation

/// The English demo needs a Korean departure board. Keep both source
/// editions on the same drawing and the same interactive map.
guard CommandLine.arguments.count == 2 else {
  fatalError("Usage: swift HarborSource.swift OUTPUT")
}

let directory = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
var page = try String(contentsOf: directory.appendingPathComponent("harbor.html"), encoding: .utf8)
let labels = [
  ("<html lang=\"en\">", "<html lang=\"ko\">"),
  ("The ferry now leaves from the west pier.", "이제 배는 서쪽 부두에서 출발합니다."),
  ("The ferry leaves from the east pier.", "배는 동쪽 부두에서 출발합니다."),
  ("West pier", "서쪽 부두"),
  ("East pier", "동쪽 부두"),
  ("Back to schedule", "시간표로 돌아가기"),
  ("Pier change", "부두 변경"),
  ("Last ferry", "마지막 배"),
  ("4 minutes on foot.", "걸어서 4분 거리입니다."),
  ("6 minutes on foot.", "걸어서 6분 거리입니다."),
  (">West<", ">서쪽<"),
  (">East<", ">동쪽<"),
  (">You<", ">현 위치<"),
  ("Lighthouse Island", "등대섬"),
  ("Updated just now", "방금 변경"),
  ("Check for updates", "운항 정보"),
  ("WALKING DIRECTIONS", "도보 경로"),
  ("NORTH HARBOR LINE", "북항 여객선"),
  ("</style>", ":lang(ko) h1{word-break:keep-all;letter-spacing:-1.9px;font-size:39px}</style>"),
]
for (original, replacement) in labels {
  precondition(page.contains(original), "Missing harbor source label: \(original)")
  page = page.replacing(original, with: replacement)
}

let destination = URL(fileURLWithPath: CommandLine.arguments[1])
try Data(page.utf8).write(to: destination, options: .withoutOverwriting)
