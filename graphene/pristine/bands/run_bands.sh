#!/bin/bash
#SBATCH --job-name=pristine_bands
#SBATCH --account=<your_account>
#SBATCH --partition=dcgp_usr_prod
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=32
#SBATCH --cpus-per-task=1
#SBATCH --exclude=lrdn4318,lrdn4839
#SBATCH --time=00:30:00
#SBATCH --output=qe-bands-%j.out
#SBATCH --error=qe-bands-%j.err

module purge
module load profile/chem-phys
module load quantum-espresso/7.3.1--intel-oneapi-mpi--2021.10.0--intel--2021.10.0-mkl

# One thread per MPI task, and tell Intel MPI how to talk to Slurm
export OMP_NUM_THREADS=1
export I_MPI_PMI_LIBRARY=/usr/lib64/libpmi2.so

# Record which modules and which programs were used
module list
which pw.x
which bands.x

# Copy the charge density from the scf folder (only if not already here)
if [ ! -d SCRATCH ]; then
  cp -r ../scf/SCRATCH .
fi

# Step 1: bands calculation along Gamma-M-K-Gamma (-nk 8 = 8 pools)
srun --mpi=pmi2 --exact pw.x -nk 8 -in pristine_bands.in > pristine_bands.out 2>&1

if ! grep -q "JOB DONE" pristine_bands.out; then
  echo "FAILED in bands, see pristine_bands.out"
  exit 1
fi

# Step 2: post-processing, writes graphene.bands and graphene.bands.gnu (1 process)
srun --mpi=pmi2 --exact -n 1 bands.x -in pristine_bands_post.in > pristine_bands_post.out 2>&1

if ! grep -q "JOB DONE" pristine_bands_post.out; then
  echo "FAILED in bands.x, see pristine_bands_post.out"
  exit 1
fi

echo "Finished!"
ls graphene.bands*
