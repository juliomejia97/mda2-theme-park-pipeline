# Contract: ride tags (optional)

Owner: Dashboard and story. Bonus: it helps suggest a similar ride when one has a long queue or stops. No other ticket depends on it.

File: [fixtures/ride_tags.csv](../../fixtures/ride_tags.csv), one row per ride. Join it with the other data by `ride_id`, not by name: "Disneyland Railroad Main Street Station" appears twice.

| Column | Meaning |
| --- | --- |
| `ride_id` | ride UUID from the API |
| `ride_name` | name from the API |
| `category_1` | what it is: coaster, dark ride, spinning, drop, walk-through, playground, transport, scenic, show or simulator, game |
| `category_2` | who it is for: thrill, family, young kids, relaxed |
| `covered` | `yes` if you stay out of the rain during the ride, `no` if not, `?` if not confirmed |

**Source:** tagged by hand on 28 December 2026 and compared with independent park guides, not with the official site. `category_2` is partly our judgement.

**How to use it:** suggest a nearby ride with the same `category_1` and `category_2` and a shorter queue. If there is none, use the same `category_2`.
