# 7/12/2026
- Added new classes ColorMap and HueColor to the fmt folder to convert from/to RGB/colormap entvar.

# 28/11/2026
- Added Player::ClientPrediction utility to get client's latency and sync temporary entities.
- Added ft::HUE namespace to convert RGB to/from HUE color (Player colormap entvar)

# 24/11/2026
- Added Player::ScreenFade class builder for ease of use of concurrent screen fade effects with additional settings.

# 05/11/2026
- Added a case-sensitive option at String::from_bool
- Added a new class Entity/Entity which is a wrapper to EHandle for ease of use

# 02/11/2026
- Add Server::IsFacing and Entity::IsFacing due to CBasePlayer::IsFacing not working propertly.
- Add Server::FreeEdicts to know when to not spawn entities.
- Add Player::MultiTouch iterator to know which players are touching a entity.

# 01/11/2026
- Added tooling to format all AngelScript files with four-space indentation, normalized line endings, and MIT license headers.
- Added complete and selective dependency inlining with JSON or comma-separated include lists.
- Added recursive include resolution with duplicate prevention and protection for dependencies still required by non-inlined scripts.
- Added inline markers and comment stripping for submodule scripts while preserving project script comments.
- Added cleanup of unused submodule files, inlined files, and empty directories for packaging.
- Added a reusable GitHub Actions template for initializing and using the submodule.

# 29/10/2026
- Created Logger V1

# 20/10/2026
- Formated and fixed all files.
- Added "core" scripts including everything in their respective category.
- Added doxygen to [ChatColor](Player/ChatColor.as)
- Move all utility scripts from https://github.com/Mikk155/Sven-Co-op
