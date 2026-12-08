#!/bin/bash
#SBATCH --job-name=sc4_vac_dos
#SBATCH --account=<your_account>
#SBATCH --partition=dcgp_usr_prod
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=104
#SBATCH --cpus-per-task=1
#SBATCH --exclude=lrdn4318,lrdn4839
#SBATCH --time=02:00:00
#SBATCH --output=qe-vac4dos-%j.out
#SBATCH --error=qe-vac4dos-%j.err

module purge
module load profile/chem-phys
module load quantum-espresso/7.3.1--intel-oneapi-mpi--2021.10.0--intel--2021.10.0-mkl

# One thread per MPI task, and tell Intel MPI how to talk to Slurm
export OMP_NUM_THREADS=1
export I_MPI_PMI_LIBRARY=/usr/lib64/libpmi2.so

# Record which modules and which programs were used
module list
which pw.x
which projwfc.x

# Copy the charge density from the relax folder (only if not already here)
if [ ! -d SCRATCH ]; then
  cp -r ../vacancy_relax/SCRATCH .
fi

# Step 1: non-self-consistent run on the dense k-grid (-nk 13 = 13 pools)
srun --mpi=pmi2 --exact pw.x -nk 13 -in vacancy_sc4_nscf.in > vacancy_sc4_nscf.out 2>&1

if ! grep -q "JOB DONE" vacancy_sc4_nscf.out; then
  echo "FAILED in nscf, see vacancy_sc4_nscf.out"
  exit 1
fi

# Save the Fermi energy of the dense grid
grep "the Fermi energy" vacancy_sc4_nscf.out | tail -1 | awk '{print $(NF-1)}' > fermi_energy.dat

# Step 2: total and projected DOS (-nd 1 avoids the linear-algebra error)
srun --mpi=pmi2 --exact -n 32 projwfc.x -nd 1 -in vacancy_sc4_projwfc.in > vacancy_sc4_projwfc.out 2>&1

if ! grep -q "JOB DONE" vacancy_sc4_projwfc.out; then
  echo "FAILED in projwfc, see vacancy_sc4_projwfc.out"
  exit 1
fi

echo "Finished! Fermi energy (eV) = $(cat fermi_energy.dat)"
ls vac.pdos_tot
