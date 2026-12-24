# Orbit Odyssey

Game eksplorasi luar angkasa 3D untuk iPhone dan iPad, dibangun dengan **Swift, SwiftUI, RealityKit, dan simd**. Semua model, tekstur, dan suara dibuat secara prosedural; tidak ada aset berhak cipta.

## Requirements

- iOS 18.0 atau lebih baru
- iPhone/iPad dengan dukungan RealityKit (A9 ke atas)
- Xcode 16+ untuk build lokal
- Orientasi landscape

## Menjalankan

```bash
xcodegen generate
open OrbitOdyssey.xcodeproj
```

Pilih target `OrbitOdyssey`, destination iPhone asli, lalu **Run**. Untuk iPhone asli, aktifkan Developer Mode dan pilih tim Apple kamu di **Signing & Capabilities**.

## GitHub Actions

Push ke `main` membangun IPA unsigned memakai runner macOS. Asset tersedia di tab **Actions**. Tag `v*` juga membuat GitHub Release berisi IPA dan checksum.

IPA **unsigned** tidak bisa dipasang langsung seperti APK. Gunakan Xcode untuk signing dengan Apple ID gratis atau akun Apple Developer, lalu install lewat TestFlight/App Store Connect atau distribusi internal.

## License

Kode game ini menggunakan MIT License. Model dan tekstur prosedural dibuat khusus untuk proyek ini.
