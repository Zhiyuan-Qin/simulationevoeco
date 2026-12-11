# Scientific Computing and Simulation for Ecology and Evolution (LIFE70065) — Coursework

Coursework for LIFE70065 (Imperial College London, Autumn 2026). The project contains:

- **Part 1** – a stochastic vs deterministic demographic (stage-structured) population model, with extinction simulations run in parallel on the Imperial HPC cluster.
- **Part 2** – a neutral model of an ecological community, written from scratch as a reproducible simulation.
- **Part 3** – a microproject: an individual-based model of community assembly inspired by neutral theory.

## Requirements

- R 4.6.1 (local)
- No additional packages so far (will be listed here if added)
- Access to the Imperial HPC (CX3) for the cluster runs in Parts 1 and 3

## Project structure

```
.
├── code/        # R scripts, shell scripts for the HPC, and tests
├── data/        # simulation output (RDA files) and summary data
├── results/     # figures (PDF) produced by the code
└── README.md    # this file, including the development diary
```

## How to run

All scripts assume the **working directory is the root of this repository**, e.g.

```r
setwd("path/to/this/repository")
source("code/<script_name>.R")
```

| Part | Script | What it does |
|---|---|---|
| 1 | `code/Demographic.R` | Model functions (provided by the lecturer, with fixes — see diary) |
| 1 | `code/part1_panel_a.R` | Panel a: local time-series simulation (deterministic vs stochastic) |
| 1 | `code/part1_hpc.R`, `code/part1_hpc.sh` | Panel b: simulation script and PBS array job script (`qsub -J 1-20`) for the HPC |
| 1 | `code/part1_panel_b.R` | Reads the HPC output in `data/`, estimates extinction probabilities with 95% CIs, plots panel b |
| 1 | `code/part1_figure.R` | **Reproduces the Part 1 figure**: runs both panel scripts and saves `results/part1_figure.pdf` |
| 2 | `code/part2_functions.R` | Neutral model functions (one step, one generation, richness time series, octaves, mean octaves) |
| 2 | `code/test_part2.R` | Tests for the Part 2 functions |
| 2 | `code/part2_figure.R` | **Reproduces the Part 2 figure** and saves `results/part2_figure.pdf`. Parameters are set at the top of the file |
| 3 | `code/part3_functions.R` | Model and analysis functions: habitat loss, one replicate (burn-in, loss, relaxation), reference runs, half-life, reading HPC output, summarising curves, bootstrap CIs |
| 3 | `code/test_part3.R` | Tests for the Part 3 functions (uses `data/part3_round1_summary.rda` as a regression baseline) |
| 3 | `code/part3_hpc.R`, `code/part3_hpc.sh` | HPC simulation script and PBS array job script. Round 2: `qsub -J 1-25 -v NU=0.005,BURN_IN=1500 part3_hpc.sh` and `qsub -J 1-25 -v NU=0.01,BURN_IN=1000 part3_hpc.sh` |
| 3 | `code/part3_analysis.R` | Reads the HPC output in `data/`, summarises each ν with bootstrap 95% CIs and saves `data/part3_summary.rda` |
| 3 | `code/part3_figure.R` | **Reproduces the Part 3 results figure** from `data/part3_summary.rda` and saves `results/part3_figure.pdf` |
| 3 | `code/part3_conceptual_diagram.R` | **Reproduces the Part 3 conceptual diagram** and saves `results/part3_conceptual_diagram.pdf` |

## Part 2: run time and reproducibility

Following the lecturer's announcement of 30 November, I fixed the number of generations and the random seed rather than the run time. The figure is therefore reproduced exactly, but on a much slower computer, or with much larger parameter values, the script may take longer than one minute. With the default parameters (J = 100, ν = 0.1, T = 200) it takes about 0.1 s on my laptop, and about 1.8 s with J = 500.

## Part 3: order of running

1. `source("code/test_part3.R")`: all tests should pass silently.
2. HPC runs (optional; their output is already in `data/`). Round 1 (ν = 0.002, 40 jobs) used the version of `code/part3_hpc.R` in commit 1013f20; round 2 (ν = 0.005 and 0.01, 25 jobs each) used the current version, which reads ν and the burn-in from the environment variables `NU` and `BURN_IN`.
3. `source("code/part3_analysis.R")` → `data/part3_summary.rda`
4. `source("code/part3_figure.R")` → `results/part3_figure.pdf`
5. `source("code/part3_conceptual_diagram.R")` → `results/part3_conceptual_diagram.pdf`

Steps 3–5 run locally from the data in the repository, without the HPC.

## Testing

Tests live in `code/` (`code/test_demographic.R` for Part 1, `code/test_part2.R` for Part 2, `code/test_part3.R` for Part 3) and can be run with `source()`.

- **Deterministic functions** are tested against exact expected values.
- **Stochastic functions** are tested on properties that must always hold (output length, non-negative counts, totals not exceeding the input pool), and for reproducibility using `set.seed()`.

## HPC runs

The shell scripts are in `code/`. Part 1: the results of the 20 array jobs (job 42037) are in `data/part1_hpc_output_*.rda`. Part 3: round 1 (jobs 133385 and 133618, ν = 0.002) is in `data/part3_output_*.rda`; round 2 (jobs 139016 and 139018) is in `data/part3_round2_nu*_*.rda`. Sample `.e` and `.o` files from each run are in `data/hpc_logs/`. The HPC used R 4.4.1.

## Use of AI

AI assistance (Claude) was used throughout, as permitted by the module. Each use is described in the development diary below.

---

# Development diary

Entries are in chronological order. Each entry is pushed when written and is not edited afterwards; any change of view is recorded in a new entry.

### 2026-11-22 19:45

**Catching up on Thursday 19 November (practical session)**
- Read through every function in `Demographic.R` and the document *matrix info for part 1.pdf*. I now understand what each function does, how the growth and reproduction matrices are used, and how stochasticity is added (multinomial draws for survival and maturation; a binomial draw for which adults recruit, followed by a clutch size drawn from `clutch_distribution`).
- Noticed that `multinomial()` calls `rmultinom(n=11, ...)` but only ever uses the first sample. I asked the lecturer during the practical, and he confirmed it is a typo and should be `n=1`.
- Found that `sum_vect()` is called in `survival_maturation()` but never defined, so the stochastic model cannot run as provided. The lecturer's Canvas announcement on 20 November confirmed this.

**Today**
- Set up the repository structure (`code/`, `data/`, `results/`, `README.md`) and copied the original, unmodified `Demographic.R` into `code/`. I am committing it unchanged first, so that my fixes show up as a separate commit in the Git history.
- **Plan for the fixes:** change `n=11` to `n=1` (with a comment explaining why), and define `sum_vect(x, y)`, which pads the shorter vector with zeros and then adds the two element-wise.
- **Testing plan:** deterministic functions such as `sum_vect()` will be checked against exact expected values using `stopifnot()`. Stochastic functions such as `multinomial()` cannot be checked against a fixed answer, so I will test properties that must always hold: the output has the right length, contains no negative values, sums to no more than the pool size, and gives zero for outcomes with probability zero. I will also check that the same `set.seed()` gives identical results.
- **AI usage:**
  - Asked Claude to explain the matrix returned by `rmultinom()` and how `as.vector()` unfolds a matrix column by column. This showed me exactly why only the first sample was being used.
  - Claude provided a short implementation of `sum_vect()`. I went through it line by line before using it, and I will write the tests myself.
  - Asked Claude to suggest a structure for this README and to polish the wording of this entry.
- **Next:** apply the fixes, write `code/test_demographic.R`, then start the Part 1 panel a time series.

### 2026-11-23 14:10

**Fixes and tests completed**
- Applied the two fixes planned yesterday in `code/Demographic.R`: changed `rmultinom(n=11)` to `n=1` (with a comment explaining why) and added `sum_vect()`. Checked in R that `sum_vect(c(1, 3), c(1, 0, 5, 2))` returns `2 3 5 2`.
- Wrote `code/test_demographic.R`. `sum_vect()` is tested against exact values (x shorter, y shorter, equal length). `multinomial()` is tested on properties that must always hold: output length 4, no negative values, total ≤ pool size, and zero counts where the probability is zero. All tests pass.
- Committed the fixes and the tests separately from the original file, so the Git history shows exactly what I changed.

**What I learned about testing stochastic code**
- `set.seed()` fixes the starting point of R's pseudo-random number generator, so the same seed and the same calls always give identical results. I used this to test reproducibility. This will matter for the HPC runs (`set.seed(iter)`) and for Part 2, which must reproduce exactly the same figure every time.
- At first I thought that without resetting the seed the two results "will be different". In fact they are only *likely* to differ: with small integer counts they can match by chance. So a test asserting that they differ would be unreliable (a "flaky" test). Tests for stochastic functions should only check properties that are guaranteed.

**AI usage**
- Claude gave me the test file skeleton and the `sum_vect()` tests; I wrote the five `multinomial()` tests myself. I needed an explanation of `set.seed()` for the reproducibility test, and Claude pointed out the flaw in my answer about unseeded runs.

**Next:** Part 1 panel a — local time series comparing deterministic and stochastic runs from 100 and 10 adults.

### 2026-11-23 14:39

**Plan for Part 1 panel a (before writing the code)**
- Script `code/part1_panel_a.R`: source `Demographic.R`, define the matrices and clutch distribution, set a fixed seed, then for each initial state (`c(0,0,0,100)` and `c(0,0,0,10)`) run the deterministic model once and the stochastic model 5 times for 24 steps.
- Plot: time 0–24 on the x-axis, total population on a log y-axis; red = 100 adults, blue = 10 adults; solid = deterministic, dashed = stochastic. Save as a PDF in `results/`.
- Number of stochastic runs: about 5 per initial condition. Too many lines would make the plot unreadable; too few would not show how variable the runs are. I will use a fixed seed and not re-run to pick a "nice-looking" set.

**Predictions (before running)**
- Stochastic runs should fluctuate around the deterministic line, because the stochastic model has the same expected values.
- Runs starting from 10 adults should spread out much more than runs from 100, because random births and deaths matter more in a small population.
- Because the deterministic model is linear, the run from 10 adults should be exactly 1/10 of the run from 100, so the two solid lines should be parallel on the log scale.
- Some runs from 10 adults may go extinct within 24 steps. Zero cannot be shown on a log axis, so I plan to replace 0 with `NA` (so the line stops) and mark the extinction with a symbol, rather than plotting log(N+1), which would change the meaning of the axis.

**AI usage**
- Discussed these predictions with Claude. My own answers were that the 10-adult runs would spread more, that extinction was possible and needed separate handling, and that about 5 runs was a sensible number. Claude explained why (relative fluctuations scale roughly as 1/√N), pointed out the parallel deterministic lines, and compared three ways to handle zeros on a log axis.

### 2026-11-23 19:00

**Part 1 panel a — results vs predictions**
- Wrote `code/part1_panel_a.R` and saved the figure to `results/part1_panel_a.pdf`.
- Checked the deterministic runs before plotting: 100 → 300 → 276 and 10 → 30 → 27.6, and `det_small / det_large` is exactly 0.1 at every step. This confirms my prediction that the two deterministic lines are parallel on the log scale.
- As predicted, the stochastic runs fluctuate around the deterministic lines, and the runs from 10 adults spread out much more (39 to 126 at step 24, compared with 46.6 for the deterministic run) than the runs from 100 adults.
- None of the 5 runs from 10 adults went extinct with `set.seed(1)`. Five runs are far too few to estimate how likely extinction is; panel b, with 800 runs per initial size on the HPC, will answer that. I did not change the seed to force an extinction into the figure. The code still replaces zeros with `NA`, so it will handle extinctions if they occur.
- Unexpected result: the deterministic population falls from 300 to about 195 over steps 1–4, even though the long-run growth rate is above 1 (λ ≈ 1.039). This is a transient effect. Starting with only adults produces a pulse of newborns at step 1, many of which die before maturing, so the population declines until the stage structure settles and steady growth begins. This could be a good finding to discuss in the report.

**Figure quality**
- First version: the legend covered the red lines. I raised the upper y-limit (×4 rather than a fixed amount, because on a log scale multiplying gives a constant visual gap), added a title and horizontal axis labels (`las = 1`).
- Learned to use `pdf()` and `dev.off()`, and to check the saved PDF rather than the RStudio plot pane, because the size and layout differ.
- To do when combining with panel b: replace "Panel a)" in the title with a corner label, and possibly reduce the empty space above the lines.

**Note**
- In an earlier commit today I also corrected a typo (a full-width colon) in the heading of the 14:10 entry; no content was changed. From now on I will not edit earlier entries.

**AI usage**
- Claude provided the plotting skeleton; I filled in the blue lines and the second deterministic line. I fixed a missing-comma syntax error after Claude explained how to read R's "unexpected symbol" message.
- Claude explained the transient decline (stable stage distribution) after I had noticed the numbers going down.

**Next:** Part 1 panel b — write and test locally the simulation script for the HPC.

### 2026-11-24 20:16

**Plan for Part 1 panel b (before writing the code)**
- Script `code/part1_hpc.R`, written so it can run both locally and on the HPC:
  - clear the workspace, source `Demographic.R`, define the matrices and clutch distribution;
  - read `iter` from `PBS_ARRAY_INDEX`; if it is `NA` (running locally), set `iter <- 1`;
  - `set.seed(iter)` so that each of the 20 jobs uses a different seed. If every job used the same seed, the 20 jobs would produce identical results, so the 800 "runs" per initial size would really be only 40 distinct runs repeated 20 times;
  - for each initial size (3, 10, 30, 100 adults), run 40 stochastic simulations of 120 steps;
  - save the results to `part1_hpc_output_<iter>.rda`.
- What to save: the full time series of every run, not only the final size. This allows me to look at *when* extinctions happen as well as whether they happen. Size estimate: 160 runs × 121 values × 8 bytes ≈ 155 KB per job, about 3 MB for all 20 jobs, so well under the 10 MB limit.
- Local testing: first run with a small number of simulations to catch bugs quickly; then run one full job locally with `system.time()` to estimate how long each HPC job will take.
- Afterwards, a separate script will read the 20 RDA files and compute the proportion of runs that are extinct at step 120 for each initial size.

**Predictions (before running)**
- Extinction probability will decrease as initial size increases.
- With only 3 adults it should be substantial (perhaps tens of percent), smaller with 10, and close to zero with 30 and 100.
- Most extinctions should happen early: once the population has grown, λ > 1 makes it increasingly safe.

**AI usage**
- Discussed the design with Claude. My answers: extinction decreases with size and happens early; save full series vs final value as a trade-off; test locally on fewer runs first; different seeds because the same seed gives identical results. Claude corrected my first prediction (I had said all four would be near 0), pointed out that memory is not the real reason for a small local test (speed of debugging is), and estimated the RDA size.

### 2026-11-25 22:47

**Part 1 panel b — writing and testing the HPC script locally**
- Wrote `code/part1_hpc.R`. It detects whether it is running on the cluster (`PBS_ARRAY_INDEX` set) or locally (`NA`, so `iter` is set to 1), and chooses the path to `Demographic.R` and the output folder accordingly.
- First test with `n_sims <- 2` to find bugs quickly. Two bugs: in both, the code ran without errors but the results were wrong. Both were found by checking that step 0 of every run equals the initial size:
  1. I passed the whole vector `initial_sizes` as the initial state, so every run started at 143 (= 3 + 10 + 30 + 100).
  2. I then used `initial_sizes[j]`, but `j` counts the runs, not the initial sizes, so runs started at 3 and 10 whatever the intended size. It was also a single number instead of a 4-stage state vector. The fix was `c(0, 0, 0, size)`.
- Lesson: code that runs without errors can still be wrong, so I will keep checking simple facts about the output (such as the value at step 0).
- Then ran one full job locally (40 runs × 4 sizes × 120 steps): about 5 seconds with `system.time()`, so a 30-minute walltime on the HPC will be plenty.
- Proportion extinct at step 120 in this single local job: 0.400 (3 adults), 0.075 (10), 0 (30), 0 (100). This matches my revised prediction, but 40 runs per size is too few for a reliable estimate. The 800 runs from the HPC will give the real answer.
- Found a file-name clash: the local test (`iter = 1`) would have written the same file as HPC job 1. The local test now saves to `data/part1_local_test.rda`, which is git-ignored.
- Removed the temporary `n_sims <- 2` line rather than leaving commented-out code.

**AI usage**
- Claude provided the script skeleton; I wrote the simulation loop. Claude spotted from my `str()` output that runs started at 143 and hinted at the cause. I attempted a fix (`initial_sizes[j]`), which was still wrong, and Claude explained how to read `str()` output column by column and why `j` was the wrong index.
- Claude also pointed out the file-name clash and suggested the `.gitignore` entry.
- Learned that the HPC path uses my short username without "@".

**Next:** write the `.sh` job script, log in to the HPC, and run a first test there.

### 2026-11-26 22:34

**First run on the HPC**
- Logged in to `login.cx3.hpc.imperial.ac.uk` for the first time. `echo $HOME` gave `/rds/general/user/zq725/home`, which matches the path to `Demographic.R` in `part1_hpc.R`.
- `module spider R/4.4.1-gfbf-2023b` showed that `tools/prod` must be loaded before R. Neither the classmate's Canvas post nor the course handouts mention this. Tested `module load tools/prod` then `module load R/4.4.1-gfbf-2023b` on the login node (`R --version` gave 4.4.1) and added both lines to `code/part1_hpc.sh`. The HPC runs R 4.4.1, while I use 4.6.1 locally; my code only uses base R, so this should not matter.
- Adapted the shell script from the Practical 1 template: replaced `anaconda3/personal` with the two `module load` lines, set walltime to 30 minutes (one job takes ~5 s locally), and removed the `mv` line because jobs now run in `$HOME`.
- Uploaded `Demographic.R`, `part1_hpc.R` and `part1_hpc.sh` with `scp`, then submitted a small test of 2 jobs (`qsub -J 1-2`) before the full 20.
- Job status went Q (queued) → B (array begun) → X (sub-job finished). X only means "finished", not "succeeded", so I checked the output of sub-job 1: the `.o` file starts with "R is about to run" and ends with "R has finished running", the `.e` file is empty (0 bytes), and `part1_hpc_output_1.rda` (~40 KB) appeared in `$HOME`. Since the script saves with no folder prefix on the cluster, this shows the job's working directory is `$HOME`.

**Code for panel b (written while waiting)**
- Wrote `code/part1_panel_b.R`, which reads all HPC result files and estimates the extinction probability for each initial size.
- Files are found with `list.files(pattern = "^part1_hpc_output_.*\\.rda$")`. My first idea, `"\\.rda$"`, would also have matched the local test file and mixed it into the results.
- The script adds up the number of extinctions and the number of runs across all files, then divides. This gives the same answer as averaging per-job proportions only when every job has the same number of runs; adding counts is correct in all cases. It also prints how many files were found, so a missing job will be noticed.
- Plan for the figure: log-scaled x-axis (3, 10, 30, 100 are roughly evenly spaced on a log scale), y-axis from 0 to 1 on a linear scale (probabilities of 0 cannot be shown on a log axis), and points with 95% confidence intervals rather than a line, because there are no results between the four sizes and each value is an estimate from 800 runs.

**Problem: no access from home**
- The HPC can only be reached from the Imperial network. Off campus, students need VPN or Unified Access (Zscaler), which must be requested from the ICT Service Desk. I have applied for Zscaler. The test results stay on the HPC until I can download them.

**AI usage**
- Claude provided the shell script with an explanation of each line and spotted the `tools/prod` requirement in the `module spider` output. It explained the PBS status codes (B, X), how to check `.o` and `.e` files, and why the remote path in `scp` must be quoted in zsh.
- For panel b, Claude made my file pattern more specific, confirmed my answer about adding counts and explained when it matters, and suggested points with confidence intervals instead of my proposed line plot.

**Next:** download the 2 test results on campus, test `part1_panel_b.R` on them (expect 2 files and 80 runs per size), then submit the full 20 jobs.

### 2026-11-27 20:48

**Part 1 panel b — full HPC run**
- Zscaler access was approved, so the HPC can now be used off campus.
- Confirmed that test sub-job 2 had finished (empty `.e` file, `.o` file the same size as sub-job 1), downloaded both test results with `scp` and ran `part1_panel_b.R` on them: "Found 2 result files", 80 runs per size.
- Both test jobs gave exactly the same number of extinctions (16, 3, 0, 0), which could have meant the seeds were not working. `identical(r1, r2)` returned `FALSE`, so the two jobs contain different simulations and the matching counts were a coincidence. Job 1 also gave the same result as my local test, as expected, because both use `set.seed(1)`.
- Submitted the full array job (`qsub -J 1-20`, job 42037). All 20 sub-jobs ran at the same time and finished within a few minutes. Checked: 20 RDA files, 20 `.e` files, and `find ... -size +0` found no non-empty `.e` file.
- Downloaded the 20 RDA files (812 KB in total) to `data/`, and 3 sample `.e` and `.o` files to `data/hpc_logs/`, and committed them.

**Results (800 runs per initial size)**
- Extinctions by step 120: 325/800 (3 adults), 50/800 (10), 1/800 (30), 0/800 (100).
- This matches my prediction: extinction probability decreases with initial size, is substantial (about 41%) with 3 adults and close to zero with 30 and 100. With 30 adults it is not exactly zero: one extinction in 800 runs, which the 40-run local test could not have shown.
- 95% confidence intervals use the exact binomial (Clopper–Pearson) method via `binom.test()`. The usual normal-approximation formula gives an interval of [0, 0] when there are no extinctions and a negative lower limit for 1/800. With 0/800 the exact upper limit is about 0.0046, so the data cannot rule out a small extinction probability with 100 adults.

**Part 1 figure**
- Plotted panel b: log-scaled x-axis with ticks at 3, 10, 30 and 100, y-axis from 0 to 1, points with 95% CI error bars, no connecting line.
- Combined both panels into one figure. The panel scripts no longer save their own PDF; the new `code/part1_figure.R` opens one PDF, splits it into two panels with `par(mfrow = c(1, 2))`, sources both panel scripts and saves `results/part1_figure.pdf`. The old single-panel `results/part1_panel_a.pdf` was removed because no script produces it any more; it remains in the git history.
- Kept a title on each panel and added bold corner labels "a" and "b" with `mtext()`.
- Decided to keep the y-axis of panel b at 0–1, the full range of a probability, even though this leaves empty space and the intervals for 30 and 100 adults are too small to see. Their values will be given in the caption instead.
- Updated the README ("How to run" table and the location of the HPC logs).

**AI usage**
- Claude gave the commands for checking the jobs and downloading the files (including the `[eo]` and `[123]` patterns in `scp`), and explained each one.
- Claude noticed that the two test jobs had identical counts and suggested the `identical()` check.
- Claude explained why the normal-approximation interval fails at 0 and 1 extinctions and gave the `binom.test()` code. It also gave the plotting code for panel b, the `mtext()` corner labels and the `part1_figure.R` script, with line-by-line explanations; I typed and tested them.
- Claude proposed two ways to combine the panels; I chose the simpler one. Claude suggested removing the old PDF with `git rm`. I decided to keep the y-axis at 0–1 after Claude set out the trade-off between 0–1 and 0–0.5.

**Next:** write the Part 1 caption (100 words) and explanation (150 words), then start Part 2.

### 2026-11-28 23:02

**Part 1 caption**
- Wrote a first draft of the figure caption (161 words) from a checklist of the information a reader needs: what each panel shows, initial conditions, colours and line styles, number of runs, the definition of extinction, the sample size, what the error bars mean, and the values too small to see in panel b (30 and 100 adults).
- Revised it to 99 words, under the 100-word limit: matched the panel letters to the figure (lowercase a and b), stated that there are five stochastic runs per initial size, and removed details already shown on the axes or belonging in the methods.

**AI usage**
- Claude provided the checklist and pointed out problems in my draft (panel letters, the first sentence, "proportion of extinctions"). Claude condensed the caption to 99 words; I checked it against my draft.

**Next:** write the 150-word explanation of one or two findings.

### 2026-11-29 23:36

**Part 1 explanation (150 words)**
- Chose two findings, one per panel: the transient dip in panel a and the steep fall in extinction probability with initial size in panel b.
- Panel b: the deterministic model cannot go extinct because λ > 1, so extinction in the stochastic model is caused by demographic stochasticity (adult survival per step is only 0.4 and the probability of reproducing is about 0.53). Because the model has no density dependence, the lineages of the founding adults are independent, so the extinction probability should be q^N. Using q ≈ 0.406^(1/3) ≈ 0.74 from the 3-adult result, this predicts about 0.05 for 10 adults, consistent with the observed 0.0625 (95% CI 0.047–0.082).
- Panel a: the deterministic population first rises from 100 to about 300 (all adults breed at once), then falls to about 195, because the new juveniles have high mortality and cannot yet breed while adults also die. The all-adult starting state is far from the stable stage distribution (the dominant eigenvector), so growth at rate λ only starts once the other eigenvector components have decayed (Lecture 3).
- I have not checked when the extinctions in panel b actually happen, so the text says only that transients "may" make small reintroduced populations most vulnerable early.
- Started the report document with the Part 1 figure, caption (99 words) and explanation (149 words): 248 of the 250 words allowed for Part 1.

**Workflow review of Part 1**
- Worked well and I will keep doing it: testing locally first with a small number of runs, running a small HPC test (2 jobs) before the full 20, and checking simple facts about the output (such as the value at step 0) to find bugs.
- To improve: I did not find out about off-campus HPC access (VPN/Zscaler) in advance, so I could not use the HPC from home until the request was approved.

**AI usage**
- Claude suggested choosing two findings, one per panel; I agreed.
- I explained both findings in my own words first. Claude corrected the order of events in panel a (a rise before the fall), added that adults also die during the dip, and pointed me to the relevant parts of Lectures 2 and 3. Claude added the specific parameter values, the term "demographic stochasticity", the density-dependence argument for independent lineages, and the q^N check against the data.
- I wrote English drafts of both paragraphs (191 and 117 words); Claude condensed them to 149 words in total, changed "With λ > 1" to "Although λ > 1", and softened a claim about reintroduced populations that the data do not yet support.

**Next:** make the text in the figure larger (it is small once the figure is scaled to the page width), then start Part 2.

### 2026-12-01 10:59

**Part 1 figure: text size**
- In the report the figure was scaled from 10 to about 6 inches wide, so the text shrank to about 6 pt. Changed `pdf()` to 7 × 3.5 inches with `pointsize = 9`, so the figure is used at almost its real size. The first attempt (7 × 3.5 inches with the default 12 pt) cut off the titles and the legend covered the red lines; reducing the base font size fixed all three problems at once.

**Lecturer announcement (30 Nov)**
- Part 2 code cannot both always run in under 60 seconds and always reproduce the submitted figure exactly, because computers differ in speed. One constraint may be relaxed. I will **fix the number of generations** (and use `set.seed()`), so the figure is reproduced exactly but the run time may exceed 60 seconds on a slower computer. Reason: the stated aim of Part 2 is a reproducible simulation, and the default parameters (J = 100, T = 200) are small.

**Plan for Part 2 (neutral model)**
- A community is a vector of integers giving each individual's species identity.
- Functions (input → output):
  - `species_richness(community)` → number of species, `length(unique(community))`
  - `init_community_max(size)` → `1:size` (every individual a different species)
  - `init_community_min(size)` → `rep(1, size)` (all one species)
  - `choose_two(size)` → two *different* positions, `sample(size, 2, replace = FALSE)`, so an individual is never replaced by its own offspring
  - `neutral_step(community, speciation_rate)` → community after one death and replacement; with probability ν the offspring is a new species, numbered `max(community) + 1` so that it cannot clash with a species already present
  - `neutral_generation(community, speciation_rate)` → J/2 neutral steps. For odd J I will use `floor()` or `ceiling()` explicitly rather than `round()`, because R rounds 0.5 to the nearest even number
  - `species_abundance(community)` → abundance of each species, sorted in decreasing order
  - `octaves(abundances)` → number of species with abundance 1, 2–3, 4–7, …; idea: `floor(log2(x)) + 1` gives each species' octave, then count with `tabulate()`
  - `sum_vect()` from Part 1 → add octave vectors of different lengths, to average over many readings
- Main script: parameters at the top (J, T, ν, seed and the other settings for panel b), a check that J ≥ 2 with a clear error message, then run both initial conditions for T generations, recording species richness every generation (panel a); after a burn-in, collect octaves repeatedly and average them (panel b); plot and save the PDF to `results/`. Burn-in length and how often to collect octaves: to be decided.

**Testing plan**
- Deterministic functions: small examples worked out by hand, e.g. `octaves(c(1, 2, 3, 4, 8))` should be `c(1, 2, 1, 1)`.
- Stochastic functions, properties that must always hold: `choose_two()` returns two different positions between 1 and J; after one step the community still has J individuals; species richness changes by at most 1 per step (−1 if the dying individual was the last of its species, +1 if the offspring is a new species); with ν = 0 richness can never increase; the same `set.seed()` gives identical results.

**AI usage**
- Claude explained the model in plain language and proposed the breakdown into functions with their inputs and outputs; I suggested `length(unique())` for species richness, `set.seed()` and `rbinom()` (or `runif()`) for speciation, and `replace = FALSE` in `sample()`.
- My idea for new species numbers was to start counting from 101; Claude pointed out that this assumes J = 100 and suggested `max(community) + 1`. My idea for odd J was rounding; Claude pointed out the behaviour of `round(50.5)` in R and the need to check J ≥ 2.
- For testing, I suggested hand-worked examples and checking the community length and the change in richness after one step. My hand-worked answer for `octaves(c(1, 2, 3, 4, 8))` was `(0, 1, 1, 2, 3)`; Claude explained that this is each species' octave index, which is the first step of the calculation, and that the correct output is `c(1, 2, 1, 1)`. Claude added the ν = 0 and `set.seed()` tests.
- I chose to fix the number of generations after Claude set out the two options from the announcement.

**Next:** write and test the small functions one at a time, starting with `species_richness()` and the two initial communities.

### 2026-12-05 14:43

**Part 2: functions written and tested**
- File structure: `code/part2_functions.R` contains only function definitions; `code/test_part2.R` sources it and runs the tests with `stopifnot()`; `code/part2_figure.R` (not yet written) will be the file to source to reproduce the figure, with parameters at the top.
- Written and tested: `species_richness()`, `init_community_max()`, `init_community_min()`, `choose_two()`, `neutral_step()`, `neutral_generation()`, `species_abundance()`, `octaves()` and `sum_vect()` (copied from Part 1 so that Part 2 does not depend on `Demographic.R`).
- `choose_two()` stops with a clear error message if the community has fewer than 2 individuals. `neutral_generation()` uses `floor(J/2)` steps, so an odd J gives one step fewer than J/2.
- Tests for stochastic functions check properties that must always hold, repeated 1000 times: `choose_two()` returns two different positions between 1 and J; one step keeps the community size; richness changes by at most 1 per step; with ν = 0 richness never increases; the same seed gives identical results. With ν = 1 every step creates a new species numbered `max + 1`, so the maximum species number must increase by exactly the number of steps; this checks that a generation of J = 5 has 2 steps.
- Deterministic functions are tested with hand-worked examples, e.g. `octaves(c(5, 5))` should be `c(0, 0, 2)`, which checks that empty octaves are counted as 0.

**Problems and what I learned**
- Several of my tests were wrong rather than the functions. I compared a community vector (the output of `neutral_step()`) with a species richness, then after splitting them used the richness where the length of the community was needed. One test (ν = 1) passed only by coincidence, because the test community happened to have 5 species and a maximum species number of 5. A test that passes by chance is more dangerous than one that fails.
- `set.seed()` must be called before *each* of the two runs being compared; calling it once and running twice uses different random numbers.
- A line without `stopifnot()` in a sourced script is evaluated silently, so a `FALSE` result would not have been noticed.
- `identical()` is stricter than `==`: it also checks length and type, so `1:5` (integer) is not identical to `c(1, 2, 3, 4, 5)` (double). `==` compares element by element and recycles a shorter vector, so a wrong length can go unnoticed.
- R functions do not modify the variable passed to them, so the original community is unchanged after `neutral_step()` and its richness only needs to be calculated once.

**AI usage**
- Claude explained each function as pseudocode and suggested which properties to test; I wrote the functions and tests and ran them.
- I added the `stop()` check to `choose_two()` myself, chose `floor()` for odd J, noticed that recalculating `before` was redundant, and chose to copy `sum_vect()` into the Part 2 functions file.
- Claude found the causes of the failing tests (from the error messages and the Environment pane), pointed out the coincidental ν = 1 test, the `set.seed()` placement and the missing `stopifnot()`, and explained `identical()` and the `L` suffix for integers. Claude suggested the ν = 1 test that counts the number of steps.

**Next:** write predictions for panel a (species richness over time from maximum and minimum initial richness) and panel b (species abundance octaves at equilibrium) before running the full simulation, then write `part2_figure.R`.

### 2026-12-06 03:35

**Part 2 predictions (written before running the full simulation)**
Default parameters: J = 100 individuals, ν = 0.1, 200 generations.

Panel a (species richness over time):
- Starting from maximum richness (100 species), richness can only fall at first, because there cannot be more species than individuals.
- Starting from minimum richness (1 species), richness will rise as new species arise.
- Both runs will converge to the same level, around 10 species, and then fluctuate around it rather than stay constant (dynamic equilibrium between speciation and extinction).
- Reaching equilibrium will take roughly 100 generations, and the two initial conditions will not take the same time.

Panel b (species abundance octaves at equilibrium):
- Most species will be common rather than rare; the 4th octave (abundance 8–15) will be the highest. My reasoning: about 10 species sharing 100 individuals gives about 10 individuals per species.
- The octaves from the two initial conditions will be similar, because the equilibrium does not depend on the starting state.

**AI usage**
- Claude asked questions to structure the predictions and checked the reasoning without giving the answers. It pointed out that my panel b prediction follows from my panel a prediction but assumes that species have similar abundances, and asked me to think about how many individuals a new species starts with and what the lectures said about species abundance distributions. I decided to keep my original prediction and test it against the results.

### 2026-12-06 08:43

**Part 2: time series and mean octaves**
- Added `richness_time_series()` (species richness at every generation, including generation 0) and `mean_octaves()` (burn-in, then collect octaves every `interval` generations and average them with `sum_vect()`), both with tests.
- Started `code/part2_figure.R`: parameters at the top (J = 100, ν = 0.1, T = 200, seed = 1, burn-in = 200, 100 samples, every 2 generations), checks on each parameter with a clear error message, then both initial conditions. One run takes about 0.12 s.
- Chose the burn-in after looking at panel a: both runs converged after about 30 generations, so 200 generations leaves a wide margin. It is a parameter, because a much larger J would need a longer burn-in.

**Bugs found**
- `for (g in 1:burn_in)` runs twice when `burn_in = 0`, because `1:0` is `c(1, 0)`. I added a test comparing `mean_octaves()` with burn-in 0, 1 sample and interval 1 against a single generation. It failed again after my first fix because I had changed the wrong loop, so the gap between readings was `burn_in` generations instead of `interval`; the property-based tests had not caught this. Both loops now use `seq_len()`.
- I put `system.time(source("code/part2_figure.R"))` inside the script itself, so it sourced itself in an endless loop. Timing is now done from the console.
- I called `set.seed(seed)` before each run. Because the random events (who dies, who reproduces, whether a new species arises) depend only on J, both initial conditions received exactly the same events. After about 30 generations every lineage traced back to a speciation event within the run, so the two communities were identical apart from species labels: the panel a lines overlapped exactly and the mean octaves were identical to two decimal places. The script now sets the seed once at the start, so the runs are independent but the whole figure is still reproducible.

**Results compared with predictions (written before running)**
- As predicted: both runs converge and then fluctuate; the octaves from the two initial conditions are similar (e.g. first octave 9.87 and 10.01).
- Not as predicted: richness settles at about 20–25 species, not 10; equilibrium takes about 30 generations, not 100; the first octave (abundance 1) is the highest and the bars decrease, rather than the 4th octave being highest.
- Why: a new species starts with one individual and most go extinct before becoming common, so at any time there are many rare species and a few common ones holding most individuals. My prediction assumed species have similar abundances. With J/2 = 50 steps per generation and ν = 0.1, about 5 new species arise per generation, so richness rises until extinctions also average 5 per generation, which needs many (mostly rare) species. With such a high ν, lineages quickly trace back to recent speciation events, so the initial state is forgotten within a few tens of generations.

**AI usage**
- Claude gave pseudocode for the two functions and suggested the tests; I wrote and ran them. Claude suggested the burn-in, sample number and interval; I accepted them.
- Claude spotted the `1:0` problem and suggested `seq_len()` and the edge-case test, the self-sourcing loop, and the reason the two runs were identical. The identical runs were caused by Claude's earlier advice, which had approved setting the seed before each run.
- I explained the panel b result myself (new species start with one individual) and calculated 5 new species per generation; Claude added the link to extinction balancing speciation and why equilibrium is reached quickly.

**Next:** make the final two-panel figure and save it as a PDF.

### 2026-12-06 11:05

**Part 2 figure**
- Wrote the final two-panel figure in `code/part2_figure.R`, in the same style as Part 1 (7 × 3.5 inches, 9 pt base font, title on each panel, bold corner labels). The code is now in clear sections: parameters and checks, simulations (seed set once), then plotting. The figure is saved to `results/part2_figure.pdf`.
- Panel a: species richness over time from both initial conditions, with semi-transparent lines so that the overlapping part is visible.
- Panel b: mean octaves from both initial conditions as side-by-side bars. The two octave vectors can have different lengths, so the shorter one is padded with zeros first.
- Problems while plotting: I had deleted every `set.seed()` call instead of keeping one, and the `mean_octaves()` calls had gone missing; I put colour variable names in quotes (`"red_line"`), which R reads as a colour name; and my first `ifelse()` assigned inside its arguments instead of returning a value, so the first label was still "1–1". After a plotting error the PDF device stayed open, so I closed it with `dev.off()` before rerunning.

**Testing with very different parameters**
- The worksheet says the code may be tested with parameter values very different from the defaults, so I ran it with J = 7 (odd and small), ν = 0, ν = 1, J = 500, and T = 1 with no burn-in. All ran without errors; the slowest (J = 500) took 1.8 s.
- The results make sense: with ν = 0 only one species remains, holding all 100 individuals; with ν = 1 every individual is a different species; with J = 500 richness settles at about 120.
- Two problems with the figure showed up and were fixed:
  - With more octaves, R hid some x-axis labels because labels such as "64–127" did not fit. I changed them to the lower bound of each octave (1, 2, 4, 8, …), as in Preston-style plots; the caption will explain the ranges.
  - The legends covered the data when values were high on the y-axis, so I added space at the top of both panels (y-axis up to 1.3 × J in panel a and 1.4 × the tallest bar in panel b).
- Set the parameters back to the defaults before committing, and checked the committed file.
- Updated the README: the Part 2 scripts, and my choice from the 30 November announcement (fixed generations and seed, so the run time may exceed one minute on a much slower computer).

**AI usage**
- Claude gave the structure of the figure code and the plotting functions to use (`adjustcolor()`, `barplot(beside = TRUE)`, padding with `rep(0, …)`, the `ylim` headroom), and found the causes of the plotting errors from my screenshots and the file.
- Claude suggested the list of parameter values to test; I ran each test and recorded the run times. Claude had expected panel a to be squashed with J = 500, but that did not happen because richness also increases with J.
- I chose the lower-bound octave labels from the two options Claude gave.

**Next:** write the Part 2 caption and the 150-word explanation.

### 2026-12-06 12:23

**Part 2 caption and explanation**
- Caption: I wrote a draft from a checklist of what a reader needs (model parameters, the two initial conditions, how panel b was averaged, and what the octave labels mean). It was 134 words; with Claude's corrections it became 95 words. Because the x-axis of panel b only shows the lower bound of each octave, the caption states that octave n contains species with 2^(n−1) to 2^n − 1 individuals.
- Explanation: I chose two findings, one per panel, and first explained them in my own words. Panel a: richness reaches a dynamic equilibrium (about 20–25 species after about 30 generations) because about five new species arise per generation (50 steps × ν = 0.1) and richness settles where extinctions balance speciation; both initial conditions reach the same level, so the starting state is forgotten. Panel b: rare species are the most common class because every new species starts with one individual and few lineages are lucky enough to become common.
- The link to the lectures: in a neutral model all individuals are ecologically equivalent (Lecture 4), so this uneven abundance distribution arises from ecological drift alone. Following Lecture 4, I worded the conclusion as "species differences are not needed to produce" the pattern, rather than claiming real communities are neutral.
- Part 2 in the report: caption 95 words + explanation 142 words = 237 of the 250 words allowed.

**AI usage**
- Claude gave the caption checklist and listed corrections to my draft (panel letters, ν, the y-axis of panel b, LaTeX-style superscripts), and condensed it to 95 words at my request.
- For the explanation, Claude suggested choosing one finding per panel, pointed me to the relevant wording in Lectures 4 and 5, corrected my claim that common species are "always" fewer, and asked me to add the terms *ecologically equivalent* and *ecological drift*. I wrote the English draft (188 words); at my request Claude added the speciation–extinction balance and condensed it to 142 words.

**Next:** Part 3.

### 2026-12-07 13:52

**Part 3: choosing the direction**
- Checked Canvas before planning: the deadline is 11 December 13:00, and the announcement of 3 December limits Part 3 to at most 100 HPC jobs of at most 12 hours each. I plan short jobs (1–2 h) so that there is time and budget for two rounds of simulations.
- Of the eight directions in the worksheet, I considered nearly neutral and habitat loss, and chose **habitat loss** because it is not too complex, has practical value for conservation, and lets me learn new ecological concepts (extinction debt, relaxation time). The model reuses my Part 2 functions almost unchanged.

**Literature and question**
- Inspiration: Halley & Iwasa (2011) used a neutral model to ask how fast species are lost after habitat loss, and found a hyperbolic decline (fast at first, then slow). Their model is a closed community: no immigration and no speciation. My Part 2 model has speciation (ν > 0), so richness should not fall to zero but settle at a new, lower equilibrium. Background: Diamond's "faunal relaxation" (cited in Halley & Iwasa 2011), Tilman et al. (1994) on extinction debt, and Kuussaari et al. (2009) on its conservation importance.
- My question went from "how does habitat loss affect the equilibrium?" (too vague) to: **in a neutral community with speciation, how does the fraction of habitat lost affect the relaxation time and the new equilibrium richness?**
- Habitat loss is modelled as removing a random fraction of individuals (J → J′), so the remaining habitat is a random sample of the original community. This assumption must be stated in the Methods.

**Response variables**
- Single runs fluctuate too much to tell when a new equilibrium is reached. My first idea was to take logs; instead the runs will be averaged generation by generation across many replicates, which is also the reason for using the HPC.
- New equilibrium richness S_new: from separate simulations that start at size J′ with no loss. This avoids circular reasoning (needing to know when equilibrium is reached in order to measure it). The loss runs should approach the same value after long enough, which gives a check of the code.
- Relaxation time: my first definition was the time to lose a fixed fraction of the initial species. Claude pointed out that after a small loss (e.g. 10 %) richness may never fall by 50 %, so I changed it to the **half-life**: the first generation at which mean richness falls to S_new + (S_old − S_new)/2, i.e. half of the extinction debt has been paid. This works for any loss fraction.
- Design: each replicate has its own burn-in and seed, then copies of the same equilibrium community are cut to each loss fraction. This saves computation; the loss fractions within a replicate are correlated (paired), but replicates are independent.

**Parameter tests (local, J = 5000)**
- Run time for 20 generations (ν = 0.05): 0.035 s (J = 500), 0.063 s (J = 1000), 0.227 s (J = 2000). I predicted about 4× when J doubles from 1000 to 2000; it was 3.6×, close to J² scaling.
- Convergence from maximum and minimum richness, ν = 0.05: predicted (before running) about 3000 generations and 2000–2500 species; observed about 100 generations and about 800 species. The directions were right (larger J → more species; smaller ν → slower), but I had scaled the time with J, while it depends much less on J than I expected.
- Because ν = 0.05 relaxes in only tens of generations and is an unrealistically high speciation rate, I changed to **ν = 0.01**: slower relaxation, closer to reality, still affordable.
- Convergence with ν = 0.01: predicted (before running) about 500 generations and 160 species; observed about 320 generations and 234 species (both runs ended at 234). Richness fell less than in proportion to ν. 1000 generations took 28.8 s (about 29 ms per generation).

**Round 1 plan**
- J = 5000, ν = 0.01, loss fractions 10, 30, 50, 70, 90 %, burn-in 1000 generations (about 3× the observed convergence time), 1000 generations after the loss, 1000-generation burn-in for the S_new reference runs. One value for all stages keeps the code simple and should be long enough.
- Prediction: relaxation will be faster than 320 generations, because after the loss the community starts much closer to its new equilibrium than from maximum or minimum richness.
- Estimated time per replicate: about 3–4 minutes locally. Number of replicates per job and number of jobs to be set after timing one full replicate.

**AI usage**
- Claude found and summarised the three papers, and compared the options; I made each decision (direction, question, ν, burn-in, run length).
- Claude gave the counterexample for my first relaxation-time definition, suggested the separate J′ runs, and explained averaging across replicates; I proposed using the J′ runs to judge whether the loss runs have reached equilibrium.
- Claude twice overestimated run times: first by extrapolating from the Part 2 figure timing (a different workload), then by assuming J² scaling (estimated about 70 ms per generation; measured about 29 ms). The local tests corrected both.

**Next:** write and test locally the Part 3 simulation function for one replicate.

### 2026-12-08 16:00

**Part 3 functions (code/part3_functions.R, tests in code/test_part3.R)**
- `habitat_loss(community, fraction)`: keeps a random sample of individuals without replacement. My first version sampled the indices to *remove*; with `fraction = 0` it returned an empty community, because `community[-integer(0)]` selects nothing. Of the two fixes Claude described, I chose to sample the indices to *keep* instead, which needs no special case. I also switched from `floor()` to `round()` to avoid floating-point errors (e.g. `100 * 0.29` is 28.999…).
- Claude pointed out that `try(..., silent = TRUE)` on its own does not test anything, so the error tests now use `inherits(try(...), "try-error")`, and that one test repeated the function's own formula, so it now compares with the literal expected value.
- `remaining_size(J, fraction)`: I moved the rounding into its own function so that the habitat-loss runs and the reference runs always use the same J′. I asked whether to use `length(habitat_loss(...))` instead; Claude explained that this would consume random numbers just to compute a size. The test checks that `habitat_loss()` and `remaining_size()` agree, including a fraction (0.62) where rounding matters.
- `run_replicate(J, speciation_rate, fractions, burn_in, n_after)`: one burn-in from maximum richness, then copies of the same equilibrium community are cut to each fraction and simulated forwards. I wrote it myself, including the check that at least two individuals remain. Claude suggested two exact tests: with fraction 0 the first value after the loss equals the richness before it, and with ν = 0 richness never increases.
- `reference_richness(J_prime, speciation_rate, burn_in, n_sample)`: burn-in at size J′ with no loss, then returns the whole richness series, so that I can check it has reached equilibrium. Exact test: with ν = 0 and J′ = 10, richness is always 1 after 200 generations.

**Part 2 fix**
- I noticed that `richness_time_series()` still used `1:n_generations`, which my earlier `seq_len()` fix (64ff968) had missed. With 0 generations it ran two generations and returned two wrong values without an error. Fixed with `seq_len()` and a new test (a71d2b6). The Part 2 figure is unchanged, because the random numbers are used in the same order for n ≥ 1.

**First full replicate (ν = 0.01) and changes to the plan**
- Predictions written before running: larger loss → shorter half-life; S_new falls faster than in proportion to the remaining individuals; about 2 minutes to run.
- Result: about 3 minutes (78 s replicate + 99 s reference runs). S_new was almost exactly proportional to J′ (about 210, 163, 115, 70, 25 vs 234 × remaining fraction). My explanation: a larger community has more births per generation, so more new species arise. A single replicate is too noisy to judge the half-life.
- Two problems appeared, both pointed out by Claude: (1) richness reached the new equilibrium within a few tens of generations, so the half-life would be only a few generations; (2) richness falls immediately at the moment of loss, because rare species are removed by the sampling itself. With the old definition (from S_old), this immediate loss is mixed with the delayed loss.
- My decisions: measure the half-life from the richness just after the loss, S(0), which matches the meaning of extinction debt (debt = S(0) − S_new; immediate loss = S_old − S(0) reported separately); and make relaxation slower with a smaller ν.
- ν = 0.002, convergence test (J = 5000, from maximum and minimum richness): predicted by feel about 900 generations and 30 species; observed about 800 generations and 60–70 species. Richness again fell less than in proportion to ν (800 → 234 → ~65 for ν = 0.05, 0.01, 0.002). 27 ms per generation.

**Round 1 (final)**
- J = 5000, ν = 0.002, loss fractions 10, 30, 50, 70, 90 %, burn-in 2400 generations (3 × convergence), 1000 generations after the loss (I expect the plateau within 200–300), reference runs with the same burn-in and 1000 recorded generations.
- `code/part3_hpc.R` follows the structure of `part1_hpc.R` (local or cluster from `PBS_ARRAY_INDEX`, seed = job number). Local test with the plan parameters: 284 s per replicate. 12 replicates per job, walltime 3 h, 1 GB; 40 jobs (480 replicates), leaving 58 jobs of the 100-job limit for round 2.
- Data: I first chose to keep the raw RDA files out of git and commit a summary file, because Claude estimated about 80 KB per replicate (about 30 MB in total). The real file is 10.6 KB per replicate because `save()` compresses, so 40 jobs come to about 5 MB, under the 10 MB limit in the worksheet. I therefore changed my mind and will commit the raw files. I will check the total size again after round 2.

**Predictions for round 1 (before running)**
- Half-life is shorter for larger losses, because rare species in a smaller community are lost faster by drift.
- Half-life about 100 generations.
- S_new is still proportional to the remaining individuals.
- Immediate loss is proportional to the loss fraction, because species with one individual are the easiest to remove.

**AI usage**
- Claude gave the pseudocode and test ideas for each function and found the causes of my test failures from screenshots; I wrote and ran all the code, and made each design decision (sampling kept indices, `round()`, helper function, return the full reference series, ν, burn-in, run length, how to store the HPC output).
- Claude raised the two design problems and the S(0) definition; I chose the definition and the response (smaller ν).
- Claude's estimates were wrong twice today: the data size (80 KB vs 10.6 KB), and the time for a full replicate (~7 min estimated vs 4.7 min measured).

**Next:** upload to the HPC, run a 2-job test, then the full 40-job array.

### 2026-12-09 07:22

**Round 1 on the HPC: what went wrong**
- Jobs: 133385 (array 1–2, test) and 133618 (array 3–40), 12 replicates per job, walltime 3 h. I submitted 3–40 after the two test jobs had run for 30 minutes without an `.e` or `.o` file.
- Only 12 of the 40 jobs finished (1–8 and 37–40). Jobs 9–36 were killed: `PBS: job killed: walltime 10815 exceeded limit 10800`, Exit_status −29. Job 1 took about 1 h 45 min (8.7 min per replicate, 1.9 × my laptop), and job 9 ran with `cpupercent = 77`, so some nodes were slower still.
- Because the script saved only after all 12 replicates, the killed jobs lost everything. Claude's estimate (HPC about 1.5 × slower, 2 × margin) was too low.
- I decided not to rerun round 1: the 12 successful jobs give 144 replicates, enough for smooth mean curves, and 60 of the 100 jobs are left for round 2. Sample logs in `data/hpc_logs/` include one failed job (9) as a record.

**Analysis (code/part3_analysis.R, half_life() in part3_functions.R)**
- `half_life(curve, s_new)`: first generation at which the mean curve falls to S_new + (S(0) − S_new)/2; returns NA rather than an error if this never happens, so one fraction cannot stop the whole analysis. Tested with hand-calculated curves.
- The analysis script checks that every file has the same parameters, averages the curves over all replicates, and compares the last 500 generations with S_new. Tested on the local file first (1 replicate, S_old = 52), then on the 12 HPC files (144 replicates).
- Check: the last-500-generation mean is within 1 species of S_new for every fraction, so the loss runs do reach the reference equilibrium.

**Round 1 results (ν = 0.002, 144 replicates, S_old = 62.0)**

| loss | S(0) | immediate loss | S_new | debt | t½ |
|---|---|---|---|---|---|
| 10 % | 60.9 | 1.1 | 56.7 | 4.2 | 8 |
| 30 % | 58.4 | 3.6 | 43.6 | 14.8 | 20 |
| 50 % | 55.4 | 6.6 | 31.5 | 23.9 | 23 |
| 70 % | 50.2 | 11.8 | 19.2 | 30.9 | 16 |
| 90 % | 39.4 | 22.6 | 6.8 | 32.6 | 13 |

- Prediction "larger loss → shorter half-life": only half right. t½ rises to a peak at 50 % and then falls.
- Prediction "t½ about 100 generations": wrong, it is 8–23 generations.
- Prediction "S_new proportional to the remaining individuals": right (within 1 species of 62 × remaining fraction).
- Prediction "immediate loss proportional to the loss fraction": wrong. Immediate loss / fraction rises from 10.6 to 25.1. A species with n individuals is removed completely with probability about fⁿ, so only the rarest species are lost at small f, but commoner species are also lost at large f.
- The extinction debt grows with loss but levels off above 70 %, because S(0) and S_new both shrink.
- Explanation of the peak: two opposing effects. I identified them as the size of the debt and the size of the remaining community; Claude pointed out that I had them the wrong way round. At small losses the debt is small and consists of the rarest species, which drift to extinction quickly, so t½ is short and increases with loss. At large losses the remaining community is very small, so drift is fast and t½ falls. At 10 % loss half the debt is only 2 species, so that t½ is coarse.

**Round 2 plan: compare speciation rates**
- Question: does the speciation rate control how fast the debt is paid, and does the peak remain? I chose this over a finer grid of loss fractions (Claude recommended it because it asks a new question and is cheap, since larger ν reaches equilibrium faster).
- ν = 0.005 and ν = 0.01, same five loss fractions, plus the round 1 results for ν = 0.002.
- Convergence test for ν = 0.005 (J = 5000): predicted by interpolating by feel, about 600 generations and 100 species; observed about 500 generations and 130–150 species. This is the third time richness has fallen less with ν than I expected.
- Burn-in 1500 (ν = 0.005) and 1000 (ν = 0.01), about 3 × convergence. 500 generations after the loss (t½ was only 8–23 in round 1), 500 reference generations, 8 replicates per job, walltime 4 h, 25 jobs per ν.
- `part3_hpc.R` now reads ν and burn-in from environment variables (`qsub -v NU=...,BURN_IN=...`), sets the seed to iter + 100000 ν so that seeds do not overlap between ν values or with round 1, puts ν in the file name, and saves after every replicate. My own idea: write to a `.tmp` file first and then rename it, so that a job killed while writing cannot leave a broken file. Test: with 2 replicates, stopping during the second left a file with 1 replicate. Local time: 172 s per replicate.

**Predictions for round 2 (before running)**
- Larger ν → shorter t½. More species, each with fewer individuals, so the debt is paid faster. (My first answer was that t½ would increase; Claude pointed out that this contradicted my reason for choosing ν = 0.002 to slow relaxation, and I changed it.)
- The peak remains, still near 50 % (intuition).
- S_new is still proportional to the remaining individuals (intuition).
- Immediate loss is larger for larger ν (intuition).

**AI usage**
- Claude diagnosed the walltime failure from the `.e` file and `qstat -fx`, and suggested saving after each replicate; the `.tmp`-then-rename idea was mine.
- Claude gave the pseudocode for `half_life()` and the analysis script and suggested the parameter-consistency check; I wrote and ran all the code.
- Claude's estimates were wrong again: HPC speed (walltime too short), as above.

**Next:** submit round 2 (50 jobs), then make the figure and conceptual diagram while it runs.

### 2026-12-09 14:41

**Results figure plan.** Decided to build one multi-panel figure around two conclusions from round 1: (1) half-life t½ rises then falls with the fraction of habitat lost; (2) most extinctions are delayed (extinction debt > immediate extinction). The role of ν was left open until the round 2 data were in. Panel (a): richness over time for ν = 0.002; panel (b): t½ against loss fraction for the three ν values with bootstrap 95% CIs; panel (c): immediate extinction and extinction debt against loss fraction. I checked the worksheet: Part 3 needs one conceptual diagram and one multi-panel figure; I asked Claude which version of panel (c) and whether to add CIs; I followed its suggestions.

**Refactoring the analysis into tested functions** (all in `code/part3_functions.R`, tests in `code/test_part3.R`):
- `summarise_runs()` reads every matching output file and keeps each replicate's richness curve (one replicates × generations matrix per loss fraction) plus per-replicate S_old and S_new, so that replicates can be resampled. My design choices: load each file into its own environment with `new.env()` so its variables cannot overwrite anything, count the replicates actually saved (so partially finished jobs still work), and store S_new per replicate rather than as a mean. Tests use small fake `.rda` files written to `tempdir()` with known curves (exact expected means), an error when parameters differ between files, an error when no files match, and a regression test showing that the round 1 mean curves, S_new and S_old are unchanged from the old summary (144 replicates).
- `summarise_curves(runs, rows)` computes the mean curves and the summary table (S0, immediate extinction, S_new, extinction debt, t½) from any chosen set of replicate rows; it returns the mean curves as well because panel (a) needs them. Tests include using one row (needs `drop = FALSE`), selecting the same row twice (identical result), and a regression test against round 1.
- `bootstrap_t_half(runs, n_boot)` resamples replicates with replacement, recomputes the mean curves and t½ each time, and takes the 2.5% and 97.5% quantiles. NA values (threshold never reached) are excluded and counted; the seed is set in the analysis script. After Claude pointed out that the default quantile type interpolates between integer generations, I switched to `type = 1`. Tests: identical replicates give a CI of [2, 2]; on the fake data t½ can only be 1 or 2 and P(t½ = 2) = 10/27 (derived by Claude), which the bootstrap reproduces (0.35–0.39 with 10000 resamples); the same seed reproduces the result. 1000 resamples of round 1 take about 1.8 s.
- `code/part3_analysis.R` now loops over ν, skips a ν whose files are not downloaded yet, uses a fixed seed per ν (100000 × ν, so each CI does not depend on loop order), checks convergence with the mean of the last 100 generations (same window for all ν, since round 2 only has 500 generations), and saves `data/part3_summary.rda` (30 KB).

**Round 1 with CIs.** t½ (95% CI) for 10/30/50/70/90% loss: 8 (4–17), 20 (14–36), 23 (17–26), 16 (15–18), 13 (12–14). My reading: the rise-then-fall is supported (10% vs 50% and 50% vs 90% do not overlap), but the peak cannot be placed at exactly 50% because the 30% interval contains the 50% one.

**Round 2 on the HPC.** All 50 sub-jobs (139016, ν = 0.005; 139018, ν = 0.01) finished with exit status 0, no leftover `.tmp` files and empty `.e` logs. Walltime used was 35 min to 1 h 27 min against the 4 h requested, so the margin we chose after the round 1 timeouts was very conservative. Raw outputs total about 2.7 MB (`data/` is 5.1 MB), so they are committed; sample `.e`/`.o` logs are in `data/hpc_logs/`. 200 replicates per ν; the last-100-generation mean is within 1 species of S_new for every fraction.

| loss | ν = 0.002 | ν = 0.005 | ν = 0.01 |
|---|---|---|---|
| 10% | 8 (4–17) | 25 (9–27) | 13 (9–14) |
| 30% | 20 (14–36) | 16 (14–22) | 10 (9–12) |
| 50% | 23 (17–26) | 14 (13–16) | 10 (10–11) |
| 70% | 16 (15–18) | 12 (11–13) | 8 (8–9) |
| 90% | 13 (12–14) | 8 (8–8) | 6 (6–6) |

**Predictions (pushed before submitting, 7f18354) vs results** — my judgements, with the supporting numbers listed by Claude:
1. Larger ν → shorter t½: partly supported. True from 30% to 90% loss (e.g. 70%: 15–18, 11–13, 8–9), but not at 10%, where ν = 0.005 is slowest (with a very wide CI).
2. Peak still near 50%: not supported. For ν = 0.005 and 0.01, t½ mostly decreases with loss; the hump only appears at ν = 0.002.
3. S_new ∝ remaining area: supported. S_new/S_old is 0.90, 0.70, 0.50, 0.30, 0.10 for both new ν values.
4. Immediate extinction increases with ν: supported (10% loss: 1.1, 2.6, 5.4 species; 90%: 22.6, 57.2, 111.2).

Conclusion 2 (debt > immediate extinction) holds everywhere except ν = 0.01 at 90% loss (immediate 111 vs debt 97). I first said it held everywhere; Claude pointed me to that row.

**Interpretation in progress.** The hump disappears because the small-loss end becomes slow at larger ν, while the large-loss end just shifts down like the other fractions. At 10% loss the extinction debt is 4.2 species for ν = 0.002 but 11.4 and 16.5 for ν = 0.005 and 0.01, so the premise "a small debt made of a few of the rarest species" no longer holds at large ν. I still need to work out how the larger number of rare species fits into this; to finish when writing the Discussion. The figure and the wording of conclusion 1 need to change: the rise-then-fall is a low-ν result.

**AI usage.** Claude proposed the figure layout, the function split (read files / summarise / bootstrap), the pseudocode and the expected values for the tests, and listed the numbers behind my judgements; I wrote and ran all code, chose the storage structure, NA handling, seed scheme and convergence window, and made the judgements on predictions and CIs.

**Next.** Results figure (panel b now has to show that the hump depends on ν), conceptual diagram, then writing.

### 2026-12-10 13:52

**Results figure** (`code/part3_figure.R` → `results/part3_figure.pdf`). Panel (a): mean richness over the first 150 generations at ν = 0.002 for the five loss levels, with each S_new as a dashed line. Panel (b): t½ with bootstrap 95% CIs for all three ν. Panel (c): after the round 2 data, I replaced the planned "immediate extinction and debt" panel with the delayed share of total loss, debt / (immediate + debt). With three ν there would have been six lines on very different scales (S_old is 62, 134 and 232), whereas the share can be compared directly; it also shows the one exception to "most loss is delayed" (ν = 0.01, 90% loss, 0.47). Claude suggested this option; I chose it. Claude chose the two ordered colour ramps (blue for loss fraction, orange for ν) and checked them with a colour-validation script. My choices: the layout (a across the top, b and c below), 150 generations (about four times the largest CI upper limit), offsetting the ν points, drawing zero-width CIs as short bars, and guarding the delayed share against a zero denominator. Two review rounds fixed the ν legend labels and font size, an overflowing legend, inconsistent title fonts, a label crossed by the reference line and misaligned margins.

**Conceptual diagram** (`code/part3_conceptual_diagram.R` → `results/part3_conceptual_diagram.pdf`): (a) the model, (b) a schematic S(t) curve defining immediate extinction, extinction debt and t½, (c) the workflow including the round 1 → round 2 iteration. I drew the first version in base R. At my request, Claude wrote the final version of the code from my draft (one line per label so text no longer shrinks, ASCII hyphens for the PDF device, job numbers in the HPC boxes, the reference run as a dashed box, and the two responses in the same colour).

**Literature check.** Lecture 5 covers extinction debt (Brown 1984; Thomas et al. 2004 slide), neutral models (Hubbell 2001), Chisholm et al. (2018) and Thompson et al. (2019). I checked the originals: Halley and Iwasa (2011) has no speciation or immigration; Chisholm et al. (2018) studies only immediate loss and names long-term relaxation as future work; Thompson et al. (2019) simulates the repayment of the debt over time but does not report how long it takes, and its long-term richness depends on ν. This gave the gap for my question.

**Writing (Part 3).** For every section I wrote the points and the English draft first; Claude then checked them and, at my request, compressed and polished them. Introduction about 230 words (Claude pointed out the missing gap). Methods: my 590-word draft compressed to about 320 (round details moved to Fig. 3c). Captions about 185 words. Discussion about 260 words, in four points: the t½ peak only at the lowest ν (my explanation: at higher ν more species are rare, so even 10% loss leaves many with few individuals; the debt at 10% loss rose from 4.2 to 11.4 and 16.5 species), most loss is delayed (14 of 15 combinations), equilibrium richness matches neutral theory, and limitations. The neutral-theory check was suggested by Claude: θ ln(1 + J/θ) with θ ≈ νJ (Ewens, 1972) predicts 62.2, 132.6 and 230.8 species against the simulated 62.0, 134.1 and 231.8, and explains why S_new/S_old equals the fraction remaining. Claude checked the five references against publisher records. Total about 995 words, to be rechecked in WPS.

**README.** Added the Part 3 scripts to the "How to run" table, a running order (steps 3–5 run locally from the data in the repository) and the Part 3 HPC runs.

**Next (11 December).** Assemble the report in WPS, check the word counts and figure numbers, run all tests, make sure the repository is clean and pushed, and submit early.

### 2026-12-11 03:09

**Final report checks and formatting** (WPS, exported to PDF).
- Word counts in WPS: Part 1 was 255 and Part 3 was 1,043, both over the limits (250 and 1,000). Claude proposed specific cuts (repeated phrases, details already shown in Fig. 3c, a parenthetical note); I applied them, giving Part 1 ≈ 246, Part 2 ≈ 243 and Part 3 ≈ 984.
- Replaced the typed `S_old`/`S_new` and `q^N` with real subscripts and superscripts. Claude's first check missed leftover underscores, because applying the subscript splits the text and its search no longer matched; a search for "_" found them.
- I tried shrinking Figs 3 and 4 so they fit on one page, but went back to full width so that all four figures match and their text stays readable.

**Final code check.** After restarting R, `source("code/test_part3.R")` passed (1,000 bootstrap resamples of round 1 in about 1.6 s). The test uses seed 1, so its CIs differ slightly from those in `part3_analysis.R` (seed 200).

**Next.** Submit the PDF early and keep a backup copy in `results/`.
