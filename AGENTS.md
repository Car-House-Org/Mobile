# CarHouse Mobile App Rules

## Architecture
- Use Feature-First architecture under `lib/features/<feature_name>/`.
- Each feature should be organized into `data`, `logic` (Cubit + States), and `presentation` (screens + widgets).
- Shared UI components go in `lib/core/widgets/`.

## State Management & Routing
- Use `flutter_bloc` (Cubit) with `equatable` for state management.
- Use `go_router` for navigation defined in `lib/core/routing/`.

## UI & Theming
- Never hardcode colors or text styles. Always use `Theme.of(context)` and `AppColors` / `AppTextStyles` from `lib/core/theme/`.
- Support both Light and Dark themes cleanly.
- Use `flutter_screenutil` (`.w`, `.h`, `.sp`, `.r`) for responsive sizing.
- Use `iconsax_plus` (`IconsaxPlusLinear`, `IconsaxPlusBold`, `IconsaxPlusBroken`) for all UI icons instead of default Material `Icons`.

## Memory & Token Optimization Rules
- **Check Memory First:** At the start of any new chat or task, call `search_nodes` or `read_graph` from the `memory` MCP server to retrieve project architecture, completed features, and file paths instead of scanning the codebase.
- **Update Memory on Completion:** After finishing any feature, architectural change, or bug fix, record the updated state using `create_entities` / `add_observations` in the `memory` MCP server so future sessions don't need to re-read modified files.
- **Minimal Reads:** Read only the specific lines or functions needed for the current task. Never read entire large files unless explicitly requested.


## Code Style
- Always use package imports (`package:<app_name>/...`) instead of relative imports (`../`).
- Do not add code comments unless explicitly requested.
- Keep widgets modular; extract reusable parts into separate widget classes instead of long build methods.
- All booking logic is floor-based (users select a parking floor, never a specific spot).
