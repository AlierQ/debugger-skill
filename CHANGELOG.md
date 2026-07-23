# Changelog

All notable changes to this project will be documented in this file.

## [1.0.0] — Unreleased

### Added
- Initial release: universal debugging methodology for AI coding agents
- Six-phase systematic workflow: Context → Reproduce → Root Cause → Design → Implement → Validate
- Trigger rules with three signal types (Explicit, Implicit, Contextual)
- Special scenario handling (insufficient info, intermittent bugs, performance, environment, multiple issues)
- Annotated walkthroughs (runtime error, logic error, environment issue, intermittent bug)
- Debug report output template
- Bilingual README (English / 中文) with language switcher

### Changed
- Renamed workflow from "Five-Phase" to "Six-Phase" (Phase 1–6)
- Moved detailed procedures to `references/` with mandatory-load instruction
- Inline output template replaced with reference to `templates/debug-report.md`
- Skill Collaboration table rewritten with conditional, generic language
- Removed Backup/Mark step from Implement phase; backup only on explicit user request
- README stripped of methodology duplication; now points to SKILL.md
- README dependency claim revised: diagnostic tools are suggested contextually, not required

### Fixed
- `package.json` placeholders replaced with actual values
- Examples now consistently follow all six phases with expanded Design Fix sections
- Phase cross-references updated throughout all files
