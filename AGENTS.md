# ECHO SHIFT — Agent instructions

## Mission
Develop ECHO SHIFT into a polished, original 3D arcade racing game for Android, with the ambition of a premium arcade racer. Work in small, testable milestones. Do not claim production quality or completed features that are not implemented and verified.

## Repository and engine
- Work on branch: `godot-3d-engine`.
- Native engine: Godot 4.3+, project directory: `godot/`.
- Main project: `godot/project.godot`.
- Current scene and gameplay are a prototype foundation. Existing placeholder geometry is not final art.
- Keep the project compatible with the GL Compatibility renderer and Android/mobile hardware.

## Development priorities
1. Make the driving feel genuinely good: acceleration, braking, steering, grip, drift, nitro, camera follow and collision response.
2. Build a complete race loop: countdown, track boundaries, checkpoints, lap/time tracking, finish state and restart.
3. Add AI opponents and meaningful race difficulty.
4. Replace placeholder visuals with optimized, properly licensed assets; create a cohesive visual identity and readable mobile HUD.
5. Add audio, garage/car selection, upgrades and progression.
6. Verify Android export and provide a tested APK artifact when possible.

## Working rules
- Inspect the existing project before changing it; preserve working features.
- Prefer complete playable features over decorative mockups or menu-only placeholders.
- Do not use copyrighted game assets, trademarks, music or ripped models. Use original or permissively licensed assets and record their licenses.
- Optimize for Android: sensible polygon counts, texture sizes, draw calls, memory and touch controls.
- Avoid adding large dependencies without need.
- Never commit secrets, signing keys or credentials.
- Do not change project renderer or engine version without explaining why.
- Make changes on this branch, commit coherent milestones, and summarize changed files, implemented behavior, test results and remaining issues.
- If a requirement cannot be completed in the current environment, state the blocker instead of pretending it is done.

## Validation
From the repository root:
- Import: `godot --headless --editor --path godot --quit`
- Headless smoke test: `godot --headless --path godot --quit-after 5`
- Android export workflow: `.github/workflows/android-apk.yml`
Run relevant checks after each meaningful change. Fix regressions before moving on.
