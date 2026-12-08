#!/bin/bash
#SBATCH --job-name=pristine_kpts
#SBATCH --account=<your_account>
#SBATCH --partition=dcgp_usr_prod
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=32
#SBATCH --cpus-per-task=1
#SBATCH --exclude=lrdn4318,lrdn4839
#SBATCH --time=00:30:00
#SBATCH --output=qe-kpts-%j.out
#SBATCH --error=qe-kpts-%j.err
 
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
 
# Loop through the k-grids (multiples of 3 so the Dirac point K is included)
for k in 6 9 12 15 18 24 30 36 42 48; do
  echo "Running k-grid = ${k}x${k}x1 ..."
 
  # Replace KPTVAL in the template with the current grid size
  sed "s/KPTVAL/$k/g" pristine_kpts_template.in > scf_k${k}.in
 
  # Launch command (-nk 4 = 4 k-point pools)
  srun --mpi=pmi2 --exact pw.x -nk 4 -in scf_k${k}.in > scf_k${k}.out 2>&1
 
  # Stop the loop if QE did not finish properly
  if ! grep -q "JOB DONE" scf_k${k}.out; then
    echo "FAILED at k = ${k}, see scf_k${k}.out"
    break
  fi
 
  # Clean the scratch directory (only for convergence tests)
  rm -rf SCRATCH/*
done
 
# Extract the total energies and sort them numerically
grep -H "^!" scf_k*.out | awk '{gsub(/scf_k|\.out:!/,"",$1); print $1, $(NF-1)}' | sort -n > kpts_results.dat
 
# Extract the pressures
grep -H "P=" scf_k*.out | awk '{gsub(/scf_k|\.out:/,"",$1); print $1, $NF}' | sort -n > kpts_pressure.dat
 
echo "All calculations finished! Check kpts_results.dat for data."
