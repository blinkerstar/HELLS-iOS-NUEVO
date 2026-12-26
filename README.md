# WADE PRIVATE

WADE PRIVATE is an iOS application with a license gate, profile and device settings, and a built-in collection of seven `.3105` patches in the **Funciones** section.

## Included patches

### FUNCIONES — HS
- Hs alto
- Hs legit
- Hs bajo
- Hs magic
- Hs pecho

### FUNCIONES — HS SALAS
- Hs magic (lados) v2
- Hs legit (lados) v2
- Hs bajo v2
- Hs alto 90% v2
- Hs alto/bajo (salas)

### FUNCIONES — HS + ANTENA
- Hs bajo-antena
- Hs pecho-antena

### NUEVOS PATCHES
- Olas colores v1
- Olas colores v2
- Marihuana v1
- Blando oled v1
- Olas rosadas v1

The five HS SALAS packages are bundled as `.3105` resources and appear in the requested order. The former `Hs Cuello` package is now displayed and bundled as `Hs bajo`.

## App sections

- **Funciones:** HS, HS SALAS, HS + ANTENA, the existing NUEVOS PATCHES, and patch project management.
- **Configuración:** profile, license status, device information, and appearance.

## Build

The GitHub Actions workflow is `.github/workflows/build-ipa.yml`. It builds the `WADE PRIVATE` scheme and publishes an unsigned `WADE-PRIVATE.ipa` artifact.

Open `"WADE PRIVATE.xcodeproj"` with Xcode on macOS to build locally.
