# Ab-Initio Comparison of Pristine and Monovacancy Graphene: A Foundational Study for GFET pH-Sensing

[![Quantum ESPRESSO](https://img.shields.io/badge/Software-Quantum%20ESPRESSO-blue)](https://www.quantum-espresso.org/)
[![Methodology: DFT](https://img.shields.io/badge/Method-Density%20Functional%20Theory-green)](https://en.wikipedia.org/wiki/Density_functional_theory)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

## 🔬 Project Overview
This repository contains a first-principles comparative study investigating how a single carbon vacancy defect alters the electronic and structural properties of graphene, serving as a foundational analysis for Graphene Field-Effect Transistor (GFET) pH-sensing applications. 

While pristine graphene behaves as a zero-gap semiconductor characterized by linear dispersion (Dirac cones) at the K-points, introducing a carbon vacancy disrupts the $\pi$-bonding network. This structural defect gives rise to localized mid-gap states near the Fermi level, fundamentally shifting the local density of states and electronic behavior.

*This project was developed as the final practical examination for the **LabQSM (Laboratory of Quantum Simulation of Materials)** course within the **MSc in Physics at the Università degli Studi di Modena e Reggio Emilia (UNIMORE)**.*

---

## 👤 Author & Academic Context
* **Kasun Anuradha Herath**  
* **Program:** MSc in Physics, UNIMORE (Università degli Studi di Modena e Reggio Emilia)  
* **Course:** LabQSM (Laboratory of Quantum Simulation of Materials) — Final Exam Project  
* **Focus:** Computational Materials Science | DFT
---

## 🛠️ Computational Methodology
All calculations were performed using **Quantum ESPRESSO (v7.x)** within the framework of Density Functional Theory (DFT).

* **Exchange-Correlation Functional:** Perdew-Burke-Ernzerhof (PBE) GGA
* **Supercell Geometry:** Hexagonal supercell with carbon vacancy defect
* **Kinetic Energy Cutoffs:** 
  * Wavefunctions: `50 Ry`
  * Charge Density: `400 Ry`

---

## 📂 Repository Structure

```text
graphene-vacancy-dft/
├── README.md               # Project documentation
├── pristine/               # Pristine graphene study
│   ├── convergence/        # ──> All convergence tests
│   │   ├── ecut/           # Kinetic energy cutoff tests
│   │   ├── kpoints/        # k-point grid mesh tests
│   │   └── lattice/        # Lattice constant optimization
│   ├── scf/                # Converged ground-state SCF
│   ├── dos/                # Density of States calculation & plots
│   └── bands/              # Band structure calculation & path
└── vacancy/                # Monovacancy graphene study
    ├── scf/                # Defect relaxation / SCF
    └── bands/              # Defect band structure

