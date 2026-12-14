# Changelog

All notable changes to this project are documented here. Each entry summarizes the corresponding
[GitHub release](https://github.com/oznetmaster/KasaTapoCrestronDriver/releases), which remains the
authoritative, detailed record (including build assets) for that version. This file exists as a
single, scannable index of the full version history.

The format is loosely based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this
project follows [Semantic Versioning](https://semver.org/).

This changelog records shipped features, fixes, compatibility and runtime dependency changes. See [development and validation history](DEVELOPMENT-HISTORY.md) for tests, CI, build tooling and work not yet released.

## [2.1.18](https://github.com/oznetmaster/KasaTapoCrestronDriver/releases/tag/v2.1.18) — 2026-12-15

- Use KasaTapoClient 2.4.0 and ship System.Text.Json 10.0.16 in the driver package.
- Incorporate the client’s SMART hub-child availability corrections since the previous public driver build.

## [2.1.17](https://github.com/oznetmaster/KasaTapoCrestronDriver/releases/tag/v2.1.17) — 2026-11-22

- Use KasaTapoClient 2.2.2 to recover from timed-out SMART refresh batches with individual requests and read all pages of child outlets.
- Give SMART-strip discovery time for the individual requests after a batch timeout. Legacy XOR strips retain their existing discovery timeout.

## [2.1.16](https://github.com/oznetmaster/KasaTapoCrestronDriver/releases/tag/v2.1.16) - 2026-11-10

- Use KasaTapoClient 2.2.1.
- Close background-work admission before shutdown, drain discovery, refresh and cache work, and retain synchronization objects while cancelled observers unwind.
- Preserve cached child identities, pairing/configuration, confirmed feedback events, startup baselines and staggered outlet polling.

## [2.1.15](https://github.com/oznetmaster/KasaTapoCrestronDriver/releases/tag/v2.1.15) — 2026-11-07

- Separate frequent standalone outlet state polling from full energy refreshes, normally about once a minute. Stagger background polls, cap concurrency at three per platform and share physical-strip polls while retaining prompt confirmed command feedback.
- Round published voltage to 0.1 V before comparison/notification, reducing reports caused by finer raw fluctuations. Preserve other energy precision and existing tile feedback programming.
- Persist verified reconnect protocol metadata only after matching the saved physical device identity. Keep existing child IDs, placement and configuration.
- Use public KasaTapoClient 2.2.0. Customer CP4-R testing of the corresponding .0003 test build confirmed working tile feedback and substantially reduced log activity.

## [2.1.14](https://github.com/oznetmaster/KasaTapoCrestronDriver/releases/tag/v2.1.14) — 2026-11-05

- Stop replaying full outlet property snapshots on scheduled polls, shared-parent updates and command completion. Continue polling and publish changed energy/state/availability values and confirmed On/Off events; retain complete lifecycle/startup snapshots. Compile routine controller-registration, shared-parent polling and processor-baseline informational diagnostics out of Release builds; retain error reporting.

- Keep recovery polling from marking a light ready while its initial processor-baseline synchronization is still pending.

- Convert the relative light level to percentage correctly when synchronizing the processor baseline, preventing a 60% light from being restored at 1%.

- Publish the complete confirmed startup state and its matching state events once, including off/normal sensor states. Hold extension startup events until confirmed state, host Running and the first host-facing state read; self-reads do not release pending events. Preserve awaited processor colour/white baseline synchronization before light notifications and readiness; later unchanged polls remain quiet.

- Stop forced light-state notifications on unchanged scheduled polls and shared parent updates, preventing native Home level programming from replaying. Publish retained colour channels once when a confirmed white/colour mode switch requires them.

- Report light/dimmer power, brightness and colour changes only after device readback. Keep requested slider/channel values separate from confirmed feedback; ignored commands and failed reads retain the last confirmed state.
- Publish all outlet and sensor state, status, icon and availability updates before matching state events. Each sensor signal announces its first valid reading once, even when first reported on a later poll; missing telemetry and connection loss preserve its baseline.
- Publish button availability and icon before observed gesture events while retaining historical-log suppression and buffered gesture replay.

## [2.1.5](https://github.com/oznetmaster/KasaTapoCrestronDriver/releases/tag/v2.1.5) — 2026-11-02

- Publish outlet on/off events after confirmed device-state transitions, including changes detected from the Kasa/Tapo app or physical controls. Failed commands, unchanged readbacks and repeated polls no longer generate misleading events. Initial state is published without inventing a transition.
- Document feedback programming and initial-state synchronization for third-party outlet tiles. Customer confirmed the fix on CP4-R with Ultamation and Control Programming LLC toggle tiles.

## [2.1.4](https://github.com/oznetmaster/KasaTapoCrestronDriver/releases/tag/v2.1.4) — 2026-10-28

- Fix power control for SMART dimmers, including HS220 and KS225, using the client's dimmer-compatible power API. Brightness control and Crestron Home's existing zero/full-level mapping are preserved.
- Remove the temporary problem-specific diagnostic file logger from both Debug and Release builds and retire diagnostic-log collection from the Windows uploader. Existing Home logging remains available.
- Keep KasaTapoClient 2.0.1 and the existing bulb, strip and non-dimmable switch power paths.

## 2.1.3 — NuGet documentation update

- Correct README links and supply NuGet release notes. This NuGet wrapper contains the unchanged 2.1.2 driver (`2.1.002.0000`); no GitHub driver release was made for 2.1.3.

## [2.1.2](https://github.com/oznetmaster/KasaTapoCrestronDriver/releases/tag/v2.1.2) — 2026-09-26

- Use KasaTapoClient 2.0.1 to renew TPAP sessions rejected after a device restarts, allowing automatic recovery without reloading the driver.
- Keep outlet polling active after a transport request timeout and report the device offline until a subsequent refresh succeeds.
- Publish outlet, sensor and button availability through Crestron Home's standard online/ready interfaces, preserving the existing extension property bindings.
- Preserve the parent device identity separately from each child's serial number when saving and restoring managed devices; recover unambiguous parent identities from older caches.
- Register cached child controllers before advertising their identities during startup, so Crestron Home can restore their configuration without waiting for network discovery.

- Include illustrated user help, an account-free support contact and third-party license notices in the driver package.
- Use the descriptive `NeilColvin_Platform_KasaTapo_IP_V2` package and DLL filename while preserving the existing driver identity and controls.

## [2.1.1](https://github.com/oznetmaster/KasaTapoCrestronDriver/releases/tag/v2.1.1) — 2026-09-22

- Upgrade to KasaTapoClient 2.0.0 and Crestron.DeviceDrivers.DevKit 29.0.10. The bundled client uses typed System.Text.Json contracts and removes its Newtonsoft.Json and log4net dependencies.
- Preserve JSON serialization attributes when preparing the merged assembly for the processor. Existing device controls and configuration remain compatible.
- Preserve persistent child configuration on both newer SDKs and existing processor runtimes, using the persistence property supported by the installed SDK.

## [2.1.0](https://github.com/oznetmaster/KasaTapoCrestronDriver/releases/tag/v2.1.0) — 2026-09-16

- Add read-only outlet identity and command-completion properties for independent physical control/restoration verification. Existing outlet controls and UI bindings remain unchanged.

## [2.0.1](https://github.com/oznetmaster/KasaTapoCrestronDriver/releases/tag/v2.0.1) — 2026-09-14

[Driver release notes](RELEASE-NOTES.md). Test-only changes do not require a driver release.

- Release Debug diagnostic listeners when disposing a platform driver.

- Fix an offline callback reaching an entity removed or replaced by an earlier callback in the same notification pass.

## [2.0.0](https://github.com/oznetmaster/KasaTapoCrestronDriver/releases/tag/v2.0.0) — 2026-09-09

Major release: native hub sensor and button device support, alongside supporting reliability and configuration improvements. Bumped to 2.0.0 due to the significant new functionality and the architectural rearchitecture of hub polling described below.

- Added native support for Kasa/Tapo hub-connected **sensor devices** (contact, motion, leak, temperature/humidity) and **button devices**, published as their own standalone managed child entities (`KasaSensorEntity` / `KasaButtonEntity`), following the same one-entity-per-kind pattern used for lights and outlets.

- Rearchitected hub child polling from a single fixed-interval poll loop per child to a shared, push-based `ManagedParentDevicePoller` model: one poller per physical hub connection fans out pushed state to all of its registered children on each refresh, and only polls at all while at least one child has active event subscribers, avoiding unnecessary traffic to hubs with no actively-displayed children.

- The shared hub poller's polling cadence is now automatically derived from the children themselves: it polls at **50% of the shortest report interval currently reported by any connected child**, so pushed state changes are picked up well within a single reporting cycle instead of only matching it. The **Sensor/Button Poll Interval (Seconds)** setting is now only a fallback used until a child has reported its own interval.

- Added a per-device **Report Interval (Seconds)** configuration item for sensor and button child devices, allowing the device's own internal reporting cadence to be overridden directly (via `KasaTapoClient` 1.8.0's `ChildReportModeModule.SetIntervalAsync`). The default value of `0` leaves the device's own default interval untouched. Changing this value also immediately notifies the owning hub poller to recompute and reset its own polling cadence, rather than waiting out a delay based on the previous interval.

- Added a per-device **Allow Double Click** configuration item for button child devices (enabled by default), controlling whether the device reports double-click events in addition to single-click.

- Added support for shared-parent power-strip topologies where multiple managed child devices are backed by the same physical parent connection, reusing the same pooled-connection model introduced for hub sensors/buttons.

- Fixed sensor/button polling to use the dedicated **Sensor/Button Poll Interval (Seconds)** setting instead of incorrectly reusing the light-polling interval/enablement settings.

- Fixed hub child readiness so a child that publishes asynchronously and is already `Running` by the time its registration completes is correctly reconciled instead of left in a stale state.

- Fixed the **Allow Double Click** configuration item not actually applying to already-connected hub button devices in some cases.

- Fixed several nullable-reference compiler warnings in the light entity's diagnostic state-snapshot formatter.

## [1.3.1](https://github.com/oznetmaster/KasaTapoCrestronDriver/releases/tag/v1.3.1) — 2026-09-06

- Fixed the NuGet package not carrying any release notes. The release workflow passed the published GitHub Release's body to MSBuild via `-p:PackageReleaseNotesFile`, but nothing in the project file ever read that file's contents into the `PackageReleaseNotes` property NuGet actually packs, so every release notes field was silently blank. Added a `SetPackageReleaseNotesFromFile` build target that reads the file and populates `PackageReleaseNotes` before the nuspec is generated.

## [1.3.0](https://github.com/oznetmaster/KasaTapoCrestronDriver/releases/tag/v1.3.0) — 2026-09-06

- Added support for plugs and power-strip outlets as a new managed device kind, alongside the lights this driver already supported. Every discovered plug and power-strip outlet is always selectable for installation and, per child device, individually configured as either a plain **Outlet** (on/off control, plus current-power and today's-energy-usage telemetry when the connected device reports it) or a **Light**, via that child's own **Treat As Light** configuration item.

- Added full support for converting an already-installed plug or power-strip outlet child device between **Outlet** and **Light** in place, via the **Treat As Light** configuration item, without removing and re-adding the device. See the [Outlet / Plug / Power-Strip Support](README.md#outlet--plug--power-strip-support) section of the README for details.

- Added a packaged `UiDefinition.xml` and `Translations/en-US.json` for outlet entities, under `IncludeInPkg/outlet/`. Unlike `Light`, `Outlet` is a Crestron extension device type and therefore requires its own custom UI/translation assets; the layout mirrors the per-kind packaging convention used by other Entity Model V2 drivers.

- Each managed device kind (Light, Outlet) is now implemented as its own standalone entity, rather than sharing a single generic entity implementation.

- Documented a known Crestron Home **Configure Pro** limitation (not present in Setup): Configure Pro does not show the Installer Settings/configuration section for a device currently configured as a Light (including a plug/outlet converted to a Light), and can show a stale/incorrect device list after an Outlet â†’ Light â†’ Outlet conversion round-trip until the driver is reloaded. See the README for full details and the reload workaround.

- Fixed cached/reloaded child devices (e.g. KP303 strip outlets) not showing the Installer Settings section (Ready/Treat As Light/Reconfigure Driver) in Configure Pro after a driver reload, while devices that had been manually reconfigured since the reload (e.g. KP115) showed it correctly. The per-child `ConfigurationStepsDefinition` created in `CreateChildConfigurationController` never set `IncludePersistentValueData`, which defaults to `false`; without it, Configure Pro only recognizes a child controller as configured after the controller itself completes a live `ApplyConfiguration` round-trip through the host - the internal replay `PublishCachedChildControllers` performs after a reload (via a direct `GetFirstConfigurationStep`/`ApplyConfigurationStep` call, not a real Configure Pro session) is invisible to that tracking. Setting `IncludePersistentValueData = true` (and explicitly `IsNotOfflineConfigurable = false`) tells Configure Pro to honor the controller's persisted configuration values directly, so a recreated-from-cache child is recognized as already configured immediately after reload.

- Fixed a regression where devices restored from the on-disk managed-device cache on driver startup showed their serial number as the secondary info line in Configure Pro instead of manufacturer/model. The cache-seeding code path was missed when this was originally fixed for newly-discovered devices; it now passes `null` for the serial number here too, consistent with every other managed-device publication path.

- Fixed a bug where a previously-configured child device (e.g. a plug) could keep working correctly in the Room UI after a driver reload, yet never reappear in Configure Pro's Setup/Configure device list. The recreated child's configuration was being replayed back to Configured/Running *before* its controller was registered with the host via `UpdateSubControllers`, so the host never observed the NotConfigured -> Configured transition that Configure Pro's device list relies on. The replay now happens after host registration, matching the ordering used for newly-discovered devices.

- Fixed a bug where a power strip's individual child outlets (e.g. KP303 plugs) could show Offline/"Driver Not Loaded" in Configure Pro and the touchscreen UI after a driver reload. `PersistManagedDeviceCache` was rebuilding each cache entry's immutable fields without carrying over `ChildId`, so every cache rewrite silently dropped which physical child on the strip a given controllerId represented. On the next reload the recreated descriptor had `ChildId=null`, causing it to resolve its identity from the strip's own root alias instead of its own child alias/serial - which the host then treated as a mismatched/unrecognized device. `ChildId` is now preserved on every cache persist.

- Fixed the same strip-child-outlet identity bug for on-disk caches written *before* the fix above: those files still have `ChildId=null` baked in from prior rewrites, so simply stopping future drops was not enough to recover already-corrupted entries. `TryCreateCachedDescriptorAndConfiguration` now recovers a missing `ChildId` from the deterministic `device_{parentDeviceId}_{childId}` shape of a strip child's controllerId and persists the recovered value back to the cache, self-healing existing installs without requiring the cache file to be deleted manually.

## [1.2.0](https://github.com/oznetmaster/KasaTapoCrestronDriver/releases/tag/v1.2.0) — 2026-08-22

- Updated to `KasaTapoClient` 1.3.1, which negotiates device capabilities (e.g. brightness) directly from each device's SMART component list instead of relying solely on its device type.

- Fixed a discovery/classification bug so brightness-capable devices that don't classify as a `Dimmer` device type are still correctly published as dimmable lights: `P135` (a dimmable smart plug) and `KS240` (a dimmer wall switch/fan controller) are now always surfaced as `Dimmable`, regardless of the `Treat Plugs As Lights` setting.

- `WallSwitch`-classified devices are now always treated as supported light loads (previously gated in some code paths the same way plugs are); this release does not yet support treating a wall switch as a plain switched-outlet control.

## [1.1.0](https://github.com/oznetmaster/KasaTapoCrestronDriver/releases/tag/v1.1.0) — 2026-07-30

First general availability release.

- Crestron Home platform driver for TP-Link Kasa and Tapo smart lights: a single driver instance discovers devices on the local network and publishes each as a managed child light entity.

- Local-only device access: devices are discovered and controlled directly over the local network. No Tapo or Kasa cloud account is used or required.

- Includes an optional, SSH-based workaround (`ProcessorBaselineCoordinator`) for a Crestron Home processor defect in which the `lightTunable:mode` property has no effect, which can also cause the UI to initialize incorrectly at startup. See [`docs/ProcessorBaselineWorkaround.md`](docs/ProcessorBaselineWorkaround.md) for details.

- Distributed as a NuGet package containing the driver `.pkg`, installable via the Crestron Home Driver Feed Installer.

## 1.0.0-preview — 2026-07-30

Initial public preview release.

- Crestron Home platform driver for TP-Link Kasa and Tapo smart lights: a single driver instance discovers devices on the local network and publishes each as a managed child light entity.

- Local-only device access: devices are discovered and controlled directly over the local network. No Tapo or Kasa cloud account is used or required.

- Includes an optional, SSH-based workaround (`ProcessorBaselineCoordinator`) for a Crestron Home processor defect in which the `lightTunable:mode` property has no effect, which can also cause the UI to initialize incorrectly at startup. See [`docs/ProcessorBaselineWorkaround.md`](docs/ProcessorBaselineWorkaround.md) for details.

- Distributed as a NuGet package containing the driver `.pkg`, installable via the Crestron Home Driver Feed Installer.

## 1.0.001.0001 — 2026-07-01

- Improved driver reload behavior by making child-device activation nonblocking from Crestron child configuration callbacks.

- Republished cached managed child devices early during startup so installed child devices can reattach after reload.

- Kept physical device connection and state initialization in the background, allowing the platform driver to come online while child devices finish connecting.

- Added logging around discovery, cache seeding, child configuration status, activation, and startup connection timing.
