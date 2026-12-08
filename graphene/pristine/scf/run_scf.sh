#!/bin/bash
#SBATCH --job-name=pristine_scf
#SBATCH --account=<your_account>
#SBATCH --partition=dcgp_usr_prod
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=32
#SBATCH --cpus-per-task=1
#SBATCH --exclude=lrdn4318,lrdn4839
#SBATCH --time=00:20:00
#SBATCH --output=qe-scf-%j.out
#SBATCH --error=qe-scf-%j.err

module purge
module load profile/chem-phys
module load quantum-espresso/7.3.1--intel-oneapi-mpi--2021.10.0--intel--2021.10.0-mkl

# One thread per MPI task, and tell Intel MPI how to talk to Slurm
export OMP_NUM_THREADS=1
export I_MPI_PMI_LIBRARY=/usr/lib64/libpmi2.so

# Record which modules and which pw.x were used
module list
which pw.x

# Create the scratch directory (do NOT delete it: dos and bands need it)
mkdir -p SCRATCH

# Launch command (-nk 4 = 4 k-point pools)
srun --mpi=pmi2 --exact pw.x -nk 4 -in pristine_scf.in > pristine_scf.out 2>&1

# Stop if QE did not finish properly
if ! grep -q "JOB DONE" pristine_scf.out; then
  echo "FAILED, see pristine_scf.out"
  exit 1
fi

# Extract the key results
echo "Total energy (Ry)   = $(grep '^!' pristine_scf.out | tail -1 | awk '{print $(NF-1)}')" > scf_results.dat
echo "Fermi energy (eV)   = $(grep 'the Fermi energy' pristine_scf.out | tail -1 | awk '{print $(NF-1)}')" >> scf_results.dat
echo "Pressure (kbar)     = $(grep 'P=' pristine_scf.out | tail -1 | awk '{print $NF}')" >> scf_results.dat
echo "Symmetry operations = $(grep 'Sym. Ops' pristine_scf.out | head -1 | awk '{print $1}')" >> scf_results.dat

echo "Finished! Check scf_results.dat"
cat scf_results.dat
