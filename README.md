# Pristine vs. monovacancy graphene: DFT calculations (Quantum ESPRESSO)

Calculations for a project in the course **Laboratory of Quantum Simulation of Materials (LabQSM)**, MSc in Physics, University of Modena and Reggio Emilia (UniMoRe).
Course material: https://wiki.max-centre.eu/index.php/LabQSM

## Motivation
Graphene field-effect transistors (GFETs) with non-functionalized graphene channels are studied as pH sensors and biosensors, but their reported pH sensitivities vary widely. Experiments indicate that lattice defects, rather than the ideal graphene surface, control the response. This project uses density functional theory to compare pristine graphene with graphene containing a single carbon vacancy, the simplest intrinsic defect, to understand at the electronic-structure level why defects make graphene chemically active. It provides computational background for my MSc thesis on GFET pH sensing.

The workflow (convergence tests, structural optimization, band structure, density of states and projections) follows the LabQSM course and extends its graphene exercise to a point defect.

This repository contains the input files, job scripts and outputs of all calculations. Analysis scripts, figures and the report will be added later.

## Method
- Code: Quantum ESPRESSO 7.3.1
- Functional: LDA (Perdew-Zunger); pseudopotential `C.pz-vbc.UPF` (norm-conserving, not included, see below)
- `ecutwfc` = 140 Ry (`ecutrho` = 4 x `ecutwfc`), cold smearing 0.01 Ry, `conv_thr` = 1e-8
- Primitive cell: `ibrav` = 4, `celldm(1)` = 4.6116 bohr (2.4404 A), cell height 19.5 A, k-grid 24x24x1
- Vacancy: 4x4 supercell (31 atoms), k-grid 6x6x1, `nspin` = 2, BFGS relaxation

## Contents
- `graphene/pristine/`: convergence tests (cutoff, k-points, vacuum), lattice-constant scan, SCF, DOS and projected DOS, band structure
- `graphene/vacancy/sc4/`: 4x4 supercell relaxation, spin-resolved DOS and band structures

Each folder contains the input files (`.in`), the Slurm job script (`.sh`), the outputs (`.out`) and extracted results.

## Running the calculations
1. Download `C.pz-vbc.UPF` from the Quantum ESPRESSO pseudopotential library (https://pseudopotentials.quantum-espresso.org) into a folder `pseudo/`.
2. The inputs use `pseudo_dir = './pseudo/'`; adjust if needed.
3. The job scripts were written for CINECA Leonardo (Slurm, Intel MPI); replace `<your_account>` with your own project account and adapt module names to your cluster.

Note: `projwfc.x` needs `-nd 1` on this setup; `bands.x` does not print `JOB DONE`.

## Main results
| Quantity | Result |
|---|---|
| Lattice constant | 2.4404 A (exp. 2.46 A) |
| Vacancy formation energy (4x4) | 8.34 eV |
| Magnetic moment (vacancy cell) | 0.59 muB total, 0.77 muB absolute |

Known limitation: the relaxation started from a displacement that pushed two vacancy neighbours apart, so the vacancy did not reach the Jahn-Teller (5-9) reconstructed ground state.

## Acknowledgements
- Course instructors of LabQSM: Alice Ruini and Pietro Bonfà.
- Computational resources were provided by CINECA on the Leonardo supercomputer, through a training allocation for the course at the University of Modena and Reggio Emilia.
- Calculations performed with Quantum ESPRESSO (P. Giannozzi et al., J. Phys.: Condens. Matter 21, 395502 (2009); 29, 465901 (2017)).

## Author
H. M. Kasun Gayanga Anuradha Herath, MSc Physics, University of Modena and Reggio Emilia

## License
Scripts and inputs: MIT (see `LICENSE`). Outputs and data: CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/).
