# OCCT 8.0.2 SDK

CI builds a standalone, relocatable OCCT 8.0.2 SDK for macOS arm64, Linux x86_64 and Windows x86_64. Assets are published under `sdk-occt-8.0.2`; each archive has a matching `.sha256` file. Consumers of the Gmsh C++ API use the OCCT archive from the same paired release, `sdk-occt-gmsh-8.0.2-4.15.2`.

## Source and build configuration

- Upstream: [Open-Cascade-SAS/OCCT](https://github.com/Open-Cascade-SAS/OCCT), release tag `V8_0_2`, commit `83f9abe9477af36e4ca218e1468068aed052779f`.
- Release build, shared libraries. `Draw`, `Visualization` and `DETools` are disabled; FreeType and Xlib are disabled. Rendering belongs to VTK, and the SDK does not need OCCT's interactive Draw harness or standalone exchange utilities.
- The SDK retains OCCT's default Foundation, Modeling Data, Modeling Algorithms, Data Exchange and Application Framework toolkits. CMake computes toolkit dependencies and emits its exported `OpenCASCADE` package from the configured modules; no individual modeling toolkit is removed from that graph.

These retained layers cover Panta's planned injection-molding CAE workflows:

- **Foundation** (`TKernel`, `TKMath`): core types, geometry primitives, containers, math, persistence and platform services used throughout OCCT.
- **Modeling Data** (`TKGeomBase`, `TKBRep`): B-rep topology and geometry, units, shape representation, and the data model used by STEP and XCAF.
- **Modeling Algorithms** (`TKShHealing`, `TKTopAlgo`, `TKBO`, `TKBool`, `TKOffset`): shape healing/repair and sewing; Boolean fuse/cut/common and splitting for cavity, runner and gate construction; offset and intersection operations for mold surfaces and cooling-channel routing.
- **Data Exchange + Application Framework**: STEP import/export and XCAF document, product, color, layer and metadata handling. XCAF is kept to leave room for richer manufacturing-model inspection.

The module boundary is intentionally kept at these whole functional families. Their exported CMake package may pull additional toolkits through upstream dependencies; trimming individual toolkits without configuring and validating all three platforms risks a broken exported package. `Draw`, standalone `Visualization` and `DETools` remain excluded. `USE_FREETYPE=OFF` and `USE_XLIB=OFF` avoid those optional external dependencies; `USE_TBB` and `USE_OPENGL` remain at upstream defaults unless required by the selected module configuration.

## License

OCCT is redistributed under LGPL-2.1 with the OCCT exception. License texts are in `share/licenses/OCCT/` in each archive. Source is available from the upstream tag above.

## Verification

The workflow configures an installed-SDK consumer using the exported `OpenCASCADE` package and checks the Foundation, Modeling Data, healing, topology, Boolean, offset, STEP and XCAF targets before packaging. These target names are checked against the 8.0.2 toolkit families. Linux artifacts are built on Ubuntu 24.04 / GCC 13 (glibc 2.39 baseline). macOS arm64 uses deployment target 13.0.
