# XCache — XRootD caching for PUNCH4NFDI (D-TA5-WP4-3)

Portable [Apptainer](https://apptainer.org/) deployment of an **XRootD XCache** layer for scientific data access within **PUNCH4NFDI Task Area 5, Work Package 4**.

This repository supports deliverable **D-TA5-WP4-3**: evaluation of caching strategies for representative datasets, including measured cache-miss and cache-hit transfer performance on CMS Open Data files accessed via `xrdcp`.

**Related repository:** integrated ROOT pre-analysis, HVAP, and knowledge sharing — [GautamDange/hvap](https://github.com/GautamDange/hvap).

---

## Repository contents

| Path | Description |
|------|-------------|
| `xcache.def` | Apptainer definition — builds an image with XRootD 5.6.4 and XCache (PSS + PFC plugins) |
| `config/` | Host-side XCache configuration (bind-mounted at runtime) |
| `scripts/` | Helper scripts for cache service control, benchmarks, and monitoring |

Configuration files are kept on the host and bind-mounted into the container so settings can be tuned without rebuilding the image.

### Scripts and configuration

Start with `scripts/start-xcache.sh`, then use `scripts/run-benchmark.sh` for full cold-cache / warm-cache tests. Use `scripts/monitor-xcache.sh` to inspect logs and cache statistics.

| File | Purpose |
|------|---------|
| `config/xcache.cfg` | Host-side XCache config (PSS + PFC, EOS origin) |
| `scripts/start-xcache.sh` | Start cache with Apptainer bind mounts |
| `scripts/stop-xcache.sh` | Stop xrootd |
| `scripts/monitor-xcache.sh` | Process status, logs, `xrdfs` stats |
| `scripts/benchmark-files.txt` | CMS Open Data URLs used in the deliverable benchmarks |
| `scripts/print-cache-urls.sh` | Rewrite origin URLs to the cache endpoint |
| `scripts/make-benchmark-commands.sh` | Build an `xrdcp` command list from `benchmark-files.txt` |
| `scripts/run-xrdcp-commands.sh` | Run commands from the generated command list |
| `scripts/run-benchmark.sh` | Cold then warm transfer per file (Run 1 style) |
| `scripts/lib/cache-env.sh` | Shared helpers (auto-detect cache host, URL rewriting) |

---

## Requirements

- Linux with [Apptainer](https://apptainer.org/docs/admin/main/installation.html)
- Network access to the origin server (e.g. `eospublic.cern.ch` for CMS Open Data)
- Local SSD or scratch space for the cache directory

Client tools (`xrdcp`, `xrdfs`) are included in the container image after build.

---

## Quick start

### 1. Clone and build the image

```bash
git clone https://github.com/GautamDange/Xcache.git
cd Xcache
apptainer build xrootd-xcache.sif xcache.def
```

Building compiles XRootD from source inside the definition file; expect roughly 10–15 minutes on a typical workstation.

### 2. Prepare host directories

Create directories for cache data, logs, and runtime state on the host. Copy a configuration template from `config/` and adjust the origin, cache path, and disk limits as needed.

### 3. Start XCache

Use `scripts/start-xcache.sh` to start the service with Apptainer bind mounts for the cache directory, log directory, and `config/xcache.cfg`. The XRootD server listens on the port defined in the configuration (default: 1094).

### 4. Test cache miss and cache hit

Run the same `xrdcp` transfer twice against the cache endpoint. The first access fetches the file from the upstream origin and stores it locally (cache miss). The second access is served from the local cache (cache hit) and is typically much faster.

Representative CMS Open Data URLs used in the deliverable benchmarks are listed in `scripts/benchmark-files.txt` and in Appendix B of the TA5-WP4 report.

### 5. Run benchmarks

Use `scripts/run-benchmark.sh` for the full cold-cache / warm-cache benchmark loop used in the deliverable measurements (Run 1 primary, Run 2 repeatability).

---

## Configuration

The default `config/xcache.cfg` enables:

- **PSS** (`libXrdPss.so`) — proxy to the upstream origin
- **PFC** (`libXrdPfc.so`) — prefetching disk cache
- **Origin** — typically `eospublic.cern.ch` for CMS Open Data
- **Local cache** — `oss.localroot` on a bind-mounted host directory
- **Disk policy** — `pfc.diskusage` thresholds for eviction

Additional cluster-specific variants can be added under `config/` as needed.

---

## Benchmark results (summary)

Measured on a FIAS workstation with local SSD-backed cache (Run 1, primary reference). Speedup *S* = (cold-cache time) / (warm-cache time).

| Dataset | Size | Speedup |
|---------|------|---------|
| `Run2012BC_DoubleMuParked_Muons.root` | 2.1 GB | ~28.6 |
| `0271ED1A-1C70-E211-95FF-00261894388A.root` | 2.4 GB | ~14.7 |
| `04F282EE-1B70-E211-90CA-00261894394B.root` | 2.4 GB | ~14.9 |
| `0A46C88C-1A70-E211-ACE3-0025905964C2.root` | 2.5 GB | ~20.2 |

All reported cases show speedup greater than 5. Full tables, figures, and methodology are in the PUNCH4NFDI TA5-WP4 deliverable report.

---

## Deployment (PUNCH / HPC)

The same Apptainer image and bind-mount pattern is intended for laptops, workstations, **Compute4PUNCH**, and **Goethe-HLR**. On HPC systems, cache directory locations and batch integration may differ; the container image and configuration concept remain the same.

---

## Citation

Developed in the context of **PUNCH4NFDI** (DFG project number 460248186).

Deliverable: **D-TA5-WP4-3** — caching strategies for XRootD XCache.

Author: **Gautam Dange**, Frankfurt Institute for Advanced Studies (FIAS), Goethe University Frankfurt.
