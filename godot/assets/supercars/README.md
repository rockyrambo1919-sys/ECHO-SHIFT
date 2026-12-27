# ECHO SHIFT – Supercar model integration

The game loader is prepared to use the following supplied GLB models when they are present in this folder:

| Garage slot | Model file | Vehicle |
|---|---|---|
| 1 | `gt-race-supercar.glb` | GT Race Supercar |
| 2 | `super-suv.glb` | Ruby Red Super SUV |
| 3 | `electric-hypercar.glb` | Electric Hypercar |

Copy the GLB files from the user's `supercars.zip` into this folder. Godot 4 imports GLB scenes automatically. The loader keeps the existing procedural car as a fallback until the GLB files are present.

## Attribution

Models by vinish.dev, from https://vinish.dev/free-3d-models/supercars/, licensed under Creative Commons Attribution 4.0 (CC BY 4.0). Models are included only when their original GLB files are added. No model binaries are stored in this commit.
