# Submitting Jobs on an HPC Cluster Using SLURM

## Table of Contents
1. [What is SLURM?](#what-is-slurm)
2. [Key Concepts](#key-concepts)
3. [Basic SLURM Commands](#basic-slurm-commands)
4. [Writing a Job Script](#writing-a-job-script)
5. [SBATCH Directives Reference](#sbatch-directives-reference)
6. [Submitting and Managing Jobs](#submitting-and-managing-jobs)
7. [Monitoring Jobs](#monitoring-jobs)
8. [Interactive Jobs](#interactive-jobs)
9. [Job Arrays](#job-arrays)
10. [Job Dependencies](#job-dependencies)
11. [Environment Variables](#environment-variables)
12. [Common Errors and Troubleshooting](#common-errors-and-troubleshooting)
13. [Best Practices](#best-practices)

---

## What is SLURM?

**SLURM** (Simple Linux Utility for Resource Management) is an open-source workload manager and job scheduler used on the majority of the world's largest HPC clusters. It handles:

- Allocating compute resources (nodes, CPUs, memory, GPUs) to users
- Launching, monitoring, and accounting for jobs
- Queuing jobs when resources are unavailable

When you log in to an HPC cluster you land on a **login node**. You should **never run computationally intensive work on the login node**. Instead, you submit jobs to SLURM and it schedules them on **compute nodes**.

```
  Your Laptop
      |
      | SSH
      v
  Login Node  <-- where you prepare and submit jobs
      |
      | SLURM schedules work
      v
  Compute Nodes  <-- where your job actually runs
```

---

## Key Concepts

| Term | Description |
|------|-------------|
| **Job** | A unit of work submitted to SLURM (a shell script + resource request) |
| **Job ID** | A unique integer SLURM assigns to every submitted job |
| **Partition** | A logical group of nodes (like a queue); e.g. `short`, `gpu`, `highmem` |
| **Node** | A single physical compute server |
| **Core / CPU** | An individual processing unit within a node |
| **Task** | In SLURM terms, one instance of your program (relevant for MPI) |
| **Wall Time** | Maximum clock time your job is allowed to run |
| **QOS** | Quality of Service — policies that limit resources per user/group |

---

## Basic SLURM Commands

| Command | Purpose |
|---------|---------|
| `sbatch script.sh` | Submit a batch job |
| `squeue` | View job queue |
| `squeue -u $USER` | View only your jobs |
| `scancel <jobid>` | Cancel a job |
| `sinfo` | Show partition/node status |
| `scontrol show job <jobid>` | Detailed job information |
| `sacct -j <jobid>` | Job accounting/history |
| `srun` | Run a command interactively or as a job step |
| `salloc` | Request an interactive allocation |

---

## Writing a Job Script

A SLURM job script is a **bash shell script** with special `#SBATCH` comment lines at the top that tell SLURM what resources to request.

### Minimal Example

```bash
#!/bin/bash
#SBATCH --job-name=my_first_job
#SBATCH --output=output_%j.txt      # %j is replaced by Job ID
#SBATCH --error=error_%j.txt
#SBATCH --time=01:00:00             # wall time: HH:MM:SS
#SBATCH --ntasks=1                  # number of tasks (processes)
#SBATCH --cpus-per-task=4           # CPU cores per task
#SBATCH --mem=8G                    # memory per node

# Load modules (adjust to your cluster's module system)
module load python/3.11

# Run your program
python my_analysis.py
```

> **Important:** `#SBATCH` lines must appear **before any non-comment shell commands**. Once SLURM sees the first executable line, it stops reading directives.

### Structure at a Glance

```
#!/bin/bash                  <- shebang (required)
#SBATCH --option=value       <- SLURM directives
#SBATCH --option=value       <- as many as needed

# Shell setup (module loads, variable definitions)

# Your actual commands
```

---

## SBATCH Directives Reference

### Job Identity

```bash
#SBATCH --job-name=descriptive_name   # Shows in squeue
#SBATCH --output=job_%j.out           # stdout file (%j = job ID)
#SBATCH --error=job_%j.err            # stderr file
#SBATCH --mail-type=END,FAIL          # email on end or failure
#SBATCH --mail-user=you@example.com
```

### Time

```bash
#SBATCH --time=01:00:00       # 1 hour  (HH:MM:SS)
#SBATCH --time=2-12:00:00     # 2 days 12 hours  (D-HH:MM:SS)
#SBATCH --time=30             # 30 minutes (integer = minutes)
```

### Partition / Queue

```bash
#SBATCH --partition=short       # partition name (check with sinfo)
#SBATCH --qos=normal            # quality of service (if required)
#SBATCH --account=myproject     # account/allocation to charge
```

### CPU Resources

```bash
# Single-node, multi-core (OpenMP / multi-threaded)
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=16

# Multi-node MPI
#SBATCH --nodes=4
#SBATCH --ntasks-per-node=32    # MPI ranks per node
#SBATCH --cpus-per-task=1
```

### Memory

```bash
#SBATCH --mem=16G           # memory per NODE
#SBATCH --mem-per-cpu=2G    # memory per CPU (use one or the other)
```

### GPU Resources

```bash
#SBATCH --partition=gpu
#SBATCH --gres=gpu:1          # 1 GPU of any type
#SBATCH --gres=gpu:a100:2     # 2 NVIDIA A100 GPUs specifically
```

### Working Directory

```bash
#SBATCH --chdir=/path/to/workdir   # set working directory before execution
```

By default SLURM uses the directory from which `sbatch` was called.

---

## Submitting and Managing Jobs

### Submit a job

```bash
sbatch my_job.sh
# Submitted batch job 12345678
```

### Cancel a job

```bash
scancel 12345678            # cancel by Job ID
scancel -u $USER            # cancel ALL your jobs
scancel -n my_first_job     # cancel by job name
```

### Hold / release a job

```bash
scontrol hold 12345678      # prevent job from starting
scontrol release 12345678   # allow it to be scheduled again
```

### Modify a pending job

```bash
scontrol update JobId=12345678 TimeLimit=02:00:00
```

---

## Monitoring Jobs

### View the queue

```bash
squeue -u $USER
# JOBID   PARTITION  NAME       USER   ST  TIME  NODES  NODELIST
# 12345678 short      my_job     alice  R   0:42  1      node042
```

**Status codes (ST column):**

| Code | Meaning |
|------|---------|
| `PD` | Pending — waiting for resources |
| `R` | Running |
| `CG` | Completing — cleaning up |
| `CA` | Cancelled |
| `F` | Failed |
| `TO` | Timed Out |

### Detailed job info (while running or pending)

```bash
scontrol show job 12345678
```

### Job accounting (after completion)

```bash
# Basic info
sacct -j 12345678

# Formatted output with useful fields
sacct -j 12345678 \
  --format=JobID,JobName,Partition,AllocCPUS,State,ExitCode,Elapsed,MaxRSS
```

`MaxRSS` is the peak memory usage — useful for tuning future requests.

### Node status

```bash
sinfo                           # all partitions
sinfo -p short                  # specific partition
sinfo -N -l                     # node-level detail
```

---

## Interactive Jobs

Sometimes you need an interactive shell on a compute node (e.g. for testing or debugging).

### Using srun

```bash
# Request 1 node, 4 cores, 8 GB, for 1 hour
srun --nodes=1 --ntasks=1 --cpus-per-task=4 --mem=8G \
     --time=01:00:00 --partition=short --pty bash
```

After the prompt appears you are **on the compute node** — run commands directly.

### Using salloc

```bash
salloc --nodes=1 --ntasks=1 --cpus-per-task=4 --mem=8G --time=01:00:00
# Grants allocation; then use srun inside to launch steps
srun python interactive_test.py
exit   # release the allocation
```

### Interactive GPU session

```bash
srun --partition=gpu --gres=gpu:1 --cpus-per-task=4 --mem=16G \
     --time=02:00:00 --pty bash
```

---

## Job Arrays

Job arrays let you submit many similar jobs with a single `sbatch` command — ideal for parameter sweeps or processing many files.

```bash
#!/bin/bash
#SBATCH --job-name=array_demo
#SBATCH --output=logs/job_%A_%a.out   # %A = array master ID, %a = index
#SBATCH --array=1-100                 # run indices 1 through 100
#SBATCH --time=00:30:00
#SBATCH --ntasks=1
#SBATCH --mem=4G

# SLURM_ARRAY_TASK_ID holds the current index (1..100)
echo "Running task index: $SLURM_ARRAY_TASK_ID"

# Example: process a file named input_1.txt, input_2.txt, ...
python process.py input_${SLURM_ARRAY_TASK_ID}.txt
```

**Useful array patterns:**

```bash
#SBATCH --array=0-9          # indices 0 to 9  (10 jobs)
#SBATCH --array=1,3,5,7      # specific indices
#SBATCH --array=1-50%5       # 1 to 50, but max 5 running at once
```

---

## Job Dependencies

Chain jobs so that one starts only after another finishes.

```bash
# Submit the first job
jid1=$(sbatch --parsable step1.sh)

# Submit step2 to run only after step1 succeeds
jid2=$(sbatch --parsable --dependency=afterok:$jid1 step2.sh)

# Submit cleanup to run after step2, regardless of outcome
sbatch --dependency=afterany:$jid2 cleanup.sh
```

**Dependency types:**

| Type | Meaning |
|------|---------|
| `afterok:<id>` | Start after job `<id>` completes successfully |
| `afternotok:<id>` | Start after job `<id>` fails |
| `afterany:<id>` | Start after job `<id>` ends (any state) |
| `after:<id>` | Start after job `<id>` has begun |
| `aftercorr:<id>` | For arrays: each task starts after the corresponding task of `<id>` |

---

## Environment Variables

SLURM sets these automatically inside a running job:

| Variable | Value |
|----------|-------|
| `$SLURM_JOB_ID` | Job ID |
| `$SLURM_JOB_NAME` | Job name |
| `$SLURM_NODELIST` | List of assigned nodes |
| `$SLURM_NTASKS` | Total number of tasks |
| `$SLURM_CPUS_PER_TASK` | CPUs allocated per task |
| `$SLURM_MEM_PER_NODE` | Memory (MB) per node |
| `$SLURM_SUBMIT_DIR` | Directory where sbatch was run |
| `$SLURM_ARRAY_TASK_ID` | Array index (job arrays only) |

Use these in your scripts to avoid hard-coding values:

```bash
echo "Job $SLURM_JOB_ID is using $SLURM_CPUS_PER_TASK cores"
cd $SLURM_SUBMIT_DIR
```

---

## Common Errors and Troubleshooting

### Job stays in PD (Pending) forever

```bash
squeue -u $USER --start    # shows estimated start time
scontrol show job <jobid>  # look at "Reason" field
```

Common reasons:
- **Resources**: requested more CPUs/memory/GPUs than any single node provides
- **QOSMaxCpuPerUserLimit**: exceeded your allocation's per-user CPU cap
- **Priority**: many jobs ahead of yours in queue
- **ReqNodeNotAvail**: requested specific nodes that are down/reserved

### Job fails immediately (exit code non-zero)

Check your error file (`error_%j.txt`) first. Also:

```bash
sacct -j <jobid> --format=JobID,State,ExitCode,DerivedExitCode
```

Common causes:
- Module not loaded (`command not found`)
- Wrong working directory or missing input file
- Out of memory (exit code 137 / state `OUT_OF_MEMORY`)
- Exceeded wall time (state `TIMEOUT`)

### Out of Memory (OOM)

```bash
sacct -j <jobid> --format=MaxRSS   # check actual peak memory used
```

Increase `--mem` in your next submission based on `MaxRSS`.

### Timed out

Increase `--time`, or split the work into smaller jobs or use checkpointing.

### Wrong number of cores used

If your program is OpenMP, make sure it reads the right variable:

```bash
export OMP_NUM_THREADS=$SLURM_CPUS_PER_TASK
```

---

## Best Practices

1. **Start small.** Test with 1–2 cores and short wall time before scaling up.

2. **Request realistic resources.** Over-requesting wastes your allocation and increases queue wait time. Use `sacct --format=MaxRSS,Elapsed` after runs to right-size future jobs.

3. **Use scratch storage for I/O.** Most clusters provide a fast scratch filesystem (`$SCRATCH` or `/scratch/$USER`). Write intermediate files there, not to your home directory.

4. **Load modules explicitly.** Don't rely on modules loaded in your `~/.bashrc` — they may not be available in the non-interactive batch environment.

5. **Name your output files with Job IDs.** Use `%j` (or `%A_%a` for arrays) in `--output` and `--error` to avoid overwriting logs.

6. **Set email notifications for long jobs.**
   ```bash
   #SBATCH --mail-type=BEGIN,END,FAIL
   #SBATCH --mail-user=you@example.com
   ```

7. **Check cluster policies.** Partitions, max wall times, and GPU availability vary by cluster. Always run `sinfo` and read your center's documentation.

8. **Use job arrays instead of loops.** Submitting 100 individual `sbatch` commands stresses the scheduler; a single array job is cleaner and preferred.

9. **Clean up after yourself.** Remove large temporary files from scratch after jobs complete. Many clusters enforce quotas.

10. **Version-control your job scripts.** Treat scripts like code — commit them so you can reproduce results later.

---

## Quick Reference Card

```
# Check available partitions
sinfo

# Submit a job
sbatch myjob.sh

# Check your jobs
squeue -u $USER

# Cancel a job
scancel <jobid>

# Get job details
scontrol show job <jobid>

# Accounting info after job finishes
sacct -j <jobid> --format=JobID,State,Elapsed,MaxRSS,ExitCode

# Interactive session (1 node, 4 cores, 8 GB, 1 hour)
srun -N1 -n1 -c4 --mem=8G -t 1:00:00 -p short --pty bash
```
