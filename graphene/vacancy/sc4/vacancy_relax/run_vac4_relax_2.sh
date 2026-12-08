#!/bin/bash
#SBATCH --job-name=sc4_vac_relax2
#SBATCH --account=<your_account>
#SBATCH --partition=dcgp_usr_prod
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=104
#SBATCH --cpus-per-task=1
#SBATCH --exclude=lrdn4318,lrdn4839
#SBATCH --time=08:00:00
#SBATCH --output=qe-vac4-%j.out
#SBATCH --error=qe-vac4-%j.err

module purge
module load profile/chem-phys
module load quantum-espresso/7.3.1--intel-oneapi-mpi--2021.10.0--intel--2021.10.0-mkl

# One thread per MPI task, and tell Intel MPI how to talk to Slurm
export OMP_NUM_THREADS=1
export I_MPI_PMI_LIBRARY=/usr/lib64/libpmi2.so

# Record which modules and which pw.x were used
module list
which pw.x

# Create the scratch directory (keep it: later steps may need it)
mkdir -p SCRATCH

# Launch command (-nk 13 = 13 pools of 8 processes: 13 k-points x 2 spins)
srun --mpi=pmi2 --exact pw.x -nk 13 -in vacancy_sc4_relax_2.in > vacancy_sc4_relax_2.out 2>&1

# Stop if QE did not finish properly
if ! grep -q "JOB DONE" vacancy_sc4_relax_2.out; then
  echo "FAILED, see vacancy_sc4_relax_2.out"
  exit 1
fi

# Warn if the relaxation itself is not converged (time limit or step limit)
if ! grep -q "bfgs converged" vacancy_sc4_relax_2.out; then
  echo "WARNING: relaxation NOT converged yet, restart from the last positions"
fi

# Save the relaxed coordinates (needed for the next calculations)
sed -n '/Begin final coordinates/,/End final coordinates/p' vacancy_sc4_relax_2.out > final_positions.dat

# Extract the key results
echo "Final energy (Ry)    = $(grep '^!' vacancy_sc4_relax_2.out | tail -1 | awk '{print $(NF-1)}')" > vac4_results.dat
echo "Total magnetization  = $(grep 'total magnetization' vacancy_sc4_relax_2.out | tail -1 | awk '{print $4}') Bohr mag/cell" >> vac4_results.dat
echo "Absolute magnetiz.   = $(grep 'absolute magnetization' vacancy_sc4_relax_2.out | tail -1 | awk '{print $4}') Bohr mag/cell" >> vac4_results.dat
echo "Fermi energy (eV)    = $(grep 'the Fermi energy' vacancy_sc4_relax_2.out | tail -1 | awk '{print $(NF-1)}')" >> vac4_results.dat
echo "Total force (Ry/au)  = $(grep 'Total force' vacancy_sc4_relax_2.out | tail -1 | awk '{print $4}')" >> vac4_results.dat
echo "bfgs                 = $(grep 'bfgs converged' vacancy_sc4_relax_2.out | tail -1)" >> vac4_results.dat
echo "Wall time            = $(grep 'PWSCF.*WALL' vacancy_sc4_relax_2.out | tail -1 | awk '{print $(NF-1)}')" >> vac4_results.dat

echo "Finished! Check vac4_results.dat"
cat vac4_results.dat
