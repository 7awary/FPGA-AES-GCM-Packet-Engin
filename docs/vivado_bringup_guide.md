# 🚀 Vivado Simulation & Basys 3 Bring-Up Guide

This guide provides step-by-step instructions to simulate the **AES-128 Core**, generate the FPGA bitstream, and verify hardware execution on the **Digilent Basys 3 (`xc7a35tcpg236-1`)** board for **Milestone 1**.

---

## 🧪 Part 1: Behavioral Simulation (Verification)

1. **Create Vivado Project:**
   * Open **Xilinx Vivado** and click **Create Project**.
   * Select **RTL Project** and check *"Do not specify sources at this time"*.
   * Choose the **Basys 3** board (or part `xc7a35tcpg236-1`).
2. **Add Source & Simulation Files:**
   * Click **Add Sources** -> **Add or create design sources** -> Add all `.v` files from `rtl/aes_core/`.
   * Click **Add Sources** -> **Add or create simulation sources** -> Add `tb/tb_aes128.v`.
3. **Set Top Modules:**
   * Under **Design Sources**, right-click `aes128_top` and select **Set as Top**.
   * Under **Simulation Sources**, ensure `tb_aes128` is set as Top.
4. **Run Simulation:**
   * In the left **Flow Navigator**, click **Run Simulation** -> **Run Behavioral Simulation**.
   * Check the **Tcl Console** at the bottom for the verification message:
     ```text
     Expected Ciphertext : 69c4e0d86a7b0430d8cdb78070b4c55a
     Actual Ciphertext   : 69c4e0d86a7b0430d8cdb78070b4c55a
     RESULT: [PASS] AES-128 Encryption Verified Successfully!
     ```
   * *(Optional)* Run `python scripts/verify_aes.py` to cross-check with the Python software reference.

---

## ⚡ Part 2: Basys 3 Hardware Bring-Up (On-Board Test)

To verify the core directly on the Basys 3 board without external PC drivers, use the `basys3_demo_top` self-checking wrapper.

1. **Configure Top Module & Constraints:**
   * Under **Design Sources**, right-click `basys3_demo_top` and select **Set as Top**.
   * Click **Add Sources** -> **Add or create constraints** -> Add `constraints/Basys3_demo.xdc`.
2. **Generate Bitstream:**
   * Click **Generate Bitstream** in the left **Flow Navigator** (this automatically runs Synthesis and Implementation).
   * Once complete, save a copy of the generated `.bit` file into the `releases/` folder.
3. **Program the Basys 3 Board:**
   * Connect the Basys 3 board via USB and turn it **ON**.
   * Open **Hardware Manager** -> **Open Target** -> **Auto Connect**.
   * Click **Program Device** and select the generated `.bit` file.
4. **Verify On-Board LED Status:**
   * **`LED[0]` ON (Green):** Encryption succeeded and matched the NIST FIPS 197 test vector.
   * **`LED[1]` ON:** Mismatch error detected.
   * **`btnC` (Center Button):** Press to reset and re-run the hardware test.

---

## 📊 Part 3: Recording Milestone 1 Metrics
After **Implementation** finishes in Vivado, open the **Project Summary** tab and record the following baseline numbers in your Milestone 1 report:
* **Clock Frequency:** `100 MHz` (Verify **WNS - Worst Negative Slack** is positive `>= 0 ns`).
* **Block Latency:** `11 clock cycles` per 128-bit block (`110 ns` at 100 MHz).
* **Resource Utilization:** Record **Slice LUTs**, **Slice Registers (Flip-Flops)**, and **BRAM** count (should be `0` BRAMs).
