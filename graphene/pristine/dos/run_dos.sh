#!/bin/bash
#SBATCH --job-name=pristine_dos
#SBATCH --account=<your_account>
#SBATCH --partition=dcgp_usr_prod
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=32
#SBATCH --cpus-per-task=1
#SBATCH --exclude=lrdn4318,lrdn4839
#SBATCH --time=00:40:00
#SBATCH --output=qe-dos-%j.out
#SBATCH --error=qe-dos-%j.err

module purge
module load profile/chem-phys
module load quantum-espresso/7.3.1--intel-oneapi-mpi--2021.10.0--intel--2021.10.0-mkl

# One thread per MPI task, and tell Intel MPI how to talk to Slurm
export OMP_NUM_THREADS=1
export I_MPI_PMI_LIBRARY=/usr/lib64/libpmi2.so

# Record which modules and which pw.x / projwfc.x were used
module list
which pw.x
which projwfc.x

# Copy the charge density from the scf folder (only if not already here)
if [ ! -d SCRATCH ]; then
  cp -r ../scf/SCRATCH .
fi

# Step 1: non-self-consistent run on the dense k-grid (-nk 8 = 8 pools)
srun --mpi=pmi2 --exact pw.x -nk 8 -in pristine_dos_nscf.in > pristine_dos_nscf.out 2>&1

if ! grep -q "JOB DONE" pristine_dos_nscf.out; then
  echo "FAILED in nscf, see pristine_dos_nscf.out"
  exit 1
fi

# Save the Fermi energy of the dense grid
grep "the Fermi energy" pristine_dos_nscf.out | tail -1 | awk '{print $(NF-1)}' > fermi_energy.dat

# Step 2: total and projected DOS
srun --mpi=pmi2 --exact projwfc.x -nd 1 -in pristine_dos_projwfc.in > pristine_dos_projwfc.out 2>&1

if ! grep -q "JOB DONE" pristine_dos_projwfc.out; then
  echo "FAILED in projwfc, see pristine_dos_projwfc.out"
  exit 1
fi

echo "Finished! Fermi energy (eV) = $(cat fermi_energy.dat)"
ls graphene.pdos_*
