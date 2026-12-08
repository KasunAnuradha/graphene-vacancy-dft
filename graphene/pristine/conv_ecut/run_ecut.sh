#!/bin/bash
#SBATCH --job-name=pristine_ecut
#SBATCH --account=<your_account>
#SBATCH --partition=dcgp_usr_prod
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=32
#SBATCH --cpus-per-task=1
#SBATCH --exclude=lrdn4318
#SBATCH --time=01:00:00
#SBATCH --output=qe-ecut-%j.out
#SBATCH --error=qe-ecut-%j.err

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

# Loop through the cutoff values
for ecut in $(seq 30 5 200); do
  echo "Running ecut = ${ecut} Ry..."

  # Replace ECUTVAL in the template with the current loop number
  sed "s/ECUTVAL/$ecut/" pristine_ecut_template.in > scf_ecut${ecut}.in

  # Launch command (retry up to 3 times if srun fails to start QE)
  for try in 1 2 3; do
    srun --mpi=pmi2 --exact pw.x -in scf_ecut${ecut}.in > scf_ecut${ecut}.out 2>&1
    grep -q "Program PWSCF" scf_ecut${ecut}.out && break
    echo "Launch failed (try ${try}), waiting 30 s..."
    sleep 30
  done

  # Stop the loop if QE did not finish properly
  if ! grep -q "JOB DONE" scf_ecut${ecut}.out; then
    echo "FAILED at ecut = ${ecut} Ry, see scf_ecut${ecut}.out"
    break
  fi

  # Clean the scratch directory (only for convergence tests)
  rm -rf SCRATCH/*
done

# Extract the total energies and sort them numerically
grep -H "^!" scf_ecut*.out | awk '{gsub(/scf_ecut|\.out:!/,"",$1); print $1, $(NF-1)}' | sort -n > ecut_results.dat

# Extract the pressures (only if tstress = .true. is in the template)
grep -H "P=" scf_ecut*.out | awk '{gsub(/scf_ecut|\.out:/,"",$1); print $1, $NF}' | sort -n > ecut_pressure.dat

echo "All calculations finished! Check ecut_results.dat for data."
