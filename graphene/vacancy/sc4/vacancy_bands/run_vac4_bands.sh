#!/bin/bash
#SBATCH --job-name=sc4_vac_bands
#SBATCH --account=<your_account>
#SBATCH --partition=dcgp_usr_prod
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=104
#SBATCH --cpus-per-task=1
#SBATCH --exclude=lrdn4318,lrdn4839
#SBATCH --time=02:00:00
#SBATCH --output=qe-vac4bands-%j.out
#SBATCH --error=qe-vac4bands-%j.err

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

# Copy the charge density from the RELAX folder (not from the dos folder)
if [ ! -d SCRATCH ]; then
  cp -r ../vacancy_relax/SCRATCH .
fi

# Step 1: bands along Gamma-M-K-Gamma (-nk 13 = 13 pools)
srun --mpi=pmi2 --exact pw.x -nk 13 -in vacancy_sc4_bands.in > vacancy_sc4_bands.out 2>&1

if ! grep -q "JOB DONE" vacancy_sc4_bands.out; then
  echo "FAILED in bands, see vacancy_sc4_bands.out"
  exit 1
fi

# Step 2: post-processing, spin up and spin down (1 process each)
srun --mpi=pmi2 --exact -n 1 bands.x -in vacancy_sc4_bands_up.in > vacancy_sc4_bands_up.out 2>&1
srun --mpi=pmi2 --exact -n 1 bands.x -in vacancy_sc4_bands_dw.in > vacancy_sc4_bands_dw.out 2>&1

if ! grep -q "JOB DONE" vacancy_sc4_bands_up.out || ! grep -q "JOB DONE" vacancy_sc4_bands_dw.out; then
  echo "FAILED in bands.x, see vacancy_sc4_bands_up.out and _dw.out"
  exit 1
fi

echo "Finished!"
ls vac.bands_up* vac.bands_dw*
