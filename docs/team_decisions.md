# 🤝 Team Architecture & Interface Decisions (Basys 3 FPGA)

**Purpose:** This document outlines the key engineering choices required to integrate **Student 2 (AES-128/GCM)**, **Student 3 (SHA-256/HMAC)**, **Student 4 (Transceiver/Host Stack)**, and **Student 5 (Key Manager)** on the **Digilent Basys 3 (`XC7A35T`)** FPGA.

> **Instructions for Team:** Please review the options below. **Option A** is pre-selected as the recommended baseline for Basys 3 resource efficiency. Confirm your agreement in the Sign-off table at the bottom.

---

## 1. Data Bus Handshake Protocol
How modules signal valid data and backpressure across internal boundaries.

* **[x] Option A (Recommended):** **AXI4-Stream Style (`valid` / `ready`)**
  * *Pros:* Standard, supports backpressure, seamless consecutive block streaming.
* **[ ] Option B:** **Pulse Control (`start` / `done`)**
  * *Pros:* Slightly simpler FSM for single blocks. *Cons:* Adds latency overhead between consecutive blocks.

---

## 2. Internal Data Bus Width
How 128-bit AES blocks and keys are transferred internally on the FPGA fabric.

* **[x] Option A (Recommended):** **128-bit Parallel Bus**
  * *Pros:* Single-cycle block transfer between Student 4's framing logic and Student 2's AES core.
* **[ ] Option B:** **32-bit or 8-bit Serial Stream**
  * *Pros:* Uses fewer routing wires. *Cons:* Requires extra shift registers and 4–16 cycles per block transfer.

---

## 3. Byte Ordering (Endianness)
Byte alignment between Python/Host software and FPGA hardware registers.

* **[x] Option A (Recommended):** **Big-Endian (Network Byte Order)**
  * *Details:* First byte of payload maps to MSB `data[127:120]`. Matches FIPS-197 AES standard and IPsec network order.
* **[ ] Option B:** **Little-Endian**
  * *Details:* First byte maps to LSB `data[7:0]`. Requires byte-swapping logic in hardware.

---

## 4. Key Loading & Zeroization Interface (Student 2 ↔ Student 5)
How Student 5's Key Manager delivers and clears keys in the AES engine.

* **[x] Option A (Recommended):** **Dedicated Key Port (`key_in[127:0]`, `key_valid`, `key_clear`, `key_cleared`)**
  * *Pros:* Clean separation between key control and data path; instant hardware zeroization.
* **[ ] Option B:** **Shared Data Bus (`is_key` flag)**
  * *Pros:* Fewer ports. *Cons:* Complicates packet control state machines.

---

## 5. System Clock & AES Core Architecture
Balancing clock speed and LUT/FF utilization on the Basys 3 (`Artix-7 35T`).

* **[x] Option A (Recommended):** **100 MHz System Clock + Iterative AES Core (1 Round/Cycle)**
  * *Pros:* Uses `< 5%` of Basys 3 LUTs, leaving plenty of room for SHA-256 (Student 3) and Transceiver logic (Student 4). Latency = 11 cycles/block.
* **[ ] Option B:** **50 MHz System Clock + Iterative AES Core**
  * *Pros:* Easier timing closure if routing becomes congested in Term 2.
* **[ ] Option C:** **100 MHz + Fully Pipelined AES Core**
  * *Pros:* 1 block/cycle throughput. *Cons:* Uses `> 40%` of Basys 3 resources (high risk of exceeding board capacity).

---

## 6. Reset Polarity & Timing
Global reset convention across all team RTL modules.

* **[x] Option A (Recommended):** **Active-Low Synchronous Reset (`rst_n`)**
  * *Pros:* Xilinx Artix-7 recommended coding style; avoids dedicated global reset routing issues.
* **[ ] Option B:** **Active-High Asynchronous Reset (`rst`)**
  * *Pros:* Immediate reset without clock edge.

---

## ✅ Team Sign-Off Table
Once agreed upon during the Week 1–2 meeting, update your status below:

| Role | Student | Status | Notes / Selected Overrides |
| :--- | :--- | :--- | :--- |
| **AES-128 / GCM Engine** | Student 2 | ✅ Agreed | Baseline author |
| **SHA-256 / HMAC Engine** | Student 3 | ⏳ Pending | Confirm `valid`/`ready` & `rst_n` match |
| **Transceiver & Host UI** | Student 4 | ⏳ Pending | Confirm `128-bit` width & `Big-Endian` |
| **Key Manager Controller** | Student 5 | ⏳ Pending | Confirm `key_clear` / `key_cleared` handshake |
