# WADE PRIVATE — compiler support repair

This revision restores the Swift support declarations referenced by ContainerStore.swift:
- AppDisplayNamePolicy
- ContainerDiscoveryMerger
- LaunchServicesCandidateExtractor
- ContainerBundleCandidateResolver
- ApplicationBundleMetadata and ApplicationBundleMetadataReader

It also adds the FileDocumentPicker UIKit bridge used by PatchProjectEditorView.swift.

The supplied source archive was inspected and the missing symbols were absent. This repair is source-level; a full iOS/Xcode build must still be run by GitHub Actions on macOS to confirm compiler compatibility and reveal any further diagnostics.
