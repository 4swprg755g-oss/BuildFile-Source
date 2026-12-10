# KernelCore source provenance

Faithful port of the **process-resolution layer** from 3105
(`ThreeOneOSFive/kexploit/`): exploit establishment, early kernel R/W,
`proc_self`/`proc_find` via the socket→thread chain, and `sandbox_escape`.

## Files (verbatim copies of 3105 unless noted)

| File | 3105 source | Notes |
|---|---|---|
| `kexploit_opa334.h` / `.m` | `kexploit/kexploit_opa334.h` / `.m` | exploit entry, spray, race, early KRW. QoS via `pthread_set_qos_class_self_np` only — no `setpriority` path. |
| `krw.h` / `.m` | `kexploit/krw.h` / `.m` | kernel R/W primitives over early KRW. |
| `kutils.h` / `.m` | `kexploit/kutils.h` / `.m` | `proc_self()` = `rwSocket → so_background_thread → current_thread → tro → tro_proc`. `proc_find` walks `p_list` both directions. |
| `sandbox_escape.h` / `.m` | `kexploit/sandbox_escape.h` / `.m` | takes `self_proc`, patches ucred/sandbox, verifies with write probe. |
| `offsets.h` / `.m`, `machine_info.h`, `xpaci.h` | `kexploit/*` | version/SoC-branched offsets incl. the iOS 18.6 block. |

## Deliberately NOT ported

- `vnode.h` / `.m` (`get_rootvnode`): dormant in 3105, no caller on the
  file-access path.
- Anything allproc/Mach-O finder shaped (`KKAllprocFinder`, zombie-string
  scan, ADRP/ADD chain): does not exist in 3105; forbidden here
  (`scripts/test_kernel_procres.py` fails the suite if reintroduced).

## Orchestration

`bad_query/DarkSwordSandboxService.m` runs the 3105 chain
(`kexploit_opa334 → proc_self → sandbox_escape`, cf. 3105
`helpers/KernelExploit.swift run()`) on the global user-initiated queue
(cf. 3105 `App.swift runKernelExploitIfNeeded`), never on a custom GCD
workqueue.

Wiring (3105 runs the exploit unconditionally at startup on 17/18; the old
`compat == .darkswordSandboxSupported` gate was dead because
`evaluateCompatibility()` returns `.legacyMCMSupported` for 17/18):

- `ContentView.onAppear`: starts the chain on 17/18 (`.legacyMCMSupported`
  or `.darkswordSandboxSupported`), mirroring 3105 `maybeAutoRunKernelExploit`.
- `ContainerResolverAdapter.resolveDetailed`: gate opened for
  `.legacyMCMSupported` (both the low-level-init branch and the final
  failure branch); after `executeEscapeSync` (async), waits bounded (45s)
  via `waitForChainResultWithTimeout` so the metadata scan can read the MCM
  plists and resolve `application/<UUID>` on the first attempt.
- `DarkSwordSandboxService executeEscapeSync`: guards match 3105
  `AppState.runKernelExploitIfNeeded` — skip if already running, already
  succeeded, or already failed (relaunch to retry). The chain runs at most
  once per launch on 17/18.
- MCM/MHA-C2 remains try-first; kernel is the fallback enabler — same as 3105.

