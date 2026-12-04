# FPGA AES-128 & AES-GCM Packet Engine (Basys 3)

## 📌 Overview
This repository contains the hardware implementation, verification testbenches, and benchmarking scripts for the **AES-128 Cryptographic Core** and **AES-GCM Packet Engine** on a **Digilent Basys 3 (Xilinx Artix-7)** FPGA. 

This work represents **Student 2's contribution** to a multi-student senior design project focused on hardware-accelerated secure packet transmission across a two-PC baseband link.

### Research Question
> *How does moving AES-GCM packet processing onto the FPGA affect goodput, delay, host CPU use, and FPGA resources compared with offloading AES block encryption alone?*

---

## 🏗️ System Architecture & Team Integration
To fit comfortably within the Basys 3 (`XC7A35T`) resource budget alongside other team modules, the core uses an **iterative architecture** (1 round per clock cycle) operating at **100 MHz** with a standardized `valid`/`ready` streaming interface.

* **Student 2 (This Repo):** Standalone AES-128 core (Term 1) and full AES-GCM packet engine with GHASH authentication (Term 2).
* **Student 3:** Shared SHA-256 / HMAC-SHA-256 streaming accelerator for file integrity.
* **Student 4:** Two-PC web interface, host service, protocol stack (IPsec ESP), and FPGA baseband transceiver integration.
* **Student 5:** Hardware Key Management Controller (Single-slot & Two-slot zero-interruption key rotation).

---

## 📂 Repository Structure
```text
├── docs/                  # Interface specifications (interface_spec.md) & architecture diagrams
├── rtl/                   # Synthesizable Verilog/SystemVerilog source files
│   ├── aes_core/          # Term 1: AES-128 block encryption & key expansion
│   └── aes_gcm/           # Term 2: Counter mode, GHASH, and packet control engine
├── tb/                    # Self-checking HDL testbenches (NIST FIPS 197 test vectors)
├── constraints/           # Basys 3 master XDC pinout and timing constraints
├── scripts/               # Python reference models, test vector generators, and benchmark plots
└── releases/              # Verified FPGA bitstreams (.bit) for hardware testing
```

---

## 🗓️ Project Roadmap & Milestones

### Term 1: Standalone AES-128 Core
- [ ] **Weeks 1–2:** Architecture selection & Interface Specification sign-off with Students 3, 4, and 5.
- [ ] **Weeks 3–4:** RTL implementation of AES-128 encryption and key schedule + NIST simulation verification.
- [ ] **Weeks 5–7 (`Milestone 1`):** Basys 3 FPGA bring-up, cycle latency, and resource utilization baseline.
- [ ] **Weeks 9–12:** Consecutive block streaming interface, flow control, and host-to-FPGA throughput benchmarks.
- [ ] **Weeks 13–15 (`Milestone 2`):** Final regression testing, core freeze, and integration handoff.

### Term 2: AES-GCM Packet Engine
- [ ] **Weeks 1–2:** AES-GCM packet engine architecture proposal & HW/SW boundary definition.
- [ ] **Weeks 3–7 (`Milestone 3`):** GHASH + Counter + AES integration, tag verification gating, and first protected two-PC transfer.
- [ ] **Weeks 9–12:** Comparative benchmarking (SW-only vs. AES-only offload vs. Full AES-GCM offload).
- [ ] **Weeks 13–15 (`Milestone 4`):** Final validation, reproducible benchmark scripts, and final defense release.

---

## 🛠️ Tools & Environment
* **FPGA Board:** Digilent Basys 3 (`xc7a35tcpg236-1`)
* **EDA Toolchain:** Xilinx Vivado Design Suite (Synthesis, Implementation, Simulator)
* **HDL Language:** Verilog / SystemVerilog
* **Verification & Analysis:** Python 3 (`cryptography` library), Jupyter Notebook

---

## 🚀 Quick Start (Simulation)
1. Clone the repository:
   ```bash
   git clone https://github.com<your-username>/<your-repo-name>.git
   ```
2. Open **Vivado** and create a new RTL project targeting the `Basys 3` board.
3. Add all source files from `rtl/aes_core/` and simulation files from `tb/`.
4. Run **Behavioral Simulation** to verify outputs against NIST FIPS 197 known-answer vectors.
5. *(Optional)* Run Python reference verification:
   ```bash
   python scripts/verify_aes.py
   ```

---

## 📄 Documentation
For detailed pinout, byte-ordering (Big-Endian), and handshake signal timing (`key_valid`, `data_in_valid`, `key_clear`), please refer to [`docs/interface_spec.md`](docs/interface_spec.md).
