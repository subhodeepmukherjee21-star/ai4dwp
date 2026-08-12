# AVD Incident Analysis: POOL-FIN-01 Black Screen

## Scope Facts
- Symptom: black screen post-login
  - clears after ~30s for some users
  - persists for others
- Who: ~40% of users on `POOL-FIN-01`
- `POOL-FIN-02` is completely unaffected
- Since: ~07:00 this morning
- Change: overnight image update to `POOL-FIN-01` at 02:00
- `POOL-FIN-02` was NOT updated

## Ranked Likely Causes

1. Image update regression on `POOL-FIN-01`
   - Why it fits: the only pool changed overnight is `POOL-FIN-01`, and the unaffected pool was not updated. This makes the new image the strongest candidate.
   - Fastest check: compare the deployed image version on `POOL-FIN-01` to `POOL-FIN-02` and confirm whether the updated image differs.

2. Graphics/display driver or AVD host driver conflict introduced by the new image
   - Why it fits: a black screen after login is commonly tied to graphics or display driver issues, and the issue is limited to the updated pool.
   - Fastest check: inspect Windows Event Viewer for recent Remote Desktop, graphics, or display driver errors on an affected `POOL-FIN-01` session host.

3. FSLogix profile container or profile load delay triggered by the updated image
   - Why it fits: variability between users (some recover, some do not) is consistent with inconsistent profile initialization, and only the updated pool is impacted.
   - Fastest check: check FSLogix profile mount status and error logs on an affected host in `POOL-FIN-01`.

4. Shell/explorer startup regression in the new image
   - Why it fits: a delayed or failed user shell can produce a black screen that may clear later for some users, and it aligns with the update-only impact on `POOL-FIN-01`.
   - Fastest check: verify whether `explorer.exe` starts successfully in an affected session and review shell startup errors.

5. Pool-specific host/configuration state or partial rollout issue within `POOL-FIN-01`
   - Why it fits: because only ~40% of users are impacted, the problem may be isolated to specific hosts or a partial deployment state inside the updated pool.
   - Fastest check: identify which hosts the affected users landed on and compare their update or configuration state to unaffected hosts.

## Timing Clue Reasoning
- Most consistent with `POOL-FIN-02` being unaffected: the image update regression hypothesis.
- This is the strongest candidate because it directly explains why only the updated pool has symptoms and the untouched pool remains healthy.

## Hypothesis Summary
The incident is likely tied to the overnight image update on `POOL-FIN-01`. The top hypotheses are an image regression or a driver-related change introduced by that deployment, with secondary possibilities including FSLogix or shell startup regressions on the updated pool.
