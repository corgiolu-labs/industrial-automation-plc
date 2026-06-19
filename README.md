# ⚙️ Industrial Automation & PLC

Control engineering on **Siemens PLCs** (STEP 7 · TIA Portal), **HMI** panels and
**electrical panels** — from field wiring to the control logic that runs the
machine. This repo collects the **patterns and reference code** I work with in
**IEC 61131-3 Structured Text**, plus the control architecture behind them.

<p align="center">
  <img src="docs/architecture.svg" width="820"><br>
  <em>The same loop everywhere: read inputs → run deterministic logic → drive outputs, with safety always overriding.</em>
</p>

## Where this comes from

Automation has been part of my hands-on engineering for a long time, alongside electronics and robotics:

- **It started with ladder logic** — **3 years on a Siemens S7-200** (LAD / KOP) at technical high school: the classic carry-bridge and drilling-machine exercises that teach you to think in **scan cycles and interlocks**.
- **PLC / HMI across two ecosystems** — **Siemens S7** (STEP 7 / TIA Portal · LAD / FBD / SCL) and **Beckhoff TwinCAT** (IEC 61131-3 + TwinCAT HMI), the latter during my **Mechatronics ITS**.
- **Industrial robotics & process automation** — automation technician in a **food-industry plant** (olive-oil processing) and at an automation-software company, on **6-axis industrial robots** and PLC-controlled lines.
- **Electrical panels & field wiring** — building and commissioning control cabinets; background in wind/PV and high-voltage-adjacent installations (technical institute + field certifications).
- It connects directly to my embedded/robotics work — [JONNY5](https://github.com/corgiolu-labs/jonny5) (real-time motion control) and the [DED powder-flow sensor](https://github.com/corgiolu-labs/ded-powder-flow-sensor) (a sensor feeding a robotic additive-manufacturing cell).

## What's here

Self-contained **IEC 61131-3 Structured Text** reference blocks — the kind of building blocks a real line is made of:

| File | What it shows |
|---|---|
| [`examples/conveyor_station.st`](examples/conveyor_station.st) | A deterministic **state machine** for a handling station — latched faults, an **E-stop that always wins**, debounced start/stop, and watchdog timeouts (`TON`). |
| [`examples/analog_scaling.st`](examples/analog_scaling.st) | **Field instrumentation**: scale a 4–20 mA / S7-normalized raw word into engineering units, with **wire-break detection** and **hysteresis alarms**. |

These read as Siemens SCL but stay close to vendor-neutral IEC 61131-3, so they map cleanly to CODESYS as well.

## Stack

**PLC:** Siemens S7 (S7-200 ladder → STEP 7 / TIA Portal) · Beckhoff TwinCAT · IEC 61131-3 (SCL / LAD / FBD)
**HMI & supervision:** operator panels · alarms · recipes · SCADA / OPC UA basics
**Field:** digital & analog I/O · 4–20 mA instrumentation · VFD / motor drives · E-stop & safety chains · PROFINET / PROFIBUS
**Electrical:** control-panel design & wiring · commissioning · drawings
**Robotics:** 6-axis industrial robots · RoboDK · cell integration

## A note on honesty

The code here consists of **illustrative reference implementations I wrote for this portfolio** to demonstrate the patterns I use — **not** proprietary code from any employer, and free of any plant-specific or confidential detail. The point is the engineering approach: deterministic logic, safety-first design, and clean field interfacing.

## Author

**Alessandro Corgiolu** — System / Embedded Integration & Validation Engineer
GitHub [@corgiolu-labs](https://github.com/corgiolu-labs) · part of a hardware & controls portfolio that also includes [JONNY5](https://github.com/corgiolu-labs/jonny5), the [UAV LoRa transponder](https://github.com/corgiolu-labs/uav-lora-transponder), the [DED powder-flow sensor](https://github.com/corgiolu-labs/ded-powder-flow-sensor) and the [PCB design journey](https://github.com/corgiolu-labs/pcb-design-journey).
