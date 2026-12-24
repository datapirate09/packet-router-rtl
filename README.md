# 4×4 Packet Switch — SystemVerilog RTL

## Overview

A 4×4 packet switch designed and implemented in SystemVerilog. The design routes incoming packets from four independent input ports to one of four output ports based on the destination address encoded in each packet.

The architecture uses independent input FIFOs, input FSMs, output arbiters, and output multiplexers to support concurrent packet transfers to different destinations while resolving contention when multiple inputs request the same output.

## Block Diagram

The block diagram shown below depicts the scenario for 1 input and 1 output. Hence one input fsm and one output arbiter have been represented. The same structure is replicated for each input and output in the 4x4 packet switch

![4x4 Packet Switch](block_diagram/packet_router_single_block_diagram.jpg)

## Architecture

The design consists of four major components:

1. **Input FIFOs**
   - Each input port has an independent synchronous FIFO with a depth of 8 entries.
   - Stores incoming packet entries.
   - Provides packet metadata, including start-of-packet, end-of-packet, and destination information.
   - Uses registered read data.

2. **Input FSMs**
   - Each input FIFO is controlled by its own FSM.
   - Detects the beginning of a packet and extracts its destination.
   - Sends a request to the corresponding output arbiter.
   - Waits for an arbitration grant before transmitting.
   - Retains the packet destination throughout transmission.
   - Signals packet completion when the end-of-packet entry is reached.

3. **Output Arbiters**
   - Each output port has an independent arbiter.
   - Receives requests from all four input FSMs.
   - Uses a round-robin arbitration policy to resolve contention.
   - Grants access to one input at a time.
   - Retains ownership until the packet is complete.
   - Generates an output-valid signal aligned with the FIFO read data.

4. **Output Multiplexers**
   - Each output port has its own 4-to-1 multiplexer.
   - Selects the data from the input FIFO granted by its corresponding arbiter.
   - Routes the selected packet entry to the appropriate output.

## Packet Format

Each FIFO entry is 18 bits wide.

| Bits | Description |
|---|---|
| [17] | End-of-packet (STOP) |
| [16] | Start-of-packet (START) |
| [15:14] | 2-bit destination address |
| [13:0] | Payload |

The 2-bit destination address supports four output ports.

| Destination bits | Output port |
|---|---|
| 00 | Output 0 |
| 01 | Output 1 |
| 10 | Output 2 |
| 11 | Output 3 |

## Arbitration and Packet Transfer

- Each input FSM independently monitors its FIFO for a new packet.
- On detecting a START entry, the FSM captures the destination address.
- The FSM requests access to the corresponding output arbiter.
- The arbiter grants access according to its round-robin arbitration policy.
- Once granted, the input FSM begins reading entries from its FIFO.
- The corresponding output multiplexer selects that input's data.
- The arbiter maintains ownership until the STOP entry is transmitted.
- On packet completion, the arbiter releases the output and advances its arbitration pointer.

Since each output has an independent arbiter, packets destined for different outputs can be transmitted concurrently. When multiple inputs request the same output, the arbiter serializes their access.

## Key Features

- 4 input ports and 4 output ports.
- Independent depth-8 synchronous FIFOs.
- Independent input FSMs.
- Independent round-robin output arbiters.
- Destination-based packet routing.
- Packet-level output ownership.
- Concurrent transfers across different output ports.
- Output-valid signalling aligned with FIFO read data.
- Modular SystemVerilog design.

## Verification

The design was integrated and simulated using QuestaSim.

The testbench exercises:

1. **Different destinations:** Two input ports transmit packets to different output ports, demonstrating concurrent transfers.
2. **Same destination:** Two input ports request the same output port, exercising arbitration and sequential packet transmission.

Simulation waveforms were inspected to verify request generation, arbitration grants, FIFO reads, output multiplexing, packet completion, and output-valid timing.
