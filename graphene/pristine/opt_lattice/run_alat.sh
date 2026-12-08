#!/bin/bash
#SBATCH --job-name=pristine_alat
#SBATCH --account=<your_account>
#SBATCH --partition=dcgp_usr_prod
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=32
#SBATCH --cpus-per-task=1
#SBATCH --exclude=lrdn4318,lrdn4839
#SBATCH --time=00:30:00
#SBATCH --output=qe-alat-%j.out
#SBATCH --error=qe-alat-%j.err

module purge
module load profile/chem-phys
module load quantum-espresso/7.3.1--intel-oneapi-mpi--2021.10.0--intel--2021.10.0-mkl

# One thread per MPI task, and tell Intel MPI how to talk to Slurm
export OMP_NUM_THREADS=1
export I_MPI_PMI_LIBRARY=/usr/lib64/libpmi2.so

# Record which modules and which pw.x were used
module list
which pw.x

# Create the temporary scratch directory
mkdir -p SCRATCH

# Loop through the lattice constants (bohr)
for alat in $(seq 4.55 0.01 4.70); do
  echo "Running celldm(1) = ${alat} bohr..."

  # Replace ALATVAL in the template with the current value
  sed "s/ALATVAL/$alat/" pristine_alat_template.in > scf_alat${alat}.in

  # Launch command (-nk 4 = 4 k-point pools)
  srun --mpi=pmi2 --exact pw.x -nk 4 -in scf_alat${alat}.in > scf_alat${alat}.out 2>&1

  # Stop the loop if QE did not finish properly
  if ! grep -q "JOB DONE" scf_alat${alat}.out; then
    echo "FAILED at celldm(1) = ${alat}, see scf_alat${alat}.out"
    break
  fi

  # Clean the scratch directory (only for this scan)
  rm -rf SCRATCH/*
done

# Extract celldm(1), total energy (Ry) and pressure (kbar)
for f in scf_alat*.out; do
  a=${f#scf_alat}; a=${a%.out}
  E=$(grep "^!" $f | tail -1 | awk '{print $(NF-1)}')
  P=$(grep "P=" $f | tail -1 | awk '{print $NF}')
  echo "$a $E $P"
done | sort -n > alat_results.dat

echo "All calculations finished! Check alat_results.dat for data."
