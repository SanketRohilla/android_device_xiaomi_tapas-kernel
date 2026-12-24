# android_device_xiaomi_tapas-kernel

Prebuilt Linux 7.3.11 kernel, device tree blobs, and split Stage-1 / Stage-2 kernel modules for **Xiaomi Redmi Note 12 4G (`tapas` / `topaz`, SM6225)** targeting AOSP 17 / LineageOS 24.0.

## Provenance

- **Kernel Source:** `SanketRohilla/android_kernel_xiaomi_sm6225_7.3`
- **Branch:** `cronoxremix-7.3.11`
- **Tag:** `v7.3.11-cronoxremix-v1.0`
- **Commit:** `ac8e8fd2040d4c14025f4526113ce4b1df1fd33c`
- **Variant:** `noksu` (`ThinLTO`, AOSP build)
- **Kernel Release:** `7.3.11-cronoxremix-v1.0`
- **DTB (`dtb.img`):** Extracted cleanly from stock `OS2.0.210.0.VMTMIXM` `vendor_boot.img` (1,305,239 bytes, 6 FDT entries)
- **DTBO (`dtbo.img`):** Stock-equivalent `dtbo.img` from CI prebuilts (8,388,608 bytes)

## Checksums (SHA256)

```text
ff55c78c7ece541838c32b457088cff02ca9870d8902297c6c605bc8075d60aa  Image
4807f4f9e8a59223ee68da71c15d1d97ffc4cdc0194e63477d4ac933ceb85fc  dtb.img
dbe328e72baa9f6bfe369d0f3eff26dc09f70ef327bd415669e758fbca2819a3  dtbo.img
```

## Module Layout

- `modules/stage1/`: **192** `.ko` modules for `vendor_boot` (`first_stage_mount` + recovery), with `modules.load` (81 entries) and `modules.load.recovery` (192 entries).
- `modules/stage2/`: **351** `.ko` modules for `vendor_dlkm`, with `modules.load` (344 entries) and deduplicated `modules.blocklist`.

## Refreshing from CI

```bash
./sync-from-ci.sh /path/to/ci-output-dir [~/android_kernel_xiaomi_sm6225_7.3]
```
