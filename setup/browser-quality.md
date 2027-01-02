# Browser quality at the point of play

The [proposed targets](browser-target.json) serve as a repeatable comparison for the [target laptop](environment.md). Revise with the owner after real captures. They are independent of the reference game's geometry count. Preserve accepted close-up detail and the timing of input, feedback and simulation.

## Compare one change at a time

1. Pick representative views with the owner after the [design walkthrough](../project/walkthrough.md). Record a close-up with fine detail, a repeatable camera turn or traversal and the busiest agreed interaction. Use the same build inputs, path, seed, camera, field of view, lighting, actor count and resolution for each A/B pair. Keep high-detail masters and a rollback revision.
2. Capture the first load and first use of an effect separately so shader compilation or network stalls remain visible. For each steady scenario warm up for 15 seconds, then measure at least 60 continuous seconds. Repeat three times with the laptop plugged in and stable power settings. Collect each run independently. Report the worst result as well as typical results. Repeat under sustained load to catch thermal slowdown.
3. Record intervals in milliseconds between successive rendered frames with a monotonic clock. Store the actual drawing buffer size. Include hitches and dropped frames. Skip unrendered callbacks when computing intervals. Invalidate the run if the tab loses focus, the viewport changes or dynamic scaling kicks in. These intervals describe frame pacing. Use browser profiling to distinguish CPU work, GPU work and presentation delays.
4. Keep raw reports in ignored `.verification/`. Use [the timing tool](../_tools/browser_report.py) on each capture. Compare matched stills and motion alongside the numbers. Inspect texture shimmer, seams, foot sliding, shadow stability, input lag, audio cues and the readability of threats. Follow the [asset contract](../quality/asset-refinement.md) and save review evidence before promoting changes.
5. If the target holds, raise the most visible constraint one step and remeasure. If it fails, isolate the expensive pass first. Keep a manual quality selection. Record all differences and retest on the same path.

| Observed symptom | Controlled comparison | Check before accepting |
|---|---|---|
| GPU time grows with pixel count | Temporarily disable one costly effect, then test reflection distance, fog samples or shadow coverage individually | Preserve silhouettes, contact shadows, motion clarity and target resolution in the final comparison |
| CPU time grows with visible objects | Compare draw submissions, visibility culling and repeated prop instancing | Confirm distant and near details remain stable on camera turns |
| Crowds stall near obstacles | Profile animation, navigation updates and collision separately. Test shared routing and staggered distant updates where appropriate | Inspect corners, separation, blocked attacks and hit timing before and after |
| Hitches on first use | Inspect shader work, texture uploads, mesh decoding and allocation bursts | Repeat cold launch and first use, then repeat the steady test |

## Capture contract

Use one UTF-8 JSON object per run. The abbreviated example deliberately returns `INCOMPARABLE`. The future demo must supply actual intervals and metadata. Mark `target_verified` true only after checking the laptop, accelerated renderer and test conditions. A fixture cannot establish a hardware result.

```json
{
  "build": "example-only",
  "scenario": "camera-turn",
  "preset": "high",
  "browser": "record name and version",
  "renderer": "record active graphics backend and GPU",
  "width": 2560,
  "height": 1440,
  "foreground": true,
  "fixed_resolution": true,
  "target_verified": false,
  "warmup_seconds": 15,
  "frames_ms": [16.7, 16.5, 16.8]
}
```

Run `python3 _tools/browser_report.py .verification/run.json` at the repository root. The tool uses total frames divided by elapsed time and nearest-rank frame percentiles. The starting threshold allows 1 fps of average variation around 60, with 95% of intervals at or below 18 ms, 99% at or below 25 ms and none above 50 ms. Classification uses unrounded values.

| Exit | Timing result |
|---|---|
| 0 | MET for this capture only |
| 1 | MISSED one or more initial timing limits |
| 2 | Bad input or unreadable capture |
| 3 | INCOMPARABLE because conditions, size or duration differ |

No timing verdict approves artwork, gameplay, target identity or release. See [synthetic tests](../_tools/test_browser_report.py) and [delivery procedure](../release/browser-demo.md).
