# Changelog

## [1.4.0](https://github.com/ajbeck/quorra/compare/v1.3.0...v1.4.0) (2026-12-23)


### Features

* **menubar:** open a row's options with a click instead of on hover ([#119](https://github.com/ajbeck/quorra/issues/119)) ([f55cc0a](https://github.com/ajbeck/quorra/commit/f55cc0abaa1e492fb55967629a1df78a62dac097))
* open the disk image on a styled install window ([#118](https://github.com/ajbeck/quorra/issues/118)) ([84faef8](https://github.com/ajbeck/quorra/commit/84faef8fd1878f016207a4d995562d398130898a))

## [1.3.0](https://github.com/ajbeck/quorra/compare/v1.2.0...v1.3.0) (2026-12-22)


### Features

* **menubar:** add, edit and delete from the menu bar ([#112](https://github.com/ajbeck/quorra/issues/112)) ([d13e207](https://github.com/ajbeck/quorra/commit/d13e2073adca7bb280791b756c648af35a13e4d6))
* **menubar:** operate Quorra from an AppKit menu with switches ([#110](https://github.com/ajbeck/quorra/issues/110)) ([925d210](https://github.com/ajbeck/quorra/commit/925d210a8e1c8456ba6eff98c99086e1544625a5))


### Bug Fixes

* **vpn:** update the OpenVPN core to 3.11.8 ([#114](https://github.com/ajbeck/quorra/issues/114)) ([966cbf7](https://github.com/ajbeck/quorra/commit/966cbf735c7232c953be3f6860088559de9e141f))

## [1.2.0](https://github.com/ajbeck/quorra/compare/v1.1.0...v1.2.0) (2026-10-12)


### Features

* **cli:** install the quorra command with one click ([#94](https://github.com/ajbeck/quorra/issues/94)) ([388748e](https://github.com/ajbeck/quorra/commit/388748e82c44d5d0f34cc53a0cd9bf26a0258e34))
* **databases:** manage and run database connections from the window and menu bar ([#103](https://github.com/ajbeck/quorra/issues/103)) ([967bccc](https://github.com/ajbeck/quorra/commit/967bccc95cf3aa3cdc0522e1ce4da188959c3985))
* **databases:** port Duck Blind's database proxy core ([#100](https://github.com/ajbeck/quorra/issues/100)) ([52c09b3](https://github.com/ajbeck/quorra/commit/52c09b32422fc69e1c17e71b2a1864be84ad693d))
* **databases:** run database connections and log their events ([#102](https://github.com/ajbeck/quorra/issues/102)) ([5cf650d](https://github.com/ajbeck/quorra/commit/5cf650d044fc8ee3257e668b3b36c7dd8100b417))
* **databases:** save database connections and credentials ([#101](https://github.com/ajbeck/quorra/issues/101)) ([e0975a0](https://github.com/ajbeck/quorra/commit/e0975a0dff27fa5de822e4aa2d67cfc6ef2780fe))
* **identity-center:** sign in through the browser with PKCE ([#99](https://github.com/ajbeck/quorra/issues/99)) ([bc6f055](https://github.com/ajbeck/quorra/commit/bc6f055ffcaaef8615f93e2f90aaa1a728910dd0))
* **imds:** switch the served profile of any running endpoint ([#96](https://github.com/ajbeck/quorra/issues/96)) ([c2cd135](https://github.com/ajbeck/quorra/commit/c2cd13543e70725b5e0d90a3fc3983635419f66b))
* **menubar:** list every endpoint and session with its own submenu ([#98](https://github.com/ajbeck/quorra/issues/98)) ([65a7e89](https://github.com/ajbeck/quorra/commit/65a7e894f119c1b832b8d02e56bcdc47649c2040))
* read ~/.aws without a setup screen ([#93](https://github.com/ajbeck/quorra/issues/93)) ([7d2b5d5](https://github.com/ajbeck/quorra/commit/7d2b5d5ff7c0dbbacae486446de869500b7c80d6))
* run Quorra outside App Sandbox ([#89](https://github.com/ajbeck/quorra/issues/89)) ([7afc79c](https://github.com/ajbeck/quorra/commit/7afc79c4a8e47adc7966b313a6143e0ca80f9477))
* **ui:** group the sidebar under AWS and drop the All source ([#97](https://github.com/ajbeck/quorra/issues/97)) ([0110799](https://github.com/ajbeck/quorra/commit/0110799982ce27eb5906b0dd5823cf1db56f6039))
* **vpn:** add the packet tunnel provider for AWS Client VPN ([#105](https://github.com/ajbeck/quorra/issues/105)) ([04f5ed1](https://github.com/ajbeck/quorra/commit/04f5ed1e0b57b98ee2da0597ea4d3eaaf67bb9e4))
* **vpn:** bundle the OpenVPN 3.11.7 core with its build tooling ([#104](https://github.com/ajbeck/quorra/issues/104)) ([b32786b](https://github.com/ajbeck/quorra/commit/b32786b143957e2ded3f92c0504e4af04c2e5a08))
* **vpn:** connect Client VPN profiles from the app ([#106](https://github.com/ajbeck/quorra/issues/106)) ([f1ca321](https://github.com/ajbeck/quorra/commit/f1ca32131e43eafe2ba9e8487c3540ab0472a5c5))
* **vpn:** save Client VPN profiles and connect them for databases ([#107](https://github.com/ajbeck/quorra/issues/107)) ([0fbf277](https://github.com/ajbeck/quorra/commit/0fbf2771633bfa1264ad2b035062d29d79896b7b))

## [1.1.0](https://github.com/ajbeck/quorra/compare/v1.0.0...v1.1.0) (2026-09-16)


### Features

* **credentials:** show the exact Copy env snippet and support zsh, fish, and PowerShell ([#83](https://github.com/ajbeck/quorra/issues/83)) ([2933620](https://github.com/ajbeck/quorra/commit/29336209430877cbb26deacbad2755cc0096eebf))


### Bug Fixes

* **app:** keep the menu bar item when ⌘Q closes a window ([#78](https://github.com/ajbeck/quorra/issues/78)) ([6357f63](https://github.com/ajbeck/quorra/commit/6357f630871ecb6531743fae372e9321d6e476c0))
* **credentials:** draw the profile detail once when the selection changes ([#81](https://github.com/ajbeck/quorra/issues/81)) ([d40ef7d](https://github.com/ajbeck/quorra/commit/d40ef7dfb5038b483cf6a0a2d3a7e8e007da4672))
* **credentials:** keep the shell picker the same width in every card state ([#82](https://github.com/ajbeck/quorra/issues/82)) ([657e77b](https://github.com/ajbeck/quorra/commit/657e77bda5d2072078c529d474ce468ae0c9222c))
* **menubar:** keep the same icon while a session needs sign-in ([#79](https://github.com/ajbeck/quorra/issues/79)) ([e643db2](https://github.com/ajbeck/quorra/commit/e643db29b27d52480c6b0bd3f043e45e709f4c38))

## [1.0.0](https://github.com/ajbeck/quorra/compare/v0.6.1...v1.0.0) (2026-09-16)


### ⚠ BREAKING CHANGES

* existing metadata stores drop the folder entities through SwiftData's inferred lightweight migration; folder assignments are not preserved.

### Features

* **cli:** list profiles from the identity store over IPC ([#74](https://github.com/ajbeck/quorra/issues/74)) ([96c675d](https://github.com/ajbeck/quorra/commit/96c675de893f49ec2d7c972faea33d2793427ff5))
* **identity:** add session and profile definitions to the store ([#67](https://github.com/ajbeck/quorra/issues/67)) ([b6fe114](https://github.com/ajbeck/quorra/commit/b6fe114416011cbca0140302125d0e2d070293e2))
* **identity:** edit sessions and profiles in the store ([#70](https://github.com/ajbeck/quorra/issues/70)) ([f656f2f](https://github.com/ajbeck/quorra/commit/f656f2fee3711bb5029e512da9611ec252c6fc2f))
* **identity:** export sessions and profiles to the AWS config file ([#73](https://github.com/ajbeck/quorra/issues/73)) ([3d4fa4f](https://github.com/ajbeck/quorra/commit/3d4fa4f6a23a7bca7f753a5d7fd2b69a92bfd236))
* **identity:** import SSO sessions and profiles from the AWS folder once ([#68](https://github.com/ajbeck/quorra/issues/68)) ([41cf06b](https://github.com/ajbeck/quorra/commit/41cf06bc668d8274aa28ede4cd981fbe12bae5f4))
* **identity:** resolve runtime profiles and sessions from the store ([#69](https://github.com/ajbeck/quorra/issues/69)) ([6126e39](https://github.com/ajbeck/quorra/commit/6126e392b140000d5b0d89947e58c17f7b18bc6c))
* **imds:** surface sign-in calls to action for the served session ([#72](https://github.com/ajbeck/quorra/issues/72)) ([af281c4](https://github.com/ajbeck/quorra/commit/af281c4acdc9d70e4b2947011f76546498f272be))
* remove metadata folders ([#64](https://github.com/ajbeck/quorra/issues/64)) ([802ca3b](https://github.com/ajbeck/quorra/commit/802ca3b692497ff0c87cfc28625a1dd796c83117))


### Bug Fixes

* **build:** ship the app bundle as Quorra.app ([#66](https://github.com/ajbeck/quorra/issues/66)) ([5337347](https://github.com/ajbeck/quorra/commit/5337347a555f3d4eac293ddb89e6be13d1a8a5b7))
* **identity:** mint role credentials in the session's Identity Center region ([#71](https://github.com/ajbeck/quorra/issues/71)) ([471a1cb](https://github.com/ajbeck/quorra/commit/471a1cbcc14b555c04d92d418cbee62514df71fc))
* **ui:** move the list selection with the arrow keys ([#75](https://github.com/ajbeck/quorra/issues/75)) ([21fecf1](https://github.com/ajbeck/quorra/commit/21fecf10f9efa8473d10e28745fcc883c3c7634e))

## [0.6.1](https://github.com/ajbeck/quorra/compare/v0.6.0...v0.6.1) (2026-09-14)


### Bug Fixes

* recover system integration state for 0.6.1 ([#61](https://github.com/ajbeck/quorra/issues/61)) ([5f70b6a](https://github.com/ajbeck/quorra/commit/5f70b6aad1b6d54c136a3281bf6d3a757464981b))

## [0.6.0](https://github.com/ajbeck/quorra/compare/v0.5.2...v0.6.0) (2026-09-13)


### Features

* **imds:** ship the default endpoint as a system extension ([#58](https://github.com/ajbeck/quorra/issues/58)) ([9b0beff](https://github.com/ajbeck/quorra/commit/9b0beffdedf33ad3404d4747c3d7f4e392846ad7))
* **imds:** support native default endpoint ([#55](https://github.com/ajbeck/quorra/issues/55)) ([35595d0](https://github.com/ajbeck/quorra/commit/35595d0b4bf182b2ae0da72d4683d13ff8056fc7))


### Bug Fixes

* **auth:** use the default browser for sign-in ([#56](https://github.com/ajbeck/quorra/issues/56)) ([62028a5](https://github.com/ajbeck/quorra/commit/62028a5fa49a97ec0280ddfa78ee5a96c22e5baa))
* **ci:** preserve required test check ([#59](https://github.com/ajbeck/quorra/issues/59)) ([c5bf55f](https://github.com/ajbeck/quorra/commit/c5bf55f9cea66eb4821a9912ec9abbe99c1fabb9))
* **menu-bar:** reopen the main window ([#57](https://github.com/ajbeck/quorra/issues/57)) ([5e479a6](https://github.com/ajbeck/quorra/commit/5e479a6caae5f5fc00c575304bc2c48822de3cf1))
* **release:** verify CLI architectures with Xcode 27 ([#52](https://github.com/ajbeck/quorra/issues/52)) ([7860ebb](https://github.com/ajbeck/quorra/commit/7860ebbbdb1e25b31309437d08dcef37f176ef0d))

## [0.5.2](https://github.com/ajbeck/quorra/compare/v0.5.1...v0.5.2) (2026-09-07)


### Bug Fixes

* **release:** parse exported CLI entitlements as XML ([#49](https://github.com/ajbeck/quorra/issues/49)) ([035b897](https://github.com/ajbeck/quorra/commit/035b897b9e3f887837c5454ea1f47aa0f2075710))


### Performance Improvements

* **ci:** share Xcode package caches ([#51](https://github.com/ajbeck/quorra/issues/51)) ([5c04e62](https://github.com/ajbeck/quorra/commit/5c04e6236e0d1e9c30c69a65aba871f28b80f7cc))

## [0.5.1](https://github.com/ajbeck/quorra/compare/v0.5.0...v0.5.1) (2026-09-07)


### Bug Fixes

* **release:** build signed assets with Xcode 27 ([#47](https://github.com/ajbeck/quorra/issues/47)) ([12982c1](https://github.com/ajbeck/quorra/commit/12982c1ec25a02bc76aff8c5df35530dab379844))

## [0.5.0](https://github.com/ajbeck/quorra/compare/v0.4.0...v0.5.0) (2026-09-07)


### Features

* add CLI and menu bar background operation ([#46](https://github.com/ajbeck/quorra/issues/46)) ([66ed707](https://github.com/ajbeck/quorra/commit/66ed7078b614a1a1a6528ba26ff268ee6870f665))
* add default IMDS endpoint ([#44](https://github.com/ajbeck/quorra/issues/44)) ([186c9db](https://github.com/ajbeck/quorra/commit/186c9dbd8216a8cfbb7229de4b215fa74de2d72b))

## [0.4.0](https://github.com/ajbeck/quorra/compare/v0.3.0...v0.4.0) (2026-09-05)


### Features

* link profiles and IMDS endpoints ([#43](https://github.com/ajbeck/quorra/issues/43)) ([76299f9](https://github.com/ajbeck/quorra/commit/76299f9e4ecb1ef02abaa45e08fc96acc22746ef))


### Performance Improvements

* improve app startup responsiveness ([#41](https://github.com/ajbeck/quorra/issues/41)) ([a1c08ac](https://github.com/ajbeck/quorra/commit/a1c08acd2b9941559ebcfae6a55e5a21624c077b))

## [0.3.0](https://github.com/ajbeck/quorra/compare/v0.2.2...v0.3.0) (2026-09-04)


### Features

* add in-app updates ([#37](https://github.com/ajbeck/quorra/issues/37)) ([5515494](https://github.com/ajbeck/quorra/commit/5515494efb21660934083bcb4c29c4f541abce24))

## [0.2.2](https://github.com/ajbeck/quorra/compare/v0.2.1...v0.2.2) (2026-09-04)


### Bug Fixes

* **imds:** improve endpoint performance and logging ([#35](https://github.com/ajbeck/quorra/issues/35)) ([f3339d0](https://github.com/ajbeck/quorra/commit/f3339d0dbe443a05e3dd8d76d1f81ee47c6d1441))

## [0.2.1](https://github.com/ajbeck/quorra/compare/v0.2.0...v0.2.1) (2026-09-01)


### Bug Fixes

* guard expired countdown ranges ([#30](https://github.com/ajbeck/quorra/issues/30)) ([1eae487](https://github.com/ajbeck/quorra/commit/1eae487c121a98ef3e9330475b8f3c98847e2e39))

## [0.2.0](https://github.com/ajbeck/quorra/compare/v0.1.2...v0.2.0) (2026-09-01)


### Features

* add GitHub release update checks ([#29](https://github.com/ajbeck/quorra/issues/29)) ([94b96d8](https://github.com/ajbeck/quorra/commit/94b96d8c79facb89af9ea73a47c69db6f8f0f1dc))


### Bug Fixes

* adapt refresh skew to credential lifetime ([#23](https://github.com/ajbeck/quorra/issues/23)) ([2bf1c1a](https://github.com/ajbeck/quorra/commit/2bf1c1add62aba52e5d2f2f0e7996b0eadae3080))
* display imds ports without grouping ([#27](https://github.com/ajbeck/quorra/issues/27)) ([776022a](https://github.com/ajbeck/quorra/commit/776022a48eb4a9eb02eb767e7bcca5666b8f21c3))
* initialize active sso session refresh ([#22](https://github.com/ajbeck/quorra/issues/22)) ([8f4aec7](https://github.com/ajbeck/quorra/commit/8f4aec79f4d6e28449ed581623e801a6b2e274a2))
* open sso sign-in in an app-owned browser ([#26](https://github.com/ajbeck/quorra/issues/26)) ([a01072b](https://github.com/ajbeck/quorra/commit/a01072bcb909a11ff1d7cce4e446564b25739904))
* serve live credentials from imds endpoints ([#25](https://github.com/ajbeck/quorra/issues/25)) ([cfdfd54](https://github.com/ajbeck/quorra/commit/cfdfd54e07869c44b002a738aabbfcb523e58cd6))

## [0.1.2](https://github.com/ajbeck/quorra/compare/v0.1.1...v0.1.2) (2026-08-29)


### Bug Fixes

* **release:** rely on stapler validation ([88765d1](https://github.com/ajbeck/quorra/commit/88765d185e3f13ab25efb25348fc3eaff4876fc6))

## [0.1.1](https://github.com/ajbeck/quorra/compare/v0.1.0...v0.1.1) (2026-08-29)


### Bug Fixes

* **ci:** recover release asset publishing ([6a2a005](https://github.com/ajbeck/quorra/commit/6a2a00522b6f964c22a6c7c5a49498a50149769e))
* **ci:** set repository context for recovery ([5d5785b](https://github.com/ajbeck/quorra/commit/5d5785bc6e5bdbb44ff417ce6151746ace44e489))
* **release:** build distribution archives ([2c0edc5](https://github.com/ajbeck/quorra/commit/2c0edc5a723b6d9703f3324736eea309a68214db))
* **release:** scope distribution signing ([560f951](https://github.com/ajbeck/quorra/commit/560f95124d101f4b9af239031e5f05cba20daba5))

## 0.1.0 (2026-08-29)


### Features

* add AppModel state machine and root view with placeholders ([1718905](https://github.com/ajbeck/quorra/commit/17189056cdfbfdf3cfad2435a01142a67eb34af8))
* add AWSConfigINI ([cceab50](https://github.com/ajbeck/quorra/commit/cceab50b5ef3814b50f893d1763c20ce1f2d96d6))
* add BookmarkStorage helper and test target ([ebd6939](https://github.com/ajbeck/quorra/commit/ebd6939114fcc5b20f46823e5a55d86a07872e52))
* add split view profile layout ([cf458ef](https://github.com/ajbeck/quorra/commit/cf458ef8dab73002f29e48e188e6c162a49cafba))
* **app:** empty-state copy + accessibility polish ([d00fcb0](https://github.com/ajbeck/quorra/commit/d00fcb0ddc1223c69b61cfb0f76356741d012854))
* **app:** MainView NavigationSplitView shell + stub sidebar/detail ([bc7324c](https://github.com/ajbeck/quorra/commit/bc7324caf02ce3205ff50feb24bec83778687492))
* **app:** mode preference on AppModel + setup card ([64b54eb](https://github.com/ajbeck/quorra/commit/64b54ebdb3f72d77736c863481b853168d551d83))
* **app:** persist ManagedMode via ModePreferenceStorage ([e6c0827](https://github.com/ajbeck/quorra/commit/e6c082705283feaac90bd3f2f394d71578922cc4))
* **app:** profile + session detail panes (read path) ([6d06461](https://github.com/ajbeck/quorra/commit/6d064618551032479f8e7de8a99e61c8d64e3d27))
* **app:** ProfilesModel + sidebar classification ladder ([3c7c9f9](https://github.com/ajbeck/quorra/commit/3c7c9f9793043cef40c950ecb5c56cb893e8e330))
* **app:** real sidebar grammar with SSO outline + flat sections ([25e8be7](https://github.com/ajbeck/quorra/commit/25e8be7bcf910be1f271e0b1f0381a4155a507ba))
* **app:** save round-trip with confirmation flows ([cd61681](https://github.com/ajbeck/quorra/commit/cd616815b686a27013534220ee06da561adf9cf5))
* **app:** Settings scene with General + About tabs ([0a7eeb1](https://github.com/ajbeck/quorra/commit/0a7eeb1d958a24e8df4fd60cc8870405162a4e1c))
* **app:** wire RootView into quorraApp and remove Xcode-template ContentView ([1e31d9c](https://github.com/ajbeck/quorra/commit/1e31d9ca08265eecdd664ddf1024311c298d994f))
* automate signed DMG releases ([693e991](https://github.com/ajbeck/quorra/commit/693e9918331869d1012e2d99d0dae282045af5bb))
* **AWSConfigINI:** add Profile sso fields + LocalizedError conformance ([8b4bb9b](https://github.com/ajbeck/quorra/commit/8b4bb9b6200e501f01be0447c95cb197005e5c8c))
* **bookmarks:** add FolderPicker AppKit bridge ([b9e33ac](https://github.com/ajbeck/quorra/commit/b9e33aca37468b9d0520fe8ed80e0ac05a9d74e6))
* **error:** differentiate ErrorView per AppError case with recovery actions ([71e15a0](https://github.com/ajbeck/quorra/commit/71e15a05829cf68fc5a9fe470080a3d6a1cfe61c))
* flesh out imds detail view ([c0782fd](https://github.com/ajbeck/quorra/commit/c0782fd29d6239e40c6720a8d4cfdbe2d6ded536))
* **iam-identity-center:** phase A — package skeleton + Keychain actor ([7d0e297](https://github.com/ajbeck/quorra/commit/7d0e297d505d6452898d336f33cbdbfc4934ab1b))
* **iam-identity-center:** phase B — OIDCClient + Wire types ([0d97444](https://github.com/ajbeck/quorra/commit/0d974447e50440a2d3ec1f89ef6a2e432bd74c96))
* **iam-identity-center:** phase C — IdentityCenterService.signIn ([af0e7b4](https://github.com/ajbeck/quorra/commit/af0e7b4bc2fd2ff93809e113fd0bb8e0e2dbb495))
* **iam-identity-center:** phase D — CredentialsModel + app integration ([7a6662d](https://github.com/ajbeck/quorra/commit/7a6662d8b03396d0db59cdfcde4e07de5baa078d))
* **iam-identity-center:** phase E — sign-in panel success state + browser hop ([916072b](https://github.com/ajbeck/quorra/commit/916072b6804b41561351f5e54eae47888436ffaa))
* **iam-identity-center:** route OIDC through AWS SDK for Swift, per-region ([bc56094](https://github.com/ajbeck/quorra/commit/bc560942865df8b53451c1ee855280ed447e38d5))
* **iam-identity-center:** scope A1 — sign-out, status, event stream ([4ff1757](https://github.com/ajbeck/quorra/commit/4ff175788a9cc335567db71a63425c1850671334))
* **iam-identity-center:** scope A2 — silent refresh + live token ([32294fc](https://github.com/ajbeck/quorra/commit/32294fc5f9d9749fa9e8bc4ede5c417e75bafd6c))
* **iam-identity-center:** scope B chunk 1 — role-cred data + Portal wire ([f20d200](https://github.com/ajbeck/quorra/commit/f20d200529a13bf2d1a6881268a72bed8ed1743f))
* **iam-identity-center:** scope B chunk 2 — liveCredentials + single-flight ([90bcf65](https://github.com/ajbeck/quorra/commit/90bcf651f5f7e4c1e38ed77608a4b6b950354ca4))
* **iam-identity-center:** scope B chunk 3 — T_mint proactive timer ([6064dcc](https://github.com/ajbeck/quorra/commit/6064dcc079b8afec32f1c659a1e3422fa985516c))
* **iam-identity-center:** scope B chunk 4 — ProfileAuthStatus + status verb ([5727cae](https://github.com/ajbeck/quorra/commit/5727cae150ac0d0523eb87620ba55e6bdda96040))
* **iam-identity-center:** scope B chunk 5 — sign-out cascade ([4548708](https://github.com/ajbeck/quorra/commit/45487086f7802f311d3a0f4d64d2ccf5bd1b8448))
* **iam-identity-center:** scope B chunk 6a — mint events + model wiring ([150512d](https://github.com/ajbeck/quorra/commit/150512dd36592e70152403e708220423c6dc12f4))
* **iam-identity-center:** scope B chunk 6b — credentials reveal + profile status icon ([5ff6763](https://github.com/ajbeck/quorra/commit/5ff6763f2bd40985e6b446e0160500af2ae680ac))
* **main:** wire MainView to show the bookmarked folder's contents ([c51417c](https://github.com/ajbeck/quorra/commit/c51417cc1389e8fba31e5b324a35661b3cc9c7a3))
* present sso sign-in with auth session ([fb8ce2d](https://github.com/ajbeck/quorra/commit/fb8ce2db903f6b52f52e9be064314848b014ad3c))
* preserve legacy inline sso fields ([e577de3](https://github.com/ajbeck/quorra/commit/e577de3777650f9f2074fa81e1595a175d41c160))
* redesign navigation and add PR validation ([2368a53](https://github.com/ajbeck/quorra/commit/2368a53f26848d0dc3c6ccece3e326678887e559))
* refine credential imds controls ([73f8df1](https://github.com/ajbeck/quorra/commit/73f8df121009893ab3e87d7d9653dc20eba67561))
* restyle profile detail cards ([2e6a90f](https://github.com/ajbeck/quorra/commit/2e6a90f936a3700696e9a87fdcb0d46cd1c61c4f))
* scaffold app phase/error enums and fix bundle ID ([39ea25a](https://github.com/ajbeck/quorra/commit/39ea25a5b8e5c716cc2ca3b6e053cbaef31a567d))
* serve local imds endpoint ([631eaa4](https://github.com/ajbeck/quorra/commit/631eaa4484c5265cf4f27c680422291db88cff8a))
* **setup:** flesh out SetupView with welcome content and folder picker ([2eb8435](https://github.com/ajbeck/quorra/commit/2eb843570dadafd6a1b6b63e5c16ba21207badda))
* **setup:** redesign SetupView to match Manifest design ([7187ef8](https://github.com/ajbeck/quorra/commit/7187ef82bc4e8ddabfeeceeccc066fac38071cea))
* **setup:** replace non-standard folder modal alert with inline warning panel ([e063ed3](https://github.com/ajbeck/quorra/commit/e063ed37dcd76eaed4a93b89d1366e73042c1121))
* **sidebar:** add profile-first sidebar tabs ([f513506](https://github.com/ajbeck/quorra/commit/f513506d90b312f9372909cf97e001a08999bb98))
* **theme:** add Theme palette matching Claude Design brief ([8e39616](https://github.com/ajbeck/quorra/commit/8e39616abfffcc1ff81a1d6794bf8f4e6836f645))


### Bug Fixes

* add expired credential sign-in CTA ([be3f9ee](https://github.com/ajbeck/quorra/commit/be3f9ee3dbabfe5da89939348621834c4e603e2a))
* **ci:** provide release workflow repository context ([eca9bb4](https://github.com/ajbeck/quorra/commit/eca9bb409a05356157d3534074021191ee80959b))
* **iam-identity-center:** re-register OIDC client on invalidClient during sign-in ([f7d1bfb](https://github.com/ajbeck/quorra/commit/f7d1bfba23b754a386ad05ae56f322fb170c138d))
* **previews:** seed loaded app state deterministically ([fafe20d](https://github.com/ajbeck/quorra/commit/fafe20db2c2bbe6b5c3b606b5fbf03c780bbc341))
* **setup:** replace deprecated Text + concatenation with markdown interpolation ([8ad8288](https://github.com/ajbeck/quorra/commit/8ad82889015aaa6b90293b6e85d89c43dda35196))
* **setup:** use real user home when detecting the default AWS folder ([0bf089c](https://github.com/ajbeck/quorra/commit/0bf089c58cee8eda721ce48b627392997f2eab48))
* sleep / wait testing ([6634ac5](https://github.com/ajbeck/quorra/commit/6634ac5e50c8a9f1a8a9e1b01f168936dcfe0da3))
* stabilize package test helpers ([a5849fb](https://github.com/ajbeck/quorra/commit/a5849fbd48edbfcbf641d7d66d53edb1f4849bad))
* tighten credential command row ([a9071d6](https://github.com/ajbeck/quorra/commit/a9071d674ddc40d0a2bcf33c2eef9d108dae9822))
* unify credential detail states ([0b393ac](https://github.com/ajbeck/quorra/commit/0b393ac29d6df001b69fb8c351034ef60c6d25f9))
* update file locking tests ([37a5700](https://github.com/ajbeck/quorra/commit/37a57000d56aae9417ee14639273299e99a87d54))


### Miscellaneous Chores

* prepare repository for public release ([9ec73ad](https://github.com/ajbeck/quorra/commit/9ec73add8999c8ed379c747c14976f23161a899d))

## Changelog

All notable changes to Quorra are documented in this file.
