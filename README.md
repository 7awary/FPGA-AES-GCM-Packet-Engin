# 🔐 FPGA AES-128 & AES-GCM Packet Engine (Basys 3)

[![FPGA](https://shields.io)]()
[![HDL](https://shields.io)]()
[![EDA](https://shields.io)]()
[![Standard](https://shields.io)]()

## 📌 Overview
This repository contains the synthesizable hardware description (RTL), self-checking verification testbenches, on-board demo wrappers, and Python reference scripts for an **AES-128 Cryptographic Core** and **AES-GCM Authenticated Packet Engine** targeting the **Digilent Basys 3 (`xc7a35tcpg236-1`)** FPGA.

This work represents **Elhawary's contribution** to a multi-student senior engineering project evaluating hardware-accelerated secure communication over a two-PC FPGA baseband link.

### Research Question
> *How does moving AES-GCM packet processing onto the FPGA affect goodput, delay, host CPU use, and FPGA resources compared with offloading AES block encryption alone?*

---

## 🏗️ System Architecture & Team Integration
To fit comfortably within the Basys 3 (`Artix-7 35T`) resource budget alongside other team modules, the core utilizes a resource-efficient **iterative architecture** (1 round per clock cycle) running at **100 MHz** with a standardized `valid`/`ready` streaming handshake.

* **Elhawary (This Repo):** Standalone AES-128 core (Term 1) and full AES-GCM packet engine with GHASH authentication (Term 2).
* **Student 3:** Shared SHA-256 / HMAC-SHA-256 streaming accelerator for file digest verification.
* **Student 4:** Two-PC web interface, host service, protocol stack (IPsec ESP), and FPGA baseband transceiver integration.
* **Student 5:** Hardware Key Management Controller (Single-slot & Two-slot zero-interruption key rotation).

---

## 📂 Repository Structure
```text
├── docs/                           # Engineering specs, team decisions & Milestone reports
│   ├── interface_spec.md           # Pinout, byte-ordering (Big-Endian) & handshake timing
│   ├── team_decisions.md           # Architecture sign-off sheet across Elhawary & team
│   ├── vivado_bringup_guide.md     # Step-by-step simulation & Basys 3 hardware bring-up guide
│   └── milestone1_report.md        # Milestone 1 latency & resource utilization report template
├── rtl/                            # Synthesizable Verilog source files
│   ├── aes_core/                   # Term 1: AES-128 Core & Basys 3 Demo Wrapper
│   │   ├── aes128_top.v            # Top-level iterative AES-128 core with key zeroization
│   │   ├── aes_round.v             # Single-round datapath (SubBytes, ShiftRows, MixColumns, AddRoundKey)
│   │   ├── aes_key_expand.v        # On-the-fly 128-bit round key generator
│   │   ├── aes_sbox.v              # 256-entry substitution box LUT
│   │   └── basys3_demo_top.v       # Self-checking on-board LED verification wrapper
│   └── aes_gcm/                    # Term 2: Counter mode, GHASH & packet control engine
├── tb/                             # Self-checking HDL testbenches
│   └── tb_aes128.v                 # Verifies NIST FIPS 197 vector, consecutive blocks & key clear
├── constraints/                    # FPGA pinout & clock constraints
│   └── Basys3_demo.xdc             # Master constraints for 100 MHz clock, btnC reset & status LEDs
├── scripts/                        # Software verification & analysis
│   └── verify_aes.py               # Python reference script using standard cryptography library
└── releases/                       # Verified FPGA bitstreams (.bit) for hardware deployment
```

---

## 🚀 Quick Start (Simulation & Hardware Test)

1. **Clone the Repository:**
   ```bash
   git clone https://github.com
   cd FPGA-AES-GCM-Packet-Engin
   ```
2. **Run Python Reference Check:**
   ```bash
   pip install cryptography
   python scripts/verify_aes.py
   ```
3. **Simulate & Deploy in Vivado:**
   * Follow the detailed step-by-step instructions in [`docs/vivado_bringup_guide.md`](docs/vivado_bringup_guide.md) to run behavioral simulation (`[PASS]` check) and generate the bitstream for the **Basys 3** board.

---

## 🗓️ Project Roadmap & Milestones

### Term 1: Standalone AES-128 Core
- [x] **Weeks 1–2:** Architecture selection & Interface Specification (`docs/interface_spec.md`).
- [x] **Weeks 3–4:** RTL implementation of AES-128 encryption, key schedule & NIST testbench.
- [ ] **Weeks 5–7 (`Milestone 1`):** Basys 3 FPGA bring-up, cycle latency (`11 cycles`), and resource baseline (`docs/milestone1_report.md`).
- [ ] **Weeks 9–12:** Consecutive block streaming interface, flow control, and throughput benchmarks.
- [ ] **Weeks 13–15 (`Milestone 2`):** Final regression testing, core freeze, and integration handoff to Students 4 & 5.

### Term 2: AES-GCM Packet Engine
- [ ] **Weeks 1–2:** AES-GCM packet engine architecture proposal & HW/SW boundary definition.
- [ ] **Weeks 3–7 (`Milestone 3`):** GHASH + Counter + AES integration, tag verification gating, and first protected two-PC transfer.
- [ ] **Weeks 9–12:** Comparative benchmarking (SW-only vs. AES-only offload vs. Full AES-GCM offload).
- [ ] **Weeks 13–15 (`Milestone 4`):** Final validation, reproducible benchmark scripts, and final defense release.

---

## 📄 Key Documentation
* **[Interface Specification](docs/interface_spec.md):** Full signal definitions, Big-Endian byte alignment, and `key_clear` zeroization protocol.
* **[Team Decisions](docs/team_decisions.md):** Shared system parameters agreed upon by the project team.
* **[Vivado Bring-Up Guide](docs/vivado_bringup_guide.md):** Instructions for simulation and on-board LED testing.
* 
