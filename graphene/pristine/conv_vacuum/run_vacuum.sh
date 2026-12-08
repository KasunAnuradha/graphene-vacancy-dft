#!/bin/bash
#SBATCH --job-name=pristine_vacuum
#SBATCH --account=<your_account>
#SBATCH --partition=dcgp_usr_prod
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=32
#SBATCH --cpus-per-task=1
#SBATCH --exclude=lrdn4318,lrdn4839
#SBATCH --time=00:30:00
#SBATCH --output=qe-vacuum-%j.out
#SBATCH --error=qe-vacuum-%j.err

module purge
module load profile/chem-phys
module load quantum-espresso/7.3.1--intel-oneapi-mpi--2021.10.0--intel--2021.10.0-mkl

# One thread per MPI task, and tell Intel MPI how to talk to Slurm
export OMP_NUM_THREADS=1
export I_MPI_PMI_LIBRARY=/usr/lib64/libpmi2.so

# Record which modules and which pw.x were used
module list
which pw.x

# Lattice constant from opt_lattice (bohr), used only to print the cell height
ALAT=4.6116

# Create the temporary scratch directory
mkdir -p SCRATCH

# Loop through the celldm(3) values (cell height = celldm(3) x celldm(1))
for c in 3 4 5 6 7 8 9 10 11 12; do
  echo "Running celldm(3) = ${c} ..."

  # Replace CVAL in the template with the current value
  sed "s/CVAL/$c/" pristine_vacuum_template.in > scf_c${c}.in

  # Launch command (-nk 4 = 4 k-point pools)
  srun --mpi=pmi2 --exact pw.x -nk 4 -in scf_c${c}.in > scf_c${c}.out 2>&1

  # Stop the loop if QE did not finish properly
  if ! grep -q "JOB DONE" scf_c${c}.out; then
    echo "FAILED at celldm(3) = ${c}, see scf_c${c}.out"
    break
  fi

  # Clean the scratch directory (only for convergence tests)
  rm -rf SCRATCH/*
done

# Extract: celldm(3), cell height (Angstrom), total energy (Ry)
for f in scf_c*.out; do
  c=${f#scf_c}; c=${c%.out}
  E=$(grep "^!" $f | tail -1 | awk '{print $(NF-1)}')
  H=$(awk -v c=$c -v a=$ALAT 'BEGIN{printf "%.2f", c*a*0.529177210903}')
  echo "$c $H $E"
done | sort -n > vacuum_results.dat

echo "All calculations finished! Check vacuum_results.dat for data."
