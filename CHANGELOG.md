# Changelog

## [1.2.0](https://github.com/canonical/iam-bundle-integration/compare/v1.1.1...v1.2.0) (2026-12-02)


### Features

* add examples/istio ([f389487](https://github.com/canonical/iam-bundle-integration/commit/f3894876c8c5b3334e71cd9e62611755714c45ab))
* add examples/istio ([b8a7f9f](https://github.com/canonical/iam-bundle-integration/commit/b8a7f9fafc875dd8281d7e79321bad609e1ebd2b))
* **examples/enterprise:** add enterprise deployment example ([f8e6063](https://github.com/canonical/iam-bundle-integration/commit/f8e60630db8edad4642ec079cedfcada8f69fc5b))
* **examples/enterprise:** add optional smtp-integrator and gate hook-service ([4257a04](https://github.com/canonical/iam-bundle-integration/commit/4257a04668c93fa6912c2ba9f51c093758d4991b))
* relax juju tf provider version constraints to &gt;= 1.0.0 ([67c9eaa](https://github.com/canonical/iam-bundle-integration/commit/67c9eaa00d8967311d244799028969a329f87487)), closes [#124](https://github.com/canonical/iam-bundle-integration/issues/124)


### Bug Fixes

* add multitenancy ([82adfa1](https://github.com/canonical/iam-bundle-integration/commit/82adfa108228b2479ee519a707a63c2bbf95b547)), closes [#116](https://github.com/canonical/iam-bundle-integration/issues/116)
* add saml provider deployment tutorial ([6456578](https://github.com/canonical/iam-bundle-integration/commit/64565780184f684ec2d6c23b41b52e8d1c67221e))
* **examples/enterprise:** address review on smtp and hook-service ([3c2dc21](https://github.com/canonical/iam-bundle-integration/commit/3c2dc2150515e8d7c32d047cccb66ae960fc8d9d))
* fix terraform provider version mismatch ([1630c7f](https://github.com/canonical/iam-bundle-integration/commit/1630c7f670ed6b4b03610a8aed6adff6138c7379))
* fix the custom claim example ([067629b](https://github.com/canonical/iam-bundle-integration/commit/067629bcb560d60738f83e49db54a187348af98b))
* fix the default values for saml provider example ([84379ff](https://github.com/canonical/iam-bundle-integration/commit/84379ff1b72e87279f6f28d732ea616a27175261))
* fix the pre-commit issues ([cd9df73](https://github.com/canonical/iam-bundle-integration/commit/cd9df73b3d7da3730c0559cffa15ee171ad68731))
* fix the type mismatch issue ([7d4d499](https://github.com/canonical/iam-bundle-integration/commit/7d4d499426a724df08000ffa80f6d2606bc68fda))
* fix the user verification secret default value ([905571f](https://github.com/canonical/iam-bundle-integration/commit/905571f8700e8bc7036bec95afe744edb1b7414d))
* fix the workflow permission issues ([5461399](https://github.com/canonical/iam-bundle-integration/commit/54613999d564f52827e8320bd3849f16fad5b995))
* provide upper limit for juju provider version ([dace17b](https://github.com/canonical/iam-bundle-integration/commit/dace17b9946461d08606be97c985ce10d3af6cdc))
* remove hook-service salesforce config ([a0072d0](https://github.com/canonical/iam-bundle-integration/commit/a0072d0e9dad404538526e6024c248cf70b145b7)), closes [#117](https://github.com/canonical/iam-bundle-integration/issues/117)

## [1.1.1](https://github.com/canonical/iam-bundle-integration/compare/v1.1.0...v1.1.1) (2026-04-13)


### Bug Fixes

* remove unused `send_ca_certificate_offer_url` variable ([1a52645](https://github.com/canonical/iam-bundle-integration/commit/1a5264567addc5edde8cc94a4697394b3d236f98)), closes [#101](https://github.com/canonical/iam-bundle-integration/issues/101)

## [1.1.0](https://github.com/canonical/iam-bundle-integration/compare/v1.0.2...v1.1.0) (2026-02-06)


### Features

* add forward-auth offer ([7b2e698](https://github.com/canonical/iam-bundle-integration/commit/7b2e69806f0fc0e75baae4a80e417f6244a91b2f))

## [1.0.2](https://github.com/canonical/iam-bundle-integration/compare/v1.0.1...v1.0.2) (2026-02-02)


### Bug Fixes

* bump login-ui to 2.1.0 to fix CSRF issues ([6569fe6](https://github.com/canonical/iam-bundle-integration/commit/6569fe6b3467ffbcdf6481715c416426904de0a8))
* default to latest/stable in examples ([f59cb49](https://github.com/canonical/iam-bundle-integration/commit/f59cb49ffae61c21d58acf21a3e4feb1df618b91))

## [1.0.1](https://github.com/canonical/iam-bundle-integration/compare/v1.0.0...v1.0.1) (2026-01-12)


### Bug Fixes

* add grafana dashboard offer as parameter and related integrations ([a22a28e](https://github.com/canonical/iam-bundle-integration/commit/a22a28eb4ce803fb45930f042b5bd37d2b71fb73)), closes [#73](https://github.com/canonical/iam-bundle-integration/issues/73)

## [1.0.0](https://github.com/canonical/iam-bundle-integration/compare/v0.9.1...v1.0.0) (2025-11-18)


### ⚠ BREAKING CHANGES

* use public-route relation for IAM integrations with ingress cotnroller

### Features

* use public-route relation for IAM integrations with ingress cotnroller ([9a31f13](https://github.com/canonical/iam-bundle-integration/commit/9a31f132c5ee31a59dea1d7fc00bacfe82db46e5))


### Bug Fixes

* update examples with traefik route changes ([d9b784d](https://github.com/canonical/iam-bundle-integration/commit/d9b784df1c58d56bad5e901626b7e6e576620cc6))
* update IAM modules ([1284a0d](https://github.com/canonical/iam-bundle-integration/commit/1284a0d680e7250d7a1c5d780a137a6ba35eae37))
* update tf version to be at least 1.6.6 ([ee1befd](https://github.com/canonical/iam-bundle-integration/commit/ee1befdf119f18fc1bf9a3f1b3c9e86a9ebb6eab))
* use outputs for integration requirers and providers ([c8a58cd](https://github.com/canonical/iam-bundle-integration/commit/c8a58cd1917c3d73b6eac07f47a7fb32e2d77d4f))

## [0.9.1](https://github.com/canonical/iam-bundle-integration/compare/v0.9.0...v0.9.1) (2025-11-17)


### Bug Fixes

* add admin-ui example ([5b347da](https://github.com/canonical/iam-bundle-integration/commit/5b347da964534d9ca43c0bd0bca113bc411435bc))
* allow revisions in charms ([62b12cf](https://github.com/canonical/iam-bundle-integration/commit/62b12cfc838041e5c168ffd15f2787f759ea431b))
* drop admin-ui from module ([ac743ea](https://github.com/canonical/iam-bundle-integration/commit/ac743ea2141652ae59abac48d3479c750f83f8de))
* update login-ui to v2.0.0 ([974b7cf](https://github.com/canonical/iam-bundle-integration/commit/974b7cfb68c7ffecd372c974fa86700c26fe176b))

## [0.9.0](https://github.com/canonical/iam-bundle-integration/compare/v0.8.0...v0.9.0) (2025-11-17)


### Features

* upgrade to juju 1.0.0 ([5ed3e40](https://github.com/canonical/iam-bundle-integration/commit/5ed3e407cd784607b7d026f7510913af82de2cbb))


### Bug Fixes

* drop external idp module ([7204464](https://github.com/canonical/iam-bundle-integration/commit/72044649c893c7705a9961e661acac66df2cc0df))
* update example tutorial ([ecb547f](https://github.com/canonical/iam-bundle-integration/commit/ecb547f6f8d730253d0cc8c1b66214b1e42a44a8))

## [0.8.0](https://github.com/canonical/iam-bundle-integration/compare/v0.7.0...v0.8.0) (2025-07-07)


### Features

* add cos integration ([d7a0d9f](https://github.com/canonical/iam-bundle-integration/commit/d7a0d9fce3b8edea14a8cecccd8e641257f2dd56))


### Bug Fixes

* adjust tutorial ([2dfe1e5](https://github.com/canonical/iam-bundle-integration/commit/2dfe1e5f965ddb2ef3aee65f51a940a980504ec1))
* allow constraints to be passed ([87c3ac9](https://github.com/canonical/iam-bundle-integration/commit/87c3ac9113761816de856bf9f416ce0435e112ba))
* allow kratos-ext-idp to be passed vars ([9896c36](https://github.com/canonical/iam-bundle-integration/commit/9896c3636a3e6a4cf1928d7af0162ade1fb5d97c))
* allow name to be specified for juju apps ([6602855](https://github.com/canonical/iam-bundle-integration/commit/6602855bd8d146b92b497e988fbe25f405f8a22c))
* update to hydra module v1.1.7 ([1484c51](https://github.com/canonical/iam-bundle-integration/commit/1484c51281d0448a906106861daf3f4fc39a9726))
* update to use juju 0.20 ([58ce4fb](https://github.com/canonical/iam-bundle-integration/commit/58ce4fb6398d497d8a0bb14b93fed9c91d146284))

## [0.7.0](https://github.com/canonical/iam-bundle-integration/compare/v0.6.0...v0.7.0) (2025-07-07)


### Features

* reuse charm repository modules ([8fabde3](https://github.com/canonical/iam-bundle-integration/commit/8fabde3278ebfc7d71d1229f6867100877362689))

## [0.6.0](https://github.com/canonical/iam-bundle-integration/compare/v0.5.0...v0.6.0) (2025-07-01)


### Features

* add tutorial example and core dependencies module ([bba923d](https://github.com/canonical/iam-bundle-integration/commit/bba923ddec07c68488fe24ebfa0c2b6aeb124638))

## [0.5.0](https://github.com/canonical/iam-bundle-integration/compare/v0.4.1...v0.5.0) (2025-01-21)


### Features

* drop ingress, postgres and openfga deployments, use offers instead ([47ab5f2](https://github.com/canonical/iam-bundle-integration/commit/47ab5f2573b6c1479d3faa55fbff8c7e0d5bb278))


### Bug Fixes

* add send-ca-certificate for oauth tls trust ([7a2981a](https://github.com/canonical/iam-bundle-integration/commit/7a2981ad3eb0efad8b23385fdbf784c6941cfa0b))
* adjust hydra-endpoint-info integrations ([f269bf4](https://github.com/canonical/iam-bundle-integration/commit/f269bf43e780c10daa783b25979d42fd7cfa2aac))
* adjust juju version for external idp ([c93cfb7](https://github.com/canonical/iam-bundle-integration/commit/c93cfb75c6d4a80ca066c2bd3c227d6435d535eb))
* drop postgresql module ([799f101](https://github.com/canonical/iam-bundle-integration/commit/799f101e84d029edd6d251c86199549d4ae73421))

## [0.4.1](https://github.com/canonical/iam-bundle-integration/compare/v0.4.0...v0.4.1) (2024-10-18)


### Bug Fixes

* update config values for psql ([fddb292](https://github.com/canonical/iam-bundle-integration/commit/fddb2922cd08b36511406835b63757802bfe7786))

## [0.4.0](https://github.com/canonical/iam-bundle-integration/compare/v0.3.0...v0.4.0) (2024-10-18)


### Features

* add psql plugins ([aa6e65d](https://github.com/canonical/iam-bundle-integration/commit/aa6e65d358e8378507bc8e1525d9349cfed91dc7))

## [0.3.0](https://github.com/canonical/iam-bundle-integration/compare/v0.2.2...v0.3.0) (2024-09-24)


### Features

* introduce admin ui and related components ([654c444](https://github.com/canonical/iam-bundle-integration/commit/654c44449e1927a05dd49079c6d5d85c74d37e97))

## [0.2.2](https://github.com/canonical/iam-bundle-integration/compare/v0.2.1...v0.2.2) (2024-09-09)


### Bug Fixes

* move to use kratos-info relation ([6a39273](https://github.com/canonical/iam-bundle-integration/commit/6a392731a3060bb68ce400b30f50e3734fd8caa5))

## [0.2.1](https://github.com/canonical/iam-bundle-integration/compare/v0.2.0...v0.2.1) (2024-07-10)


### Bug Fixes

* drop internal ingress integrations ([fd4b5ed](https://github.com/canonical/iam-bundle-integration/commit/fd4b5ed624069e658ad52cd56352b328dbe99c87))
* drop offer ([6d220b6](https://github.com/canonical/iam-bundle-integration/commit/6d220b62e24e82da14075531d79ed13ed8c27f6c))
* drop usage of data.juju_offer due to how it creates map ([e95946c](https://github.com/canonical/iam-bundle-integration/commit/e95946cd34571878a15192a574f2dcebc31e0059))
* flatten down juju integrations ([a3fb82b](https://github.com/canonical/iam-bundle-integration/commit/a3fb82b514b389785712a7b8114de7aa2b4c832e))
* introduce outputs for the offers ([2f8b2a4](https://github.com/canonical/iam-bundle-integration/commit/2f8b2a452777f7da13c59c9391f05856fb6d70c4))
* pass config to applications via var ([3e88585](https://github.com/canonical/iam-bundle-integration/commit/3e8858554c51f0d22e02835155d9945774dfa53e))
* remove obsolete juju provider def ([a0eecd7](https://github.com/canonical/iam-bundle-integration/commit/a0eecd73dc7ee863118d60e934e1326a78c1fb7f))

## [0.2.0](https://github.com/canonical/iam-bundle-integration/compare/v0.1.1...v0.2.0) (2024-04-30)


### Features

* expose kratos-info as juju offer for potential oathkeeper integration ([e5bdc17](https://github.com/canonical/iam-bundle-integration/commit/e5bdc17a86bb4c451719b0b08a3ebb831eba31be))
* use base instead of series for juju applications ([afe948f](https://github.com/canonical/iam-bundle-integration/commit/afe948f9e8e7f0465841a319a61915d80165360e))


### Bug Fixes

* add dependency between application deployments ([afcdc30](https://github.com/canonical/iam-bundle-integration/commit/afcdc30792ee081ced2347dffd30a769d004b417))
* address an issue with channel not being x/y but simply y ([610bcf7](https://github.com/canonical/iam-bundle-integration/commit/610bcf78732ccb605c8f007c5017101f111618a3))
* upgrade to juju 0.11.0 ([f2fdfa4](https://github.com/canonical/iam-bundle-integration/commit/f2fdfa4a53a44306d880b6eaaef711292d2f0200))
* use user friendly keys for mappings ([af1b6da](https://github.com/canonical/iam-bundle-integration/commit/af1b6daa2fe6410ab502ecac7956383972de6603))

## [0.1.1](https://github.com/canonical/iam-bundle-integration/compare/v0.1.0...v0.1.1) (2023-08-25)


### Bug Fixes

* updated hydra_endpoints relation name ([7e98d76](https://github.com/canonical/iam-bundle-integration/commit/7e98d76e99938e56df42e8fd88193e4cdbaa3bec))

## 0.1.0 (2023-07-18)


### Features

* create the iam bundle terraform module ([#1](https://github.com/canonical/iam-bundle-integration/issues/1)) ([22e13bd](https://github.com/canonical/iam-bundle-integration/commit/22e13bd5a1ad8b05a919eb0e2fe687c6826784db))
* provide Makefile, terraform-docs action, release-please action ([#3](https://github.com/canonical/iam-bundle-integration/issues/3)) ([d5fa08a](https://github.com/canonical/iam-bundle-integration/commit/d5fa08a3d2386117b1665cc275badc7b4b7847ed))
