#!/bin/bash
#SBATCH --job-name=sc4_pristine
#SBATCH --account=<your_account>
#SBATCH --partition=dcgp_usr_prod
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=32
#SBATCH --cpus-per-task=1
#SBATCH --exclude=lrdn4318,lrdn4839
#SBATCH --time=00:30:00
#SBATCH --output=qe-sc4-%j.out
#SBATCH --error=qe-sc4-%j.err

module purge
module load profile/chem-phys
module load quantum-espresso/7.3.1--intel-oneapi-mpi--2021.10.0--intel--2021.10.0-mkl

# One thread per MPI task, and tell Intel MPI how to talk to Slurm
export OMP_NUM_THREADS=1
export I_MPI_PMI_LIBRARY=/usr/lib64/libpmi2.so

# Record which modules and which pw.x were used
module list
which pw.x

# Create the scratch directory
mkdir -p SCRATCH

# Launch command (-nk 4 = 4 k-point pools)
srun --mpi=pmi2 --exact pw.x -nk 4 -in pristine_sc4_scf.in > pristine_sc4_scf.out 2>&1

# Stop if QE did not finish properly
if ! grep -q "JOB DONE" pristine_sc4_scf.out; then
  echo "FAILED, see pristine_sc4_scf.out"
  exit 1
fi

# Extract the key results
echo "Total energy (Ry)   = $(grep '^!' pristine_sc4_scf.out | tail -1 | awk '{print $(NF-1)}')" > sc4_results.dat
echo "Fermi energy (eV)   = $(grep 'the Fermi energy' pristine_sc4_scf.out | tail -1 | awk '{print $(NF-1)}')" >> sc4_results.dat
echo "Total force (Ry/au) = $(grep 'Total force' pristine_sc4_scf.out | tail -1 | awk '{print $4}')" >> sc4_results.dat
echo "Wall time           = $(grep 'PWSCF.*WALL' pristine_sc4_scf.out | tail -1 | awk '{print $(NF-1)}')" >> sc4_results.dat

echo "Finished! Check sc4_results.dat"
cat sc4_results.dat
