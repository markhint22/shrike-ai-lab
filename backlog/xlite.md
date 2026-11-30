# xlite — RELEASE-READINESS backlog (27B-friendly GDScript/GUT), release-blockers FIRST
# TOP blockers: crash guards (corrupt save_version) + economy bugs (negative spend grants credits)
# + soft-lock guards. battle.gd and mission_select.gd are HARD-BANNED for the fleet (Claude only).

# --- next-year roadmap decomposition (2026-09-05): tutorial + content expansion + release ---

# --- platform-completion pure-logic (2026-09-05): desktop/mobile/steam helpers + tests ---

# --- refill (2026-09-05): pure-logic coverage + new testable helper modules (not battle.gd/mission_select.gd) ---

# --- refill 2026-09-06: new self-contained pure GDScript modules + GUT tests (landable) ---

# --- refill 2026-09-06: more pure GDScript modules + GUT tests (self-verifying) ---

# --- COMPETITIVE 2026-09-06: xlite vs Into the Breach — telegraphed enemy intents (their signature) + no-pay-to-wait ---
# Full-information / telegraphed enemy moves — the defining Into the Breach feature xlite lacks



# --- 27B-decomposed from roadmap [2026-09-07]: Telegraphed enemy intents (Into-the-Breach signature): planned target, threat overlay, int (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-07]: Wire pure combat predicates into battle.gd (suppression, overwatch, flanking, friendly-fir (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-08]: Save/load hardening + settings + UX polish {cat: game; size: M; multifile: yes; research:  (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-10]: Fog-of-war follow-through (base is done, this is the remainder): (1) land the patrol-enemy (review + tweak) ---
# NOTE (2026-09-10): the planner decomposed this from the SERVER's overnight/feature clone, which didn't
# yet have the patrol-AI work that already shipped on claude/feature -> develop (_enemy_can_see_a_player/
# _patrol_step in battle.gd, MissionData.enemy_patrol_routes, tests/test_battle_patrol.gd,
# tests/test_mission_data_patrol_route.gd - all real and tested). Removed 7 duplicate items that would
# have rebuilt the same feature as new patrol_ai.gd/enemy_sight-adjacent files once overnight/feature
# catches up to develop. Kept only the genuinely still-open piece: per-archetype sight range - but split
# so the fleet only gets the standalone-file half; battle.gd is in .queue-hard-banned-files (mechanical
# enforcement in run_overnight.sh discards the WHOLE cycle if a commit touches it), so wiring
# EnemySight.get_range into battle.gd's actual usage site is Claude-only, noted in OVERNIGHT_PROGRESS.md's
# hard-ban section instead of left here where the fleet would burn a guaranteed-discarded cycle on it.

# --- 27B-decomposed from roadmap [2026-09-10]: Mission variety + campaign arc — Adopt Into the Breach's model: a small fixed set of ~6 ob (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-10]: Roster depth: classes, abilities, synergy, upgrades — Ship 4-6 mechanically distinct class (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-10]: Desktop release (Steam/itch) prep — Steam: create Steamworks account, pay the $100 Steam D (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-10]: Mobile port (Android first) — touch controls, safe-area — Remap desktop trackpad pinch-zoo (review + tweak) ---
- [x] (implemented via manual staged-pipeline test 2026-09-14, see scripts/battle/touch_move.gd) [T1] scripts/battle/touch_move.gd — Add static function `validate_move_target(cell: Vector2i, unit_pos: Vector2i, move_range: int, obstacles: Array[Vector2i]) -> bool` that checks if a tapped cell is within range and not blocked, for tap-to-move logic. VERIFY: `godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests/unit/test_touch_move.gd -gexit` passes with grid pathfinding edge cases. (cat:godot; multifile:no)

# --- 27B-decomposed from roadmap [2026-09-13]: Ability synergy/combo tags — pure two-ability combo detection for the roster-depth epic: n (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-13]: Per-class perk/upgrade tier data — new scripts/roster/class_perks.gd (class_name ClassPerk (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-13]: Partial-success degraded reward calc — new scripts/battle/partial_success_reward.gd (class (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-13]: Objective failure predicate — new scripts/mission/objective_failure.gd (class_name Objecti (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-13]: Campaign branch-point resolver — new scripts/mission/campaign_branch.gd (class_name Campai (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Extract misplaced Steam/UI helpers out of accuracy_curve.gd — scripts/battle/accuracy_curv (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: New difficulty_scaling.gd (Easy/Normal/Hard multiplier, pure calc) — verified via read tha (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Achievement registry: add milestones for systems that already exist but aren't tracked — s (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: New itch_readiness_check.gd (fills a verified asymmetry with the Steam release checklist)  (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: New player_stats_validator.gd (mirrors the existing EnemyStatsValidator/AbilityStatsValida (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Mission validator: terrain theme + turn-limit checks — scripts/mission/mission_validator.g (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Injury recovery: progress percentage — scripts/roster/injury_recovery.gd (verified via rea (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Input remapper: detect duplicate key bindings — scripts/settings/input_remapper.gd (verifi (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Codex: tech entries missing their reveal key/wrapper — scripts/codex/codex_data.gd (verifi (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Loot tier: minimum-level lookup (inverse of loot_tier) — scripts/battle/loot_tier.gd (veri (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Shield absorb: remaining shield after a hit — scripts/battle/shield_absorb.gd (verified vi (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Cooldown: turns-remaining counter — scripts/units/cooldown.gd (verified via read, 5 lines) (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: TieBreaker highest-id tie-break helper — scripts/battle/tie_breaker.gd (verified via read, (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: RageMeter UI progress percent — scripts/battle/rage_meter.gd (verified via read, 11 lines) (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: GrenadeArc remaining-reach indicator — scripts/battle/grenade_arc.gd (verified via read, 7 (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: ZoneOfControl overlap-cells (contested tiles) — scripts/grid/zone_of_control.gd (verified  (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: UpkeepCost: actual-payable-amount helper (dedupes RosterManager's inline clamp) — scripts/ (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-19]: MultiObjective: progress ratio (multi-objective counterpart to Objective.progress_ratio) — (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-19]: TileCost: remaining move-budget after a path — scripts/grid/tile_cost.gd (verified via rea (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-19]: TurnOrder: previous-actor lookup (reverse of next_actor_id) — scripts/turn/turn_order.gd ( (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-20]: ApPool: fill percentage for an AP-bar UI — scripts/units/ap_pool.gd (verified via read, 17 (review + tweak) [feat:xlite-20260920-appool-fill-percentage-for-an-ap-bar-ui-] ---

# --- 27B-decomposed from roadmap [2026-09-20]: Extraction: percent of squad extracted (feeds the existing "full_squad_extraction" achieve (review + tweak) [feat:xlite-20260920-extraction-percent-of-squad-extracted-fe] ---

# --- 27B-decomposed from roadmap [2026-09-20]: Grid: dedupe two identical Manhattan-distance implementations — scripts/grid/manhattan.gd  (review + tweak) [feat:xlite-20260920-grid-dedupe-two-identical-manhattan-dist] ---









# --- Claude-decomposed from roadmap [2026-09-22]: Dedupe scripts/battle/upkeep.gd (orphaned duplicate of UpkeepCost.amount_payable) ---

# --- Claude-decomposed from roadmap [2026-09-22]: XpCurve level-for-xp inverse lookup — scripts/units/xp_curve.gd ---

# --- Claude-decomposed from roadmap [2026-09-22]: CritOdds bonus-needed-for-guaranteed-crit — scripts/battle/crit_odds.gd ---

# --- Claude-decomposed from roadmap [2026-09-22]: BurstFire hit-percent-needed-to-kill — scripts/battle/burst_fire.gd ---

# --- Claude-decomposed from roadmap [2026-09-22]: ArmorPen damage-reduced-percentage — scripts/battle/armor_pen.gd ---

# --- Claude-decomposed from roadmap [2026-09-22]: SlotName index-from-label inverse — scripts/save/slot_name.gd ---

# --- Claude-decomposed from roadmap [2026-09-22 deep pass]: CoverValue cover-tier-needed-for-target-defense — scripts/battle/cover_value.gd ---

# --- Claude-decomposed from roadmap [2026-09-22 deep pass]: DodgeChance agility-needed-for-target-dodge — scripts/battle/dodge_chance.gd ---

# --- Claude-decomposed from roadmap [2026-09-22 deep pass]: SalvageValue total-scrap-for-a-tiered-batch — scripts/battle/salvage_value.gd ---

# --- Claude-decomposed from roadmap [2026-09-22 deep pass]: ExecuteThreshold percent-above-threshold — scripts/battle/execute_threshold.gd ---

# --- Claude-decomposed from roadmap [2026-09-22 deep pass]: HeightDamage levels-needed-for-bonus — scripts/battle/height_damage.gd ---

# --- Claude-decomposed from roadmap [2026-09-22 deep pass]: StatGrowth levels-needed-for-stat — scripts/roster/stat_growth.gd ---

# --- Claude-decomposed from roadmap [2026-09-22 deep pass]: ReloadCost ap-after-reload — scripts/battle/reload_cost.gd ---

# --- Claude-decomposed from roadmap [2026-09-22 deep pass]: ThreatPreview is_threatened — scripts/battle/threat_preview.gd ---

# --- Claude-decomposed from roadmap [2026-09-22 deep pass]: Hazard damage-over-turns — scripts/mission/hazard.gd ---

# --- Claude-decomposed from roadmap [2026-09-22 deep pass]: CounterAttack remaining-ap-after-counter — scripts/battle/counter_attack.gd ---

# --- Claude-decomposed from roadmap [2026-09-22 deep pass]: DamageFalloff falloff-percent — scripts/battle/damage_falloff.gd ---

# --- Claude-decomposed from roadmap [2026-09-22 deep pass]: Lifesteal overheal-wasted — scripts/battle/lifesteal.gd ---

# --- Claude-decomposed from roadmap [2026-09-22 deep pass]: StreakBonus hits-to-cap — scripts/battle/streak_bonus.gd ---

# --- Claude-decomposed from roadmap [2026-09-22 deep pass]: DamageVariance roll-percent-of-range — scripts/battle/damage_variance.gd ---

# --- Claude-decomposed from roadmap [2026-09-22 deep pass]: CoverDegradation durability-percent — scripts/battle/cover_degradation.gd ---

# --- Claude-decomposed from roadmap [2026-09-22 deep pass]: SpiralCells filled-area — scripts/grid/spiral_cells.gd ---

# --- Claude-decomposed from roadmap [2026-09-22 deep pass]: Catapult is-out-of-range — scripts/battle/catapult.gd ---

# --- Claude-decomposed from roadmap [2026-09-22 deep pass]: Dead-code delete FlankBonus.get_bonus() — scripts/battle/flank_bonus.gd ---

# --- Claude-decomposed from roadmap [2026-09-22 deep pass]: Dead-code delete Destructible.is_destructible_obstacle() — scripts/battle/destructible.gd ---

# --- Claude-decomposed from roadmap [2026-09-22 deep pass]: Dedupe retire scripts/units/xp_curve.gd (full duplicate of XpCalc) ---

# --- 27B-decomposed from roadmap [2026-09-28]: Enemy faction enum + themed archetype re-skin (MACHINE/MUTANT) — the design direction from (review + tweak) [feat:xlite-20260928-enemy-faction-enum-themed-archetype-re-s] ---

# --- 27B-decomposed from roadmap [2026-09-28]: Equipment/Loadout stat-modifier system (new economy sink + progression axis) — add new scr (review + tweak) [feat:xlite-20260928-equipment-loadout-stat-modifier-system-n] ---

# --- 27B-decomposed from roadmap [2026-09-29]: Mission Directives: per-mission modifier rolls (cheap combinatorial variety, no new author (review + tweak) [feat:xlite-20260929-mission-directives-per-mission-modifier-] ---

# --- 27B-decomposed from roadmap [2026-09-29]: MissionSummary: post-mission totals aggregator (composes 3 already-verified, currently-unw (review + tweak) [feat:xlite-20260929-missionsummary-post-mission-totals-aggre] ---

# --- 27B-decomposed from roadmap [2026-09-29]: Veteran Scars: permanent post-injury stat trade-off (fills the gap between "heals fully" a (review + tweak) [feat:xlite-20260929-veteran-scars-permanent-post-injury-stat] ---

# --- 27B-decomposed from roadmap [2026-09-29]: Squad Loadout Presets: save/recall a named 4-unit squad composition — add new scripts/rost (review + tweak) [feat:xlite-20260929-squad-loadout-presets-save-recall-a-name] ---

# --- 27B-decomposed from roadmap [2026-09-29]: Codex: faction lore category — add `static func faction_key(faction_name: String) -> Strin (review + tweak) [feat:xlite-20260929-codex-faction-lore-category-add-static-f] ---

# --- 27B-decomposed from roadmap [2026-09-29]: Achievements: faction-completionist milestones ("defeated every MACHINE archetype at least (review + tweak) [feat:xlite-20260929-achievements-faction-completionist-miles] ---

# --- 27B-decomposed from roadmap [2026-09-30]: LIVE BUG: fallen soldiers are never dropped from the roster and casualties are never detec (review + tweak) [feat:xlite-20260930-live-bug-fallen-soldiers-are-never-dropp] ---

# --- 27B-decomposed from roadmap [2026-09-30]: LIVE BUG: mid-battle autosave/resume corrupts enemy patrol routes — scripts/battle/battle. (review + tweak) [feat:xlite-20260930-live-bug-mid-battle-autosave-resume-corr] ---

# --- 27B-decomposed from roadmap [2026-09-30]: LIVE BUG: the mid-battle autosave is one global slot, not per save slot — battle.gd:2834 ` (review + tweak) [feat:xlite-20260930-live-bug-the-mid-battle-autosave-is-one-] ---

# --- 27B-decomposed from roadmap [2026-09-30]: Make SaveManager writes atomic with a one-deep backup — scripts/save/save_manager.gd:66-72 (review + tweak) [feat:xlite-20260930-make-savemanager-writes-atomic-with-a-on] ---

# --- 27B-decomposed from roadmap [2026-09-30]: Stop silently reseeding over a corrupt roster/tech save — roster_manager.gd `_load_roster` (review + tweak) [feat:xlite-20260930-stop-silently-reseeding-over-a-corrupt-r] ---

# --- 27B-decomposed from roadmap [2026-09-30]: TechManager never picks up balance changes or new techs for existing saves — `_save_techs` (review + tweak) [feat:xlite-20260930-techmanager-never-picks-up-balance-chang] ---

# --- 27B-decomposed from roadmap [2026-09-30]: Harden mid-battle resume against incomplete/older payloads — battle.gd `_try_resume_battle (review + tweak) [feat:xlite-20260930-harden-mid-battle-resume-against-incompl] ---

# --- 27B-decomposed from roadmap [2026-09-30]: Result banner shows gross credits while upkeep is silently deducted, and reward math is du (review + tweak) [feat:xlite-20260930-result-banner-shows-gross-credits-while-] ---

# --- 27B-decomposed from roadmap [2026-09-30]: Bleed-out deaths skip the morale hit that every other soldier death applies — `_kill_or_do (review + tweak) [feat:xlite-20260930-bleed-out-deaths-skip-the-morale-hit-tha] ---

# --- 27B-decomposed from roadmap [2026-10-01]: Remove dead `_shot_aim` and the obsolete aim-space suppression dock — battle.gd:2319 `_sho (review + tweak) [feat:xlite-20261001-remove-dead-shot-aim-and-the-obsolete-ai] ---

# --- 27B-decomposed from roadmap [2026-10-01]: Guard the repo's Godot .uid hygiene with a test and clean stragglers — `git ls-files` show (review + tweak) [feat:xlite-20261001-guard-the-repo-s-godot-uid-hygiene-with-] ---

# --- 27B-decomposed from roadmap [2026-10-03]: DamagePreview: add test for `calculate_projected_damage` + remove orphaned `intent_data` p (review + tweak) [feat:xlite-20261003-damagepreview-add-test-for-calculate-pro] ---

# --- 27B-decomposed from roadmap [2026-10-03]: LoadoutPreset: delete dead always-true stub — scripts/roster/loadout_preset.gd:3-4: `is_va (review + tweak) [feat:xlite-20261003-loadoutpreset-delete-dead-always-true-st] ---

# --- 27B-decomposed from roadmap [2026-10-03]: CellRing.ring_index: delegate to AoeFalloff.ring_of to eliminate duplicate Chebyshev-dista (review + tweak) [feat:xlite-20261003-cellring-ring-index-delegate-to-aoefallo] ---

# --- 27B-decomposed from roadmap [2026-10-03]: MissionDirective: add `armor_reduction_percent` and `is_stealth_required` for HEAVY_ARMOR  (review + tweak) [feat:xlite-20261003-missiondirective-add-armor-reduction-per] ---

# --- 27B-decomposed from roadmap [2026-10-03]: Scar: add `wound_severity_for_penalty` inverse of `stat_penalty_percent` — scripts/roster/ (review + tweak) [feat:xlite-20261003-scar-add-wound-severity-for-penalty-inve] ---

# --- 27B-decomposed from roadmap [2026-10-03]: Morale: add `morale_percent(current, cap)` UI bar helper — scripts/battle/morale.gd has `m (review + tweak) [feat:xlite-20261003-morale-add-morale-percent-current-cap-ui] ---

# --- 27B-decomposed from roadmap [2026-10-03]: Resistance: add `is_resistant` and `is_weak` predicates mirroring `is_immune` — scripts/ba (review + tweak) [feat:xlite-20261003-resistance-add-is-resistant-and-is-weak-] ---

# --- 27B-decomposed from roadmap [2026-10-03]: StatusModifiers: add `is_stunned` and `is_slowed` predicates — scripts/units/status_modifi (review + tweak) [feat:xlite-20261003-statusmodifiers-add-is-stunned-and-is-sl] ---

# --- 27B-decomposed from roadmap [2026-10-03]: Momentum: add `tiles_for_max_bonus(per_tile, cap)` inverse of `charge_bonus` — scripts/bat (review + tweak) [feat:xlite-20261003-momentum-add-tiles-for-max-bonus-per-til] ---

# --- 27B-decomposed from roadmap [2026-10-03]: HitOdds: add `aim_bonus_needed(cover_tier, flanked, target_pct, height_bonus)` inverse of  (review + tweak) [feat:xlite-20261003-hitodds-add-aim-bonus-needed-cover-tier-] ---

# --- 27B-decomposed from roadmap [2026-10-03]: Dead-code: delete `DamagePreview.calculate_projected_damage` — Resolves the roadmap's flag (review + tweak) [feat:xlite-20261003-dead-code-delete-damagepreview-calculate] ---

# --- 27B-decomposed from roadmap [2026-10-03]: Dead-code: delete `Suppression.is_suppressed` and `has_suppression_tag` — `scripts/battle/ (review + tweak) [feat:xlite-20261003-dead-code-delete-suppression-is-suppress] ---

# --- 27B-decomposed from roadmap [2026-10-03]: Dead-code: delete INERT `Elevation` class — `scripts/battle/elevation.gd` (17 lines, verif (review + tweak) [feat:xlite-20261003-dead-code-delete-inert-elevation-class-s] ---

# --- 27B-decomposed from roadmap [2026-10-03]: Misplaced: move `AimModifiers.validate_itch_channel_name` → `scripts/release/itch_readines (review + tweak) [feat:xlite-20261003-misplaced-move-aimmodifiers-validate-itc] ---

# --- 27B-decomposed from roadmap [2026-10-03]: `TurnLimit.percent_elapsed` — turn-progress-bar helper — `scripts/mission/turn_limit.gd` ( (review + tweak) [feat:xlite-20261003-turnlimit-percent-elapsed-turn-progress-] ---

# --- 27B-decomposed from roadmap [2026-10-03]: `LoadoutPreset.is_valid_preset` stub — implement no-duplicate validation — `scripts/roster (review + tweak) [feat:xlite-20261003-loadoutpreset-is-valid-preset-stub-imple] ---

# --- 27B-decomposed from roadmap [2026-10-03]: Dead-code: delete `Aoe.hit_percent_needed` — `scripts/battle/aoe.gd:30-35` has a `hit_perc (review + tweak) [feat:xlite-20261003-dead-code-delete-aoe-hit-percent-needed-] ---

# --- 27B-decomposed from roadmap [2026-10-03]: Dead-code: delete `InRange` class — `scripts/grid/in_range.gd` (7 lines, verified) has `in (review + tweak) [feat:xlite-20261003-dead-code-delete-inrange-class-scripts-g] ---

# --- 27B-decomposed from roadmap [2026-10-04]: Delete scripts/battle/elevation.gd — roadmap credits this deletion as done ([x] feat:xlite (review + tweak) [feat:xlite-20261004-delete-scripts-battle-elevation-gd-roadm] ---

# --- 27B-decomposed from roadmap [2026-10-04]: Delete scripts/grid/in_range.gd — same missed-deletion as elevation.gd: roadmap marks [x]  (review + tweak) [feat:xlite-20261004-delete-scripts-grid-in-range-gd-same-mis] ---

# --- 27B-decomposed from roadmap [2026-10-04]: Resistance: apply_with_immunity combinator — scripts/battle/resistance.gd (verified via re (review + tweak) [feat:xlite-20261004-resistance-apply-with-immunity-combinato] ---

# --- 27B-decomposed from roadmap [2026-10-04]: Equipment: is_valid_tier predicate (silent-failure guard) — scripts/roster/equipment.gd (v (review + tweak) [feat:xlite-20261004-equipment-is-valid-tier-predicate-silent] ---

# --- 27B-decomposed from roadmap [2026-10-04]: FlankSide: side_name label helper — scripts/battle/flank_side.gd (verified via read, 22 li (review + tweak) [feat:xlite-20261004-flankside-side-name-label-helper-scripts] ---

# --- 27B-decomposed from roadmap [2026-10-04]: MissionDirective: HEAVY_ARMOR and SILENT_KILL are pure stubs — scripts/mission/mission_dir (review + tweak) [feat:xlite-20261004-missiondirective-heavy-armor-and-silent-] ---

# --- 27B-decomposed from roadmap [2026-10-04]: Formation: min_pair_gap exposes value is_bunched hides — scripts/battle/formation.gd (veri (review + tweak) [feat:xlite-20261004-formation-min-pair-gap-exposes-value-is-] ---

# --- 27B-decomposed from roadmap [2026-10-04]: Capture: turns_to_struggle_free counter — scripts/battle/capture.gd (verified via read, 71 (review + tweak) [feat:xlite-20261004-capture-turns-to-struggle-free-counter-s] ---

# --- 27B-decomposed from roadmap [2026-10-04]: ApRefund: refund_overflow wasted-AP counter — scripts/battle/ap_refund.gd (verified via re (review + tweak) [feat:xlite-20261004-aprefund-refund-overflow-wasted-ap-count] ---

# --- 27B-decomposed from roadmap [2026-10-04]: Test: BattleSaveCodec unit test file — scripts/battle/battle_save_codec.gd (169 lines, ver (review + tweak) [feat:xlite-20261004-test-battlesavecodec-unit-test-file-scri] ---

# --- 27B-decomposed from roadmap [2026-10-04]: Dead-code: delete AccuracyCurve.get_build_metadata + its three test cases — scripts/battle (review + tweak) [feat:xlite-20261004-dead-code-delete-accuracycurve-get-build] ---

# --- 27B-decomposed from roadmap [2026-10-04]: Dead-code: delete now-superseded BattleResumeValidator class — scripts/battle/battle_resum (review + tweak) [feat:xlite-20261004-dead-code-delete-now-superseded-battlere] ---

# --- 27B-decomposed from roadmap [2026-10-04]: Wire ItchReadinessCheck.validate_itch_channel_name into itch_uploader.gd before upload — s (review + tweak) [feat:xlite-20261004-wire-itchreadinesscheck-validate-itch-ch] ---

# --- 27B-decomposed from roadmap [2026-10-04]: Dead-code: delete LineOfFire class — scripts/battle/line_of_fire.gd (verified via Read) ha (review + tweak) [feat:xlite-20261004-dead-code-delete-lineoffire-class-script] ---

# --- 27B-decomposed from roadmap [2026-10-04]: Dead-code: delete SpawnBudget class — scripts/battle/spawn_budget.gd (verified via Read) h (review + tweak) [feat:xlite-20261004-dead-code-delete-spawnbudget-class-scrip] ---

# --- 27B-decomposed from roadmap [2026-10-04]: Dead-code: delete WeightedPick.cumulative — scripts/battle/weighted_pick.gd:9-12 (verified (review + tweak) [feat:xlite-20261004-dead-code-delete-weightedpick-cumulative] ---

# --- 27B-decomposed from roadmap [2026-10-04]: Delete FlankSide dead class — `scripts/battle/flank_side.gd` (`side_of`, `is_rear`) has 0  (review + tweak) [feat:xlite-20261004-delete-flankside-dead-class-scripts-batt] ---

# --- 27B-decomposed from roadmap [2026-10-04]: Deduplicate AoeTargeting._chebyshev via GridDistance.chebyshev — `scripts/battle/aoe_targe (review + tweak) [feat:xlite-20261004-deduplicate-aoetargeting-chebyshev-via-g] ---

# --- 27B-decomposed from roadmap [2026-10-04]: HitBreakdown.breakdown missing base key — `scripts/battle/hit_breakdown.gd:5-12` builds a  (review + tweak) [feat:xlite-20261004-hitbreakdown-breakdown-missing-base-key-] ---

# --- 27B-decomposed from roadmap [2026-10-04]: Wire MissionDirective into MissionData validation — `scripts/mission/mission_directive.gd` (review + tweak) [feat:xlite-20261004-wire-missiondirective-into-missiondata-v] ---

# --- 27B-decomposed from roadmap [2026-10-04]: Wire SquadScore.missing_roles into roster_view warning label — `scripts/mission/roster_vie (review + tweak) [feat:xlite-20261004-wire-squadscore-missing-roles-into-roste] ---

# --- 27B-decomposed from roadmap [2026-10-04]: Delete UnitFaction dead enum class — `scripts/units/unit_faction.gd` defines `enum Faction (review + tweak) [feat:xlite-20261004-delete-unitfaction-dead-enum-class-scrip] ---

# --- 27B-decomposed from roadmap [2026-10-05]: Delete 8 orphaned .uid sidecars that cause test_uid_hygiene.gd to fail — `tests/test_uid_h (review + tweak) [feat:xlite-20261005-delete-8-orphaned-uid-sidecars-that-caus] ---

# --- 27B-decomposed from roadmap [2026-10-05]: Delete dead Scatter class — zero callers across all of scripts/ — `scripts/battle/scatter. (review + tweak) [feat:xlite-20261005-delete-dead-scatter-class-zero-callers-a] ---

# --- 27B-decomposed from roadmap [2026-10-05]: Delete dead SpawnSpread class — zero callers across all of scripts/ — `scripts/grid/spawn_ (review + tweak) [feat:xlite-20261005-delete-dead-spawnspread-class-zero-calle] ---

# --- 27B-decomposed from roadmap [2026-10-05]: Refactor Overwatch._chebyshev → GridDistance.chebyshev — `scripts/battle/overwatch.gd:45-4 (review + tweak) [feat:xlite-20261005-refactor-overwatch-chebyshev-griddistanc] ---

# --- 27B-decomposed from roadmap [2026-10-05]: Fix SCOUT missing from recruit button loop — `scripts/mission/roster_view.gd:107` iterates (review + tweak) [feat:xlite-20261005-fix-scout-missing-from-recruit-button-lo] ---

# --- 27B-decomposed from roadmap [2026-10-05]: Fix SquadScore.get_missing_roles_label str-on-int produces numeric strings — `scripts/batt (review + tweak) [feat:xlite-20261005-fix-squadscore-get-missing-roles-label-s] ---

# --- 27B-decomposed from roadmap [2026-10-05]: Implement MissionSummary.build() — `scripts/mission/mission_summary.gd` returns `{}` and ` (review + tweak) [feat:xlite-20261005-implement-missionsummary-build-scripts-m] ---

# --- 27B-decomposed from roadmap [2026-10-05]: Implement SpawnBudget.compute() — `scripts/battle/spawn_budget.gd` is a single-line placeh (review + tweak) [feat:xlite-20261005-implement-spawnbudget-compute-scripts-ba] ---

# --- 27B-decomposed from roadmap [2026-10-05]: Wire machine_completionist and mutant_completionist achievements — `scripts/steam/achievem (review + tweak) [feat:xlite-20261005-wire-machine-completionist-and-mutant-co] ---

# --- 27B-decomposed from roadmap [2026-10-05]: Wire KillPriority.score() to AI targeting or remove — `scripts/battle/kill_priority.gd` `s (review + tweak) [feat:xlite-20261005-wire-killpriority-score-to-ai-targeting-] ---

# --- 27B-decomposed from roadmap [2026-10-05]: Fix Damage.expected_damage floor inconsistency — `scripts/battle/damage.gd` `expected_dama (review + tweak) [feat:xlite-20261005-fix-damage-expected-damage-floor-inconsi] ---

# --- 27B-decomposed from roadmap [2026-10-05]: Remove dead enemy_pos parameter from EnemyIntent.generate_intent — `scripts/battle/enemy_i (review + tweak) [feat:xlite-20261005-remove-dead-enemy-pos-parameter-from-ene] ---

# --- 27B-decomposed from roadmap [2026-10-05]: Harden the roster save loader against corrupt scalar values — `scripts/roster/roster_manag (review + tweak) [feat:xlite-20261005-harden-the-roster-save-loader-against-co] ---

# --- 27B-decomposed from roadmap [2026-10-05]: Clamp the numeric fields of `RosterEntry` and coerce them on load — `scripts/roster/roster (review + tweak) [feat:xlite-20261005-clamp-the-numeric-fields-of-rosterentry-] ---

# --- 27B-decomposed from roadmap [2026-10-05]: Make the tech-tree loader reject corrupt and duplicate entries — `scripts/tech/tech_manage (review + tweak) [feat:xlite-20261005-make-the-tech-tree-loader-reject-corrupt] ---

# --- 27B-decomposed from roadmap [2026-10-05]: Cover the autosave validator's reject branches — `scripts/battle/battle_save_codec.gd:77-1 (review + tweak) [feat:xlite-20261005-cover-the-autosave-validator-s-reject-br] ---

# --- 27B-decomposed from roadmap [2026-10-05]: Remove the divergent, unused `XpCalc` XP curve so `RANKS` is the only one — `scripts/battl (review + tweak) [feat:xlite-20261005-remove-the-divergent-unused-xpcalc-xp-cu] ---

# --- 27B-decomposed from roadmap [2026-10-07]: Delete `KillPriority.get_target_priority_score` dead scene-coupled function — `scripts/bat (review + tweak) [feat:xlite-20261007-delete-killpriority-get-target-priority-] ---

# --- 27B-decomposed from roadmap [2026-10-07]: Fix `SquadScore._ROLE_NAMES` incomplete dict + wire label into roster_view + move ghost te (review + tweak) [feat:xlite-20261007-fix-squadscore-role-names-incomplete-dic] ---

# --- 27B-decomposed from roadmap [2026-10-07]: Delete `scripts/grid/manhattan_distance.gd` + `tests/test_manhattan_distance.gd` — `Manhat (review + tweak) [feat:xlite-20261007-delete-scripts-grid-manhattan-distance-g] ---

# --- 27B-decomposed from roadmap [2026-10-07]: `Momentum.tiles_to_charge` complement of live `is_charging` — `scripts/battle/battle.gd:21 (review + tweak) [feat:xlite-20261007-momentum-tiles-to-charge-complement-of-l] ---

# --- 27B-decomposed from roadmap [2026-10-07]: `StatusEffects.apply` always hardcodes merge-mode 0 making modes 1 and 2 unreachable — `sc (review + tweak) [feat:xlite-20261007-statuseffects-apply-always-hardcodes-mer] ---

# --- 27B-decomposed from roadmap [2026-10-07]: Add exhaustive faction assertions to `tests/test_enemy_faction_map.gd` — `EnemyFactionMap. (review + tweak) [feat:xlite-20261007-add-exhaustive-faction-assertions-to-tes] ---

# --- 27B-decomposed from roadmap [2026-10-07]: Consolidate `DiagonalStep` into `GridDistance` + wire into `knockback.gd` — `scripts/grid/ (review + tweak) [feat:xlite-20261007-consolidate-diagonalstep-into-griddistan] ---

# --- 27B-decomposed from roadmap [2026-10-07]: `MissionDirective.is_valid_directive` hardcodes `<= 4` — `scripts/mission/mission_directiv (review + tweak) [feat:xlite-20261007-missiondirective-is-valid-directive-hard] ---

# --- 27B-decomposed from roadmap [2026-10-07]: Fix SpawnBudget.compute ignoring difficulty parameter — scripts/battle/spawn_budget.gd:11- (review + tweak) [feat:xlite-20261007-fix-spawnbudget-compute-ignoring-difficu] ---

# --- 27B-decomposed from roadmap [2026-10-07]: Fix tech_tree.gd CREDIT_COSTS missing Kevlar and Optics — scripts/mission/tech_tree.gd CRE (review + tweak) [feat:xlite-20261007-fix-tech-tree-gd-credit-costs-missing-ke] ---

# --- 27B-decomposed from roadmap [2026-10-07]: Delete FlankBonus.get_flank_bonus hardcoded stub — scripts/battle/flank_bonus.gd `get_flan (review + tweak) [feat:xlite-20261007-delete-flankbonus-get-flank-bonus-hardco] ---

# --- 27B-decomposed from roadmap [2026-10-07]: Add Weapon Upgrades and Combat Stims to tech_tree.gd CREDIT_COSTS and MATERIAL_COSTS — scr (review + tweak) [feat:xlite-20261007-add-weapon-upgrades-and-combat-stims-to-] ---

# --- 27B-decomposed from roadmap [2026-10-07]: Fix dead file_exists variable and redundant SaveManager.file_exists_for call in tech_manag (review + tweak) [feat:xlite-20261007-fix-dead-file-exists-variable-and-redund] ---

# --- 27B-decomposed from roadmap [2026-10-08]: Fix MissionData.is_valid() ignoring invalid directive — `scripts/mission/mission_data.gd:9 (review + tweak) [feat:xlite-20261008-fix-missiondata-is-valid-ignoring-invali] ---

# --- 27B-decomposed from roadmap [2026-10-08]: tests/test_star_rating.gd — `scripts/mission/star_rating.gd:stars()` is called from `scrip (review + tweak) [feat:xlite-20261008-tests-test-star-rating-gd-scripts-missio] ---

# --- 27B-decomposed from roadmap [2026-10-08]: tests/test_mission_validator.gd — `scripts/mission/mission_validator.gd` has three functio (review + tweak) [feat:xlite-20261008-tests-test-mission-validator-gd-scripts-] ---

# --- 27B-decomposed from roadmap [2026-10-08]: Fix mission_data.gd:is_valid() allows directive=5 (off-by-one vs enum range) — scripts/mis (review + tweak) [feat:xlite-20261008-fix-mission-data-gd-is-valid-allows-dire] ---

# --- 27B-decomposed from roadmap [2026-10-08]: Delete ManhattanDistance orphan — queue misidentified it as already gone — scripts/grid/ma (review + tweak) [feat:xlite-20261008-delete-manhattandistance-orphan-queue-mi] ---

# --- 27B-decomposed from roadmap [2026-10-08]: Delete two dead helpers fleet added to ArmorPen with no production callers — scripts/battl (review + tweak) [feat:xlite-20261008-delete-two-dead-helpers-fleet-added-to-a] ---

# --- 27B-decomposed from roadmap [2026-10-08]: Delete 3 ghost/stub test files that have no test functions — tests/test_line_of_fire.gd (e (review + tweak) [feat:xlite-20261008-delete-3-ghost-stub-test-files-that-have] ---

# --- deterministic work supply 2026-10-08 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- deterministic work supply 2026-10-08 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- deterministic work supply 2026-10-08 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- deterministic work supply 2026-10-08 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- 27B-decomposed from roadmap [2026-10-09]: Wire _is_valid_save_name() into save_save() to block path-traversal save names — `save_man (review + tweak) [feat:xlite-20261009-wire-is-valid-save-name-into-save-save-t] ---

# --- 27B-decomposed from roadmap [2026-10-09]: Delete BattleResumeValidator and its test file — `scripts/battle/battle_resume_validator.g (review + tweak) [feat:xlite-20261009-delete-battleresumevalidator-and-its-tes] ---

# --- 27B-decomposed from roadmap [2026-10-09]: Delete AimModifiers.get_aim_modifier_percent() and _is_directive_valid() silent stubs — `s (review + tweak) [feat:xlite-20261009-delete-aimmodifiers-get-aim-modifier-per] ---

# --- 27B-decomposed from roadmap [2026-10-09]: Batch-delete 5 orphaned .uid files with no matching .gd source — Glob confirms no `.gd` co (review + tweak) [feat:xlite-20261009-batch-delete-5-orphaned-uid-files-with-n] ---

# --- 27B-decomposed from roadmap [2026-10-09]: Move CREDIT_COSTS and MATERIAL_COSTS from tech_tree.gd into TechManager — `scripts/mission (review + tweak) [feat:xlite-20261009-move-credit-costs-and-material-costs-fro] ---

# --- 27B-decomposed from roadmap [2026-10-09]: Fix TechManager prerequisite enforcement — can_research() and research_tech() ignore the ` (review + tweak) [feat:xlite-20261009-fix-techmanager-prerequisite-enforcement] ---

# --- 27B-decomposed from roadmap [2026-10-09]: Delete AchievementTriggers.on_enemy_faction_fully_seen() and its registry entries — `scrip (review + tweak) [feat:xlite-20261009-delete-achievementtriggers-on-enemy-fact] ---

# --- 27B-decomposed from roadmap [2026-10-09]: Delete EnemyFactionMap.get_faction() and get_all_factions() dead functions — `scripts/batt (review + tweak) [feat:xlite-20261009-delete-enemyfactionmap-get-faction-and-g] ---

# --- deterministic work supply 2026-10-09 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- 27B-decomposed from roadmap [2026-10-09]: Coerce techs_data to Array on load — `scripts/tech/tech_manager.gd:195` reads `save_data.g (review + tweak) [feat:xlite-20261009-coerce-techs-data-to-array-on-load-scrip] ---

# --- 27B-decomposed from roadmap [2026-10-09]: Coerce seen_data to Dictionary on load — `scripts/codex/codex_manager.gd:100` reads `save_ (review + tweak) [feat:xlite-20261009-coerce-seen-data-to-dictionary-on-load-s] ---

# --- 27B-decomposed from roadmap [2026-10-09]: Coerce captured and entries to Arrays on load — `scripts/roster/roster_manager.gd:564` and (review + tweak) [feat:xlite-20261009-coerce-captured-and-entries-to-arrays-on] ---

# --- deterministic work supply 2026-10-09 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- deterministic work supply 2026-10-09 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- deterministic work supply 2026-10-09 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- deterministic work supply 2026-10-09 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- deterministic work supply 2026-10-09 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- deterministic work supply 2026-10-09 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- 27B-decomposed from roadmap [2026-10-10]: Fix `_load_roster` double disk-read — `scripts/roster/roster_manager.gd:551-561`: when a s (review + tweak) [feat:xlite-20261010-fix-load-roster-double-disk-read-scripts] ---

# --- 27B-decomposed from roadmap [2026-10-10]: Fix `mission_data.gd::is_valid()` accepts out-of-range directive — `scripts/mission/missio (review + tweak) [feat:xlite-20261010-fix-mission-data-gd-is-valid-accepts-out] ---

# --- 27B-decomposed from roadmap [2026-10-10]: Atomic write for `save_manager.gd::save_save()` — `scripts/save/save_manager.gd:66`: `File (review + tweak) [feat:xlite-20261010-atomic-write-for-save-manager-gd-save-sa] ---

# --- 27B-decomposed from roadmap [2026-10-10]: Wire `TechManager.material_cost()` to real per-tech values — `scripts/tech/tech_manager.gd (review + tweak) [feat:xlite-20261010-wire-techmanager-material-cost-to-real-p] ---

# --- 27B-decomposed from roadmap [2026-10-10]: Gate mission-hub debug tools behind `OS.is_debug_build()` — `scripts/mission/mission_hub.g (review + tweak) [feat:xlite-20261010-gate-mission-hub-debug-tools-behind-os-i] ---

# --- 27B-decomposed from roadmap [2026-10-11]: Ghost tests in `test/` directory never run — `test/battle/test_squad_score.gd` and `test/c (review + tweak) [feat:xlite-20261011-ghost-tests-in-test-directory-never-run-] ---

# --- 27B-decomposed from roadmap [2026-10-11]: `SfxBus.play_music()` ignores mute and volume state — `scripts/audio/sfx_bus.gd:55-65`: `p (review + tweak) [feat:xlite-20261011-sfxbus-play-music-ignores-mute-and-volum] ---

# --- 27B-decomposed from roadmap [2026-10-11]: `AimModifiers.calc_suppression_aim_penalty` returns float but its consumer `final_percent` (review + tweak) [feat:xlite-20261011-aimmodifiers-calc-suppression-aim-penalt] ---

# --- 27B-decomposed from roadmap [2026-10-11]: Delete orphan `scripts/battle/save_manager.gd` — 9-line file with `extends Node` and no `c (review + tweak) [feat:xlite-20261011-delete-orphan-scripts-battle-save-manage] ---

# --- 27B-decomposed from roadmap [2026-10-11]: Delete root-level placeholder stubs `scatter.gd` and `in_range.gd` — both files at repo ro (review + tweak) [feat:xlite-20261011-delete-root-level-placeholder-stubs-scat] ---

# --- 27B-decomposed from roadmap [2026-10-11]: Delete dead `CodexData.get_soldier_name` and align its test to the canonical function — `s (review + tweak) [feat:xlite-20261011-delete-dead-codexdata-get-soldier-name-a] ---

# --- 27B-decomposed from roadmap [2026-10-11]: Delete `scripts/battle/enemy_fattle/enemy_faction_map.gd` typo-directory artifact — empty  (review + tweak) [feat:xlite-20261011-delete-scripts-battle-enemy-fattle-enemy] ---

# --- 27B-decomposed from roadmap [2026-10-12]: Add `EnemyFactionMap.faction_for()` + `AchievementTriggers.on_faction_codex_complete()` to (review + tweak) [feat:xlite-20261012-add-enemyfactionmap-faction-for-achievem] ---

# --- 27B-decomposed from roadmap [2026-10-12]: Fix `Aggro.is_valid_directive` hardcoded `<= 4` sentinel — `scripts/battle/aggro.gd:25-26` (review + tweak) [feat:xlite-20261012-fix-aggro-is-valid-directive-hardcoded-4] ---

# --- 27B-decomposed from roadmap [2026-10-12]: Delete `Damage.coerce_to_array` and `Damage.simulate_single_load` — misplaced functions br (review + tweak) [feat:xlite-20261012-delete-damage-coerce-to-array-and-damage] ---

# --- 27B-decomposed from roadmap [2026-10-12]: Delete `Aoe.is_destructible_type` (dead String-keyed orphan) and its 3 redundant test file (review + tweak) [feat:xlite-20261012-delete-aoe-is-destructible-type-dead-str] ---

# --- 27B-decomposed from roadmap [2026-10-12]: Delete `AccuracyCurve.get_build_metadata` (exact duplicate of `BuildInfo.get_build_metadat (review + tweak) [feat:xlite-20261012-delete-accuracycurve-get-build-metadata-] ---

# --- 27B-decomposed from roadmap [2026-10-12]: Delete `CellRing` — full geometry duplicate of `SpiralCells`, both INERT — `scripts/battle (review + tweak) [feat:xlite-20261012-delete-cellring-full-geometry-duplicate-] ---

# --- 27B-decomposed from roadmap [2026-10-12]: Delete `FlankBonus.get_flank_bonus` (ignores both Vector2 parameters, returns constant 1.0 (review + tweak) [feat:xlite-20261012-delete-flankbonus-get-flank-bonus-ignore] ---

# --- 27B-decomposed from roadmap [2026-10-13]: Fix Unit.display_name() omitting EnemyType.RAIDER — scripts/units/unit.gd:802-824 match st (review + tweak) [feat:xlite-20261013-fix-unit-display-name-omitting-enemytype] ---

# --- 27B-decomposed from roadmap [2026-10-13]: Fix slot deletion leaving codex save on disk — save_slot_select.gd:44 SLOT_SUFFIXES list i (review + tweak) [feat:xlite-20261013-fix-slot-deletion-leaving-codex-save-on-] ---

# --- 27B-decomposed from roadmap [2026-10-13]: Fix get_techs() copying TechItem without preserving material_cost — tech_manager.gd:61 cre (review + tweak) [feat:xlite-20261013-fix-get-techs-copying-techitem-without-p] ---

# --- 27B-decomposed from roadmap [2026-10-13]: Fix CAPTURED_CLASS missing "Bomber" and "Arc Gunner" entries — roster_manager.gd:299-309 C (review + tweak) [feat:xlite-20261013-fix-captured-class-missing-bomber-and-ar] ---

# --- 27B-decomposed from roadmap [2026-10-13]: Add display_name() invariant to test_unit_enemy_archetypes.gd — tests/test_unit_enemy_arch (review + tweak) [feat:xlite-20261013-add-display-name-invariant-to-test-unit-] ---

# --- 27B-decomposed from roadmap [2026-10-13]: Wire MissionDirective.bonus_enemy_count and aim_modifier_percent into battle spawn — scrip (review + tweak) [feat:xlite-20261013-wire-missiondirective-bonus-enemy-count-] ---

# --- 27B-decomposed from roadmap [2026-10-13]: Harden test_campaign_save_load_integration.gd to cover codex slot isolation — tests/test_c (review + tweak) [feat:xlite-20261013-harden-test-campaign-save-load-integrati] ---

# --- 27B-decomposed from roadmap [2026-10-14]: Fix Scout display_name returning "Assault" — `scripts/units/unit.gd:793-801` `display_name (review + tweak) [feat:xlite-20261014-fix-scout-display-name-returning-assault] ---

# --- 27B-decomposed from roadmap [2026-10-14]: Fix _codex suffix not stripped in slot-picker — `scripts/mission/save_slot_select.gd:28-35 (review + tweak) [feat:xlite-20261014-fix-codex-suffix-not-stripped-in-slot-pi] ---

# --- 27B-decomposed from roadmap [2026-10-14]: Fix Boss display_name mismatch with codex — `scripts/units/unit.gd:820` returns "Boss" for (review + tweak) [feat:xlite-20261014-fix-boss-display-name-mismatch-with-code] ---

# --- 27B-decomposed from roadmap [2026-10-14]: Fix Research button enabled despite unmet prerequisites — `scripts/mission/tech_tree.gd:15 (review + tweak) [feat:xlite-20261014-fix-research-button-enabled-despite-unme] ---

# --- 27B-decomposed from roadmap [2026-10-15]: _save_techs() silently drops material_cost field — `tech_manager.gd:168–182` builds the sa (review + tweak) [feat:xlite-20261015-save-techs-silently-drops-material-cost-] ---

# --- 27B-decomposed from roadmap [2026-10-15]: directive_ok integration path has zero test coverage — `test_all_numbered_missions_pass_mi (review + tweak) [feat:xlite-20261015-directive-ok-integration-path-has-zero-t] ---

# --- 27B-decomposed from roadmap [2026-10-16]: Rescue unique directive sweep from ghost test then delete all three subdirectory ghost fil (review + tweak) [feat:xlite-20261016-rescue-unique-directive-sweep-from-ghost] ---

# --- 27B-decomposed from roadmap [2026-10-16]: Delete dead `AchievementRegistry.on_faction_codex_update` and replace its tests with asser (review + tweak) [feat:xlite-20261016-delete-dead-achievementregistry-on-facti] ---

# --- 27B-decomposed from roadmap [2026-10-16]: Delete dead `Aggro.bonus_enemy_count` wrapper — `scripts/battle/aggro.gd:28-31` defines `s (review + tweak) [feat:xlite-20261016-delete-dead-aggro-bonus-enemy-count-wrap] ---

# --- 27B-decomposed from roadmap [2026-10-16]: Cancel the stale deletion of `tests/test_roster_load_hardening.gd` and remove it from the  (review + tweak) [feat:xlite-20261016-cancel-the-stale-deletion-of-tests-test-] ---

# --- 27B-decomposed from roadmap [2026-10-17]: Delete `Damage.get_max_directive_value` dead helper — `scripts/battle/damage.gd:55-56` has (review + tweak) [feat:xlite-20261017-delete-damage-get-max-directive-value-de] ---

# --- 27B-decomposed from roadmap [2026-10-17]: Delete INERT `LootTable` class — `scripts/battle/loot_table.gd` provides `roll()`, `total_ (review + tweak) [feat:xlite-20261017-delete-inert-loottable-class-scripts-bat] ---

# --- 27B-decomposed from roadmap [2026-10-17]: Delete dead `FriendlyFire.is_friendly_fire()` and `allies_in_blast()` — `scripts/battle/fr (review + tweak) [feat:xlite-20261017-delete-dead-friendlyfire-is-friendly-fir] ---

# --- 27B-decomposed from roadmap [2026-10-17]: Fix doubled warning label in roster_view — `scripts/mission/roster_view.gd:76` produces "⚠ (review + tweak) [feat:xlite-20261017-fix-doubled-warning-label-in-roster-view] ---

# --- 27B-decomposed from roadmap [2026-10-17]: Delete `Aggro.is_valid_directive` dead production wrapper — `scripts/battle/aggro.gd:25-26 (review + tweak) [feat:xlite-20261017-delete-aggro-is-valid-directive-dead-pro] ---

# --- 27B-decomposed from roadmap [2026-10-17]: Delete `EnemyIntent.generate_intent` and `EnemyIntent.intent_label` dead helpers — `script (review + tweak) [feat:xlite-20261017-delete-enemyintent-generate-intent-and-e] ---

# --- 27B-decomposed from roadmap [2026-10-17]: Show next-mission objective type in mission hub — `scripts/mission/mission_hub.gd:74` rend (review + tweak) [feat:xlite-20261017-show-next-mission-objective-type-in-miss] ---

# --- 27B-decomposed from roadmap [2026-10-17]: `MissionDirective` effects invisible to player — `scripts/mission/mission_directive.gd` de (review + tweak) [feat:xlite-20261017-missiondirective-effects-invisible-to-pl] ---

# --- 27B-decomposed from roadmap [2026-10-17]: `MissionValidator` does not check patrol-route waypoint bounds — `scripts/mission/mission_ (review + tweak) [feat:xlite-20261017-missionvalidator-does-not-check-patrol-r] ---

# --- 27B-decomposed from roadmap [2026-10-18]: delete Overwatch.has_line_of_sight — dead divergent LOS implementation, zero production ca (review + tweak) [feat:xlite-20261018-delete-overwatch-has-line-of-sight-dead-] ---

# --- 27B-decomposed from roadmap [2026-10-18]: delete AimModifiers.calc_suppression_aim_penalty and its float constant — dead per-stack p (review + tweak) [feat:xlite-20261018-delete-aimmodifiers-calc-suppression-aim] ---

# --- 27B-decomposed from roadmap [2026-10-18]: Mission directives shown in hub but never applied in battle — `MissionDirective.aim_modifi (review + tweak) [feat:xlite-20261018-mission-directives-shown-in-hub-but-neve] ---

# --- 27B-decomposed from roadmap [2026-10-18]: `Aoe.hit_percent_needed` returns >100 in violation of its documented 0-100 contract — `scr (review + tweak) [feat:xlite-20261018-aoe-hit-percent-needed-returns-100-in-vi] ---

# --- 27B-decomposed from roadmap [2026-10-18]: `StatusEffects`/`StatusModifiers` are fully implemented and tested but completely inert in (review + tweak) [feat:xlite-20261018-statuseffects-statusmodifiers-are-fully-] ---

# --- 27B-decomposed from roadmap [2026-10-18]: `MissionValidator.directive_ok` is wired into `MissionData.is_valid()` at `scripts/mission (review + tweak) [feat:xlite-20261018-missionvalidator-directive-ok-is-wired-i] ---

# --- 27B-decomposed from roadmap [2026-10-18]: `AchievementRegistry.MAP` silently drops `perfect_mission` and `full_squad_extraction` — ` (review + tweak) [feat:xlite-20261018-achievementregistry-map-silently-drops-p] ---

# --- 27B-decomposed from roadmap [2026-10-18]: `AchievementRegistry.on_faction_codex_update` (lines 62-71) and `on_faction_codex_complete (review + tweak) [feat:xlite-20261018-achievementregistry-on-faction-codex-upd] ---

# --- 27B-decomposed from roadmap [2026-10-18]: `MissionPathMap.status_for` has an off-by-one when `current == completed`: `mission_path_m (review + tweak) [feat:xlite-20261018-missionpathmap-status-for-has-an-off-by-] ---

# --- 27B-decomposed from roadmap [2026-10-18]: Fix Capture.hits_to_incapacitate false-zero for dead units — scripts/battle/capture.gd:52  (review + tweak) [feat:xlite-20261018-fix-capture-hits-to-incapacitate-false-z] ---

# --- 27B-decomposed from roadmap [2026-10-18]: Fix misleading capture-fail message when captor is out of reach — scripts/battle/battle.gd (review + tweak) [feat:xlite-20261018-fix-misleading-capture-fail-message-when] ---

# --- 27B-decomposed from roadmap [2026-10-18]: Fix StatusModifiers.move_multiplier_percent ignoring Blind — scripts/units/status_modifier (review + tweak) [feat:xlite-20261018-fix-statusmodifiers-move-multiplier-perc] ---

# --- 27B-decomposed from roadmap [2026-10-18]: Delete ~20 dead TurnManager helpers — scripts/turn/turn_manager.gd:48-178 contains get_pha (review + tweak) [feat:xlite-20261018-delete-20-dead-turnmanager-helpers-scrip] ---

# --- 27B-decomposed from roadmap [2026-10-18]: Fix Overwatch.will_trigger missing exits-range case — `scripts/battle/overwatch.gd:7-17`:  (review + tweak) [feat:xlite-20261018-fix-overwatch-will-trigger-missing-exits] ---

# --- 27B-decomposed from roadmap [2026-10-18]: Delete Cover.hit_chance dead function — `scripts/battle/cover.gd:14-15` `hit_chance(base,  (review + tweak) [feat:xlite-20261018-delete-cover-hit-chance-dead-function-sc] ---

# --- 27B-decomposed from roadmap [2026-10-18]: Fix AoeTargeting.get_affected_cells out-of-bounds returns — `scripts/battle/aoe_targeting. (review + tweak) [feat:xlite-20261018-fix-aoetargeting-get-affected-cells-out-] ---

# --- 27B-decomposed from roadmap [2026-10-18]: Coerce codex seen load to dict — `scripts/codex/codex_manager.gd:135` reads `save_data.get (review + tweak) [feat:xlite-20261018-coerce-codex-seen-load-to-dict-scripts-c] ---

# --- 27B-decomposed from roadmap [2026-10-19]: Delete INERT LevelCurve class — `scripts/roster/level_curve.gd` (verified: parameterized X (review + tweak) [feat:xlite-20261019-delete-inert-levelcurve-class-scripts-ro] ---

# --- 27B-decomposed from roadmap [2026-10-20]: Dead code: delete `DamagePreview` class and its test — `scripts/battle/damage_preview.gd`  (review + tweak) [feat:xlite-20261020-dead-code-delete-damagepreview-class-and] ---

# --- 27B-decomposed from roadmap [2026-10-20]: Dead code: delete `LevelCurve` class and its test — `scripts/roster/level_curve.gd` (29 li (review + tweak) [feat:xlite-20261020-dead-code-delete-levelcurve-class-and-it] ---

# --- 27B-decomposed from roadmap [2026-10-20]: Fix ThreatPreview to use Chebyshev distance matching the targeting system — `scripts/battl (review + tweak) [feat:xlite-20261020-fix-threatpreview-to-use-chebyshev-dista] ---

# --- 27B-decomposed from roadmap [2026-10-20]: Fix StatusEffects.get_move_speed_multiplier returns 0.5 for stunned, contradicting StatusM (review + tweak) [feat:xlite-20261020-fix-statuseffects-get-move-speed-multipl] ---

# --- 27B-decomposed from roadmap [2026-10-20]: Fix SNIPER faction mapping wrong (mutant) contradicting the design doc — `scripts/battle/e (review + tweak) [feat:xlite-20261020-fix-sniper-faction-mapping-wrong-mutant-] ---

# --- 27B-decomposed from roadmap [2026-10-20]: Add charges field to Ability to close the API gap with AbilityStatsValidator and AbilityRe (review + tweak) [feat:xlite-20261020-add-charges-field-to-ability-to-close-th] ---

# --- 27B-decomposed from roadmap [2026-10-20]: Fix Damage.expected_damage floors armor-mitigated damage at 1 but mitigated() and resolve_ (review + tweak) [feat:xlite-20261020-fix-damage-expected-damage-floors-armor-] ---

# --- 27B-decomposed from roadmap [2026-10-20]: Delete dead `Resistance` class (no production callers) — `scripts/battle/resistance.gd` (c (review + tweak) [feat:xlite-20261020-delete-dead-resistance-class-no-producti] ---

# --- 27B-decomposed from roadmap [2026-10-20]: Silent DOT damage scaling bug — `scripts/battle/battle.gd:3356-3358` calls `DotDamage.tick (review + tweak) [feat:xlite-20261020-silent-dot-damage-scaling-bug-scripts-ba] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Wire TechManager.research_tech to call CodexManager.mark_tech_seen — `CodexManager.mark_te (review + tweak) [feat:xlite-20261021-wire-techmanager-research-tech-to-call-c] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Wire CodexManager.mark_faction_seen inside mark_enemy_seen to reveal faction codex entries (review + tweak) [feat:xlite-20261021-wire-codexmanager-mark-faction-seen-insi] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Delete dead AchievementRegistry.on_faction_codex_update and on_faction_codex_complete — Bo (review + tweak) [feat:xlite-20261021-delete-dead-achievementregistry-on-facti] ---

# --- 27B-decomposed from roadmap [2026-10-21]: GridDistance.within_chebyshev convenience predicate — `scripts/grid/grid_distance.gd` (ver (review + tweak) [feat:xlite-20261021-griddistance-within-chebyshev-convenienc] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Persist and restore the colorblind and large-text accessibility prefs — today `scripts/mis (review + tweak) [feat:xlite-20261028-persist-and-restore-the-colorblind-and-l] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Add user UI-scale preference on top of the automatic factor — `scripts/ui/ui_scale.gd` onl (review + tweak) [feat:xlite-20261028-add-user-ui-scale-preference-on-top-of-t] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Mission validator: spawn and objective bounds checks — `scripts/mission/mission_validator. (review + tweak) [feat:xlite-20261028-mission-validator-spawn-and-objective-bo] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Music state to track mapping with crossfade in the SFX bus — `scripts/audio/audio_state.gd (review + tweak) [feat:xlite-20261028-music-state-to-track-mapping-with-crossf] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Export preset readiness check — `export_presets.cfg` defines presets "Windows Desktop", "m (review + tweak) [feat:xlite-20261028-export-preset-readiness-check-export-pre] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Campaign totals for the mission hub — `scripts/mission/mission_summary.gd` only has `Missi (review + tweak) [feat:xlite-20261028-campaign-totals-for-the-mission-hub-scri] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Codex search over seen entries — `scripts/codex/codex_manager.gd` has `mark_seen`/`has_see (review + tweak) [feat:xlite-20261028-codex-search-over-seen-entries-scripts-c] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Fix InputRemapper default "pause" binding pointing at a non-existent action — `scripts/set (review + tweak) [feat:xlite-20261101-fix-inputremapper-default-pause-binding-] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Coerce loaded bindings in InputRemapper.load_bindings — `scripts/settings/input_remapper.g (review + tweak) [feat:xlite-20261101-coerce-loaded-bindings-in-inputremapper-] ---

# --- 27B-decomposed from roadmap [2026-11-01]: ExportPresetCheck should match presets by their `platform=` line, not their display `name= (review + tweak) [feat:xlite-20261101-exportpresetcheck-should-match-presets-b] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Clamp and coerce ui_scale_pct when WindowConfig loads it — `scripts/settings/window_config (review + tweak) [feat:xlite-20261101-clamp-and-coerce-ui-scale-pct-when-windo] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Make WindowConfig._map_accessibility_prefs return strict booleans — `scripts/settings/wind (review + tweak) [feat:xlite-20261101-make-windowconfig-map-accessibility-pref] ---

# --- 27B-decomposed from roadmap [2026-11-01]: MissionSummary.aggregate must skip entries with non-numeric fields instead of crashing — ` (review + tweak) [feat:xlite-20261101-missionsummary-aggregate-must-skip-entri] ---

# --- 27B-decomposed from roadmap [2026-11-01]: UpkeepCost.deficit should clamp negative funds like amount_payable does — `scripts/roster/ (review + tweak) [feat:xlite-20261101-upkeepcost-deficit-should-clamp-negative] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Move enemy spawns off obstacle cells in missions 12 and 20 — a repo scan of `missions/*.tr (review + tweak) [feat:xlite-20261101-move-enemy-spawns-off-obstacle-cells-in-] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Move enemy spawns off obstacle cells in missions 24, 31 and 37 — `missions/mission_24.tres (review + tweak) [feat:xlite-20261101-move-enemy-spawns-off-obstacle-cells-in-] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Wire the bounds and obstacle validators into MissionData.is_valid — `scripts/mission/missi (review + tweak) [feat:xlite-20261101-wire-the-bounds-and-obstacle-validators-] ---

# --- 27B-decomposed from roadmap [2026-11-02]: WindowConfig load path re-breaks its own sanitizer: `int()` around the raw value and `bool (review + tweak) [feat:xlite-20261102-windowconfig-load-path-re-breaks-its-own] ---

# --- 27B-decomposed from roadmap [2026-11-02]: TutorialManager.has_seen_tutorial returns the raw Variant — `scripts/tutorial/tutorial_man (review + tweak) [feat:xlite-20261102-tutorialmanager-has-seen-tutorial-return] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Sanitize SfxBus volume and mute values loaded from the settings save — `scripts/audio/sfx_ (review + tweak) [feat:xlite-20261102-sanitize-sfxbus-volume-and-mute-values-l] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Make SfxBus use AudioState for music-state mapping and crossfade decisions — `scripts/audi (review + tweak) [feat:xlite-20261102-make-sfxbus-use-audiostate-for-music-sta] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Coerce string and bool fields when TechManager loads a tech save — `scripts/tech/tech_mana (review + tweak) [feat:xlite-20261102-coerce-string-and-bool-fields-when-techm] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Validate soldier name and class when RosterManager loads a roster save — `scripts/roster/r (review + tweak) [feat:xlite-20261102-validate-soldier-name-and-class-when-ros] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Enforce roster invariants at load: unique names, strict deployed flag, MAX_SQUAD cap — `sc (review + tweak) [feat:xlite-20261102-enforce-roster-invariants-at-load-unique] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Release readiness check that actually runs the release helpers — `scripts/release/export_p (review + tweak) [feat:xlite-20261102-release-readiness-check-that-actually-ru] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Mission validator: terrain cells must be inside the grid — `scripts/mission/mission_valida (review + tweak) [feat:xlite-20261102-mission-validator-terrain-cells-must-be-] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Mission validator: no duplicate or overlapping spawn cells — `scripts/mission/mission_vali (review + tweak) [feat:xlite-20261102-mission-validator-no-duplicate-or-overla] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Mission validator: objective cells must be reachable and parameters sane — `scripts/missio (review + tweak) [feat:xlite-20261102-mission-validator-objective-cells-must-b] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Show research materials on the mission hub status line — `scripts/mission/mission_hub.gd`  (review + tweak) [feat:xlite-20261102-show-research-materials-on-the-mission-h] ---

# --- 27B-decomposed from roadmap [2026-11-04]: MissionEditor load then save silently drops patrol routes, defend_until and directive — `s (review + tweak) [feat:xlite-20261104-missioneditor-load-then-save-silently-dr] ---

# --- 27B-decomposed from roadmap [2026-11-04]: MissionEditor dropdowns cannot represent Defend objective or the 9 non-wasteland/city them (review + tweak) [feat:xlite-20261104-missioneditor-dropdowns-cannot-represent] ---

# --- 27B-decomposed from roadmap [2026-11-04]: MissionEditor Save must refuse invalid missions and unsafe filenames — `scripts/tools/miss (review + tweak) [feat:xlite-20261104-missioneditor-save-must-refuse-invalid-m] ---

# --- 27B-decomposed from roadmap [2026-11-04]: SaveManager.list_saves lists quarantined .corrupt-<ts>.json files as real saves — `scripts (review + tweak) [feat:xlite-20261104-savemanager-list-saves-lists-quarantined] ---

# --- 27B-decomposed from roadmap [2026-11-04]: SaveManager load_save/delete_save/file_exists_for/quarantine accept path-traversal names — (review + tweak) [feat:xlite-20261104-savemanager-load-save-delete-save-file-e] ---

# --- 27B-decomposed from roadmap [2026-11-04]: SaveManager.save_save mutates the caller's Dictionary (adds save_version) — `scripts/save/ (review + tweak) [feat:xlite-20261104-savemanager-save-save-mutates-the-caller] ---

# --- 27B-decomposed from roadmap [2026-11-04]: InputRemapper accepts key names that resolve to no key and stores them as the binding — `s (review + tweak) [feat:xlite-20261104-inputremapper-accepts-key-names-that-res] ---

# --- 27B-decomposed from roadmap [2026-11-04]: BattleSaveCodec.validate checks types only, so out-of-range values pass and crash resume — (review + tweak) [feat:xlite-20261104-battlesavecodec-validate-checks-types-on] ---

# --- 27B-decomposed from roadmap [2026-11-04]: Apply the saved UI scale: WindowConfig stores ui_scale_pct but nothing ever uses it — `scr (review + tweak) [feat:xlite-20261104-apply-the-saved-ui-scale-windowconfig-st] ---

# --- 27B-decomposed from roadmap [2026-11-04]: CodexManager accepts arbitrary category strings and persists phantom categories — `scripts (review + tweak) [feat:xlite-20261104-codexmanager-accepts-arbitrary-category-] ---

# --- 27B-decomposed from roadmap [2026-11-04]: Back navigation: Escape / gamepad B (ui_cancel) does nothing on the Codex, Tech Tree, Cont (review + tweak) [feat:xlite-20261104-back-navigation-escape-gamepad-b-ui-canc] ---

# --- 27B-decomposed from roadmap [2026-11-04]: Tutorial overlay never takes keyboard/gamepad focus, so "Got it" cannot be pressed without (review + tweak) [feat:xlite-20261104-tutorial-overlay-never-takes-keyboard-ga] ---

# --- 27B-decomposed from roadmap [2026-11-04]: RosterManager.get_all_class_ids is a hardcoded [0..4] that can drift from CLASS_DEFS — `sc (review + tweak) [feat:xlite-20261104-rostermanager-get-all-class-ids-is-a-har] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `RosterManager.normalize_loaded_entries` duplicate-rename can itself create a duplicate na (review + tweak) [feat:xlite-20261106-rostermanager-normalize-loaded-entries-d] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Benched survivors are never re-deployed, so a won mission can leave ZERO deployed soldiers (review + tweak) [feat:xlite-20261106-benched-survivors-are-never-re-deployed-] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Destructive one-click buttons have no confirmation: "Reset Techs" and slot "Delete" — `scr (review + tweak) [feat:xlite-20261106-destructive-one-click-buttons-have-no-co] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Tech tree Research button stays enabled when the player cannot afford the credits/material (review + tweak) [feat:xlite-20261106-tech-tree-research-button-stays-enabled-] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Pending promotions leak across slots: `load_slot` and `reset_roster` never clear `last_pro (review + tweak) [feat:xlite-20261106-pending-promotions-leak-across-slots-loa] ---

# --- 27B-decomposed from roadmap [2026-11-06]: No test guards that every enemy archetype is present in the roster/codex/faction tables (a (review + tweak) [feat:xlite-20261106-no-test-guards-that-every-enemy-archetyp] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Aspect threshold and letterbox-bar math is untested at its boundaries (mutation scan: `>=` (review + tweak) [feat:xlite-20261106-aspect-threshold-and-letterbox-bar-math-] ---

# --- 27B-decomposed from roadmap [2026-11-06]: CoverDegradation tier thresholds and the zero-max percent guard are untested at the bounda (review + tweak) [feat:xlite-20261106-coverdegradation-tier-thresholds-and-the] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Capture reach/fail-reason tests only ever put the captor at (0,0), so a sign flip in the C (review + tweak) [feat:xlite-20261106-capture-reach-fail-reason-tests-only-eve] ---

# --- 27B-decomposed from roadmap [2026-11-06]: InteriorDetector never seeds its flood from the right or bottom map border in any test (mu (review + tweak) [feat:xlite-20261106-interiordetector-never-seeds-its-flood-f] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Formation helpers are only tested with cells at/near the origin, and one test uses `Format (review + tweak) [feat:xlite-20261106-formation-helpers-are-only-tested-with-c] ---

# --- 27B-decomposed from roadmap [2026-11-06]: IsoGrid line-of-sight is only tested with axis-aligned and adjacent shots, and `IsoGrid._l (review + tweak) [feat:xlite-20261106-isogrid-line-of-sight-is-only-tested-wit] ---

# --- 27B-decomposed from roadmap [2026-11-06]: README claims no assets are needed and lists 3 of 9 autoloads — drift vs code — README.md  (review + tweak) [feat:xlite-20261106-readme-claims-no-assets-are-needed-and-l] ---

# --- 27B-decomposed from roadmap [2026-11-09]: BuildInfo.is_valid_version accepts a trailing newline, so a version of "1.2.3\n" is report (review + tweak) [feat:xlite-20261109-buildinfo-is-valid-version-accepts-a-tra] ---

# --- 27B-decomposed from roadmap [2026-11-09]: Objective.progress_ratio for ELIMINATE is not clamped, so a bad context gives a negative o (review + tweak) [feat:xlite-20261109-objective-progress-ratio-for-eliminate-i] ---

# --- 27B-decomposed from roadmap [2026-11-09]: WeightedPick lets a negative weight corrupt the buckets so later entries can never be pick (review + tweak) [feat:xlite-20261109-weightedpick-lets-a-negative-weight-corr] ---

# --- 27B-decomposed from roadmap [2026-11-09]: TurnSnapshot.capture crashes on a non-Dictionary entry instead of skipping it - `scripts/t (review + tweak) [feat:xlite-20261109-turnsnapshot-capture-crashes-on-a-non-di] ---

# --- 27B-decomposed from roadmap [2026-11-09]: ItchUploader.build_butler_command builds a butler push argv with an empty build path - `sc (review + tweak) [feat:xlite-20261109-itchuploader-build-butler-command-builds] ---

# --- 27B-decomposed from roadmap [2026-11-09]: StatusModifiers.get_move_speed_multiplier is order-dependent and ignores slowed, disagreei (review + tweak) [feat:xlite-20261109-statusmodifiers-get-move-speed-multiplie] ---

# --- 27B-decomposed from roadmap [2026-11-09]: SpiralCells.count_in_radius(-1) returns 1 while filled_area(center, -1) is empty - `script (review + tweak) [feat:xlite-20261109-spiralcells-count-in-radius-1-returns-1-] ---

# --- 27B-decomposed from roadmap [2026-11-09]: TouchSelect tie-break and threshold boundaries are untested (docs promise ties go to the l (review + tweak) [feat:xlite-20261109-touchselect-tie-break-and-threshold-boun] ---

# --- 27B-decomposed from roadmap [2026-11-09]: No test pins the hard-coded terrain ints in TileCost, Hazard and Destructible to MissionDa (review + tweak) [feat:xlite-20261109-no-test-pins-the-hard-coded-terrain-ints] ---

# --- 27B-decomposed from roadmap [2026-11-09]: No test checks that every achievement id the triggers can emit exists in AchievementRegist (review + tweak) [feat:xlite-20261109-no-test-checks-that-every-achievement-id] ---

# --- 27B-decomposed from roadmap [2026-11-09]: No test keeps SquadScore's hard-coded role names in sync with RosterManager.CLASS_DEFS - ` (review + tweak) [feat:xlite-20261109-no-test-keeps-squadscore-s-hard-coded-ro] ---

# --- 27B-decomposed from roadmap [2026-11-09]: ArmorPen.damage_reduced_percent hard-codes the valid directive range 0..4 with no test tie (review + tweak) [feat:xlite-20261109-armorpen-damage-reduced-percent-hard-cod] ---

# --- 27B-decomposed from roadmap [2026-11-09]: ObjectiveFailure's hard-coded objective constants are not tied to Objective's objective li (review + tweak) [feat:xlite-20261109-objectivefailure-s-hard-coded-objective-] ---

# --- 27B-decomposed from roadmap [2026-11-09]: Catapult range checks are only tested from the origin, so a sign flip in the Chebyshev dis (review + tweak) [feat:xlite-20261109-catapult-range-checks-are-only-tested-fr] ---

# --- 27B-decomposed from roadmap [2026-11-09]: Threat.nearest_target and count_in_range are only tested with the enemy at (0,0) - `script (review + tweak) [feat:xlite-20261109-threat-nearest-target-and-count-in-range] ---

# --- 27B-decomposed from roadmap [2026-11-09]: ExportPresetCheck is untested against Windows (CRLF) export_presets.cfg text - `scripts/re (review + tweak) [feat:xlite-20261109-exportpresetcheck-is-untested-against-wi] ---

# --- 27B-decomposed from roadmap [2026-11-10]: MissionData.first_invalid_reason never calls MissionValidator.terrain_cells_ok, so a missi (review + tweak) [feat:xlite-20261110-missiondata-first-invalid-reason-never-c] ---

# --- 27B-decomposed from roadmap [2026-11-10]: MissionValidator.objective_ok has no direct test, so the objective-type, SURVIVE turn-limi (review + tweak) [feat:xlite-20261110-missionvalidator-objective-ok-has-no-dir] ---

# --- 27B-decomposed from roadmap [2026-11-10]: Aoe.hit_percent_needed returns 0 ("no hit needed") for a negative shot count or negative p (review + tweak) [feat:xlite-20261110-aoe-hit-percent-needed-returns-0-no-hit-] ---

# --- 27B-decomposed from roadmap [2026-11-10]: ChainDamage.at_jump with a decay_percent above 100 flips the sign each hop and makes damag (review + tweak) [feat:xlite-20261110-chaindamage-at-jump-with-a-decay-percent] ---

# --- 27B-decomposed from roadmap [2026-11-10]: Damage.resolve gives a SHOTGUN attack extra damage when the target distance is below 1, so (review + tweak) [feat:xlite-20261110-damage-resolve-gives-a-shotgun-attack-ex] ---

# --- 27B-decomposed from roadmap [2026-11-10]: Ammo.shots_after_fire adds ammo back when called with a negative shot count - `scripts/bat (review + tweak) [feat:xlite-20261110-ammo-shots-after-fire-adds-ammo-back-whe] ---

# --- 27B-decomposed from roadmap [2026-11-10]: RangeFalloff.damage_at_range returns negative damage for a negative base while DamageFallo (review + tweak) [feat:xlite-20261110-rangefalloff-damage-at-range-returns-neg] ---

# --- 27B-decomposed from roadmap [2026-11-10]: DamageVariance.roll_percent_of_range returns NaN when the band is degenerate (max_val equa (review + tweak) [feat:xlite-20261110-damagevariance-roll-percent-of-range-ret] ---

# --- 27B-decomposed from roadmap [2026-11-10]: Capture.paralysis_percent returns a negative percent for negative paralysis - `scripts/bat (review + tweak) [feat:xlite-20261110-capture-paralysis-percent-returns-a-nega] ---

# --- 27B-decomposed from roadmap [2026-11-10]: StatGrowth.stat_at_level drops below the base stat for a level below 1 - `scripts/roster/s (review + tweak) [feat:xlite-20261110-statgrowth-stat-at-level-drops-below-the] ---

# --- 27B-decomposed from roadmap [2026-11-10]: CoverDegradation.durability_after_hits repairs cover when given a negative hit count or ne (review + tweak) [feat:xlite-20261110-coverdegradation-durability-after-hits-r] ---

# --- 27B-decomposed from roadmap [2026-11-10]: AimModifiers.height_bonus goes negative for a negative per_level or negative cap, turning  (review + tweak) [feat:xlite-20261110-aimmodifiers-height-bonus-goes-negative-] ---

# --- 27B-decomposed from roadmap [2026-11-10]: HeightDamage.total returns negative damage when the bonus percent is below -100 - `scripts (review + tweak) [feat:xlite-20261110-heightdamage-total-returns-negative-dama] ---

# --- 27B-decomposed from roadmap [2026-11-10]: AoeFalloff.damage_at increases damage with distance for a negative falloff_per_ring - `scr (review + tweak) [feat:xlite-20261110-aoefalloff-damage-at-increases-damage-wi] ---

# --- 27B-decomposed from roadmap [2026-11-10]: CritOdds.crit_damage returns negative damage for a negative multiplier percent - `scripts/ (review + tweak) [feat:xlite-20261110-critodds-crit-damage-returns-negative-da] ---

# --- 27B-decomposed from roadmap [2026-11-10]: TileCost.cost_for_terrain, the function every path-cost helper is built on, has no direct  (review + tweak) [feat:xlite-20261110-tilecost-cost-for-terrain-the-function-e] ---

# --- 27B-decomposed from roadmap [2026-11-10]: CameraInput.remap_touch_to_camera passes NaN straight through, so a degenerate pinch (two  (review + tweak) [feat:xlite-20261110-camerainput-remap-touch-to-camera-passes] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `SafeArea.top_left`, `top_right` and `bottom_left` have no test - `scripts/ui/safe_area.gd (review + tweak) [feat:xlite-20261110-safearea-top-left-top-right-and-bottom-l] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `Unit.portrait_path` is never tested - `scripts/units/unit.gd` `portrait_path(state := "id (review + tweak) [feat:xlite-20261110-unit-portrait-path-is-never-tested-scrip] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `MissionPathMap.configure` has no test - `scripts/mission/mission_path_map.gd` `configure( (review + tweak) [feat:xlite-20261110-missionpathmap-configure-has-no-test-scr] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `SteamManager.unlock_milestone` is untested - `scripts/integrations/steam_manager.gd` `unl (review + tweak) [feat:xlite-20261110-steammanager-unlock-milestone-is-unteste] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `Unit.play_pose`, `play_attack` and `stand_up` have no tests of their guard and reset beha (review + tweak) [feat:xlite-20261110-unit-play-pose-play-attack-and-stand-up-] ---

# --- 27B-decomposed from roadmap [2026-11-10]: The Python mission-file helpers in `tools/tres_format.py` have no tests - `parse_vec_list` (review + tweak) [feat:xlite-20261110-the-python-mission-file-helpers-in-tools] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `tres_format.assemble_tres` and `reachable_ok` have no tests - `tools/tres_format.py` `ass (review + tweak) [feat:xlite-20261110-tres-format-assemble-tres-and-reachable-] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Add a codex entry filter and use it in the populate loops - add `static func entry_visible (review + tweak) [feat:xlite-20261112-add-a-codex-entry-filter-and-use-it-in-t] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Add the codex search box - in `scripts/mission/codex_view.gd` add `var _search_box: LineEd (review + tweak) [feat:xlite-20261112-add-the-codex-search-box-in-scripts-miss] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Show the match count while searching - in `scripts/mission/codex_view.gd` add `static func (review + tweak) [feat:xlite-20261112-show-the-match-count-while-searching-in-] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Say when a codex search matches nothing - in `scripts/mission/codex_view.gd` add `static f (review + tweak) [feat:xlite-20261112-say-when-a-codex-search-matches-nothing-] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Let the search also filter the tech rows - in the Tech loop of `_populate()` in `scripts/m (review + tweak) [feat:xlite-20261112-let-the-search-also-filter-the-tech-rows] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Show a one-line summary under each used slot - in `scripts/mission/save_slot_select.gd` ad (review + tweak) [feat:xlite-20261112-show-a-one-line-summary-under-each-used-] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Label an unreadable used slot - in `scripts/mission/save_slot_select.gd` add `static func  (review + tweak) [feat:xlite-20261112-label-an-unreadable-used-slot-in-scripts] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Give the slot buttons descriptive tooltips - in `scripts/mission/save_slot_select.gd` add  (review + tweak) [feat:xlite-20261112-give-the-slot-buttons-descriptive-toolti] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Start keyboard and gamepad focus on the first used slot - in `scripts/mission/save_slot_se (review + tweak) [feat:xlite-20261112-start-keyboard-and-gamepad-focus-on-the-] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Show "Step N of M" on the tutorial overlay - in `scripts/tutorial/tutorial_manager.gd` add (review + tweak) [feat:xlite-20261112-show-step-n-of-m-on-the-tutorial-overlay] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Add a Back button to the tutorial overlay - in `scripts/tutorial/tutorial_manager.gd` add  (review + tweak) [feat:xlite-20261112-add-a-back-button-to-the-tutorial-overla] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Name the key or button for the step being taught - in `scripts/tutorial/tutorial_manager.g (review + tweak) [feat:xlite-20261112-name-the-key-or-button-for-the-step-bein] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Show the volume slider as a percent - in `scripts/mission/mission_select.gd` add `static f (review + tweak) [feat:xlite-20261112-show-the-volume-slider-as-a-percent-in-s] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Add a volume readout next to the slider - in `scripts/mission/mission_select.gd` add `stat (review + tweak) [feat:xlite-20261112-add-a-volume-readout-next-to-the-slider-] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Name the Start, Back and trigger inputs in the glyph hints - in `scripts/ui/glyph_hints.gd (review + tweak) [feat:xlite-20261112-name-the-start-back-and-trigger-inputs-i] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Take the controls help column headers from one function - in `scripts/ui/glyph_hints.gd` a (review + tweak) [feat:xlite-20261112-take-the-controls-help-column-headers-fr] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Add plain tooltips to the settings widgets - in `scripts/mission/mission_select.gd` add `s (review + tweak) [feat:xlite-20261112-add-plain-tooltips-to-the-settings-widge] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Add the Loc hook and use it in the save slot picker - create `scripts/ui/loc.gd` with `cla (review + tweak) [feat:xlite-20261112-add-the-loc-hook-and-use-it-in-the-save-] ---

# --- 27B-decomposed from roadmap [2026-11-14]: Route the controls help action labels through Loc - in the row loop of `_populate()` in `s (review + tweak) [feat:xlite-20261114-route-the-controls-help-action-labels-th] ---

# --- 27B-decomposed from roadmap [2026-11-14]: Route codex enemy and soldier names through Loc - in `scripts/codex/codex_data.gd` make `e (review + tweak) [feat:xlite-20261114-route-codex-enemy-and-soldier-names-thro] ---

# --- 27B-decomposed from roadmap [2026-11-15]: Add a key extraction tool for the Loc calls - create `tools/extract_loc_keys.py` with `ext (review + tweak) [feat:xlite-20261115-add-a-key-extraction-tool-for-the-loc-ca] ---

# --- 27B-decomposed from roadmap [2026-11-15]: Keep each Loc key tied to one English text - create `tests/test_loc_keys_consistent.gd` (` (review + tweak) [feat:xlite-20261115-keep-each-loc-key-tied-to-one-english-te] ---

# --- 27B-decomposed from roadmap [2026-11-15]: Print an ASCII preview of a generated mission - in `tools/mission_level_generator.py` add  (review + tweak) [feat:xlite-20261115-print-an-ascii-preview-of-a-generated-mi] ---

# --- 27B-decomposed from roadmap [2026-11-15]: Give ASSASSINATE missions a real target - `generate()` in `tools/mission_level_generator.p (review + tweak) [feat:xlite-20261115-give-assassinate-missions-a-real-target-] ---

# --- 27B-decomposed from roadmap [2026-11-15]: Let the generator set the SURVIVE turn count - add a `max_turns=8` parameter to `generate( (review + tweak) [feat:xlite-20261115-let-the-generator-set-the-survive-turn-c] ---

# --- 27B-decomposed from roadmap [2026-11-15]: Sweep a range of seeds for generator failures - in `tools/mission_level_generator.py` add  (review + tweak) [feat:xlite-20261115-sweep-a-range-of-seeds-for-generator-fai] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Add an enemy mix option that leaves the default alone - in `tools/mission_level_generator. (review + tweak) [feat:xlite-20261116-add-an-enemy-mix-option-that-leaves-the-] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Print a generated mission summary - in `tools/mission_level_generator.py` add `summarize_m (review + tweak) [feat:xlite-20261116-print-a-generated-mission-summary-in-too] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Add the roster ordering helper - create `scripts/roster/roster_sort.gd` (`class_name Roste (review + tweak) [feat:xlite-20261116-add-the-roster-ordering-helper-create-sc] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Add the auto-fill selection helper - in `scripts/roster/roster_sort.gd` add `static func a (review + tweak) [feat:xlite-20261116-add-the-auto-fill-selection-helper-in-sc] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Name the sort modes for the UI - in `scripts/roster/roster_sort.gd` add `static func mode_ (review + tweak) [feat:xlite-20261116-name-the-sort-modes-for-the-ui-in-script] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Add the sort selector to the squad screen - in `scripts/mission/roster_view.gd` add `var _ (review + tweak) [feat:xlite-20261116-add-the-sort-selector-to-the-squad-scree] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Add the Auto-fill squad button - in `scripts/mission/roster_view.gd` add `static func auto (review + tweak) [feat:xlite-20261116-add-the-auto-fill-squad-button-in-script] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Test the spawn-proximity geometry helpers - create `tools/tests/test_fix_enemy_spawn_proxi (review + tweak) [feat:xlite-20261116-test-the-spawn-proximity-geometry-helper] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Test the relocation search - extend `tools/tests/test_fix_enemy_spawn_proximity.py` with a (review + tweak) [feat:xlite-20261116-test-the-relocation-search-extend-tools-] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Make `building_editor.py` importable and test its text helpers - `tools/building_editor.py (review + tweak) [feat:xlite-20261116-make-building-editor-py-importable-and-t] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Test the building reachability check - extend `tools/tests/test_building_editor.py` with a (review + tweak) [feat:xlite-20261116-test-the-building-reachability-check-ext] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Test the spawn-proximity audit on a temp mission - extend `tools/tests/test_fix_enemy_spaw (review + tweak) [feat:xlite-20261116-test-the-spawn-proximity-audit-on-a-temp] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Add the version label formatter - in `scripts/release/build_info.gd` add `static func vers (review + tweak) [feat:xlite-20261116-add-the-version-label-formatter-in-scrip] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Show the version footer on the hub - in `scripts/mission/mission_hub.gd` add `static func  (review + tweak) [feat:xlite-20261116-show-the-version-footer-on-the-hub-in-sc] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Add the reduced motion settings reader - in `scripts/settings/window_config.gd` add `stati (review + tweak) [feat:xlite-20261116-add-the-reduced-motion-settings-reader-i] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Add the reduced motion setter - in `scripts/settings/window_config.gd` add `func set_reduc (review + tweak) [feat:xlite-20261116-add-the-reduced-motion-setter-in-scripts] ---

# --- 27B-decomposed from roadmap [2026-11-18]: Add the damage number rise helper - in `scripts/ui/damage_number.gd` add `static func rise (review + tweak) [feat:xlite-20261118-add-the-damage-number-rise-helper-in-scr] ---

# --- 27B-decomposed from roadmap [2026-11-18]: Add the Reduced motion checkbox - in `scripts/mission/mission_select.gd` `_setup_settings_ (review + tweak) [feat:xlite-20261118-add-the-reduced-motion-checkbox-in-scrip] ---

# --- 27B-decomposed from roadmap [2026-11-18]: Reset Reduced motion with the other settings defaults - in `scripts/mission/mission_select (review + tweak) [feat:xlite-20261118-reset-reduced-motion-with-the-other-sett] ---

# --- 27B-decomposed from roadmap [2026-11-18]: Add the preset table - create `scripts/ui/ui_scale_presets.gd` (`class_name UiScalePresets (review + tweak) [feat:xlite-20261118-add-the-preset-table-create-scripts-ui-u] ---

# --- 27B-decomposed from roadmap [2026-11-18]: Pin the presets to the clamp - extend `tests/test_ui_scale_presets.gd` with `test_every_pr (review + tweak) [feat:xlite-20261118-pin-the-presets-to-the-clamp-extend-test] ---

# --- 27B-decomposed from roadmap [2026-11-18]: Add the Interface size dropdown - in `scripts/mission/mission_select.gd` `_setup_settings_ (review + tweak) [feat:xlite-20261118-add-the-interface-size-dropdown-in-scrip] ---

# --- 27B-decomposed from roadmap [2026-11-18]: Reset Interface size with the other settings defaults - in `scripts/mission/mission_select (review + tweak) [feat:xlite-20261118-reset-interface-size-with-the-other-sett] ---

# --- 27B-decomposed from roadmap [2026-11-18]: Add the price table - create `scripts/tech/tech_prices.gd` (`class_name TechPrices`, `exte (review + tweak) [feat:xlite-20261118-add-the-price-table-create-scripts-tech-] ---

# --- 27B-decomposed from roadmap [2026-11-18]: Make the tech tree read the table - in `scripts/mission/tech_tree.gd` replace the two lite (review + tweak) [feat:xlite-20261118-make-the-tech-tree-read-the-table-in-scr] ---

# --- 27B-decomposed from roadmap [2026-11-18]: Add the totals helper - in `scripts/tech/tech_prices.gd` add `static func total_for(tech_n (review + tweak) [feat:xlite-20261118-add-the-totals-helper-in-scripts-tech-te] ---

# --- 27B-decomposed from roadmap [2026-11-18]: Add the remaining-cost text helper - in `scripts/tech/tech_prices.gd` add `static func rem (review + tweak) [feat:xlite-20261118-add-the-remaining-cost-text-helper-in-sc] ---

# --- 27B-decomposed from roadmap [2026-11-18]: Show the remaining total on the tech tree - in `scripts/mission/tech_tree.gd` `_ready()` a (review + tweak) [feat:xlite-20261118-show-the-remaining-total-on-the-tech-tre] ---

# --- 27B-decomposed from roadmap [2026-11-18]: Add the all-reasons list - in `scripts/mission/mission_data.gd` add `func all_invalid_reas (review + tweak) [feat:xlite-20261118-add-the-all-reasons-list-in-scripts-miss] ---

# --- 27B-decomposed from roadmap [2026-11-18]: Add the summary line - in `scripts/mission/mission_data.gd` add `func validation_summary() (review + tweak) [feat:xlite-20261118-add-the-summary-line-in-scripts-mission-] ---

# --- 27B-decomposed from roadmap [2026-11-18]: Pin that shipped missions report nothing - create `tests/test_all_missions_have_no_reasons (review + tweak) [feat:xlite-20261118-pin-that-shipped-missions-report-nothing] ---

# --- 27B-decomposed from roadmap [2026-11-18]: Add the stars sentence - create `scripts/mission/result_text.gd` (`class_name ResultText`, (review + tweak) [feat:xlite-20261118-add-the-stars-sentence-create-scripts-mi] ---

# --- 27B-decomposed from roadmap [2026-11-19]: Add the turns against par sentence - in `scripts/mission/result_text.gd` add `static func  (review + tweak) [feat:xlite-20261119-add-the-turns-against-par-sentence-in-sc] ---

# --- 27B-decomposed from roadmap [2026-11-19]: Add the casualties sentence - in `scripts/mission/result_text.gd` add `static func casualt (review + tweak) [feat:xlite-20261119-add-the-casualties-sentence-in-scripts-m] ---

# --- 27B-decomposed from roadmap [2026-11-19]: Add the summary lines - in `scripts/mission/result_text.gd` add `static func summary_lines (review + tweak) [feat:xlite-20261119-add-the-summary-lines-in-scripts-mission] ---

# --- 27B-decomposed from roadmap [2026-11-19]: Add the cooldown label - create `scripts/units/readiness_text.gd` (`class_name ReadinessTe (review + tweak) [feat:xlite-20261119-add-the-cooldown-label-create-scripts-un] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the cost text - in `scripts/units/readiness_text.gd` add `static func ap_cost_text(cos (review + tweak) [feat:xlite-20261120-add-the-cost-text-in-scripts-units-readi] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the affordability text - in `scripts/units/readiness_text.gd` add `static func afforda (review + tweak) [feat:xlite-20261120-add-the-affordability-text-in-scripts-un] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the missions to heal sentence - create `scripts/roster/recovery_text.gd` (`class_name  (review + tweak) [feat:xlite-20261120-add-the-missions-to-heal-sentence-create] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the progress sentence - in `scripts/roster/recovery_text.gd` add `static func progress (review + tweak) [feat:xlite-20261120-add-the-progress-sentence-in-scripts-ros] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the combined recovery line - in `scripts/roster/recovery_text.gd` add `static func des (review + tweak) [feat:xlite-20261120-add-the-combined-recovery-line-in-script] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the turn counter text - create `scripts/mission/turn_text.gd` (`class_name TurnText`,  (review + tweak) [feat:xlite-20261120-add-the-turn-counter-text-create-scripts] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the turns left text - in `scripts/mission/turn_text.gd` add `static func remaining_tex (review + tweak) [feat:xlite-20261120-add-the-turns-left-text-in-scripts-missi] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the urgency level - in `scripts/mission/turn_text.gd` add `const URGENCY_CALM: int = 0 (review + tweak) [feat:xlite-20261120-add-the-urgency-level-in-scripts-mission] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the upkeep status text - create `scripts/roster/upkeep_text.gd` (`class_name UpkeepTex (review + tweak) [feat:xlite-20261120-add-the-upkeep-status-text-create-script] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the squad bill text - in `scripts/roster/upkeep_text.gd` add `static func squad_bill(u (review + tweak) [feat:xlite-20261120-add-the-squad-bill-text-in-scripts-roste] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the growth table rows - create `scripts/roster/growth_table.gd` (`class_name GrowthTab (review + tweak) [feat:xlite-20261120-add-the-growth-table-rows-create-scripts] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the growth table text - in `scripts/roster/growth_table.gd` add `static func row_text( (review + tweak) [feat:xlite-20261120-add-the-growth-table-text-in-scripts-ros] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the slot label - create `scripts/roster/equipment_text.gd` (`class_name EquipmentText` (review + tweak) [feat:xlite-20261120-add-the-slot-label-create-scripts-roster] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the tier label - in `scripts/roster/equipment_text.gd` add `static func tier_label(tie (review + tweak) [feat:xlite-20261120-add-the-tier-label-in-scripts-roster-equ] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the bonus text - in `scripts/roster/equipment_text.gd` add `static func bonus_text(tie (review + tweak) [feat:xlite-20261120-add-the-bonus-text-in-scripts-roster-equ] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the cost text - in `scripts/roster/equipment_text.gd` add `static func cost_text(tier: (review + tweak) [feat:xlite-20261120-add-the-cost-text-in-scripts-roster-equi] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the summary line - in `scripts/roster/equipment_text.gd` add `static func summary(slot (review + tweak) [feat:xlite-20261120-add-the-summary-line-in-scripts-roster-e] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the penalty text - create `scripts/roster/scar_text.gd` (`class_name ScarText`, `exten (review + tweak) [feat:xlite-20261121-add-the-penalty-text-create-scripts-rost] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the outcome text - in `scripts/roster/scar_text.gd` add `static func outcome_text(woun (review + tweak) [feat:xlite-20261121-add-the-outcome-text-in-scripts-roster-s] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the warning line - in `scripts/roster/scar_text.gd` add `static func warning_line(woun (review + tweak) [feat:xlite-20261121-add-the-warning-line-in-scripts-roster-s] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the severity needed text - in `scripts/roster/scar_text.gd` add `static func severity_ (review + tweak) [feat:xlite-20261121-add-the-severity-needed-text-in-scripts-] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the movement text - create `scripts/units/status_modifier_text.gd` (`class_name Status (review + tweak) [feat:xlite-20261121-add-the-movement-text-create-scripts-uni] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the aim text - in `scripts/units/status_modifier_text.gd` add `static func aim_text(ef (review + tweak) [feat:xlite-20261121-add-the-aim-text-in-scripts-units-status] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the modifier lines - in `scripts/units/status_modifier_text.gd` add `static func lines (review + tweak) [feat:xlite-20261121-add-the-modifier-lines-in-scripts-units-] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the summary string - in `scripts/units/status_modifier_text.gd` add `static func summa (review + tweak) [feat:xlite-20261121-add-the-summary-string-in-scripts-units-] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the terrain names - create `scripts/grid/terrain_legend.gd` (`class_name TerrainLegend (review + tweak) [feat:xlite-20261121-add-the-terrain-names-create-scripts-gri] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the cost text - in `scripts/grid/terrain_legend.gd` add `static func cost_text(terrain (review + tweak) [feat:xlite-20261121-add-the-cost-text-in-scripts-grid-terrai] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the legend lines - in `scripts/grid/terrain_legend.gd` add `const LEGEND_ORDER: Array[ (review + tweak) [feat:xlite-20261121-add-the-legend-lines-in-scripts-grid-ter] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the route text - in `scripts/grid/terrain_legend.gd` add `static func route_text(terra (review + tweak) [feat:xlite-20261121-add-the-route-text-in-scripts-grid-terra] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the combo names - create `scripts/units/combo_text.gd` (`class_name ComboText`, `exten (review + tweak) [feat:xlite-20261122-add-the-combo-names-create-scripts-units] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the combo label - in `scripts/units/combo_text.gd` add `static func label(combo_name:  (review + tweak) [feat:xlite-20261122-add-the-combo-label-in-scripts-units-com] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the combo sentence - in `scripts/units/combo_text.gd` add `static func combo_text(setu (review + tweak) [feat:xlite-20261122-add-the-combo-sentence-in-scripts-units-] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the combo count - in `scripts/units/combo_text.gd` add `static func combo_count(setup_ (review + tweak) [feat:xlite-20261122-add-the-combo-count-in-scripts-units-com] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the prompt text - create `scripts/mission/campaign_branch_text.gd` (`class_name Campai (review + tweak) [feat:xlite-20261122-add-the-prompt-text-create-scripts-missi] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the option text - in `scripts/mission/campaign_branch_text.gd` add `static func option (review + tweak) [feat:xlite-20261122-add-the-option-text-in-scripts-mission-c] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the choice lines - in `scripts/mission/campaign_branch_text.gd` add `static func choic (review + tweak) [feat:xlite-20261122-add-the-choice-lines-in-scripts-mission-] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the chosen text - in `scripts/mission/campaign_branch_text.gd` add `static func chosen (review + tweak) [feat:xlite-20261122-add-the-chosen-text-in-scripts-mission-c] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Morale text helpers - create `scripts/battle/morale_text.gd` (`class_name MoraleText`, `ex (review + tweak) [feat:xlite-20261122-morale-text-helpers-create-scripts-battl] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Charge momentum text helpers - create `scripts/battle/momentum_text.gd` (`class_name Momen (review + tweak) [feat:xlite-20261122-charge-momentum-text-helpers-create-scri] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Rage meter text helpers - create `scripts/battle/rage_meter_text.gd` (`class_name RageMete (review + tweak) [feat:xlite-20261122-rage-meter-text-helpers-create-scripts-b] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Suppression text helpers - create `scripts/battle/suppression_text.gd` (`class_name Suppre (review + tweak) [feat:xlite-20261122-suppression-text-helpers-create-scripts-] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Streak bonus text helpers - create `scripts/battle/streak_text.gd` (`class_name StreakText (review + tweak) [feat:xlite-20261123-streak-bonus-text-helpers-create-scripts] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Overkill text helpers - create `scripts/battle/overkill_text.gd` (`class_name OverkillText (review + tweak) [feat:xlite-20261123-overkill-text-helpers-create-scripts-bat] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Shield absorb text helpers - create `scripts/battle/shield_text.gd` (`class_name ShieldTex (review + tweak) [feat:xlite-20261123-shield-absorb-text-helpers-create-script] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Lifesteal text helpers - create `scripts/battle/lifesteal_text.gd` (`class_name LifestealT (review + tweak) [feat:xlite-20261123-lifesteal-text-helpers-create-scripts-ba] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Execute threshold text helpers - create `scripts/battle/execute_text.gd` (`class_name Exec (review + tweak) [feat:xlite-20261123-execute-threshold-text-helpers-create-sc] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Action point text helpers - create `scripts/units/ap_pool_text.gd` (`class_name ApPoolText (review + tweak) [feat:xlite-20261123-action-point-text-helpers-create-scripts] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Ammo text helpers - create `scripts/battle/ammo_text.gd` (`class_name AmmoText`, `extends  (review + tweak) [feat:xlite-20261123-ammo-text-helpers-create-scripts-battle-] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Critical hit text helpers - create `scripts/battle/crit_text.gd` (`class_name CritText`, ` (review + tweak) [feat:xlite-20261123-critical-hit-text-helpers-create-scripts] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Range band text helpers - create `scripts/battle/range_band_text.gd` (`class_name RangeBan (review + tweak) [feat:xlite-20261123-range-band-text-helpers-create-scripts-b] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Knockback text helpers - create `scripts/battle/knockback_text.gd` (`class_name KnockbackT (review + tweak) [feat:xlite-20261123-knockback-text-helpers-create-scripts-ba] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Heal text helpers - create `scripts/battle/heal_text.gd` (`class_name HealText`, `extends  (review + tweak) [feat:xlite-20261123-heal-text-helpers-create-scripts-battle-] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Campaign pacing report tool - the campaign is 57 numbered missions plus a tutorial in `mis (review + tweak) [feat:xlite-20261123-campaign-pacing-report-tool-the-campaign] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Asset attribution audit tool - `assets/ATTRIBUTION.md` documents sources, but nothing chec (review + tweak) [feat:xlite-20261123-asset-attribution-audit-tool-assets-attr] ---

# --- 27B-decomposed from roadmap [2026-11-24]: Save file inspector tool - a tester with a broken run can only read raw JSON in `user://sa (review + tweak) [feat:xlite-20261124-save-file-inspector-tool-a-tester-with-a] ---

# --- 27B-decomposed from roadmap [2026-11-24]: Slot bundle export and import - a save slot is several files (`slot1_roster`, `_tech`, `_s (review + tweak) [feat:xlite-20261124-slot-bundle-export-and-import-a-save-slo] ---

# --- 27B-decomposed from roadmap [2026-11-24]: Codex shows class abilities and enemy factions - `scripts/mission/codex_view.gd` (`_popula (review + tweak) [feat:xlite-20261124-codex-shows-class-abilities-and-enemy-fa] ---

# --- 27B-decomposed from roadmap [2026-11-24]: Shipped stat audit - `EnemyStatsValidator.ok(stats)` (`scripts/units/enemy_stats_validator (review + tweak) [feat:xlite-20261124-shipped-stat-audit-enemystatsvalidator-o] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Credits screen - `assets/ATTRIBUTION.md` records licences (CC0 audio, AI-generated art) bu (review + tweak) [feat:xlite-20261125-credits-screen-assets-attribution-md-rec] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Mission SVG preview tool - designers (see `docs/LEVEL_DESIGN_GUIDELINES.md`) can only judg (review + tweak) [feat:xlite-20261125-mission-svg-preview-tool-designers-see-d] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Menu button click sound - `assets/audio/sfx/confirm.ogg` ships (ATTRIBUTION.md: "not yet w (review + tweak) [feat:xlite-20261125-menu-button-click-sound-assets-audio-sfx] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Mission file field lint tool - mission `.tres` files are hand-edited and script-generated, (review + tweak) [feat:xlite-20261125-mission-file-field-lint-tool-mission-tre] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Enemy mix usage report tool - `Unit.EnemyType` in `scripts/units/unit.gd` has 12 archetype (review + tweak) [feat:xlite-20261125-enemy-mix-usage-report-tool-unit-enemyty] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Spawn ambush check tool - `docs/LEVEL_DESIGN_GUIDELINES.md` section 2 says no player spawn (review + tweak) [feat:xlite-20261125-spawn-ambush-check-tool-docs-level-desig] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Mission layout checklist lint - `docs/LEVEL_DESIGN_GUIDELINES.md` ends with an authoring c (review + tweak) [feat:xlite-20261125-mission-layout-checklist-lint-docs-level] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Patrol route lint tool - `enemy_patrol_routes` in `missions/*.tres` (for example the route (review + tweak) [feat:xlite-20261125-patrol-route-lint-tool-enemy-patrol-rout] ---

# --- 27B-decomposed from roadmap [2026-11-26]: High ground contest check tool - `high_ground_cells` in `missions/*.tres` give a hit and d (review + tweak) [feat:xlite-20261126-high-ground-contest-check-tool-high-grou] ---

# --- 27B-decomposed from roadmap [2026-11-26]: GDScript function length report tool - the largest scripts (`scripts/battle/battle.gd`, `s (review + tweak) [feat:xlite-20261126-gdscript-function-length-report-tool-the] ---

# --- 27B-decomposed from roadmap [2026-11-26]: Unused signal audit tool - scripts declare `signal` lines but nothing checks that each one (review + tweak) [feat:xlite-20261126-unused-signal-audit-tool-scripts-declare] ---

# --- 27B-decomposed from roadmap [2026-11-27]: Doc path reference check tool - `README.md`, `AGENTS.md` and `docs/*.md` name many files i (review + tweak) [feat:xlite-20261127-doc-path-reference-check-tool-readme-md-] ---

# --- 27B-decomposed from roadmap [2026-11-27]: GUT test hygiene lint tool - the same mistakes keep costing runs: a helper named `func _te (review + tweak) [feat:xlite-20261127-gut-test-hygiene-lint-tool-the-same-mist] ---

# --- 27B-decomposed from roadmap [2026-11-27]: Commit changelog tool - releases (`tools/export.sh`, `tools/publish_itch.sh`) have no chan (review + tweak) [feat:xlite-20261127-commit-changelog-tool-releases-tools-exp] ---

# --- 27B-decomposed from roadmap [2026-11-28]: Version sync check tool - `export_presets.cfg` says its version is "kept in lock-step with (review + tweak) [feat:xlite-20261128-version-sync-check-tool-export-presets-c] ---

# --- 27B-decomposed from roadmap [2026-11-28]: Resource path reference check tool - scenes, missions and scripts hold `res://` paths (`pr (review + tweak) [feat:xlite-20261128-resource-path-reference-check-tool-scene] ---

# --- 27B-decomposed from roadmap [2026-11-28]: Player-facing copy scan tool - in-game text must avoid exclamation marks and emoji (the pr (review + tweak) [feat:xlite-20261128-player-facing-copy-scan-tool-in-game-tex] ---

# --- 27B-decomposed from roadmap [2026-11-28]: Untested script inventory tool - 969 files sit in `tests/` but nothing lists which `script (review + tweak) [feat:xlite-20261128-untested-script-inventory-tool-969-files] ---

# --- 27B-decomposed from roadmap [2026-11-28]: Text format helpers - each text helper formats counts by hand (`"1 shot left"` against `"% (review + tweak) [feat:xlite-20261128-text-format-helpers-each-text-helper-for] ---

# --- 27B-decomposed from roadmap [2026-11-29]: Colour vision palettes and contrast helper - `grid_renderer.gd` and `cover_object.gd` read (review + tweak) [feat:xlite-20261129-colour-vision-palettes-and-contrast-help] ---
- [ ] [T1] scripts/ui/colour_palettes.gd — Add `static func colour_distance(a: Color, b: Color) -> float` for Euclidean distance and `static func all_distinct(palette: String, min_distance: float) -> bool` to check role separation. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_colour_palettes_distinct.gd -gexit` shows `All tests passed`. (cat:godot; multifile:no) [feat:xlite-20261129-colour-vision-palettes-and-contrast-help]
- [ ] [T2] tests/test_colour_palettes_contrast.gd — Create test file with `test_black_luminance_is_zero`, `test_white_luminance_is_one`, `test_white_on_black_is_twenty_one`, `test_same_colour_is_one`, and `test_ratio_is_symmetric`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_colour_palettes_contrast.gd -gexit` shows `All tests passed`. (cat:test; multifile:no) [feat:xlite-20261129-colour-vision-palettes-and-contrast-help]
- [ ] [T2] tests/test_colour_palettes_table.gd — Create test file with `test_names_in_order`, `test_every_palette_has_every_role`, `test_ally_colour_is_blue`, `test_tritanopia_hit_differs_from_deuteranopia`, and `test_unknown_palette_is_white`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_colour_palettes_table.gd -gexit` shows `All tests passed`. (cat:test; multifile:no) [feat:xlite-20261129-colour-vision-palettes-and-contrast-help]
- [ ] [T2] tests/test_colour_palettes_min_contrast.gd — Create test file with `test_every_palette_reads_on_black`, `test_unknown_palette_is_zero`, and `test_white_background_is_lower_than_black_for_bright_roles`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_colour_palettes_min_contrast.gd -gexit` shows `All tests passed`. (cat:test; multifile:no) [feat:xlite-20261129-colour-vision-palettes-and-contrast-help]
- [ ] [T2] tests/test_colour_palettes_distinct.gd — Create test file with `test_distance_of_black_and_white`, `test_distance_of_same_colour_is_zero`, `test_every_palette_is_distinct_at_quarter`, and `test_impossible_distance_fails`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_colour_palettes_distinct.gd -gexit` shows `All tests passed`. (cat:test; multifile:no) [feat:xlite-20261129-colour-vision-palettes-and-contrast-help]

# --- 27B-decomposed from roadmap [2026-11-29]: Mission reachability check - `MissionValidator` (`scripts/mission/mission_validator.gd`) c (review + tweak) [feat:xlite-20261129-mission-reachability-check-missionvalida] ---
- [ ] [T1] scripts/mission/mission_reach.gd — Add `class_name MissionReach extends RefCounted` and `static func reachable_cells(size: Vector2i, blocked: Array, start: Vector2i) -> Dictionary` implementing 4-neighbour flood fill returning `{cell: true}` (empty if start blocked/out-of-bounds). VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_mission_reach_cells.gd -gexit` shows "All tests passed". (cat:godot; multifile:no) [feat:xlite-20261129-mission-reachability-check-missionvalida]
- [ ] [T3] scripts/mission/mission_reach.gd — Add `static func unreachable_from(size: Vector2i, blocked: Array, start: Vector2i, targets: Array) -> Array` returning targets not in flood fill (input order; blocked/OOB targets included). VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_mission_reach_targets.gd -gexit` shows "All tests passed". (cat:godot; multifile:no) [feat:xlite-20261129-mission-reachability-check-missionvalida]
- [ ] [T2] tests/test_mission_reach_cells.gd — Add `extends GutTest`, `const MissionReach := preload("res://scripts/mission/mission_reach.gd")`, and tests `test_open_grid_reaches_every_cell` (3x3=9), `test_wall_column_splits_grid` (5x3 blocked x=2, start(0,0)=6), `test_blocked_start_is_empty`, `test_out_of_bounds_start_is_empty`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_mission_reach_cells.gd -gexit` shows "All tests passed". (cat:test; multifile:no) [feat:xlite-20261129-mission-reachability-check-missionvalida]
- [ ] [T4] tests/test_mission_reach_targets.gd — Add `extends GutTest`, `const MissionReach := preload("res://scripts/mission/mission_reach.gd")`, and tests `test_all_reachable_gives_empty`, `test_walled_off_target_listed`, `test_blocked_target_listed`, `test_order_follows_targets`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_mission_reach_targets.gd -gexit` shows "All tests passed". (cat:test; multifile:no) [feat:xlite-20261129-mission-reachability-check-missionvalida]
- [ ] [T5] scripts/mission/mission_reach.gd — Add `static func problems(m: MissionData) -> Array[String]` using obstacles as blocked, first player spawn as start; returns specific strings for unreachable enemy spawns, extraction zone (type 1), or target cell (type 3); empty array if no player spawns. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_mission_reach_problems.gd -gexit` shows "All tests passed". (cat:godot; multifile:no) [feat:xlite-20261129-mission-reachability-check-missionvalida]

# --- 27B-decomposed from roadmap [2026-11-29]: Movement range cells - `Battle._reachable` in `scripts/battle/battle.gd` computes where a  (review + tweak) [feat:xlite-20261129-movement-range-cells-battle-reachable-in] ---
- [ ] [T1] scripts/grid/move_range.gd — Add `class_name MoveRange`, `extends RefCounted`, and `const TileCost := preload("res://scripts/grid/tile_cost.gd")` to the new file. VERIFY: `grep -q "class_name MoveRange" scripts/grid/move_range.gd && grep -q "const TileCost" scripts/grid/move_range.gd`. (cat:godot; multifile:no) [feat:xlite-20261129-movement-range-cells-battle-reachable-in]
- [ ] [T1] scripts/grid/move_range.gd — Add `static func cells(size: Vector2i, terrain: Dictionary, occupied: Array, origin: Vector2i, budget: int) -> Dictionary` implementing Dijkstra over 4-neighbours with `TileCost.cost_for_terrain`, blocking `IMPASSABLE_COST` and `occupied` cells, returning `{cell: cost}` for costs <= budget (0 for origin) or `{}` if budget < 0. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_move_range_cells.gd -gexit`. (cat:godot; multifile:no) [feat:xlite-20261129-movement-range-cells-battle-reachable-in]
- [ ] [T1] scripts/grid/move_range.gd — Add `static func cost_to(size: Vector2i, terrain: Dictionary, occupied: Array, origin: Vector2i, target: Vector2i, budget: int) -> int` returning the cost from `cells` or -1 if unreachable. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_move_range_cost_to.gd -gexit`. (cat:godot; multifile:no) [feat:xlite-20261129-movement-range-cells-battle-reachable-in]
- [ ] [T1] tests/test_move_range_cost_to.gd — Create `extends GutTest` file with `const MoveRange := preload("res://scripts/grid/move_range.gd")` and tests `test_straight_line_cost`, `test_unreachable_is_minus_one`, `test_cost_of_origin_is_zero`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_move_range_cost_to.gd -gexit`. (cat:test; multifile:no) [feat:xlite-20261129-movement-range-cells-battle-reachable-in]
- [ ] [T1] scripts/grid/move_range.gd — Add `static func best_cell_toward(reach: Dictionary, goal: Vector2i) -> Vector2i` selecting the cell with min Manhattan distance to goal, breaking ties by lower cost, then lower y, then lower x; return `goal` if `reach` is empty. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_move_range_best_cell.gd -gexit`. (cat:godot; multifile:no) [feat:xlite-20261129-movement-range-cells-battle-reachable-in]
- [ ] [T1] scripts/grid/move_range.gd — Add `static func attack_cells(reach: Dictionary, size: Vector2i, attack_range: int) -> Dictionary` returning `{cell: true}` for all in-bounds cells within Manhattan `attack_range` of any key in `reach`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_move_range_attack_cells.gd -gexit`. (cat:godot; multifile:no) [feat:xlite-20261129-movement-range-cells-battle-reachable-in]
- [ ] [T1] tests/test_move_range_cells.gd — Create `extends GutTest` file with `const MoveRange := preload("res://scripts/grid/move_range.gd")` and tests `test_open_budget_two_reaches_six_cells`, `test_origin_costs_zero`, `test_rubble_costs_three`, `test_budget_three_enters_rubble`, `test_wall_blocks`, `test_occupied_cell_blocks`, `test_negative_budget_is_empty`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_move_range_cells.gd -gexit`. (cat:test; multifile:no) [feat:xlite-20261129-movement-range-cells-battle-reachable-in]
- [ ] [T1] tests/test_move_range_best_cell.gd — Create `extends GutTest` file with `const MoveRange := preload("res://scripts/grid/move_range.gd")` and tests `test_closest_reachable_cell_wins`, `test_tie_goes_to_lower_cost`, `test_tie_goes_to_lower_y_then_x`, `test_empty_reach_returns_goal`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_move_range_best_cell.gd -gexit`. (cat:test; multifile:no) [feat:xlite-20261129-movement-range-cells-battle-reachable-in]
- [ ] [T1] tests/test_move_range_attack_cells.gd — Create `extends GutTest` file with `const MoveRange := preload("res://scripts/grid/move_range.gd")` and tests `test_range_zero_equals_reach`, `test_range_one_adds_a_ring`, `test_cells_outside_the_grid_are_dropped`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_move_range_attack_cells.gd -gexit`. (cat:test; multifile:no) [feat:xlite-20261129-movement-range-cells-battle-reachable-in]

# --- 27B-decomposed from roadmap [2026-11-29]: Combat log line formatter - the battle has damage numbers but no readable log of what happ (review + tweak) [feat:xlite-20261129-combat-log-line-formatter-the-battle-has] ---
- [ ] [T1] scripts/battle/combat_log_format.gd — Add `class_name CombatLogFormat extends RefCounted` and `static func line(event: Dictionary) -> String` handling hit, miss, kill, heal, move types with singular/plural tile logic, defaulting missing actor/target to "Unit" and missing amount/tiles to 0, returning "" for unknown/missing types. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_combat_log_line.gd -gexit` shows `All tests passed`. (cat:godot; multifile:no) [feat:xlite-20261129-combat-log-line-formatter-the-battle-has]
- [ ] [T2] tests/test_combat_log_line.gd — Create GutTest file with `const CombatLogFormat := preload("res://scripts/battle/combat_log_format.gd")` and tests for each event type, singular tile case, unknown type empty string, and missing names defaulting to "Unit". VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_combat_log_line.gd -gexit` shows `All tests passed`. (cat:test; multifile:no) [feat:xlite-20261129-combat-log-line-formatter-the-battle-has]
- [ ] [T4] tests/test_combat_log_lines.gd — Create GutTest file with tests for skipping unknown events, tail keeping last two, tail zero returning empty array, and tail larger than log returning all lines. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_combat_log_lines.gd -gexit` shows `All tests passed`. (cat:test; multifile:no) [feat:xlite-20261129-combat-log-line-formatter-the-battle-has]
- [ ] [T3] scripts/battle/combat_log_format.gd — Add `static func lines(events: Array) -> Array[String]` filtering non-empty lines in order and `static func tail(events: Array, count: int) -> Array[String]` returning last N lines (empty if count<=0, all if count>size). VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_combat_log_lines.gd -gexit` shows `All tests passed`. (cat:godot; multifile:no) [feat:xlite-20261129-combat-log-line-formatter-the-battle-has]
- [ ] [T5] scripts/battle/combat_log_format.gd — Add `static func totals(events: Array) -> Dictionary` calculating counts for hits, misses, kills and summing amount for damage (hits only) and healing (heals only). VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_combat_log_totals.gd -gexit` shows `All tests passed`. (cat:godot; multifile:no) [feat:xlite-20261129-combat-log-line-formatter-the-battle-has]

# --- 27B-decomposed from roadmap [2026-11-29]: Battle event log buffer - a combat log or a bug report needs the last N battle events kept (review + tweak) [feat:xlite-20261129-battle-event-log-buffer-a-combat-log-or-] ---
- [ ] [T3] scripts/battle/event_log.gd — Add `func last() -> Dictionary` returning `{}` if empty else the newest event, and `func count_of(type: String) -> int` counting events where `"type"` equals `type`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_event_log_query.gd -gexit` shows "All tests passed". (cat:godot; multifile:no) [feat:xlite-20261129-battle-event-log-buffer-a-combat-log-or-]
- [ ] [T1] scripts/battle/event_log.gd — Add `class_name EventLog extends RefCounted`, `var capacity: int`, `_init(p_capacity: int = 50)` clamping to min 1, `push(event: Dictionary) -> void` dropping oldest beyond capacity, `size() -> int`, `events() -> Array` returning a copy oldest-first, and `clear() -> void`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_event_log_buffer.gd -gexit` shows "All tests passed". (cat:godot; multifile:no) [feat:xlite-20261129-battle-event-log-buffer-a-combat-log-or-]
- [ ] [T5] scripts/battle/event_log.gd — Add `func to_json() -> String` returning `JSON.stringify({"capacity": capacity, "events": events()}, "", true)`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_event_log_json.gd -gexit` shows "All tests passed". (cat:godot; multifile:no) [feat:xlite-20261129-battle-event-log-buffer-a-combat-log-or-]
- [ ] [T2] tests/test_event_log_buffer.gd — Create `extends GutTest` with `const EventLog := preload("res://scripts/battle/event_log.gd")`, implementing `test_push_keeps_order`, `test_oldest_dropped_at_capacity` (cap 2, 3 pushes), `test_capacity_below_one_becomes_one`, `test_events_returns_a_copy`, and `test_clear_empties`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_event_log_buffer.gd -gexit` shows "All tests passed". (cat:test; multifile:no) [feat:xlite-20261129-battle-event-log-buffer-a-combat-log-or-]
- [ ] [T4] tests/test_event_log_query.gd — Create `extends GutTest` with `const EventLog := preload("res://scripts/battle/event_log.gd")`, implementing `test_last_of_empty_is_empty`, `test_last_returns_newest`, `test_count_of_type`, and `test_count_ignores_events_without_type`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_event_log_query.gd -gexit` shows "All tests passed". (cat:test; multifile:no) [feat:xlite-20261129-battle-event-log-buffer-a-combat-log-or-]

# --- 27B-decomposed from roadmap [2026-11-29]: Enemy retreat rule helpers - enemy behaviour has no rule for pulling back a wounded unit ( (review + tweak) [feat:xlite-20261129-enemy-retreat-rule-helpers-enemy-behavio] ---
- [ ] [T1] scripts/battle/retreat_rule.gd — Add static func is_wounded_enough(hp: int, max_hp: int, threshold_percent: int) -> bool and static func should_retreat(hp: int, max_hp: int, threshold_percent: int, allies_nearby: int, foes_nearby: int) -> bool. VERIFY: ~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_retreat_rule_decision.gd -gexit (cat:godot; multifile:no) [feat:xlite-20261129-enemy-retreat-rule-helpers-enemy-behavio]
- [ ] [T1] scripts/battle/retreat_rule.gd — Add static func retreat_cell(unit_cell: Vector2i, threats: Array, candidates: Array) -> Vector2i that selects the candidate with the largest minimum Chebyshev distance to any threat, breaking ties by lower y then lower x. VERIFY: ~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_retreat_rule_cell.gd -gexit (cat:godot; multifile:no) [feat:xlite-20261129-enemy-retreat-rule-helpers-enemy-behavio]
- [ ] [T1] scripts/battle/retreat_rule.gd — Add static func plan(hp: int, max_hp: int, threshold_percent: int, unit_cell: Vector2i, threats: Array, candidates: Array, allies_nearby: int) -> Dictionary that returns {"retreat": bool, "cell": Vector2i} based on should_retreat and retreat_cell. VERIFY: ~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_retreat_rule_plan.gd -gexit (cat:godot; multifile:no) [feat:xlite-20261129-enemy-retreat-rule-helpers-enemy-behavio]
- [ ] [T1] scripts/battle/retreat_rule.gd — Add class_name RetreatRule, extends RefCounted, and static func hp_percent(hp: int, max_hp: int) -> int that returns 0 if max_hp <= 0 else clampi(floori(100 * hp / max_hp), 0, 100). VERIFY: ~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_retreat_rule_percent.gd -gexit (cat:godot; multifile:no) [feat:xlite-20261129-enemy-retreat-rule-helpers-enemy-behavio]
- [ ] [T2] tests/test_retreat_rule_percent.gd — Add test_half_health, test_one_third_floors, test_over_max_is_capped, test_zero_max_is_zero, and test_negative_hp_is_zero verifying hp_percent logic. VERIFY: ~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_retreat_rule_percent.gd -gexit (cat:test; multifile:no) [feat:xlite-20261129-enemy-retreat-rule-helpers-enemy-behavio]
- [ ] [T2] tests/test_retreat_rule_decision.gd — Add test_at_threshold_is_wounded, test_above_threshold_is_not, test_outnumbered_and_wounded_retreats, test_wounded_but_not_outnumbered_holds, and test_healthy_and_outnumbered_holds. VERIFY: ~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_retreat_rule_decision.gd -gexit (cat:test; multifile:no) [feat:xlite-20261129-enemy-retreat-rule-helpers-enemy-behavio]
- [ ] [T2] tests/test_retreat_rule_cell.gd — Add test_farthest_from_threat_wins, test_tie_goes_to_lower_y_then_x, test_no_candidates_returns_unit_cell, test_no_threats_returns_first_candidate, and test_nearest_of_two_threats_is_used. VERIFY: ~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_retreat_rule_cell.gd -gexit (cat:test; multifile:no) [feat:xlite-20261129-enemy-retreat-rule-helpers-enemy-behavio]
- [ ] [T2] tests/test_retreat_rule_plan.gd — Add test_plan_retreats_to_far_cell and test_plan_holds_position_when_healthy verifying the plan output structure and logic. VERIFY: ~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_retreat_rule_plan.gd -gexit (cat:test; multifile:no) [feat:xlite-20261129-enemy-retreat-rule-helpers-enemy-behavio]

# --- 27B-decomposed from roadmap [2026-11-29]: Tile info text helpers - hovering a tile could show what it is, but terrain name, move cos (review + tweak) [feat:xlite-20261129-tile-info-text-helpers-hovering-a-tile-c] ---
- [ ] [T1] scripts/grid/tile_info_text.gd — Add `static func cover_text(cover_tier: int) -> String` returning "" for <=0 else `HitOdds.cover_tier_name(cover_tier)`, and `static func height_text(high_ground: bool) -> String` returning "High ground" or "". VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_tile_info_cover_height.gd -gexit` shows "All tests passed". (cat:godot; multifile:no) [feat:xlite-20261129-tile-info-text-helpers-hovering-a-tile-c]
- [ ] [T1] tests/test_tile_info_line.gd — Create GutTest file with tests for `line(0, 0, false)`, `line(2, 1, false)`, `line(-1, 2, true)`, and `line(9, 0, false)` verifying joined output strings. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_tile_info_line.gd -gexit` shows "All tests passed". (cat:test; multifile:no) [feat:xlite-20261129-tile-info-text-helpers-hovering-a-tile-c]
- [ ] [T1] scripts/grid/tile_info_text.gd — Add `static func line(terrain_type: int, cover_tier: int, high_ground: bool) -> String` joining non-empty parts of terrain name, move text, cover text, and height text with ", ". VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_tile_info_line.gd -gexit` shows "All tests passed". (cat:godot; multifile:no) [feat:xlite-20261129-tile-info-text-helpers-hovering-a-tile-c]
- [ ] [T1] scripts/grid/tile_info_text.gd — Add `class_name TileInfoText`, `extends RefCounted`, preloads for `TerrainLegend`, `TileCost`, `HitOdds`, and implement `static func move_text(terrain_type: int) -> String` returning "impassable" if cost >= `TileCost.IMPASSABLE_COST` else `"move cost %d"`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_tile_info_move.gd -gexit` shows "All tests passed". (cat:godot; multifile:no) [feat:xlite-20261129-tile-info-text-helpers-hovering-a-tile-c]
- [ ] [T1] tests/test_tile_info_cover_height.gd — Create GutTest file with `test_no_cover_is_empty`, `test_half_cover_name`, `test_full_cover_name`, `test_high_ground_label`, `test_low_ground_is_empty` verifying cover and height text helpers. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_tile_info_cover_height.gd -gexit` shows "All tests passed". (cat:test; multifile:no) [feat:xlite-20261129-tile-info-text-helpers-hovering-a-tile-c]
- [ ] [T1] scripts/grid/tile_info_text.gd — Add `static func describe_cell(terrain: Dictionary, covers: Dictionary, high_cells: Array, cell: Vector2i) -> String` resolving terrain/cover/high ground from maps and delegating to `line`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_tile_info_describe_cell.gd -gexit` shows "All tests passed". (cat:godot; multifile:no) [feat:xlite-20261129-tile-info-text-helpers-hovering-a-tile-c]
- [ ] [T1] tests/test_tile_info_move.gd — Create GutTest file with `test_crate_is_impassable`, `test_rubble_costs_three`, `test_hazard_costs_five`, `test_unknown_terrain_is_open` verifying `TileInfoText.move_text` outputs. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_tile_info_move.gd -gexit` shows "All tests passed". (cat:test; multifile:no) [feat:xlite-20261129-tile-info-text-helpers-hovering-a-tile-c]
- [ ] [T1] tests/test_tile_info_describe_cell.gd — Create GutTest file with `test_cell_in_all_maps`, `test_absent_cell_is_open`, `test_high_ground_only_cell` verifying `describe_cell` logic. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_tile_info_describe_cell.gd -gexit` shows "All tests passed". (cat:test; multifile:no) [feat:xlite-20261129-tile-info-text-helpers-hovering-a-tile-c]

# --- 27B-decomposed from roadmap [2026-11-29]: Mission briefing text helpers - the mission select screen shows names but there is no shar (review + tweak) [feat:xlite-20261129-mission-briefing-text-helpers-the-missio] ---
- [ ] [T1] scripts/mission/briefing_text.gd — Add `static func lines(objective_type: int, enemy_count: int, max_turns: int, theme: String) -> Array[String]` combining objective, enemy, time, and theme lines, dropping empty strings. VERIFY: ~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_briefing_text_lines.gd -gexit (cat:godot; multifile:no) [feat:xlite-20261129-mission-briefing-text-helpers-the-missio]
- [ ] [T1] scripts/mission/briefing_text.gd — Add `class_name BriefingText extends RefCounted` and `static func objective_line(objective_type: int) -> String` mapping 0-5 to specific strings and others to "Unknown objective". VERIFY: ~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_briefing_text_objective.gd -gexit (cat:godot; multifile:no) [feat:xlite-20261129-mission-briefing-text-helpers-the-missio]
- [ ] [T1] scripts/mission/briefing_text.gd — Add `static func time_line(objective_type: int, max_turns: int) -> String` returning "Time limit: %d turns" only if objective is 2 and turns > 0 (singular for 1), else "". VERIFY: ~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_briefing_text_counts.gd -gexit (cat:godot; multifile:no) [feat:xlite-20261129-mission-briefing-text-helpers-the-missio]
- [ ] [T1] tests/test_briefing_text_objective.gd — Create GutTest file with `const BriefingText := preload("res://scripts/mission/briefing_text.gd")` and tests for all objective types, out of range, and negative values. VERIFY: ~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_briefing_text_objective.gd -gexit (cat:test; multifile:no) [feat:xlite-20261129-mission-briefing-text-helpers-the-missio]
- [ ] [T1] scripts/mission/briefing_text.gd — Add `static func enemy_line(count: int) -> String` returning "No enemies" for <=0, "1 enemy" for 1, and "%d enemies" otherwise. VERIFY: ~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_briefing_text_counts.gd -gexit (cat:godot; multifile:no) [feat:xlite-20261129-mission-briefing-text-helpers-the-missio]
- [ ] [T1] tests/test_briefing_text_counts.gd — Create GutTest file with tests for enemy counts (0, 1, 6) and time line logic (survive objective, singular turn, other objectives, zero turns). VERIFY: ~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_briefing_text_counts.gd -gexit (cat:test; multifile:no) [feat:xlite-20261129-mission-briefing-text-helpers-the-missio]
- [ ] [T1] scripts/mission/briefing_text.gd — Add `static func theme_line(theme: String) -> String` returning "Terrain: " + theme.capitalize() for non-blank themes and "" for empty/whitespace. VERIFY: ~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_briefing_text_theme.gd -gexit (cat:godot; multifile:no) [feat:xlite-20261129-mission-briefing-text-helpers-the-missio]
- [ ] [T1] tests/test_briefing_text_theme.gd — Create GutTest file with tests for farmland theme, empty theme, and whitespace theme. VERIFY: ~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_briefing_text_theme.gd -gexit (cat:test; multifile:no) [feat:xlite-20261129-mission-briefing-text-helpers-the-missio]
- [ ] [T1] tests/test_briefing_text_lines.gd — Create GutTest file with tests for combined lines (objective 0, objective 2) and blank theme dropping. VERIFY: ~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_briefing_text_lines.gd -gexit (cat:test; multifile:no) [feat:xlite-20261129-mission-briefing-text-helpers-the-missio]

# --- 27B-decomposed from roadmap [2026-11-29]: Soldier summary text helpers - `RosterManager` saves each soldier as `name`, `health`, `ma (review + tweak) [feat:xlite-20261129-soldier-summary-text-helpers-rostermanag] ---
- [ ] [T1] scripts/roster/soldier_text.gd — Add `class_name SoldierText` and `static func health_text(health: int, max_health: int) -> String` that formats `"%d/%d HP"` clamping negative values to 0. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_soldier_text_health.gd -gexit` shows "All tests passed". (cat:godot; multifile:no) [feat:xlite-20261129-soldier-summary-text-helpers-rostermanag]
- [ ] [T1] scripts/roster/soldier_text.gd — Add `static func status_text(health: int, max_health: int) -> String` returning `"Down"` if health <= 0, `"Wounded"` if `health * 2 < max_health`, else `"Fit"`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_soldier_text_status.gd -gexit` shows "All tests passed". (cat:godot; multifile:no) [feat:xlite-20261129-soldier-summary-text-helpers-rostermanag]
- [ ] [T1] scripts/roster/soldier_text.gd — Add `static func line(entry: Dictionary, class_label: String) -> String` formatting `"<name>, <class_label>, <health_text>, <status_text>"` with defaults for missing keys and empty class label. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_soldier_text_line.gd -gexit` shows "All tests passed". (cat:godot; multifile:no) [feat:xlite-20261129-soldier-summary-text-helpers-rostermanag]
- [ ] [T1] scripts/roster/soldier_text.gd — Add `static func squad_lines(entries: Array, labels: Dictionary) -> Array[String]` mapping entries to lines using `line()`, skipping non-dictionaries and defaulting unknown classes to "Soldier". VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_soldier_text_squad.gd -gexit` shows "All tests passed". (cat:godot; multifile:no) [feat:xlite-20261129-soldier-summary-text-helpers-rostermanag]
- [ ] [T2] tests/test_soldier_text_health.gd — Create test file extending `GutTest` with `test_eight_of_ten`, `test_negative_health_reads_zero`, and `test_zero_of_zero` verifying `SoldierText.health_text` behavior. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_soldier_text_health.gd -gexit` shows "All tests passed". (cat:test; multifile:no) [feat:xlite-20261129-soldier-summary-text-helpers-rostermanag]
- [ ] [T2] tests/test_soldier_text_status.gd — Create test file extending `GutTest` with `test_down`, `test_below_half_is_wounded`, `test_exactly_half_is_fit`, and `test_full_is_fit` verifying `SoldierText.status_text` logic. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_soldier_text_status.gd -gexit` shows "All tests passed". (cat:test; multifile:no) [feat:xlite-20261129-soldier-summary-text-helpers-rostermanag]
- [ ] [T2] tests/test_soldier_text_line.gd — Create test file extending `GutTest` with `test_rook_trooper`, `test_wounded_line`, `test_missing_keys_use_defaults`, and `test_empty_class_label_reads_soldier` verifying `SoldierText.line` output. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_soldier_text_line.gd -gexit` shows "All tests passed". (cat:test; multifile:no) [feat:xlite-20261129-soldier-summary-text-helpers-rostermanag]
- [ ] [T2] tests/test_soldier_text_squad.gd — Create test file extending `GutTest` with `test_two_soldiers_in_order`, `test_unknown_class_reads_soldier`, `test_non_dictionary_entries_skipped`, and `test_empty_squad_is_empty` verifying `SoldierText.squad_lines`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_soldier_text_squad.gd -gexit` shows "All tests passed". (cat:test; multifile:no) [feat:xlite-20261129-soldier-summary-text-helpers-rostermanag]

# --- 27B-decomposed from roadmap [2026-11-29]: Save integrity envelope - a hand-edited or half-written save in `user://saves/` loads as i (review + tweak) [feat:xlite-20261129-save-integrity-envelope-a-hand-edited-or] ---
- [ ] [T2] scripts/save/save_envelope.gd — Add `static func wrap(payload: Dictionary) -> String` that returns a pretty-printed JSON string containing `sha256` and `payload` keys. VERIFY: `grep -q "static func wrap" scripts/save/save_envelope.gd`. (cat:godot; multifile:no) [feat:xlite-20261129-save-integrity-envelope-a-hand-edited-or]
- [ ] [T1] scripts/save/save_envelope.gd — Add `class_name SaveEnvelope extends RefCounted` and implement `static func canonical(payload: Dictionary) -> String` that sorts keys recursively, stringifies, parses back, and re-stringifies to normalize int/float representations. VERIFY: `grep -q "class_name SaveEnvelope" scripts/save/save_envelope.gd && grep -q "static func canonical" scripts/save/save_envelope.gd`. (cat:godot; multifile:no) [feat:xlite-20261129-save-integrity-envelope-a-hand-edited-or]
- [ ] [T2] scripts/save/save_envelope.gd — Add `static func digest(payload: Dictionary) -> String` that returns the SHA-256 hex string of `canonical(payload)`. VERIFY: `grep -q "static func digest" scripts/save/save_envelope.gd && grep -q "sha256_text" scripts/save/save_envelope.gd`. (cat:godot; multifile:no) [feat:xlite-20261129-save-integrity-envelope-a-hand-edited-or]
- [ ] [T1] tests/test_save_envelope_digest.gd — Create test file extending `GutTest` with `test_digest_is_64_chars`, `test_key_order_does_not_matter`, `test_value_change_changes_digest`, and `test_int_and_whole_float_match`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_save_envelope_digest.gd -gexit | grep "All tests passed"`. (cat:test; multifile:no) [feat:xlite-20261129-save-integrity-envelope-a-hand-edited-or]
- [ ] [T2] scripts/save/save_envelope.gd — Add `static func unwrap(text: String) -> Dictionary` that validates JSON structure, checks for envelope keys, verifies checksum, and returns a result dictionary with `ok`, `payload`, and `error` fields. VERIFY: `grep -q "static func unwrap" scripts/save/save_envelope.gd`. (cat:godot; multifile:no) [feat:xlite-20261129-save-integrity-envelope-a-hand-edited-or]
- [ ] [T1] tests/test_save_envelope_unwrap.gd — Create test file extending `GutTest` with `test_round_trip_is_ok`, `test_edited_value_is_checksum_mismatch`, `test_garbage_is_not_valid_json`, `test_plain_save_is_not_an_envelope`, and `test_missing_sha_is_not_an_envelope`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_save_envelope_unwrap.gd -gexit | grep "All tests passed"`. (cat:test; multifile:no) [feat:xlite-20261129-save-integrity-envelope-a-hand-edited-or]
- [ ] [T2] scripts/save/save_envelope.gd — Add `static func is_envelope(text: String) -> bool` that checks if text is valid JSON containing a Dictionary `payload` and String `sha256` without verifying the checksum. VERIFY: `grep -q "static func is_envelope" scripts/save/save_envelope.gd`. (cat:godot; multifile:no) [feat:xlite-20261129-save-integrity-envelope-a-hand-edited-or]
- [ ] [T1] tests/test_save_envelope_wrap.gd — Create test file extending `GutTest` with `test_wrap_has_sha_and_payload` and `test_wrap_of_empty_payload`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_save_envelope_wrap.gd -gexit | grep "All tests passed"`. (cat:test; multifile:no) [feat:xlite-20261129-save-integrity-envelope-a-hand-edited-or]
- [ ] [T1] tests/test_save_envelope_is_envelope.gd — Create test file extending `GutTest` with `test_wrapped_text_is_envelope`, `test_plain_save_is_not`, `test_empty_text_is_not`, and `test_tampered_text_is_still_an_envelope`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_save_envelope_is_envelope.gd -gexit | grep "All tests passed"`. (cat:test; multifile:no) [feat:xlite-20261129-save-integrity-envelope-a-hand-edited-or]

# --- 27B-decomposed from roadmap [2026-11-29]: Toast queue logic - short status messages (saved, researched, unit down) have no shared qu (review + tweak) [feat:xlite-20261129-toast-queue-logic-short-status-messages-] ---
- [ ] [T1] scripts/ui/toast_queue.gd — Add `class_name ToastQueue`, `extends RefCounted`, `var max_visible: int`, `var lifetime: float`, `_init(p_max_visible: int = 3, p_lifetime: float = 3.0)` with clamp logic, `push(text: String) -> void` ignoring blank text and initializing remaining time, and `visible_texts() -> Array[String]` returning the newest `max_visible` toasts oldest-first. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_toast_queue_push.gd -gexit` and confirm raw output shows dashed `All tests passed`. (cat:godot; multifile:no) [feat:xlite-20261129-toast-queue-logic-short-status-messages-]
- [ ] [T1] tests/test_toast_queue_push.gd — Create test file with `extends GutTest`, `const ToastQueue := preload("res://scripts/ui/toast_queue.gd")`, and tests `test_push_adds_text`, `test_blank_text_is_ignored`, `test_only_newest_are_visible` (cap 2, 3 pushes), `test_max_visible_below_one_becomes_one`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_toast_queue_push.gd -gexit` and confirm raw output shows dashed `All tests passed`. (cat:test; multifile:no) [feat:xlite-20261129-toast-queue-logic-short-status-messages-]
- [ ] [T1] tests/test_toast_queue_tick.gd — Create test file with `extends GutTest`, `const ToastQueue := preload("res://scripts/ui/toast_queue.gd")`, and tests `test_toast_expires_after_lifetime` (lifetime 1.0, tick 1.0), `test_partial_tick_keeps_toast`, `test_older_toast_expires_first`, `test_negative_delta_is_ignored`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_toast_queue_tick.gd -gexit` and confirm raw output shows dashed `All tests passed`. (cat:test; multifile:no) [feat:xlite-20261129-toast-queue-logic-short-status-messages-]
- [ ] [T2] scripts/ui/toast_queue.gd — Modify `push(text: String)` to check if text equals the newest toast's text; if so, refresh its remaining time to `lifetime` instead of adding a new entry. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_toast_queue_duplicates.gd -gexit` and confirm raw output shows dashed `All tests passed`. (cat:godot; multifile:no) [feat:xlite-20261129-toast-queue-logic-short-status-messages-]
- [ ] [T1] tests/test_toast_queue_duplicates.gd — Create test file with `extends GutTest`, `const ToastQueue := preload("res://scripts/ui/toast_queue.gd")`, and tests `test_same_text_twice_is_one_toast`, `test_duplicate_refreshes_lifetime` (tick 0.6, push, tick 0.6), `test_equal_text_after_another_adds_a_toast`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_toast_queue_duplicates.gd -gexit` and confirm raw output shows dashed `All tests passed`. (cat:test; multifile:no) [feat:xlite-20261129-toast-queue-logic-short-status-messages-]
- [ ] [T2] scripts/ui/toast_queue.gd — Add `func clear() -> void` to empty the queue and `func overflow_count() -> int` returning the count of toasts beyond `max_visible`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_toast_queue_overflow.gd -gexit` and confirm raw output shows dashed `All tests passed`. (cat:godot; multifile:no) [feat:xlite-20261129-toast-queue-logic-short-status-messages-]
- [ ] [T1] tests/test_toast_queue_overflow.gd — Create test file with `extends GutTest`, `const ToastQueue := preload("res://scripts/ui/toast_queue.gd")`, and tests `test_clear_empties`, `test_overflow_counts_hidden_toasts`, `test_no_overflow_within_cap`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_toast_queue_overflow.gd -gexit` and confirm raw output shows dashed `All tests passed`. (cat:test; multifile:no) [feat:xlite-20261129-toast-queue-logic-short-status-messages-]
- [ ] [T2] scripts/ui/toast_queue.gd — Add `func tick(delta: float) -> void` that subtracts delta from all toasts, drops those <= 0, ignores negative delta, and `func size() -> int`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_toast_queue_tick.gd -gexit` and confirm raw output shows dashed `All tests passed`. (cat:godot; multifile:no) [feat:xlite-20261129-toast-queue-logic-short-status-messages-]

# --- 27B-decomposed from roadmap [2026-11-29]: Text meter bar helpers - health, ammo and action points are shown as numbers only; a text  (review + tweak) [feat:xlite-20261129-text-meter-bar-helpers-health-ammo-and-a] ---
- [ ] [T1] scripts/ui/text_bar.gd — Create `class_name TextBar extends RefCounted` with `static func render(value: int, max_value: int, width: int = 10) -> String` returning `[` + `#` * filled + `-` * (width - filled) + `]` where filled is clamped 0..width, handling max<=0 and width<1. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_text_bar_render.gd -gexit` shows "All tests passed". (cat:godot; multifile:no) [feat:xlite-20261129-text-meter-bar-helpers-health-ammo-and-a]
- [ ] [T1] scripts/ui/text_bar.gd — Add `static func fraction_text(value: int, max_value: int) -> String` returning `"value/max"` (negative value as 0) and `static func percent_bar(percent: int, width: int = 10) -> String` calling `render(percent, 100, width)`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_text_bar_fraction.gd -gexit` shows "All tests passed". (cat:godot; multifile:no) [feat:xlite-20261129-text-meter-bar-helpers-health-ammo-and-a]
- [ ] [T1] scripts/ui/text_bar.gd — Add `static func labelled(label: String, value: int, max_value: int, width: int = 10) -> String` returning `"<label> <bar> <fraction>"` or `"<bar> <fraction>"` if label is empty. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_text_bar_labelled.gd -gexit` shows "All tests passed". (cat:godot; multifile:no) [feat:xlite-20261129-text-meter-bar-helpers-health-ammo-and-a]
- [ ] [T1] tests/test_text_bar_fraction.gd — Create `extends GutTest` with `const TextBar := preload("res://scripts/ui/text_bar.gd")` and tests `test_fraction_text`, `test_negative_reads_zero`, `test_percent_bar_half`, `test_percent_bar_over_hundred_is_full`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_text_bar_fraction.gd -gexit` shows "All tests passed". (cat:test; multifile:no) [feat:xlite-20261129-text-meter-bar-helpers-health-ammo-and-a]
- [ ] [T1] scripts/ui/text_bar.gd — Add `static func stack(rows: Array, width: int = 10) -> Array[String]` that skips rows missing keys, pads labels to longest length with right spaces, and returns array of `labelled` strings. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_text_bar_stack.gd -gexit` shows "All tests passed". (cat:godot; multifile:no) [feat:xlite-20261129-text-meter-bar-helpers-health-ammo-and-a]
- [ ] [T1] tests/test_text_bar_render.gd — Create `extends GutTest` with `const TextBar := preload("res://scripts/ui/text_bar.gd")` and tests `test_half_bar`, `test_full_bar`, `test_empty_bar`, `test_over_max_is_full`, `test_negative_value_is_empty`, `test_zero_max_is_empty`, `test_one_third_of_six`, `test_zero_width_is_brackets`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_text_bar_render.gd -gexit` shows "All tests passed". (cat:test; multifile:no) [feat:xlite-20261129-text-meter-bar-helpers-health-ammo-and-a]
- [ ] [T1] tests/test_text_bar_labelled.gd — Create `extends GutTest` with `const TextBar := preload("res://scripts/ui/text_bar.gd")` and tests `test_hp_example`, `test_empty_label_drops_prefix`, `test_zero_max_label`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_text_bar_labelled.gd -gexit` shows "All tests passed". (cat:test; multifile:no) [feat:xlite-20261129-text-meter-bar-helpers-health-ammo-and-a]
- [ ] [T1] tests/test_text_bar_stack.gd — Create `extends GutTest` with `const TextBar := preload("res://scripts/ui/text_bar.gd")` and tests `test_labels_are_padded_to_the_longest`, `test_row_missing_key_is_skipped`, `test_empty_rows_is_empty`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_text_bar_stack.gd -gexit` shows "All tests passed". (cat:test; multifile:no) [feat:xlite-20261129-text-meter-bar-helpers-health-ammo-and-a]

# --- 27B-decomposed from roadmap [2026-11-29]: Dodge text helpers - pure static helpers describe a dodge chance, the hit chance left afte (review + tweak) [feat:xlite-20261129-dodge-text-helpers-pure-static-helpers-d] ---
- [ ] [T1] scripts/battle/dodge_text.gd — Add `class_name DodgeText`, `extends RefCounted`, and `const DodgeChance := preload("res://scripts/battle/dodge_chance.gd")`. VERIFY: `grep -q "class_name DodgeText" scripts/battle/dodge_text.gd && grep -q "const DodgeChance" scripts/battle/dodge_text.gd`. (cat:godot; multifile:no) [feat:xlite-20261129-dodge-text-helpers-pure-static-helpers-d]
- [ ] [T2] scripts/battle/dodge_text.gd — Add `static func chance_text(agility: int, incoming_accuracy: int) -> String` returning `"Dodge %d%%" % DodgeChance.dodge_percent(agility, incoming_accuracy)`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_dodge_text_chance.gd -gexit | grep -q "All tests passed"`. (cat:godot; multifile:no) [feat:xlite-20261129-dodge-text-helpers-pure-static-helpers-d]
- [ ] [T2] scripts/battle/dodge_text.gd — Add `static func hit_text(base_hit: int, dodge: int) -> String` returning `"Hit chance %d%%" % DodgeChance.effective_hit(base_hit, dodge)`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_dodge_text_hit.gd -gexit | grep -q "All tests passed"`. (cat:godot; multifile:no) [feat:xlite-20261129-dodge-text-helpers-pure-static-helpers-d]
- [ ] [T2] scripts/battle/dodge_text.gd — Add `static func agility_text(target_dodge_percent: int) -> String` handling `-1`, `0`, and positive values using `DodgeChance.agility_needed_for_dodge`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_dodge_text_agility.gd -gexit | grep -q "All tests passed"`. (cat:godot; multifile:no) [feat:xlite-20261129-dodge-text-helpers-pure-static-helpers-d]
- [ ] [T2] scripts/battle/dodge_text.gd — Add `static func summary(agility: int, incoming_accuracy: int, base_hit: int) -> String` combining `chance_text` and `hit_text`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_dodge_text_summary.gd -gexit | grep -q "All tests passed"`. (cat:godot; multifile:no) [feat:xlite-20261129-dodge-text-helpers-pure-static-helpers-d]
- [ ] [T1] tests/test_dodge_text_chance.gd — Create test file with `test_twenty_percent`, `test_chance_is_capped`, and `test_zero_agility_is_zero` validating `chance_text` outputs. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_dodge_text_chance.gd -gexit | grep -q "All tests passed"`. (cat:test; multifile:no) [feat:xlite-20261129-dodge-text-helpers-pure-static-helpers-d]
- [ ] [T1] tests/test_dodge_text_hit.gd — Create test file with `test_dodge_lowers_hit`, `test_hit_floors_at_zero`, and `test_no_dodge_keeps_base` validating `hit_text` outputs. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_dodge_text_hit.gd -gexit | grep -q "All tests passed"`. (cat:test; multifile:no) [feat:xlite-20261129-dodge-text-helpers-pure-static-helpers-d]
- [ ] [T1] tests/test_dodge_text_agility.gd — Create test file with `test_forty_percent`, `test_odd_target_rounds_up`, `test_above_cap_is_not_possible`, and `test_zero_target_needs_none` validating `agility_text` outputs. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_dodge_text_agility.gd -gexit | grep -q "All tests passed"`. (cat:test; multifile:no) [feat:xlite-20261129-dodge-text-helpers-pure-static-helpers-d]
- [ ] [T1] tests/test_dodge_text_summary.gd — Create test file with `test_summary_example` and `test_summary_without_agility` validating `summary` output format. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_dodge_text_summary.gd -gexit | grep -q "All tests passed"`. (cat:test; multifile:no) [feat:xlite-20261129-dodge-text-helpers-pure-static-helpers-d]

# --- 27B-decomposed from roadmap [2026-11-29]: Armor text helpers - pure static helpers describe effective armor after penetration, the d (review + tweak) [feat:xlite-20261129-armor-text-helpers-pure-static-helpers-d] ---
- [ ] [T1] scripts/battle/armor_text.gd — Add `class_name ArmorText`, `extends RefCounted`, `const ArmorPen := preload("res://scripts/battle/armor_pen.gd")`, and `static func armor_text(armor: int, pen: int) -> String` returning `"Armor %d" % ArmorPen.effective_armor(armor, pen)` VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_armor_text_armor.gd -gexit` (cat:godot; multifile:no) [feat:xlite-20261129-armor-text-helpers-pure-static-helpers-d]
- [ ] [T1] scripts/battle/armor_text.gd — Add `static func damage_text(raw: int, armor: int, pen: int) -> String` returning `"Damage %d of %d" % [ArmorPen.mitigated(raw, armor, pen), raw]` VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_armor_text_damage.gd -gexit` (cat:godot; multifile:no) [feat:xlite-20261129-armor-text-helpers-pure-static-helpers-d]
- [ ] [T1] scripts/battle/armor_text.gd — Add `static func reduction_text(raw: int, armor: int, pen: int) -> String` returning `"%d%% reduced" % roundi(ArmorPen.damage_reduced_percent(raw, armor, pen))` VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_armor_text_reduction.gd -gexit` (cat:godot; multifile:no) [feat:xlite-20261129-armor-text-helpers-pure-static-helpers-d]
- [ ] [T1] scripts/battle/armor_text.gd — Add `static func summary(raw: int, armor: int, pen: int) -> String` returning `"%s, %s" % [armor_text(armor, pen), damage_text(raw, armor, pen)]` VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_armor_text_summary.gd -gexit` (cat:godot; multifile:no) [feat:xlite-20261129-armor-text-helpers-pure-static-helpers-d]
- [ ] [T2] tests/test_armor_text_armor.gd — Add `extends GutTest`, `const ArmorText := preload("res://scripts/battle/armor_text.gd")`, and tests `test_penetration_lowers_armor`, `test_armor_floors_at_zero`, `test_no_penetration_keeps_armor` VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_armor_text_armor.gd -gexit` (cat:test; multifile:no) [feat:xlite-20261129-armor-text-helpers-pure-static-helpers-d]
- [ ] [T2] tests/test_armor_text_damage.gd — Add `extends GutTest`, `const ArmorText := preload("res://scripts/battle/armor_text.gd")`, and tests `test_three_of_five`, `test_heavy_armor_stops_everything`, `test_no_armor_passes_everything` VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_armor_text_damage.gd -gexit` (cat:test; multifile:no) [feat:xlite-20261129-armor-text-helpers-pure-static-helpers-d]
- [ ] [T2] tests/test_armor_text_reduction.gd — Add `extends GutTest`, `const ArmorText := preload("res://scripts/battle/armor_text.gd")`, and tests `test_half_reduced`, `test_penetration_reduces_less`, `test_zero_raw_is_zero_percent` VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_armor_text_reduction.gd -gexit` (cat:test; multifile:no) [feat:xlite-20261129-armor-text-helpers-pure-static-helpers-d]
- [ ] [T2] tests/test_armor_text_summary.gd — Add `extends GutTest`, `const ArmorText := preload("res://scripts/battle/armor_text.gd")`, and tests `test_summary_example`, `test_summary_with_no_armor` VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_armor_text_summary.gd -gexit` (cat:test; multifile:no) [feat:xlite-20261129-armor-text-helpers-pure-static-helpers-d]

# --- 27B-decomposed from roadmap [2026-11-29]: Cover text helpers - pure static helpers name a cover tier, show the defense it gives and  (review + tweak) [feat:xlite-20261129-cover-text-helpers-pure-static-helpers-n] ---
- [ ] [T1] scripts/battle/cover_text.gd — Add `class_name CoverText`, `extends RefCounted`, preloads for `CoverValue` and `HitOdds`, and `static func tier_text(cover_tier: int) -> String` returning `HitOdds.cover_tier_name(cover_tier)`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_cover_text_defense.gd -gexit` shows `All tests passed`. (cat:godot; multifile:no) [feat:xlite-20261129-cover-text-helpers-pure-static-helpers-n]
- [ ] [T1] scripts/battle/cover_text.gd — Add `static func defense_text(cover_tier: int, per_tier: int, cap: int) -> String` returning `"No cover bonus"` if `CoverValue.defense_pct` is 0, else `"Cover -%d%% to hit"`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_cover_text_defense.gd -gexit` shows `All tests passed`. (cat:godot; multifile:no) [feat:xlite-20261129-cover-text-helpers-pure-static-helpers-n]
- [ ] [T1] scripts/battle/cover_text.gd — Add `static func hit_text(base_hit: int, cover_tier: int, per_tier: int, cap: int) -> String` returning `"Hit chance %d%% in the open"` or `"Hit chance %d%% behind cover"` based on `CoverValue.reduced_hit`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_cover_text_hit.gd -gexit` shows `All tests passed`. (cat:godot; multifile:no) [feat:xlite-20261129-cover-text-helpers-pure-static-helpers-n]
- [ ] [T1] scripts/battle/cover_text.gd — Add `static func tier_needed_text(target_pct: int, per_tier: int, cap: int) -> String` using `CoverValue.cover_tier_for_defense_pct` to return specific status strings. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_cover_text_needed.gd -gexit` shows `All tests passed`. (cat:godot; multifile:no) [feat:xlite-20261129-cover-text-helpers-pure-static-helpers-n]
- [ ] [T1] scripts/battle/cover_text.gd — Add `static func summary(base_hit: int, cover_tier: int, per_tier: int, cap: int) -> String` combining `tier_text` and `hit_text`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_cover_text_summary.gd -gexit` shows `All tests passed`. (cat:godot; multifile:no) [feat:xlite-20261129-cover-text-helpers-pure-static-helpers-n]
- [ ] [T1] tests/test_cover_text_defense.gd — Create test file with `test_tier_names`, `test_unknown_tier_is_no_cover`, `test_one_tier_defense`, `test_defense_is_capped`, `test_no_cover_has_no_bonus` verifying `tier_text` and `defense_text` outputs. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_cover_text_defense.gd -gexit` shows `All tests passed`. (cat:test; multifile:no) [feat:xlite-20261129-cover-text-helpers-pure-static-helpers-n]
- [ ] [T1] tests/test_cover_text_hit.gd — Create test file with `test_behind_cover`, `test_in_the_open`, `test_hit_floors_at_zero` verifying `hit_text` logic. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_cover_text_hit.gd -gexit` shows `All tests passed`. (cat:test; multifile:no) [feat:xlite-20261129-cover-text-helpers-pure-static-helpers-n]
- [ ] [T1] tests/test_cover_text_needed.gd — Create test file with `test_thirty_needs_tier_two`, `test_above_cap_is_not_reachable`, `test_zero_per_tier_is_not_reachable`, `test_zero_target_needs_none` verifying `tier_needed_text`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_cover_text_needed.gd -gexit` shows `All tests passed`. (cat:test; multifile:no) [feat:xlite-20261129-cover-text-helpers-pure-static-helpers-n]
- [ ] [T1] tests/test_cover_text_summary.gd — Create test file with `test_half_cover_summary`, `test_open_summary` verifying `summary` output format. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_cover_text_summary.gd -gexit` shows `All tests passed`. (cat:test; multifile:no) [feat:xlite-20261129-cover-text-helpers-pure-static-helpers-n]

# --- 27B-decomposed from roadmap [2026-11-29]: Height bonus text helpers - pure static helpers describe the high ground bonus, the damage (review + tweak) [feat:xlite-20261129-height-bonus-text-helpers-pure-static-he] ---
- [ ] [T1] scripts/battle/height_text.gd — Add `class_name HeightText`, `extends RefCounted`, `const HeightDamage := preload("res://scripts/battle/height_damage.gd")`, and `static func bonus_text(attacker_z: int, target_z: int, per_level: int) -> String` returning `"No height bonus"` if `HeightDamage.bonus_percent(attacker_z, target_z, per_level)` is 0 else `"High ground +%d%%" % HeightDamage.bonus_percent(attacker_z, target_z, per_level)`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_height_text_bonus.gd -gexit` shows `All tests passed`. (cat:godot; multifile:no) [feat:xlite-20261129-height-bonus-text-helpers-pure-static-he]
- [ ] [T1] scripts/battle/height_text.gd — Add `static func damage_text(base: int, attacker_z: int, target_z: int, per_level: int) -> String` returning `"Damage %d" % HeightDamage.total(base, HeightDamage.bonus_percent(attacker_z, target_z, per_level))`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_height_text_damage.gd -gexit` shows `All tests passed`. (cat:godot; multifile:no) [feat:xlite-20261129-height-bonus-text-helpers-pure-static-he]
- [ ] [T1] scripts/battle/height_text.gd — Add `static func levels_text(target_percent: int, per_level: int) -> String` using `HeightDamage.levels_needed_for_bonus(target_percent, per_level)` to return `"No bonus per level"` if -1, `"No height needed"` if 0, `"1 level for +%d%%" % target_percent` if 1, else `"%d levels for +%d%%" % [levels, target_percent]`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_height_text_levels.gd -gexit` shows `All tests passed`. (cat:godot; multifile:no) [feat:xlite-20261129-height-bonus-text-helpers-pure-static-he]
- [ ] [T2] tests/test_height_text_bonus.gd — Create test file with `extends GutTest`, `const HeightText := preload("res://scripts/battle/height_text.gd")`, and tests `test_two_levels_up` (asserts `HeightText.bonus_text(2, 0, 10) == "High ground +20%"`), `test_below_target_has_no_bonus` (asserts `HeightText.bonus_text(0, 2, 10) == "No height bonus"`), and `test_same_level_has_no_bonus` (asserts `HeightText.bonus_text(1, 1, 10) == "No height bonus"`). VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_height_text_bonus.gd -gexit` shows `All tests passed`. (cat:test; multifile:no) [feat:xlite-20261129-height-bonus-text-helpers-pure-static-he]
- [ ] [T2] tests/test_height_text_damage.gd — Create test file with `extends GutTest`, `const HeightText := preload("res://scripts/battle/height_text.gd")`, and tests `test_high_ground_adds_damage` (asserts `HeightText.damage_text(10, 2, 0, 10) == "Damage 12"`), `test_low_ground_keeps_damage` (asserts `HeightText.damage_text(10, 0, 2, 10) == "Damage 10"`), and `test_zero_base_is_zero` (asserts `HeightText.damage_text(0, 2, 0, 10) == "Damage 0"`). VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_height_text_damage.gd -gexit` shows `All tests passed`. (cat:test; multifile:no) [feat:xlite-20261129-height-bonus-text-helpers-pure-static-he]
- [ ] [T2] tests/test_height_text_levels.gd — Create test file with `extends GutTest`, `const HeightText := preload("res://scripts/battle/height_text.gd")`, and tests `test_three_levels` (asserts `HeightText.levels_text(25, 10) == "3 levels for +25%"`), `test_one_level_is_singular` (asserts `HeightText.levels_text(10, 10) == "1 level for +10%"`), `test_zero_per_level_gives_no_bonus` (asserts `HeightText.levels_text(10, 0) == "No bonus per level"`), and `test_zero_target_needs_no_height` (asserts `HeightText.levels_text(0, 10) == "No height needed"`). VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_height_text_levels.gd -gexit` shows `All tests passed`. (cat:test; multifile:no) [feat:xlite-20261129-height-bonus-text-helpers-pure-static-he]

# --- 27B-decomposed from roadmap [2026-11-29]: Burst fire text helpers - pure static helpers describe how many shots an ammo count allows (review + tweak) [feat:xlite-20261129-burst-fire-text-helpers-pure-static-help] ---
- [ ] [T1] scripts/battle/burst_text.gd — Add `class_name BurstText`, `extends RefCounted`, `const BurstFire := preload("res://scripts/battle/burst_fire.gd")`, and `static func shots_text(ammo: int, burst: int) -> String` returning "No shots" for ammo <= 0, "1 shot" for 1, else "%d shots". VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_burst_text_shots.gd -gexit` shows "All tests passed". (cat:godot; multifile:no) [feat:xlite-20261129-burst-fire-text-helpers-pure-static-help]
- [ ] [T1] scripts/battle/burst_text.gd — Add `static func needed_text(target_hp: int, shots: int, per_shot: int) -> String` returning "Target already down" if target_hp <= 0, "Every shot must hit" if BurstFire.hit_percent_needed is 100, else "%d%% of shots must hit". VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_burst_text_needed.gd -gexit` shows "All tests passed". (cat:godot; multifile:no) [feat:xlite-20261129-burst-fire-text-helpers-pure-static-help]
- [ ] [T1] scripts/battle/burst_text.gd — Add `static func expected_text(shots: int, per_shot: int, hit_percent: int) -> String` returning `"Expected damage %.1f" % BurstFire.expected_damage(shots, per_shot, hit_percent)`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_burst_text_expected.gd -gexit` shows "All tests passed". (cat:godot; multifile:no) [feat:xlite-20261129-burst-fire-text-helpers-pure-static-help]
- [ ] [T1] scripts/battle/burst_text.gd — Add `static func summary(ammo: int, burst: int, per_shot: int, hit_percent: int) -> String` returning `"%s, %s" % [shots_text(ammo, burst), expected_text(BurstFire.shots_from_ammo(ammo, burst), per_shot, hit_percent)]`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_burst_text_summary.gd -gexit` shows "All tests passed". (cat:godot; multifile:no) [feat:xlite-20261129-burst-fire-text-helpers-pure-static-help]
- [ ] [T2] tests/test_burst_text_shots.gd — Create test file extending GutTest with `const BurstText := preload("res://scripts/battle/burst_text.gd")` and tests `test_full_burst`, `test_short_ammo_limits_burst`, `test_one_shot_is_singular`, `test_empty_and_negative_ammo_give_no_shots`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_burst_text_shots.gd -gexit` shows "All tests passed". (cat:test; multifile:no) [feat:xlite-20261129-burst-fire-text-helpers-pure-static-help]
- [ ] [T2] tests/test_burst_text_needed.gd — Create test file extending GutTest with `const BurstText := preload("res://scripts/battle/burst_text.gd")` and tests `test_three_quarters`, `test_overkill_needs_every_shot`, `test_down_target`, `test_no_shots_needs_every_shot`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_burst_text_needed.gd -gexit` shows "All tests passed". (cat:test; multifile:no) [feat:xlite-20261129-burst-fire-text-helpers-pure-static-help]
- [ ] [T2] tests/test_burst_text_expected.gd — Create test file extending GutTest with `const BurstText := preload("res://scripts/battle/burst_text.gd")` and tests `test_half_hit_rate`, `test_three_quarter_hit_rate`, `test_no_shots_is_zero`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_burst_text_expected.gd -gexit` shows "All tests passed". (cat:test; multifile:no) [feat:xlite-20261129-burst-fire-text-helpers-pure-static-help]
- [ ] [T2] tests/test_burst_text_summary.gd — Create test file extending GutTest with `const BurstText := preload("res://scripts/battle/burst_text.gd")` and tests `test_summary_example`, `test_empty_summary`. VERIFY: `~/godot/godot4 --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_burst_text_summary.gd -gexit` shows "All tests passed". (cat:test; multifile:no) [feat:xlite-20261129-burst-fire-text-helpers-pure-static-help]
