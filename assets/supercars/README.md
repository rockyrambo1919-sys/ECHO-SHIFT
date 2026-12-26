# ECHO SHIFT — Supercar asset catalog

This branch is the isolated foundation for replacing placeholder cars with the supplied GLB vehicles. The existing Android/Capacitor release branch is intentionally untouched.

## Import status

The supplied archive `supercars.zip` was inspected. It contains nine binary glTF 2.0 models with embedded colour/normal textures and separate wheel nodes. The models are catalogued here; they are **not yet wired into the live renderer or APK**.

| Asset | Display name | Triangles | Approx. GLB size |
|---|---|---:|---:|
| wedge-supercar.glb | Wedge Supercar | 130,450 | 3.8 MB |
| gt-race-supercar.glb | GT Race Supercar | 127,209 | 3.8 MB |
| electric-hypercar.glb | Electric Hypercar | 131,880 | 3.8 MB |
| electric-super-gt.glb | Electric Super GT | 124,867 | 3.5 MB |
| v12-grand-tourer.glb | V12 Grand Tourer | 131,056 | 3.8 MB |
| front-engine-track-supercar.glb | Front-Engine Track Supercar | 130,987 | 3.8 MB |
| american-v8-supercar.glb | American V8 Supercar | 143,721 | 4.0 MB |
| four-door-super-saloon.glb | Four-Door Super Saloon | 143,049 | 3.8 MB |
| super-suv.glb | Super SUV | 152,451 | 4.2 MB |

## Runtime integration requirements

- Keep the existing Capacitor Android packaging and release/update path intact while the vehicle renderer is developed.
- Use a glTF 2.0 loader; do not recreate the supplied vehicles from primitives.
- Preserve the source model materials and textures.
- Keep the four wheel nodes independently addressable for steering/rotation.
- Add a low-detail or cached garage preview path for mobile memory/performance.
- Verify every asset loads on the target Android device before enabling it in a race.
- Do not publish a new APK until the garage, race renderer, touch/tilt controls and update flow have been checked together.

## Coordinate system

The source pack documents metres, +Y up, vehicle front +Z, and origin at ground level. Wheel node names: `Wheel_FL`, `Wheel_FR`, `Wheel_RL`, `Wheel_RR`; steering node: `Steering_Wheel`.
