Reflection
Date: 2026-08-14

Wrong first instinct:
- My immediate read was network or VPN problems — slow logins often point to bandwidth or connectivity bottlenecks. That was the simplest pattern-matching reaction.

Why I changed my thinking:
- The problem was limited to one floor and followed a Friday change. That floor-only + Friday rollout pattern pushed me to reconsider deployment-related causes.

How Section 3 helped:
- In `03-differential.md` I prioritized deployment-linked causes and explicitly stated "correlation is not proof." That disciplined me to treat the installer hypothesis as testable, not assumed.

How Section 3a influenced action:
- In `03a-script-before-after.md` I corrected the evidence script and added fixes to preserve logs and gate heavy reads. That reinforced preserving evidence and testing the deployment hypothesis rather than declaring a root cause.

Lesson:
- Start with pattern matching, but quickly convert assumptions into testable hypotheses and preserve evidence; Section 3/3a embody that shift from instinct to disciplined triage.
