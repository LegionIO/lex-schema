# lex-schema

**Level 3 Leaf Documentation**
- **Parent**: `/Users/miverso2/rubymine/legion/extensions-agentic/CLAUDE.md`
- **Gem**: `legion-extensions-schema`
- **Version**: `0.1.0`
- **Namespace**: `Legion::Extensions::Schema`

## Purpose

Builds and maintains causal schemas — structured world models of how things cause, enable, prevent, or contradict other things. Supports explanation chains (why did X happen?) and counterfactual propagation (what would change if Y were removed?). Integrates with `lex-tick` via the `update_schema` runner that reads resolved predictions from `lex-prediction` to reinforce or weaken causal relations automatically each tick.

## Gem Info

- **Gem name**: `legion-extensions-schema`
- **License**: MIT
- **Ruby**: >= 3.4
- **No runtime dependencies** beyond the Legion framework

## File Structure

```
lib/legion/extensions/schema/
  version.rb                  # VERSION = '0.1.0'
  helpers/
    constants.rb              # RELATION_TYPES, CONFIDENCE_LEVELS, SCHEMA_ALPHA, limits, rates
    causal_relation.rb        # CausalRelation class — single directed causal edge
    world_model.rb            # WorldModel class — indexed store of CausalRelation objects
  runners/
    schema.rb                 # Runners::Schema module — all public runner methods
  client.rb                   # Client class including Runners::Schema, owns WorldModel
```

## Key Constants

| Constant | Value | Purpose |
|---|---|---|
| `RELATION_TYPES` | 6 symbols | `:causes`, `:prevents`, `:enables`, `:requires`, `:correlates`, `:contradicts` |
| `CONFIDENCE_LEVELS` | hash | Named thresholds: established=0.9, strong=0.7, moderate=0.5, weak=0.3, speculative=0.1 |
| `SCHEMA_ALPHA` | 0.12 | EMA alpha (currently defined, not applied in core update loop) |
| `MAX_SCHEMAS` | 500 | Maximum CausalRelation objects stored |
| `MAX_RELATIONS_PER_SCHEMA` | 50 | Maximum relations per cause/effect entity |
| `REINFORCEMENT_BONUS` | 0.05 | Confidence increase on `reinforce` |
| `CONTRADICTION_PENALTY` | 0.15 | Confidence decrease on `weaken` |
| `DECAY_RATE` | 0.005 | Confidence decrease per `decay_all` cycle |
| `PRUNE_THRESHOLD` | 0.1 | Relations below this are removed |
| `MAX_COUNTERFACTUAL_DEPTH` | 5 | Max propagation depth for counterfactual queries |
| `MAX_EXPLANATION_CHAIN` | 10 | Max links returned by `explain` |

## Helpers

### `Helpers::CausalRelation`

Single directed causal edge between two entities.

- `initialize(cause:, effect:, relation_type:, confidence: 0.5)` — assigns UUID, clamps confidence, sets evidence_count=1
- `reinforce(amount = REINFORCEMENT_BONUS)` — increases confidence, increments evidence_count
- `weaken(amount = CONTRADICTION_PENALTY)` — decreases confidence
- `decay` — decrements confidence by DECAY_RATE
- `established?` — confidence >= 0.9
- `speculative?` — confidence <= 0.1
- `prunable?` — confidence < PRUNE_THRESHOLD
- `to_h` — serializes id, cause, effect, relation_type, confidence (rounded), evidence_count, established

### `Helpers::WorldModel`

Hash-indexed store of CausalRelation objects with domain reverse-index.

- `add_relation(cause:, effect:, relation_type:, confidence: 0.5)` — adds or reinforces; rejects invalid types; evicts weakest when at capacity
- `weaken_relation(cause:, effect:, relation_type:)` — weakens and prunes if below threshold
- `find_effects(cause)` — returns all relations where `cause` matches
- `find_causes(effect)` — returns all relations where `effect` matches
- `explain(outcome, max_depth:)` — recursive BFS returning explanation chain (up to 3 top causes per node)
- `counterfactual(cause, max_depth:)` — propagates forward from cause, returning affected entities
- `contradictions` — finds `:causes`/`:prevents` pairs on the same cause-effect pair
- `decay_all` — decays all relations and prunes below threshold
- `established_relations` — returns all relations with confidence >= 0.9
- `to_h` — summary counts

## Runners

All runners are in `Runners::Schema`. The `Client` includes this module and owns a `WorldModel` instance via `@world_model`.

| Runner | Parameters | Returns |
|---|---|---|
| `update_schema` | `tick_results: {}` | WorldModel summary; extracts resolved predictions from tick_results, reinforces/weakens causal relations accordingly, then calls `decay_all` |
| `learn_relation` | `cause:, effect:, relation_type:, confidence: 0.5` | `{ success:, relation: }` |
| `weaken_relation` | `cause:, effect:, relation_type:` | `{ success:, relation: }` |
| `explain` | `outcome:` | `{ outcome:, chain:, depth: }` |
| `counterfactual` | `cause:` | `{ cause:, affected:, impact: }` |
| `find_effects` | `cause:` | `{ cause:, effects:, count: }` |
| `find_causes` | `effect:` | `{ effect:, causes:, count: }` |
| `contradictions` | (none) | `{ contradictions:, count: }` |
| `schema_stats` | (none) | WorldModel summary + top 10 established relations |

### Tick Integration

`update_schema` reads `tick_results.dig(:prediction_engine, :resolved)` and for each resolved prediction:
- If `pred[:accurate]` is true: reinforces `causes` relation between `pred[:domain]` and `pred[:outcome_domain]` at confidence 0.6
- If false: weakens that same relation

## Integration Points

- **lex-tick**: wired as a tick phase handler; `update_schema` receives `tick_results`
- **lex-prediction**: resolved predictions drive automatic schema reinforcement/weakening
- **lex-dream**: contradiction detection in the dream cycle can compare against schema contradictions
- **lex-cortex**: discovers this extension and builds phase handler for `update_schema`

## Development Notes

- WorldModel uses a string key `"#{cause}->#{relation_type}->#{effect}"` for O(1) lookups; domain index uses both cause and effect entity names as keys pointing to the same key list
- `trim_relations` evicts by lowest confidence when `MAX_SCHEMAS` is reached
- The `@world_model` accessor on `Client` exposes the underlying model for direct inspection in specs
- `build_explanation_chain` limits to 3 top-confidence causes per node to prevent exponential branching
- `SCHEMA_ALPHA` constant defined but not currently applied in the tick update loop
