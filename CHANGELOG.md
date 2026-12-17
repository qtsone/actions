# [1.14.0](https://github.com/qtsone/actions/compare/v1.13.1...v1.14.0) (2026-12-17)


### Bug Fixes

* **git/attribution:** reject vendor trailers without an address on main ([cd7f1f9](https://github.com/qtsone/actions/commit/cd7f1f9f2b2c00110b2c97b9255b27905848f1c6))


### Features

* **git/attribution:** reject every co-author line in agent commits and PR bodies ([e0a5397](https://github.com/qtsone/actions/commit/e0a539732551f0109162b776adb1417768c52968))

## [1.13.1](https://github.com/qtsone/actions/compare/v1.13.0...v1.13.1) (2026-11-04)


### Bug Fixes

* **squash-merge:** hold only agent-account commits to the trailer rule (QTS-2814) ([#47](https://github.com/qtsone/actions/issues/47)) ([d797b10](https://github.com/qtsone/actions/commit/d797b10f96bf56859cbe18f56f8c4346f0a7668e)), closes [#1003](https://github.com/qtsone/actions/issues/1003) [#46](https://github.com/qtsone/actions/issues/46)

# [1.13.0](https://github.com/qtsone/actions/compare/v1.12.2...v1.13.0) (2026-10-28)


### Features

* **squash-merge:** credit every agent that committed on the branch (QTS-2608) ([#46](https://github.com/qtsone/actions/issues/46)) ([df8713b](https://github.com/qtsone/actions/commit/df8713b3c4d7bc87ef8d6901e536c72c5844cb58))

## [1.12.2](https://github.com/qtsone/actions/compare/v1.12.1...v1.12.2) (2026-10-17)


### Bug Fixes

* **kustomize/update-image:** re-apply the image on a moved target branch and retry (QTS-1883) ([#45](https://github.com/qtsone/actions/issues/45)) ([ea8522a](https://github.com/qtsone/actions/commit/ea8522a6e17469e93587366eb0afdab742916e76)), closes [qtsone/agentic-os#547](https://github.com/qtsone/agentic-os/issues/547)

## [1.12.1](https://github.com/qtsone/actions/compare/v1.12.0...v1.12.1) (2026-10-14)


### Bug Fixes

* **kustomize/update-image:** retry the kustomize download (QTS-1545) ([#44](https://github.com/qtsone/actions/issues/44)) ([d6b2a79](https://github.com/qtsone/actions/commit/d6b2a7965fcc2a3eb5f6d06009e0848ecde55315))

# [1.12.0](https://github.com/qtsone/actions/compare/v1.11.1...v1.12.0) (2026-10-13)


### Features

* **git/attribution:** fail non-conventional PR titles in the check and the merge script (QTS-1515) ([#43](https://github.com/qtsone/actions/issues/43)) ([c1b1eaa](https://github.com/qtsone/actions/commit/c1b1eaae8314931d39aa715cec8a997ecc99f562))

## [1.11.1](https://github.com/qtsone/actions/compare/v1.11.0...v1.11.1) (2026-10-11)


### Bug Fixes

* **squash-merge:** refuse a trailer that is not a roster pair (QTS-1466) ([#42](https://github.com/qtsone/actions/issues/42)) ([b2a0c37](https://github.com/qtsone/actions/commit/b2a0c378ec1acd48dc9b0536c25c32ed34c281d3))

# [1.11.0](https://github.com/qtsone/actions/compare/v1.10.0...v1.11.0) (2026-10-10)


### Features

* **docker/tests:** forward BuildKit secrets through a secrets input (QTS-1421) ([#41](https://github.com/qtsone/actions/issues/41)) ([898fa7b](https://github.com/qtsone/actions/commit/898fa7be680e90c214699dcb5cbd161e7c1a2f31)), closes [#40](https://github.com/qtsone/actions/issues/40) [#630](https://github.com/qtsone/actions/issues/630) [#769](https://github.com/qtsone/actions/issues/769) [#770](https://github.com/qtsone/actions/issues/770)

# [1.10.0](https://github.com/qtsone/actions/compare/v1.9.0...v1.10.0) (2026-10-10)


### Features

* **docker/build:** forward BuildKit secrets through a secrets input (QTS-1410) ([#40](https://github.com/qtsone/actions/issues/40)) ([e8ad367](https://github.com/qtsone/actions/commit/e8ad3672b89f924e645235b81f67b7779959e69c)), closes [#36](https://github.com/qtsone/actions/issues/36)

# [1.9.0](https://github.com/qtsone/actions/compare/v1.8.0...v1.9.0) (2026-10-10)


### Features

* **docker/tests:** forward BuildKit SSH mounts through an ssh input (QTS-1340) ([#39](https://github.com/qtsone/actions/issues/39)) ([8d3d3aa](https://github.com/qtsone/actions/commit/8d3d3aaaae25068104867a6aa2e46ad320602f51)), closes [#36](https://github.com/qtsone/actions/issues/36) [qtsone/forge#766](https://github.com/qtsone/forge/issues/766)

# [1.8.0](https://github.com/qtsone/actions/compare/v1.7.0...v1.8.0) (2026-10-10)


### Features

* **git/attribution:** check only agent-account commits and PRs (QTS-1386) ([#38](https://github.com/qtsone/actions/issues/38)) ([f1ca65a](https://github.com/qtsone/actions/commit/f1ca65aeb6155fd57fff1bb6c4682c7905f191bb))

# [1.7.0](https://github.com/qtsone/actions/compare/v1.6.0...v1.7.0) (2026-10-10)


### Features

* **git/attribution:** require roster Name <email> pairs, no trailer in the PR body; add squash-merge (QTS-1383) ([#37](https://github.com/qtsone/actions/issues/37)) ([10d72b4](https://github.com/qtsone/actions/commit/10d72b4747bc84da4e52ce427a955e5692e61276))

# [1.6.0](https://github.com/qtsone/actions/compare/v1.5.1...v1.6.0) (2026-10-09)


### Features

* **docker/build:** forward BuildKit SSH mounts through an ssh input (QTS-1337) ([#36](https://github.com/qtsone/actions/issues/36)) ([2e36c16](https://github.com/qtsone/actions/commit/2e36c16c553d28120152ce31f0857f424ad5d925))

## [1.5.1](https://github.com/qtsone/actions/compare/v1.5.0...v1.5.1) (2026-10-03)


### Bug Fixes

* **git/attribution:** default agents list is the post-re-org roster (QTS-776) ([#30](https://github.com/qtsone/actions/issues/30)) ([bcc9ef0](https://github.com/qtsone/actions/commit/bcc9ef0ff09e6ca8590892faa336b5bd306c67e8))

# [1.5.0](https://github.com/qtsone/actions/compare/v1.4.9...v1.5.0) (2026-10-02)


### Features

* **git/attribution:** enforce one Co-Authored-By agent trailer (QTS-599) ([#29](https://github.com/qtsone/actions/issues/29)) ([c14aa58](https://github.com/qtsone/actions/commit/c14aa58e0ca8b17c73ef09cb2101ea859e5ad058))

## [1.4.9](https://github.com/qtsone/actions/compare/v1.4.8...v1.4.9) (2026-10-02)


### Bug Fixes

* **deps:** update hadolint/hadolint-action action to v3.5.0 ([#27](https://github.com/qtsone/actions/issues/27)) ([a61063f](https://github.com/qtsone/actions/commit/a61063f2436ace22445ee3597d483bba7b625100))

## [1.4.8](https://github.com/qtsone/actions/compare/v1.4.7...v1.4.8) (2026-09-24)


### Bug Fixes

* **release:** skip npm install when semantic-release is already baked globally ([6bd4b84](https://github.com/qtsone/actions/commit/6bd4b845d6f2e5cb3e267ff2f018a3d6998f0edc))

## [1.4.7](https://github.com/qtsone/actions/compare/v1.4.6...v1.4.7) (2026-08-09)


### Bug Fixes

* **deps:** update docker/metadata-action action to v6 ([b2d3fd7](https://github.com/qtsone/actions/commit/b2d3fd79915518f50f2a89a38ca1c944558c31b8))
* **deps:** update docker/setup-buildx-action action to v4 ([04adca2](https://github.com/qtsone/actions/commit/04adca2f21dda6cc708174bb0ff40393003c9f7c))

## [1.4.6](https://github.com/qtsone/actions/compare/v1.4.5...v1.4.6) (2026-08-09)


### Bug Fixes

* **deps:** update docker/login-action action to v4 ([7f07721](https://github.com/qtsone/actions/commit/7f07721648249ceea6679d66380a29a0ced0cf30))

## [1.4.5](https://github.com/qtsone/actions/compare/v1.4.4...v1.4.5) (2026-08-09)


### Bug Fixes

* **deps:** update actions/checkout action to v7 ([c9560cc](https://github.com/qtsone/actions/commit/c9560cc85f065e5adc5de63fb02d2d409fb4920a))
* **deps:** update actions/github-script action to v9 ([8aea474](https://github.com/qtsone/actions/commit/8aea4745cde075c7b400bf9acf13fad8736dc78e))
* **deps:** update actions/setup-node action to v7 ([8f585f8](https://github.com/qtsone/actions/commit/8f585f846a74f65d6e971caa25b9baf893510e60))
* **deps:** update dependency semantic-release to v25 ([0f20a37](https://github.com/qtsone/actions/commit/0f20a37597d45a335d51117789d89bd61118c527))
* **deps:** update docker/build-push-action action to v7 ([e52c2a0](https://github.com/qtsone/actions/commit/e52c2a001d3e24502989c7fdf207c9f69fd3073e))

## [1.4.4](https://github.com/qtsone/actions/compare/v1.4.3...v1.4.4) (2026-08-08)


### Bug Fixes

* **deps:** update dependency kubernetes-sigs/kustomize to v5.8.1 ([789cf07](https://github.com/qtsone/actions/commit/789cf0760ae499dd5e78ff07385e8de885c48d7d))

## [1.4.3](https://github.com/qtsone/actions/compare/v1.4.2...v1.4.3) (2026-08-08)


### Bug Fixes

* **deps:** update hadolint/hadolint-action action to v3.4.0 ([a1b845d](https://github.com/qtsone/actions/commit/a1b845ddce873e7fb746b46846a9cfcd9f396980))

## [1.4.2](https://github.com/qtsone/actions/compare/v1.4.1...v1.4.2) (2026-08-08)


### Bug Fixes

* **deps:** update dependency semantic-release to v24.2.9 ([6f88e57](https://github.com/qtsone/actions/commit/6f88e57f0391a718c34a432b86c603d39ed45390))

## [1.4.1](https://github.com/qtsone/actions/compare/v1.4.0...v1.4.1) (2026-08-08)


### Bug Fixes

* **release:** skip npm install when semantic-release is already baked ([9b8e389](https://github.com/qtsone/actions/commit/9b8e389d2e95909346526e8622cb84f0023a4ec9))

# [1.4.0](https://github.com/qtsone/actions/compare/v1.3.7...v1.4.0) (2026-08-08)


### Features

* **release:** default node-version to 24 ([d2d8758](https://github.com/qtsone/actions/commit/d2d8758aba099a8ceb4204a73ebf90b4c7c2e5a1))

## [1.3.7](https://github.com/qtsone/actions/compare/v1.3.6...v1.3.7) (2026-08-04)


### Bug Fixes

* **docker:** correct content-addressing and readiness wiring in the preview path ([fc4c38a](https://github.com/qtsone/actions/commit/fc4c38afd95c151bc8005596ee8b6bcb7a91d31e))
* **kustomize:** keep the established dry-run and commit-disabled wording ([5199a7a](https://github.com/qtsone/actions/commit/5199a7ae3fc6b1502316ce3c65487290fd6bb08d))


### Performance Improvements

* **docker:** build the preview image once, and let a caller promote it ([686fcc2](https://github.com/qtsone/actions/commit/686fcc278732a25684306203eb357455ae883eda))

## [1.3.6](https://github.com/qtsone/actions/compare/v1.3.5...v1.3.6) (2026-05-23)


### Bug Fixes

* **kustomize:** bump 5.8.1 ([79c6c02](https://github.com/qtsone/actions/commit/79c6c0229c2e777940aa200557ec9ba5f513ed4f))

## [1.3.5](https://github.com/qtsone/actions/compare/v1.3.4...v1.3.5) (2026-05-16)


### Bug Fixes

* update Docker tests action to enable PR comment diagnostics and adjust scan requirements ([dc2091b](https://github.com/qtsone/actions/commit/dc2091b69f4f7b3c5f91e06941a6767567f65c88))

## [1.3.4](https://github.com/qtsone/actions/compare/v1.3.3...v1.3.4) (2026-05-16)


### Bug Fixes

* update add-pr-comment action to version 3 for improved functionality ([4b0d513](https://github.com/qtsone/actions/commit/4b0d5135c04594290f1f5573551e245f1cd6e9ba))

## [1.3.3](https://github.com/qtsone/actions/compare/v1.3.2...v1.3.3) (2026-05-16)


### Bug Fixes

* update context step references and enable PR comment summary ([cd8f13c](https://github.com/qtsone/actions/commit/cd8f13c05f548fc66462bf622da1136e8add4ac4))

## [1.3.2](https://github.com/qtsone/actions/compare/v1.3.1...v1.3.2) (2026-05-15)


### Bug Fixes

* update Trivy action reference to use version tag for consistency ([32b75a2](https://github.com/qtsone/actions/commit/32b75a2166a5c422fa70cd095200e494ec31da29))

## [1.3.1](https://github.com/qtsone/actions/compare/v1.3.0...v1.3.1) (2026-05-15)


### Bug Fixes

* update Trivy action version to 0.36.0 for improved vulnerability scanning ([16a8451](https://github.com/qtsone/actions/commit/16a845170e4b9d2280b5ce6eba9351ef30a7574a))

# [1.3.0](https://github.com/qtsone/actions/compare/v1.2.0...v1.3.0) (2026-05-15)


### Bug Fixes

* improve error handling in update_image script and enhance test coverage ([732e28e](https://github.com/qtsone/actions/commit/732e28e382d456e456b617319f25beab9aa72ada))
* specify branch when cloning remote repository in test workflow ([b44fac0](https://github.com/qtsone/actions/commit/b44fac04b204986c7969a8a2b529dbff848a98e3))


### Features

* allow specifying additional custom tags for Docker images ([c1a2e64](https://github.com/qtsone/actions/commit/c1a2e64e9181921e104cf9b5a6d43b20c8138503))
* **kustomize:** introduce reusable action for updating image references in kustomization overlays ([eba5034](https://github.com/qtsone/actions/commit/eba503463a3dfb95554d72d146d295fe653ffe37))

# [1.2.0](https://github.com/qtsone/actions/compare/v1.1.0...v1.2.0) (2026-01-20)


### Features

* allow specifying additional custom tags for Docker images ([5e12f8b](https://github.com/qtsone/actions/commit/5e12f8b8e394ce596d4b90ff3286834c441be6bc))

# [1.1.0](https://github.com/qtsone/actions/compare/v1.0.1...v1.1.0) (2026-01-14)


### Features

* **docker:** allow skipping checkout in build action ([921a80f](https://github.com/qtsone/actions/commit/921a80f52bb65bf32d29e981f8c5ee4a6ac4d3e7))

## [1.0.1](https://github.com/qtsone/actions/compare/v1.0.0...v1.0.1) (2026-01-13)


### Bug Fixes

* **docker:** refactor and minor fixes ([eb0e5d7](https://github.com/qtsone/actions/commit/eb0e5d71f9a77575f7458d3670d89b7931bff58c))

# 1.0.0 (2025-10-30)


### Bug Fixes

* **actions:** bump versions ([4736f6f](https://github.com/qtsone/actions/commit/4736f6ffa294f64c7170c45ad54483151de2f3df))
* add checkout step before local action reference ([261b69a](https://github.com/qtsone/actions/commit/261b69abfcf11853538e3de81a8a945c0244c916))
* add checkout step to Docker Tests action ([6fc7e8a](https://github.com/qtsone/actions/commit/6fc7e8a2e18d0929beb3803737ca1029c660d86b))
* add skip-checkout parameter to prevent config override in tests ([a57c56a](https://github.com/qtsone/actions/commit/a57c56aa7e0fc24e9b9b063acfb0c7c70203116a))
* ensure proper branch name in test workflow for semantic-release ([32dcf5f](https://github.com/qtsone/actions/commit/32dcf5f5ea3d46f21dbdf3f32acb77ad989086e6))
* explicitly set git symbolic-ref to force correct branch ([a3d2af2](https://github.com/qtsone/actions/commit/a3d2af292223203d3e9561b8ab176807a6acc0a4))
* export environment variables directly in bash script ([7a57451](https://github.com/qtsone/actions/commit/7a574510b9d6b7c304c71f6c24fc5f500015e8e1))
* override GITHUB_EVENT_NAME to prevent PR context detection ([aa70eb4](https://github.com/qtsone/actions/commit/aa70eb46262456d67b6a8020448d9eecb7952455))
* override GITHUB_REF for correct branch detection in PR tests ([68f3935](https://github.com/qtsone/actions/commit/68f393578f169ded01a1fc25f2834fb7251d965d))
* override PR detection in test workflow to enable version analysis ([a6d1cbe](https://github.com/qtsone/actions/commit/a6d1cbe5a8fbccd910f4e0a05a9435b31aa6f941))
* **release:** add back the output ([49e0973](https://github.com/qtsone/actions/commit/49e09734a955473ed193fe7c17cfc1b2c097f536))
* **release:** add branch-override input for PR testing ([4adcba2](https://github.com/qtsone/actions/commit/4adcba259ddddb18a44b20f61e408947f4cfe030))
* **release:** override GITHUB_REF inside composite action ([e2c1ba3](https://github.com/qtsone/actions/commit/e2c1ba3e2a1a7f75321ca409deb53848bf27cad6))
* **release:** update checkout version ([48fceed](https://github.com/qtsone/actions/commit/48fceedd65b7b974b93fadb77366a604d9434116))
* **release:** use correct ref branch ([550c558](https://github.com/qtsone/actions/commit/550c558c0f4ef089b77067407f27f822c628310f))
* **release:** use deploy key ([0359f1c](https://github.com/qtsone/actions/commit/0359f1ca2a990a68f7dea49567123cf3a550cece))
* remove checkout step from Docker Tests action ([8729048](https://github.com/qtsone/actions/commit/87290483319645618c821b15492050c2dec5c784))
* remove hardcoded extra_plugins from release action ([b8f3a07](https://github.com/qtsone/actions/commit/b8f3a0725ea0c2d4949b863f1fe1d2d6f144306b))
* resolve peer dependency conflicts in npm install ([4a6c140](https://github.com/qtsone/actions/commit/4a6c14034e880634bbc8e1b3f47cc90f4f44c225))
* **test-release:** add branch setup for semantic-release detection ([e8268fa](https://github.com/qtsone/actions/commit/e8268fae611929630f754582f1b27d584272ed1f))
* **test-release:** disable GitHub Actions detection for semantic-release ([ecfdc04](https://github.com/qtsone/actions/commit/ecfdc046f8a06cfc28e11cdbf7323cf3bd94cfdc))
* **test-release:** move GITHUB_REF override to job level ([5992a49](https://github.com/qtsone/actions/commit/5992a49f384f8c072784c8398cd54a30dfaeb594))
* **test-release:** override GITHUB_REF for PR context ([b9f25ff](https://github.com/qtsone/actions/commit/b9f25ffe1d282c1455dea356ea6420b2d086a01a))
* **test-release:** override GITHUB_REF for semantic-release branch detection ([97462df](https://github.com/qtsone/actions/commit/97462dfb0fb46d1d4c8cd3d7dc9db371281b2964))
* **test-release:** simplify branch configuration for PR testing ([6fd3321](https://github.com/qtsone/actions/commit/6fd332121744e7650153d1ace8340bd52d4b593b))
* **test:** allow test/* and wildcard branches in test .releaserc ([d67b67b](https://github.com/qtsone/actions/commit/d67b67ba03ff30eb3d713617e796d931f89fa076))
* **test:** checkout actual PR branch instead of merge commit ([1bff1b3](https://github.com/qtsone/actions/commit/1bff1b38a761355eff70f5de063154067cfdfefd))
* **trivy:** add check for Trivy results file before appending to output ([6559a73](https://github.com/qtsone/actions/commit/6559a7336d9f85d08c3ec8c669084e0d559cb1cb))
* **trivy:** non-blocking ([12578a2](https://github.com/qtsone/actions/commit/12578a22f52297f025db15c1738dc435cccdacaf))
* update releaserc ([ff52270](https://github.com/qtsone/actions/commit/ff522703be0e3028521f8aefed25b7b9bf389403))
* use --branches CLI flag for explicit branch specification ([aa876a1](https://github.com/qtsone/actions/commit/aa876a15f1309fcb1def8660f757614d8154c139))
* use correct org ([fa58b80](https://github.com/qtsone/actions/commit/fa58b80b46122bfc04800aa12f6e6ae3ea4c501f))
* use string prerelease identifiers instead of boolean ([cd84cd6](https://github.com/qtsone/actions/commit/cd84cd6c50b1e6d7e693b86783dfb8572d4cae0a))


### Features

* add automated release workflow for actions repository ([abb12aa](https://github.com/qtsone/actions/commit/abb12aa35343c007655a38bec09a54946186c3f8))
* add comprehensive CI test workflow for release action ([b6d2ed3](https://github.com/qtsone/actions/commit/b6d2ed35fb065dbba368a6e1f6ea8a75ce533551))
* add no-ci flag to enable version analysis in PR context ([25f6380](https://github.com/qtsone/actions/commit/25f63809126464591c21b45d7e1d578b6f8ddf5e))
* implement production-ready semantic-release action with output capture ([41945d3](https://github.com/qtsone/actions/commit/41945d3312af082a974c8910060950eda23e10f9))
* initial setup ([4052897](https://github.com/qtsone/actions/commit/4052897ae1aa45fb98ee54b6a63fcf61e93a0024))
* make extra-plugins configurable input with sensible defaults ([0b0dca6](https://github.com/qtsone/actions/commit/0b0dca68bec2ae7c67f78449ea8446b11cf6534e))
* **release:** add @semantic-release/exec plugin support ([eb9c4e1](https://github.com/qtsone/actions/commit/eb9c4e1c3f8a1c64dff5c963b803016a46185113))
